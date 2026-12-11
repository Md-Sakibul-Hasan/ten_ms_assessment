import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/app/di/notices_di.dart';
import 'package:ten_ms_assessment/core/errors/app_exception.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice_category.dart';
import 'package:ten_ms_assessment/features/notices/domain/repositories/notice_repository.dart';
import 'package:ten_ms_assessment/features/notices/presentation/providers/notice_controller.dart';

void main() {
  test('rolls back an optimistic single read when saving fails', () async {
    final repository = _FakeRepository(<Notice>[
      _notice('n_001'),
      _notice('n_002'),
    ])..failRead = true;
    final container = _containerWith(repository);
    addTearDown(container.dispose);

    await container.read(noticeControllerProvider.future);
    final controller = container.read(noticeControllerProvider.notifier);

    await expectLater(
      controller.markAsRead('n_001'),
      throwsA(isA<ServerException>()),
    );

    final state = container.read(noticeControllerProvider).value!;
    expect(
      state.notices.firstWhere((notice) => notice.id == 'n_001').isRead,
      isFalse,
    );
  });

  test('rolls back an optimistic mark-all when saving fails', () async {
    final repository = _FakeRepository(<Notice>[
      _notice('n_001'),
      _notice('n_002'),
    ])..failMarkAll = true;
    final container = _containerWith(repository);
    addTearDown(container.dispose);

    await container.read(noticeControllerProvider.future);
    final controller = container.read(noticeControllerProvider.notifier);

    await expectLater(
      controller.markAllAsRead(),
      throwsA(isA<ServerException>()),
    );

    final state = container.read(noticeControllerProvider).value!;
    expect(state.unreadCount, 2);
  });

  test(
    'updates the unread count optimistically after a successful read',
    () async {
      final repository = _FakeRepository(<Notice>[
        _notice('n_001'),
        _notice('n_002'),
      ]);
      final container = _containerWith(repository);
      addTearDown(container.dispose);

      await container.read(noticeControllerProvider.future);
      final controller = container.read(noticeControllerProvider.notifier);

      await controller.markAsRead('n_001');

      final state = container.read(noticeControllerProvider).value!;
      expect(state.unreadCount, 1);
      expect(
        state.notices.firstWhere((notice) => notice.id == 'n_001').isRead,
        isTrue,
      );
    },
  );
}

ProviderContainer _containerWith(NoticeRepository repository) {
  return ProviderContainer(
    overrides: [
      noticeRepositoryProvider.overrideWith((ref) async => repository),
    ],
  );
}

Notice _notice(String id) {
  return Notice(
    id: id,
    category: NoticeCategory.general,
    titleEn: 'Title $id',
    titleBn: 'শিরোনাম $id',
    bodyEn: 'Body $id',
    bodyBn: 'বিস্তারিত $id',
    publishedAt: '09:45:00',
    isRead: false,
  );
}

class _FakeRepository implements NoticeRepository {
  _FakeRepository(this.notices);

  final List<Notice> notices;
  bool failRead = false;
  bool failMarkAll = false;

  @override
  Future<List<Notice>> getNotices() async => List<Notice>.of(notices);

  @override
  Future<List<Notice>> getUnreadNotices() async =>
      notices.where((notice) => !notice.isRead).toList(growable: false);

  @override
  Future<void> markAsRead(String id) async {
    if (failRead) throw const ServerException();
    final index = notices.indexWhere((notice) => notice.id == id);
    if (index != -1) {
      notices[index] = notices[index].copyWith(isRead: true);
    }
  }

  @override
  Future<int> markAllAsRead() async {
    if (failMarkAll) throw const ServerException();
    var updated = 0;
    for (var index = 0; index < notices.length; index++) {
      if (!notices[index].isRead) {
        notices[index] = notices[index].copyWith(isRead: true);
        updated++;
      }
    }
    return updated;
  }
}
