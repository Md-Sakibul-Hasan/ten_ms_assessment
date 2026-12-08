import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import 'mock_notice_api_adapter.dart';

/// Convenience wiring for the mock API.
///
/// Loads the bundled seed JSON and exposes a Dio client (or just the adapter)
/// backed by [MockNoticeApiAdapter]. Asset loading is injectable so tests can
/// supply their own [AssetBundle].
abstract final class MockNoticeApi {
  static const String baseUrl = 'https://mock.notice.local';
  static const String seedAssetPath = 'assets/mock/notices.json';

  static Future<MockNoticeApiAdapter> createAdapter({
    AssetBundle? bundle,
    Duration getDelay = const Duration(seconds: 5),
    Duration saveDelay = const Duration(milliseconds: 500),
  }) async {
    final source = await (bundle ?? rootBundle).loadString(seedAssetPath);
    return MockNoticeApiAdapter.fromJsonString(
      source,
      getDelay: getDelay,
      saveDelay: saveDelay,
    );
  }

  static Future<Dio> createDio({
    AssetBundle? bundle,
    Duration getDelay = const Duration(seconds: 5),
    Duration saveDelay = const Duration(milliseconds: 500),
  }) async {
    final adapter = await createAdapter(
      bundle: bundle,
      getDelay: getDelay,
      saveDelay: saveDelay,
    );
    return Dio(BaseOptions(baseUrl: baseUrl))..httpClientAdapter = adapter;
  }
}
