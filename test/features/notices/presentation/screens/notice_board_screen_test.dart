import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/app/di/notices_di.dart';
import 'package:ten_ms_assessment/core/errors/app_exception.dart';
import 'package:ten_ms_assessment/core/localization/app_localizations.dart';
import 'package:ten_ms_assessment/core/theme/app_theme.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice_category.dart';
import 'package:ten_ms_assessment/features/notices/domain/repositories/notice_repository.dart';
import 'package:ten_ms_assessment/features/notices/presentation/screens/notice_board_screen.dart';
import 'package:ten_ms_assessment/features/notices/presentation/widgets/unread_badge.dart';

Notice _notice(
  String id, {
  required String title,
  String? body,
  bool isRead = false,
}) {
  return Notice(
    id: id,
    category: NoticeCategory.general,
    titleEn: title,
    titleBn: 'বাংলা $title',
    bodyEn: body ?? 'Body $id',
    bodyBn: 'বাংলা বডি $id',
    publishedAt: '09:45:00',
    isRead: isRead,
  );
}

class _FakeRepository implements NoticeRepository {
  _FakeRepository(this.notices);

  List<Notice> notices;
  bool failNextLoad = false;
  bool failNextMarkAsRead = false;
  bool failNextMarkAll = false;
  int getCalls = 0;
  int markReadCalls = 0;
  int markAllCalls = 0;

  @override
  Future<List<Notice>> getNotices() async {
    getCalls++;
    if (failNextLoad) {
      failNextLoad = false;
      throw const ServerException();
    }
    return List<Notice>.of(notices);
  }

  @override
  Future<List<Notice>> getUnreadNotices() async =>
      notices.where((notice) => !notice.isRead).toList(growable: false);

  @override
  Future<void> markAsRead(String id) async {
    markReadCalls++;
    if (failNextMarkAsRead) {
      failNextMarkAsRead = false;
      throw const ServerException();
    }
    notices = notices
        .map(
          (notice) => notice.id == id ? notice.copyWith(isRead: true) : notice,
        )
        .toList(growable: false);
  }

  @override
  Future<int> markAllAsRead() async {
    markAllCalls++;
    if (failNextMarkAll) {
      failNextMarkAll = false;
      throw const ServerException();
    }
    final updated = notices.where((notice) => !notice.isRead).length;
    notices = notices
        .map((notice) => notice.copyWith(isRead: true))
        .toList(growable: false);
    return updated;
  }
}

Widget _buildApp(_FakeRepository repository) {
  return EasyLocalization(
    supportedLocales: AppLocalization.supportedLocales,
    path: AppLocalization.path,
    fallbackLocale: AppLocalization.fallbackLocale,
    startLocale: const Locale('en'),
    saveLocale: false,
    assetLoader: const _MapAssetLoader(),
    child: ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        noticeRepositoryProvider.overrideWith((ref) async => repository),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: AppTheme.light(),
          home: const NoticeBoardScreen(),
        ),
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, _FakeRepository repository) async {
  await tester.pumpWidget(_buildApp(repository));
  await tester.pumpAndSettle();
}

/// Loads translations from disk instead of the async root bundle so widget
/// tests are deterministic and do not depend on asset-loading timing.
class _MapAssetLoader extends AssetLoader {
  const _MapAssetLoader();

  static final Map<String, Map<String, dynamic>> _translations = {
    'en':
        jsonDecode(File('assets/translations/en.json').readAsStringSync())
            as Map<String, dynamic>,
    'bn':
        jsonDecode(File('assets/translations/bn.json').readAsStringSync())
            as Map<String, dynamic>,
  };

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      _translations[locale.languageCode];
}

void main() {
  testWidgets('renders notices, filters and the unread badge', (tester) async {
    final repository = _FakeRepository([
      _notice('a', title: 'Unread notice'),
      _notice('b', title: 'Read notice', isRead: true),
    ]);

    await _pump(tester, repository);

    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Unread notice'), findsOneWidget);
    expect(find.text('Read notice'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Unread (1)'), findsOneWidget);
    expect(find.byType(UnreadBadge), findsOneWidget);
    expect(repository.getCalls, 1);
  });

  testWidgets('unread filter hides read notices without refetching', (
    tester,
  ) async {
    final repository = _FakeRepository([
      _notice('a', title: 'Unread notice'),
      _notice('b', title: 'Read notice', isRead: true),
    ]);

    await _pump(tester, repository);
    await tester.tap(find.text('Unread (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Unread notice'), findsOneWidget);
    expect(find.text('Read notice'), findsNothing);
    expect(repository.getCalls, 1);
  });

  testWidgets('tapping an unread notice expands it and marks it read', (
    tester,
  ) async {
    final repository = _FakeRepository([
      _notice('a', title: 'Unread notice', body: 'Expanded body'),
      _notice('b', title: 'Read notice', isRead: true),
    ]);

    await _pump(tester, repository);
    expect(find.text('Expanded body'), findsNothing);
    expect(find.byType(UnreadBadge), findsOneWidget);

    await tester.tap(find.text('Unread notice'));
    await tester.pumpAndSettle();

    expect(find.text('Expanded body'), findsOneWidget);
    expect(find.byType(UnreadBadge), findsNothing);
    expect(repository.markReadCalls, 1);
  });

  testWidgets('mark all read clears unread state and confirms', (tester) async {
    final repository = _FakeRepository([
      _notice('a', title: 'First notice'),
      _notice('b', title: 'Second notice'),
    ]);

    await _pump(tester, repository);
    await tester.tap(find.byIcon(Icons.done_all_rounded));
    await tester.pumpAndSettle();

    expect(repository.markAllCalls, 1);
    expect(find.byType(UnreadBadge), findsNothing);
    expect(find.text('All notices marked as read.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('shows an error state and retries successfully', (tester) async {
    final repository = _FakeRepository([
      _notice('a', title: 'Recovered notice'),
    ])..failNextLoad = true;

    await _pump(tester, repository);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Recovered notice'), findsOneWidget);
    expect(repository.getCalls, 2);
  });

  testWidgets('rolls back and offers retry when marking read fails', (
    tester,
  ) async {
    final repository = _FakeRepository([_notice('a', title: 'Unread notice')])
      ..failNextMarkAsRead = true;

    await _pump(tester, repository);
    await tester.tap(find.text('Unread notice'));
    await tester.pumpAndSettle();

    expect(find.byType(UnreadBadge), findsOneWidget);
    expect(find.text('Something went wrong on our side.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(UnreadBadge), findsNothing);
    expect(repository.markReadCalls, 2);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
