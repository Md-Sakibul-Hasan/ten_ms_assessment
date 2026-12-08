import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/app_exception.dart';
import 'notice_local_data_source.dart';

/// Persists read notice ids with [SharedPreferences].
///
/// This is what lets read state survive an app restart.
class NoticeLocalDataSourceImpl implements NoticeLocalDataSource {
  NoticeLocalDataSourceImpl({required SharedPreferences preferences})
    : _preferences = preferences;

  final SharedPreferences _preferences;

  @override
  Future<Set<String>> getReadNoticeIds() async {
    try {
      final ids = _preferences.getStringList(StorageKeys.readNoticeIds);
      return ids?.toSet() ?? <String>{};
    } catch (error) {
      throw CacheException(cause: error);
    }
  }

  @override
  Future<void> saveReadNoticeIds(Set<String> ids) async {
    try {
      final saved = await _preferences.setStringList(
        StorageKeys.readNoticeIds,
        ids.toList(growable: false),
      );
      if (!saved) {
        throw const CacheException(message: 'Read state could not be saved.');
      }
    } on AppException {
      rethrow;
    } catch (error) {
      throw CacheException(cause: error);
    }
  }
}
