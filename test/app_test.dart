import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/app/app.dart';
import 'package:ten_ms_assessment/app/di/notices_di.dart';
import 'package:ten_ms_assessment/core/localization/app_localizations.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice_category.dart';
import 'package:ten_ms_assessment/features/notices/domain/repositories/notice_repository.dart';

class _StubRepository implements NoticeRepository {
  @override
  Future<List<Notice>> getNotices() async => <Notice>[
    const Notice(
      id: 'a',
      category: NoticeCategory.general,
      titleEn: 'Welcome notice',
      titleBn: 'স্বাগতম নোটিশ',
      bodyEn: 'Body',
      bodyBn: 'বিস্তারিত',
      publishedAt: '09:00:00',
      isRead: false,
    ),
  ];

  @override
  Future<List<Notice>> getUnreadNotices() async => const <Notice>[];

  @override
  Future<void> markAsRead(String id) async {}

  @override
  Future<int> markAllAsRead() async => 0;
}

class _MapAssetLoader extends AssetLoader {
  const _MapAssetLoader();

  static final Map<String, Map<String, dynamic>> _data =
      <String, Map<String, dynamic>>{
        'en':
            jsonDecode(File('assets/translations/en.json').readAsStringSync())
                as Map<String, dynamic>,
        'bn':
            jsonDecode(File('assets/translations/bn.json').readAsStringSync())
                as Map<String, dynamic>,
      };

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      _data[locale.languageCode];
}

void main() {
  testWidgets('app boots into the notice board', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocalization.supportedLocales,
        path: AppLocalization.path,
        fallbackLocale: AppLocalization.fallbackLocale,
        startLocale: const Locale('en'),
        saveLocale: false,
        assetLoader: const _MapAssetLoader(),
        child: ProviderScope(
          retry: (retryCount, error) => null,
          overrides: [
            noticeRepositoryProvider.overrideWith(
              (ref) async => _StubRepository(),
            ),
          ],
          child: const App(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Welcome notice'), findsOneWidget);
  });
}
