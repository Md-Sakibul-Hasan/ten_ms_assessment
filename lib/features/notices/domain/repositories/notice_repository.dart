import '../entities/notice.dart';

/// Contract for reading and updating notices.
///
/// Implementations live in the data layer. Presentation depends only on this
/// interface, never on the concrete repository or data sources.
abstract interface class NoticeRepository {
  /// Returns notices, optionally limited to unread ones.
  Future<List<Notice>> getNotices({bool unreadOnly = false});

  /// Marks a single notice as read.
  Future<void> markAsRead(String id);

  /// Marks every notice as read and returns how many were updated.
  Future<int> markAllAsRead();
}
