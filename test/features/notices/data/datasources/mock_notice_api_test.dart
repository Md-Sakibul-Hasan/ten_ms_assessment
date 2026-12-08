import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/core/errors/app_exception.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/mock/mock_notice_api.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/mock/mock_notice_api_adapter.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/notice_remote_data_source_impl.dart';

const _seedJson = '''
{
  "notices": [
    {
      "id": "a",
      "category": "classes",
      "title_en": "A",
      "title_bn": "ক",
      "body_en": "A body",
      "body_bn": "ক শরীর",
      "published_at": "09:00:00",
      "is_read": false
    },
    {
      "id": "b",
      "category": "exams",
      "title_en": "B",
      "title_bn": "খ",
      "body_en": "B body",
      "body_bn": "খ শরীর",
      "published_at": "10:00:00",
      "is_read": false
    },
    {
      "id": "c",
      "category": "general",
      "title_en": "C",
      "title_bn": "গ",
      "body_en": "C body",
      "body_bn": "গ শরীর",
      "published_at": "11:00:00",
      "is_read": true
    }
  ]
}
''';

({MockNoticeApiAdapter adapter, NoticeRemoteDataSourceImpl dataSource})
_create() {
  final adapter = MockNoticeApiAdapter.fromJsonString(
    _seedJson,
    getDelay: Duration.zero,
    saveDelay: Duration.zero,
  );
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice.local'))
    ..httpClientAdapter = adapter;
  return (adapter: adapter, dataSource: NoticeRemoteDataSourceImpl(dio: dio));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mock configuration', () {
    test('defaults to a 5 second GET delay', () {
      final adapter = MockNoticeApiAdapter.fromJsonString(_seedJson);

      expect(adapter.getDelay, const Duration(seconds: 5));
      expect(adapter.saveDelay, const Duration(milliseconds: 500));
    });

    test('loads exactly 12 notices from the bundled JSON asset', () async {
      final adapter = await MockNoticeApi.createAdapter(
        getDelay: Duration.zero,
        saveDelay: Duration.zero,
      );
      final dio = Dio(BaseOptions(baseUrl: MockNoticeApi.baseUrl))
        ..httpClientAdapter = adapter;
      final dataSource = NoticeRemoteDataSourceImpl(dio: dio);

      final response = await dataSource.fetchNotices();

      expect(response.notices, hasLength(12));
      expect(response.serverTime, isNotEmpty);
      expect(
        response.notices.map((notice) => notice.id).toSet(),
        hasLength(12),
      );
      expect(
        response.notices.map((notice) => notice.category).toSet(),
        containsAll(<String>['classes', 'exams', 'general']),
      );
    });
  });

  group('GET /notices', () {
    test('returns every notice', () async {
      final setup = _create();

      final response = await setup.dataSource.fetchNotices();

      expect(response.notices, hasLength(3));
    });

    test('filters unread notices with ?filter=unread', () async {
      final setup = _create();

      final response = await setup.dataSource.fetchNotices(unreadOnly: true);

      expect(response.notices.map((notice) => notice.id), <String>['a', 'b']);
      expect(response.notices.every((notice) => !notice.isRead), isTrue);
    });
  });

  group('read state', () {
    test('single read is reflected by the next GET', () async {
      final setup = _create();

      await setup.dataSource.markAsRead('a');
      final response = await setup.dataSource.fetchNotices();
      final updated = response.notices.firstWhere((notice) => notice.id == 'a');

      expect(updated.isRead, isTrue);
    });

    test('read-all returns the updated count and persists state', () async {
      final setup = _create();

      final updated = await setup.dataSource.markAllAsRead();
      final response = await setup.dataSource.fetchNotices();

      expect(updated, 2);
      expect(response.notices.every((notice) => notice.isRead), isTrue);
    });
  });

  group('debug failure switches', () {
    test('failNextLoad fails exactly one GET', () async {
      final setup = _create();
      setup.adapter.debugFailNextLoad();

      await expectLater(
        setup.dataSource.fetchNotices(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );

      final response = await setup.dataSource.fetchNotices();
      expect(response.notices, hasLength(3));
    });

    test('failNextSave fails exactly one save', () async {
      final setup = _create();
      setup.adapter.debugFailNextSave();

      await expectLater(
        setup.dataSource.markAsRead('a'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );

      await setup.dataSource.markAsRead('a');
      final response = await setup.dataSource.fetchNotices();
      expect(
        response.notices.firstWhere((notice) => notice.id == 'a').isRead,
        isTrue,
      );
    });

    test('failNextSave also applies to read-all', () async {
      final setup = _create();
      setup.adapter.debugFailNextSave();

      await expectLater(
        setup.dataSource.markAllAsRead(),
        throwsA(isA<ServerException>()),
      );

      expect(await setup.dataSource.markAllAsRead(), 2);
    });
  });

  test('unknown notice returns 404', () async {
    final setup = _create();

    await expectLater(
      setup.dataSource.markAsRead('missing'),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 404),
      ),
    );
  });
}
