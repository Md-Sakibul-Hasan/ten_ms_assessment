import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import 'notice_controller.dart';
import 'notice_filter.dart';

part 'notice_selectors.g.dart';

/// Notices after applying the active filter.
///
/// This is pure local derivation: switching filters never hits the API.
@Riverpod(keepAlive: true)
AsyncValue<List<Notice>> visibleNotices(Ref ref) {
  final filter = ref.watch(noticeFilterControllerProvider);

  return ref.watch(noticeControllerProvider).whenData((state) {
    return switch (filter) {
      NoticeFilter.all => state.notices,
      NoticeFilter.unread => state.unreadNotices,
    };
  });
}

/// Unread count derived from the current notice data.
///
/// Optimistic updates change the controller state immediately, so the badge
/// counts down at once. Returns 0 while loading or on error.
@Riverpod(keepAlive: true)
int unreadCount(Ref ref) {
  return ref.watch(noticeControllerProvider).value?.unreadCount ?? 0;
}
