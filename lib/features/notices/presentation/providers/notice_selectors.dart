import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import 'expanded_notice.dart';
import 'notice_controller.dart';
import 'notice_filter.dart';

part 'notice_selectors.g.dart';

/// Notices after applying the active filter.
///
/// This is pure local derivation: switching filters never hits the API. In the
/// Unread filter a notice that was just opened stays visible while expanded
/// even though it is already optimistically marked read.
@Riverpod(keepAlive: true)
AsyncValue<List<Notice>> visibleNotices(Ref ref) {
  final filter = ref.watch(noticeFilterControllerProvider);
  final expandedId = ref.watch(expandedNoticeControllerProvider);

  return ref.watch(noticeControllerProvider).whenData((state) {
    return switch (filter) {
      NoticeFilter.all => state.notices,
      NoticeFilter.unread =>
        state.notices
            .where((notice) => !notice.isRead || notice.id == expandedId)
            .toList(growable: false),
      NoticeFilter.exams => _byCategory(state.notices, NoticeCategory.exams),
      NoticeFilter.classes => _byCategory(
        state.notices,
        NoticeCategory.classes,
      ),
      NoticeFilter.general => _byCategory(
        state.notices,
        NoticeCategory.general,
      ),
    };
  });
}

/// Unread count derived from the current notice data.
///
/// Optimistic updates change the controller state immediately, so the count
/// drops at once and "Mark all read" disables without a round trip. Returns 0
/// while loading or on error.
@Riverpod(keepAlive: true)
int unreadCount(Ref ref) {
  return ref.watch(noticeControllerProvider).value?.unreadCount ?? 0;
}

List<Notice> _byCategory(List<Notice> notices, NoticeCategory category) {
  return notices
      .where((notice) => notice.category == category)
      .toList(growable: false);
}
