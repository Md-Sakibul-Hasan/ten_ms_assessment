import '../entities/notice.dart';

/// Contract for reading and updating notices.
///
/// Implementations live in the data layer. Presentation depends only on this
/// interface, never on the concrete repository, data sources or Dio.
abstract interface class NoticeRepository {
  /// Returns every notice, newest first.
  Future<List<Notice>> getNotices();

  /// Returns only notices that are still unread.
  Future<List<Notice>> getUnreadNotices();

  /// Marks a single notice as read.
  Future<void> markAsRead(String id);

  /// Marks every notice as read and returns how many were updated.
  Future<int> markAllAsRead();
}
