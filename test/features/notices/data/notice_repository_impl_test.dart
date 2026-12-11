import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:ten_ms_assessment/features/notices/data/models/notice_model.dart';
import 'package:ten_ms_assessment/features/notices/data/models/notices_response_model.dart';
import 'package:ten_ms_assessment/features/notices/data/repositories/notice_repository_impl.dart';

void main() {
  test('merges persisted read ids and sorts notices newest first', () async {
    final remote = _FakeRemote(<NoticeModel>[
      _notice('n_001', publishedAt: '09:45:00'),
      _notice('n_002', publishedAt: '20:00:00'),
    ]);
    final local = _FakeLocal(<String>{'n_001'});
    final repository = NoticeRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );

    final notices = await repository.getNotices();

    expect(notices.map((notice) => notice.id), <String>['n_002', 'n_001']);
    expect(notices.first.isRead, isFalse);
    expect(notices.last.isRead, isTrue);
  });

  test('persists single and bulk reads across repository instances', () async {
    final local = _FakeLocal();
    final initial = <NoticeModel>[
      _notice('n_001', publishedAt: '09:45:00'),
      _notice('n_002', publishedAt: '20:00:00'),
    ];

    final firstRun = NoticeRepositoryImpl(
      remoteDataSource: _FakeRemote(List<NoticeModel>.of(initial)),
      localDataSource: local,
    );

    await firstRun.getNotices();
    await firstRun.markAsRead('n_001');
    expect(local.ids, contains('n_001'));

    final afterRestart = NoticeRepositoryImpl(
      remoteDataSource: _FakeRemote(List<NoticeModel>.of(initial)),
      localDataSource: local,
    );
    final restored = await afterRestart.getNotices();
    expect(
      restored.firstWhere((notice) => notice.id == 'n_001').isRead,
      isTrue,
    );
    expect(
      restored.firstWhere((notice) => notice.id == 'n_002').isRead,
      isFalse,
    );

    await afterRestart.markAllAsRead();
    expect(local.ids, containsAll(<String>{'n_001', 'n_002'}));

    final finalRun = NoticeRepositoryImpl(
      remoteDataSource: _FakeRemote(List<NoticeModel>.of(initial)),
      localDataSource: local,
    );
    final allRead = await finalRun.getNotices();
    expect(allRead.every((notice) => notice.isRead), isTrue);
  });
}

NoticeModel _notice(
  String id, {
  required String publishedAt,
  bool isRead = false,
}) {
  return NoticeModel(
    id: id,
    category: 'general',
    titleEn: 'Title $id',
    titleBn: 'শিরোনাম $id',
    bodyEn: 'Body $id',
    bodyBn: 'বিস্তারিত $id',
    publishedAt: publishedAt,
    isRead: isRead,
  );
}

class _FakeRemote implements NoticeRemoteDataSource {
  _FakeRemote(this.notices);

  final List<NoticeModel> notices;

  @override
  Future<NoticesResponseModel> fetchNotices({bool unreadOnly = false}) async {
    final visible = unreadOnly
        ? notices.where((notice) => !notice.isRead).toList(growable: false)
        : List<NoticeModel>.of(notices);
    return NoticesResponseModel(
      serverTime: '2026-12-12T00:00:00Z',
      notices: visible,
    );
  }

  @override
  Future<void> markAsRead(String id) async {
    final index = notices.indexWhere((notice) => notice.id == id);
    if (index != -1) {
      notices[index] = notices[index].copyWith(isRead: true);
    }
  }

  @override
  Future<int> markAllAsRead() async {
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

class _FakeLocal implements NoticeLocalDataSource {
  _FakeLocal([Set<String>? ids]) : ids = <String>{...?ids};

  Set<String> ids;

  @override
  Future<Set<String>> getReadNoticeIds() async => Set<String>.of(ids);

  @override
  Future<void> saveReadNoticeIds(Set<String> ids) async {
    this.ids = Set<String>.of(ids);
  }
}
