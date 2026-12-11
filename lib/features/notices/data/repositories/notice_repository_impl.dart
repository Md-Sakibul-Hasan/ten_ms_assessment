import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_local_data_source.dart';
import '../datasources/notice_remote_data_source.dart';

/// Data-layer implementation that coordinates remote and local sources.
///
/// Responsibilities:
/// * fetch wire models and map them to domain [Notice] entities;
/// * merge persisted read state with the server response;
/// * keep read state in sync after successful saves;
/// * guarantee callers only ever see [AppException] subtypes.
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remoteDataSource,
    required NoticeLocalDataSource localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource;

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;

  /// Ids seen during loads, used to persist read-all without an extra GET.
  final Set<String> _knownIds = <String>{};

  @override
  Future<List<Notice>> getNotices() => _guard(() => _load());

  @override
  Future<List<Notice>> getUnreadNotices() =>
      _guard(() => _load(unreadOnly: true));

  @override
  Future<void> markAsRead(String id) => _guard(() async {
    await _remote.markAsRead(id);
    _knownIds.add(id);

    final readIds = await _local.getReadNoticeIds();
    await _local.saveReadNoticeIds(<String>{...readIds, id});
  });

  @override
  Future<int> markAllAsRead() => _guard(() async {
    final updated = await _remote.markAllAsRead();

    final ids = _knownIds.isNotEmpty
        ? Set<String>.of(_knownIds)
        : (await _remote.fetchNotices()).notices
              .map((model) => model.id)
              .toSet();
    _knownIds.addAll(ids);

    await _local.saveReadNoticeIds(ids);
    return updated;
  });

  Future<List<Notice>> _load({bool unreadOnly = false}) async {
    final response = await _remote.fetchNotices(unreadOnly: unreadOnly);
    final readIds = await _local.getReadNoticeIds();

    _knownIds.addAll(response.notices.map((model) => model.id));

    final notices =
        response.notices
            .map((model) => model.toEntity())
            .map(
              (notice) => notice.copyWith(
                isRead: notice.isRead || readIds.contains(notice.id),
              ),
            )
            .toList()
          ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    if (!unreadOnly) {
      return notices;
    }
    return notices.where((notice) => !notice.isRead).toList(growable: false);
  }

  /// Ensures only expected app exceptions escape the repository.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(cause: error);
    }
  }
}
