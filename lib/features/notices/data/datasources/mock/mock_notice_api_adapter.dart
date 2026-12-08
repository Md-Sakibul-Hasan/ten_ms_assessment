import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../models/notice_model.dart';
import '../../models/notices_response_model.dart';

/// An in-memory implementation of Dio's [HttpClientAdapter].
///
/// It behaves like a tiny stateful HTTP server: it owns the notices, keeps
/// read state between requests, applies realistic delays and returns JSON
/// responses with real status codes. Because it plugs into Dio at the adapter
/// level, the rest of the data layer uses ordinary Dio calls and never knows
/// the API is mocked.
class MockNoticeApiAdapter implements HttpClientAdapter {
  MockNoticeApiAdapter({
    required List<NoticeModel> seedNotices,
    this.getDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  }) : _notices = List<NoticeModel>.of(seedNotices);

  /// Builds the adapter from a JSON document shaped like `{ "notices": [...] }`.
  factory MockNoticeApiAdapter.fromJsonString(
    String source, {
    Duration getDelay = const Duration(seconds: 5),
    Duration saveDelay = const Duration(milliseconds: 500),
  }) {
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    final notices = (decoded['notices'] as List<dynamic>)
        .map((item) => NoticeModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    return MockNoticeApiAdapter(
      seedNotices: notices,
      getDelay: getDelay,
      saveDelay: saveDelay,
    );
  }

  /// Delay applied to every GET so the loading skeleton is visible.
  final Duration getDelay;

  /// Smaller delay applied to save requests.
  final Duration saveDelay;

  final List<NoticeModel> _notices;

  bool _failNextLoad = false;
  bool _failNextSave = false;

  /// Makes the next GET fail with HTTP 500, then automatically resets.
  void debugFailNextLoad() => _failNextLoad = true;

  /// Makes the next save (single or bulk) fail with HTTP 500, then resets.
  void debugFailNextSave() => _failNextSave = true;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final method = options.method.toUpperCase();
    final path = options.uri.path;

    if (method == 'GET' && path == '/notices') {
      return _getNotices(options, cancelFuture);
    }

    if (method == 'POST') {
      if (path == '/notices/read-all') {
        return _markAllAsRead(cancelFuture);
      }

      final match = RegExp(r'^/notices/([^/]+)/read$').firstMatch(path);
      if (match != null) {
        return _markAsRead(Uri.decodeComponent(match.group(1)!), cancelFuture);
      }
    }

    return _jsonResponse(<String, dynamic>{
      'error': 'not_found',
      'message': 'No mock route for $method $path',
    }, statusCode: 404);
  }

  Future<ResponseBody> _getNotices(
    RequestOptions options,
    Future<void>? cancelFuture,
  ) async {
    await _wait(getDelay, cancelFuture, options);

    if (_failNextLoad) {
      _failNextLoad = false;
      return _jsonResponse(<String, dynamic>{
        'error': 'internal_server_error',
        'message': 'The next load was configured to fail.',
      }, statusCode: 500);
    }

    final onlyUnread = options.uri.queryParameters['filter'] == 'unread';
    final visible = onlyUnread
        ? _notices.where((notice) => !notice.isRead).toList(growable: false)
        : List<NoticeModel>.of(_notices);

    final response = NoticesResponseModel(
      serverTime: DateTime.now().toUtc().toIso8601String(),
      notices: visible,
    );
    return _jsonResponse(response.toJson());
  }

  Future<ResponseBody> _markAsRead(
    String id,
    Future<void>? cancelFuture,
  ) async {
    await _wait(saveDelay, cancelFuture, null);

    if (_failNextSave) {
      _failNextSave = false;
      return _jsonResponse(<String, dynamic>{
        'error': 'internal_server_error',
        'message': 'The next save was configured to fail.',
      }, statusCode: 500);
    }

    final index = _notices.indexWhere((notice) => notice.id == id);
    if (index == -1) {
      return _jsonResponse(<String, dynamic>{
        'error': 'not_found',
        'message': 'Notice $id was not found.',
      }, statusCode: 404);
    }

    _notices[index] = _notices[index].copyWith(isRead: true);
    return _jsonResponse(<String, dynamic>{'id': id, 'is_read': true});
  }

  Future<ResponseBody> _markAllAsRead(Future<void>? cancelFuture) async {
    await _wait(saveDelay, cancelFuture, null);

    if (_failNextSave) {
      _failNextSave = false;
      return _jsonResponse(<String, dynamic>{
        'error': 'internal_server_error',
        'message': 'The next save was configured to fail.',
      }, statusCode: 500);
    }

    var updated = 0;
    for (var i = 0; i < _notices.length; i++) {
      if (!_notices[i].isRead) {
        _notices[i] = _notices[i].copyWith(isRead: true);
        updated++;
      }
    }
    return _jsonResponse(<String, dynamic>{'updated': updated});
  }

  Future<void> _wait(
    Duration duration,
    Future<void>? cancelFuture,
    RequestOptions? options,
  ) async {
    if (duration <= Duration.zero) {
      return;
    }

    final delay = Future<void>.delayed(duration);
    if (cancelFuture == null || options == null) {
      await delay;
      return;
    }

    final cancelled = cancelFuture.then<void>(
      (_) => throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
      ),
    );
    await Future.any<void>(<Future<void>>[delay, cancelled]);
  }

  ResponseBody _jsonResponse(Object? body, {int statusCode = 200}) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {
    // In-memory adapter: nothing to release.
  }
}
