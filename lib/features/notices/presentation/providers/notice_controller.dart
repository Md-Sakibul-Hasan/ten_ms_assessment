import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../app/di/notices_di.dart';
import '../../domain/entities/notice.dart';
import 'notice_state.dart';

part 'notice_controller.g.dart';

/// Owns the notices list and all notice business logic.
///
/// The public state is `AsyncValue<NoticeState>`, so loading, data and error
/// are first-class. Filtering, expanded state and the unread count live in
/// separate providers derived from this data.
@Riverpod(keepAlive: true)
class NoticeController extends _$NoticeController {
  bool _isFetching = false;
  bool _isMarkingAll = false;
  final Set<String> _pendingReads = <String>{};

  @override
  Future<NoticeState> build() async {
    final repository = await ref.watch(noticeRepositoryProvider.future);
    final notices = await repository.getNotices();
    return NoticeState(notices: notices);
  }

  /// Re-fetches from the repository. Concurrent calls are ignored.
  ///
  /// When data is already on screen it stays visible during a pull-to-refresh;
  /// a failure is rethrown so the UI can show a Retry snackbar. Without data,
  /// the state moves to loading and then error so the error screen can render.
  Future<void> refresh() async {
    if (_isFetching) return;

    _isFetching = true;
    final hadData = state.hasValue;
    if (!hadData) state = const AsyncLoading<NoticeState>();
    try {
      final repository = await ref.read(noticeRepositoryProvider.future);
      final notices = await repository.getNotices();
      state = AsyncData(NoticeState(notices: notices));
    } catch (error, stackTrace) {
      if (hadData) rethrow;
      state = AsyncError<NoticeState>(error, stackTrace);
    } finally {
      _isFetching = false;
    }
  }

  /// Optimistically marks one notice read, rolling back if the save fails.
  ///
  /// The rethrown AppException lets the UI show a snackbar with Retry while
  /// the list itself stays in the data state.
  Future<void> markAsRead(String id) async {
    final current = state.value;
    if (current == null || _pendingReads.contains(id)) return;

    final index = current.notices.indexWhere((notice) => notice.id == id);
    if (index == -1 || current.notices[index].isRead) return;

    _pendingReads.add(id);
    state = AsyncData(
      current.copyWith(notices: _markRead(current.notices, id)),
    );

    try {
      final repository = await ref.read(noticeRepositoryProvider.future);
      await repository.markAsRead(id);
    } catch (_) {
      _revertRead(id);
      rethrow;
    } finally {
      _pendingReads.remove(id);
    }
  }

  /// Optimistically marks every notice read, restoring the previous snapshot
  /// if the save fails.
  Future<void> markAllAsRead() async {
    if (_isMarkingAll) return;

    final current = state.value;
    if (current == null || current.unreadCount == 0) return;

    _isMarkingAll = true;
    final previous = current;
    state = AsyncData(
      current.copyWith(
        notices: current.notices
            .map(
              (notice) =>
                  notice.isRead ? notice : notice.copyWith(isRead: true),
            )
            .toList(growable: false),
      ),
    );

    try {
      final repository = await ref.read(noticeRepositoryProvider.future);
      await repository.markAllAsRead();
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    } finally {
      _isMarkingAll = false;
    }
  }

  List<Notice> _markRead(List<Notice> notices, String id) {
    return notices
        .map(
          (notice) => notice.id == id ? notice.copyWith(isRead: true) : notice,
        )
        .toList(growable: false);
  }

  void _revertRead(String id) {
    final current = state.value;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(
        notices: current.notices
            .map(
              (notice) =>
                  notice.id == id ? notice.copyWith(isRead: false) : notice,
            )
            .toList(growable: false),
      ),
    );
  }
}
