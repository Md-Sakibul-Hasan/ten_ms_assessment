import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/app/di/notices_di.dart';
import 'package:ten_ms_assessment/core/errors/app_exception.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice_category.dart';
import 'package:ten_ms_assessment/features/notices/domain/repositories/notice_repository.dart';
import 'package:ten_ms_assessment/features/notices/presentation/providers/expanded_notice.dart';
import 'package:ten_ms_assessment/features/notices/presentation/providers/notice_controller.dart';
import 'package:ten_ms_assessment/features/notices/presentation/providers/notice_filter.dart';
import 'package:ten_ms_assessment/features/notices/presentation/providers/notice_selectors.dart';

Notice _notice(String id, {bool isRead = false}) {
  return Notice(
    id: id,
    category: NoticeCategory.general,
    titleEn: 'Title $id',
    titleBn: 'শিরোনাম $id',
    bodyEn: 'Body $id',
    bodyBn: 'বিস্তারিত $id',
    publishedAt: '09:00:00',
    isRead: isRead,
  );
}

final List<Notice> _seedNotices = <Notice>[
  _notice('a'),
  _notice('b'),
  _notice('c', isRead: true),
];

class _FakeNoticeRepository implements NoticeRepository {
  List<Notice> notices = List<Notice>.of(_seedNotices);

  int getNoticesCalls = 0;
  int getUnreadNoticesCalls = 0;
  int markAsReadCalls = 0;
  int markAllAsReadCalls = 0;

  bool failNextMarkAsRead = false;
  bool failNextMarkAllAsRead = false;
  bool failNextLoad = false;
  Duration delay = Duration.zero;

  @override
  Future<List<Notice>> getNotices() async {
    getNoticesCalls++;
    await _wait();
    if (failNextLoad) {
      failNextLoad = false;
      throw const ServerException();
    }
    return List<Notice>.of(notices);
  }

  @override
  Future<List<Notice>> getUnreadNotices() async {
    getUnreadNoticesCalls++;
    await _wait();
    return notices.where((notice) => !notice.isRead).toList(growable: false);
  }

  @override
  Future<void> markAsRead(String id) async {
    markAsReadCalls++;
    await _wait();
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
    markAllAsReadCalls++;
    await _wait();
    if (failNextMarkAllAsRead) {
      failNextMarkAllAsRead = false;
      throw const ServerException();
    }
    final updated = notices.where((notice) => !notice.isRead).length;
    notices = notices
        .map((notice) => notice.copyWith(isRead: true))
        .toList(growable: false);
    return updated;
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
  }
}

({ProviderContainer container, _FakeNoticeRepository repository}) _create() {
  final repository = _FakeNoticeRepository();
  final container = ProviderContainer(
    retry: (retryCount, error) => null,
    overrides: [
      noticeRepositoryProvider.overrideWith((ref) async => repository),
    ],
  );
  addTearDown(container.dispose);
  return (container: container, repository: repository);
}

void main() {
  test('initial load exposes data and derives the unread count', () async {
    final setup = _create();

    final state = await setup.container.read(noticeControllerProvider.future);

    expect(state.notices, hasLength(3));
    expect(setup.container.read(unreadCountProvider), 2);
    expect(setup.repository.getNoticesCalls, 1);
  });

  test('switching filters is local and never refetches', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    final filter = setup.container.read(
      noticeFilterControllerProvider.notifier,
    );

    filter.select(NoticeFilter.unread);
    final unread = setup.container.read(visibleNoticesProvider).value!;
    expect(unread.map((notice) => notice.id), <String>['a', 'b']);

    filter.select(NoticeFilter.all);
    final all = setup.container.read(visibleNoticesProvider).value!;
    expect(all.map((notice) => notice.id), <String>['a', 'b', 'c']);

    expect(setup.repository.getNoticesCalls, 1);
    expect(setup.repository.getUnreadNoticesCalls, 0);
  });

  test('markAsRead updates the notice and unread count', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    final controller = setup.container.read(noticeControllerProvider.notifier);

    await controller.markAsRead('a');

    final state = setup.container.read(noticeControllerProvider).value!;
    expect(
      state.notices.firstWhere((notice) => notice.id == 'a').isRead,
      isTrue,
    );
    expect(setup.container.read(unreadCountProvider), 1);
    expect(setup.repository.markAsReadCalls, 1);
  });

  test('markAsRead rolls back and rethrows when the save fails', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    final controller = setup.container.read(noticeControllerProvider.notifier);
    setup.repository.failNextMarkAsRead = true;

    await expectLater(
      controller.markAsRead('a'),
      throwsA(isA<ServerException>()),
    );

    final state = setup.container.read(noticeControllerProvider).value!;
    expect(
      state.notices.firstWhere((notice) => notice.id == 'a').isRead,
      isFalse,
    );
    expect(setup.container.read(unreadCountProvider), 2);
  });

  test('markAllAsRead updates every notice and the unread count', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    final controller = setup.container.read(noticeControllerProvider.notifier);

    await controller.markAllAsRead();

    expect(setup.container.read(unreadCountProvider), 0);
    expect(setup.repository.markAllAsReadCalls, 1);
  });

  test('markAllAsRead restores the previous state on failure', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    final controller = setup.container.read(noticeControllerProvider.notifier);
    setup.repository.failNextMarkAllAsRead = true;

    await expectLater(
      controller.markAllAsRead(),
      throwsA(isA<ServerException>()),
    );

    expect(setup.container.read(unreadCountProvider), 2);
  });

  test('refresh failure keeps existing data and rethrows', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    setup.repository.failNextLoad = true;

    await expectLater(
      setup.container.read(noticeControllerProvider.notifier).refresh(),
      throwsA(isA<ServerException>()),
    );

    final state = setup.container.read(noticeControllerProvider);
    expect(state.hasValue, isTrue);
    expect(state.value!.notices, hasLength(3));
    expect(setup.container.read(unreadCountProvider), 2);
  });

  test('concurrent refreshes collapse into one request', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    setup.repository.delay = const Duration(milliseconds: 50);
    final controller = setup.container.read(noticeControllerProvider.notifier);

    await Future.wait(<Future<void>>[
      controller.refresh(),
      controller.refresh(),
    ]);

    expect(setup.repository.getNoticesCalls, 2);
  });

  test('duplicate markAsRead taps only call the repository once', () async {
    final setup = _create();
    await setup.container.read(noticeControllerProvider.future);
    setup.repository.delay = const Duration(milliseconds: 50);
    final controller = setup.container.read(noticeControllerProvider.notifier);

    await Future.wait(<Future<void>>[
      controller.markAsRead('a'),
      controller.markAsRead('a'),
    ]);

    expect(setup.repository.markAsReadCalls, 1);
  });

  test('expanded state toggles a single notice at a time', () {
    final setup = _create();
    final expanded = setup.container.read(
      expandedNoticeControllerProvider.notifier,
    );

    expect(setup.container.read(expandedNoticeControllerProvider), isNull);

    expanded.toggle('a');
    expect(setup.container.read(expandedNoticeControllerProvider), 'a');

    expanded.toggle('b');
    expect(setup.container.read(expandedNoticeControllerProvider), 'b');

    expanded.toggle('b');
    expect(setup.container.read(expandedNoticeControllerProvider), isNull);
  });
}
