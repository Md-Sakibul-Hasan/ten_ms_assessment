/// Local contract for persisting which notices have been read.
///
/// A SharedPreferences-backed implementation is added later; the repository
/// only needs this contract so read state survives an app restart.
abstract interface class NoticeLocalDataSource {
  Future<Set<String>> getReadNoticeIds();

  Future<void> saveReadNoticeIds(Set<String> ids);
}
