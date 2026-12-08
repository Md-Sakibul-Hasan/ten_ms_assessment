import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_state.freezed.dart';

/// Immutable snapshot of the notices held by the controller.
///
/// The async wrapper (loading/error) lives in Riverpod's `AsyncValue`; this
/// class only describes the successful data payload.
@freezed
abstract class NoticeState with _$NoticeState {
  const NoticeState._();

  const factory NoticeState({required List<Notice> notices}) = _NoticeState;

  /// Number of notices that are still unread.
  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  /// Unread notices computed locally from the current data.
  List<Notice> get unreadNotices =>
      notices.where((notice) => !notice.isRead).toList(growable: false);
}
