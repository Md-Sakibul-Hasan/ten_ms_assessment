import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/core/errors/app_exception.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/mock/mock_notice_api_adapter.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:ten_ms_assessment/features/notices/data/datasources/notice_remote_data_source_impl.dart';
import 'package:ten_ms_assessment/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice_category.dart';

const _seedJson = '''
{
  "notices": [
    {
      "id": "a",
      "category": "classes",
      "title_en": "A",
      "title_bn": "ক",
      "body_en": "A body",
      "body_bn": "ক শরীর",
      "published_at": "09:00:00",
      "is_read": false
    },
    {
      "id": "b",
      "category": "exams",
      "title_en": "B",
      "title_bn": "খ",
      "body_en": "B body",
      "body_bn": "খ শরীর",
      "published_at": "10:00:00",
      "is_read": false
    },
    {
      "id": "c",
      "category": "general",
      "title_en": "C",
      "title_bn": "গ",
      "body_en": "C body",
      "body_bn": "গ শরীর",
      "published_at": "11:00:00",
      "is_read": true
    }
  ]
}
''';

class _InMemoryNoticeLocalDataSource implements NoticeLocalDataSource {
  Set<String> ids = <String>{};

  @override
  Future<Set<String>> getReadNoticeIds() async => Set<String>.of(ids);

  @override
  Future<void> saveReadNoticeIds(Set<String> ids) async {
    this.ids = Set<String>.of(ids);
  }
}

({
  MockNoticeApiAdapter adapter,
  NoticeRepositoryImpl repository,
  _InMemoryNoticeLocalDataSource local,
})
_create() {
  final adapter = MockNoticeApiAdapter.fromJsonString(
    _seedJson,
    getDelay: Duration.zero,
    saveDelay: Duration.zero,
  );
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice.local'))
    ..httpClientAdapter = adapter;
  final local = _InMemoryNoticeLocalDataSource();
  final repository = NoticeRepositoryImpl(
    remoteDataSource: NoticeRemoteDataSourceImpl(dio: dio),
    localDataSource: local,
  );
  return (adapter: adapter, repository: repository, local: local);
}

void main() {
  group('getNotices', () {
    test('returns typed domain entities', () async {
      final setup = _create();

      final notices = await setup.repository.getNotices();

      expect(notices, hasLength(3));
      expect(notices.first, isA<Notice>());
      expect(notices.first.category, isA<NoticeCategory>());
    });

    test('merges persisted read ids into the response', () async {
      final setup = _create()..local.ids = <String>{'a'};

      final notices = await setup.repository.getNotices();
      final noticeA = notices.firstWhere((notice) => notice.id == 'a');

      expect(noticeA.isRead, isTrue);
    });
  });

  group('getUnreadNotices', () {
    test('returns only unread notices', () async {
      final setup = _create();

      final notices = await setup.repository.getUnreadNotices();

      expect(notices.map((notice) => notice.id), <String>['a', 'b']);
      expect(notices.every((notice) => !notice.isRead), isTrue);
    });

    test('excludes notices marked read locally', () async {
      final setup = _create()..local.ids = <String>{'a'};

      final notices = await setup.repository.getUnreadNotices();

      expect(notices.map((notice) => notice.id), <String>['b']);
    });
  });

  group('markAsRead', () {
    test('persists locally and is reflected by the next fetch', () async {
      final setup = _create();

      await setup.repository.markAsRead('a');

      expect(setup.local.ids, contains('a'));
      final notices = await setup.repository.getNotices();
      expect(notices.firstWhere((notice) => notice.id == 'a').isRead, isTrue);
    });

    test('does not persist when the remote save fails', () async {
      final setup = _create();
      setup.adapter.debugFailNextSave();

      await expectLater(
        setup.repository.markAsRead('a'),
        throwsA(isA<ServerException>()),
      );
      expect(setup.local.ids, isEmpty);
    });
  });

  group('markAllAsRead', () {
    test('returns the updated count and persists every id', () async {
      final setup = _create();
      await setup.repository.getNotices();

      final updated = await setup.repository.markAllAsRead();

      expect(updated, 2);
      expect(setup.local.ids, <String>{'a', 'b', 'c'});
      final notices = await setup.repository.getNotices();
      expect(notices.every((notice) => notice.isRead), isTrue);
    });

    test('works without a prior load', () async {
      final setup = _create();

      final updated = await setup.repository.markAllAsRead();

      expect(updated, 2);
      expect(setup.local.ids, <String>{'a', 'b', 'c'});
    });
  });

  group('error handling', () {
    test('surfaces AppException and never DioException', () async {
      final setup = _create();
      setup.adapter.debugFailNextLoad();

      await expectLater(
        setup.repository.getNotices(),
        throwsA(allOf(isA<AppException>(), isNot(isA<DioException>()))),
      );
    });
  });
}
