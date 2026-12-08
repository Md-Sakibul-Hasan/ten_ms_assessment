import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/notices/data/datasources/mock/mock_notice_api.dart';
import '../../features/notices/data/datasources/mock/mock_notice_api_adapter.dart';
import '../../features/notices/data/datasources/notice_local_data_source_impl.dart';
import '../../features/notices/data/datasources/notice_remote_data_source_impl.dart';
import '../../features/notices/data/repositories/notice_repository_impl.dart';
import '../../features/notices/domain/repositories/notice_repository.dart';

part 'notices_di.g.dart';

/// Exposes the shared mock adapter so debug builds can trigger one-shot
/// failures (`debugFailNextLoad` / `debugFailNextSave`).
@Riverpod(keepAlive: true)
Future<MockNoticeApiAdapter> mockNoticeApiAdapter(Ref ref) {
  return MockNoticeApi.createAdapter();
}

/// Composition root for the notices feature.
///
/// Presentation depends on [NoticeRepository]; only this file knows about
/// [MockNoticeApi], Dio or the concrete data sources. The adapter is kept
/// alive so its in-memory read state is shared across requests.
@Riverpod(keepAlive: true)
Future<NoticeRepository> noticeRepository(Ref ref) async {
  final adapter = await ref.watch(mockNoticeApiAdapterProvider.future);
  final dio = Dio(BaseOptions(baseUrl: MockNoticeApi.baseUrl))
    ..httpClientAdapter = adapter;
  final preferences = await SharedPreferences.getInstance();

  return NoticeRepositoryImpl(
    remoteDataSource: NoticeRemoteDataSourceImpl(dio: dio),
    localDataSource: NoticeLocalDataSourceImpl(preferences: preferences),
  );
}
