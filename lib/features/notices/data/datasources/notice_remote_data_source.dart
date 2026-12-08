import '../models/notices_response_model.dart';

/// Remote contract for notices.
///
/// A Dio-backed implementation (mock adapter in this project) will implement
/// this; the rest of the data layer depends only on the contract.
abstract interface class NoticeRemoteDataSource {
  /// Fetches notices, optionally limited to unread ones.
  Future<NoticesResponseModel> fetchNotices({bool unreadOnly = false});

  /// Marks a single notice as read on the server.
  Future<void> markAsRead(String id);

  /// Marks all notices as read and returns the number updated.
  Future<int> markAllAsRead();
}
