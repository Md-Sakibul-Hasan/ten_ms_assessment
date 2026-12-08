import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_local_data_source.dart';
import '../datasources/notice_remote_data_source.dart';

/// Data-layer implementation that coordinates remote and local sources.
///
/// Data sources translate low-level failures into expected exceptions; this
/// class only merges persisted read state with the server response.
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remoteDataSource,
    required NoticeLocalDataSource localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource;

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    final response = await _remote.fetchNotices(unreadOnly: unreadOnly);
    final readIds = await _local.getReadNoticeIds();

    final notices = response.notices
        .map((model) => model.toEntity())
        .map(
          (notice) => notice.copyWith(
            isRead: notice.isRead || readIds.contains(notice.id),
          ),
        )
        .toList(growable: false);

    if (!unreadOnly) {
      return notices;
    }
    return notices.where((notice) => !notice.isRead).toList(growable: false);
  }

  @override
  Future<void> markAsRead(String id) async {
    await _remote.markAsRead(id);
    final readIds = await _local.getReadNoticeIds();
    await _local.saveReadNoticeIds(<String>{...readIds, id});
  }

  @override
  Future<int> markAllAsRead() async {
    final updated = await _remote.markAllAsRead();
    final response = await _remote.fetchNotices();
    await _local.saveReadNoticeIds(
      response.notices.map((model) => model.id).toSet(),
    );
    return updated;
  }
}
