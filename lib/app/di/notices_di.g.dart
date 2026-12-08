// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_di.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Exposes the shared mock adapter so debug builds can trigger one-shot
/// failures (`debugFailNextLoad` / `debugFailNextSave`).

@ProviderFor(mockNoticeApiAdapter)
final mockNoticeApiAdapterProvider = MockNoticeApiAdapterProvider._();

/// Exposes the shared mock adapter so debug builds can trigger one-shot
/// failures (`debugFailNextLoad` / `debugFailNextSave`).

final class MockNoticeApiAdapterProvider
    extends
        $FunctionalProvider<
          AsyncValue<MockNoticeApiAdapter>,
          MockNoticeApiAdapter,
          FutureOr<MockNoticeApiAdapter>
        >
    with
        $FutureModifier<MockNoticeApiAdapter>,
        $FutureProvider<MockNoticeApiAdapter> {
  /// Exposes the shared mock adapter so debug builds can trigger one-shot
  /// failures (`debugFailNextLoad` / `debugFailNextSave`).
  MockNoticeApiAdapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticeApiAdapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticeApiAdapterHash();

  @$internal
  @override
  $FutureProviderElement<MockNoticeApiAdapter> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MockNoticeApiAdapter> create(Ref ref) {
    return mockNoticeApiAdapter(ref);
  }
}

String _$mockNoticeApiAdapterHash() =>
    r'b2e5b3e8a2cb6eb44a53fc4ff18910e6d2e04af2';

/// Composition root for the notices feature.
///
/// Presentation depends on [NoticeRepository]; only this file knows about
/// [MockNoticeApi], Dio or the concrete data sources. The adapter is kept
/// alive so its in-memory read state is shared across requests.

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

/// Composition root for the notices feature.
///
/// Presentation depends on [NoticeRepository]; only this file knows about
/// [MockNoticeApi], Dio or the concrete data sources. The adapter is kept
/// alive so its in-memory read state is shared across requests.

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeRepository>,
          NoticeRepository,
          FutureOr<NoticeRepository>
        >
    with $FutureModifier<NoticeRepository>, $FutureProvider<NoticeRepository> {
  /// Composition root for the notices feature.
  ///
  /// Presentation depends on [NoticeRepository]; only this file knows about
  /// [MockNoticeApi], Dio or the concrete data sources. The adapter is kept
  /// alive so its in-memory read state is shared across requests.
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<NoticeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NoticeRepository> create(Ref ref) {
    return noticeRepository(ref);
  }
}

String _$noticeRepositoryHash() => r'771ca98bc569f1203a3781b5e836324b88ff6994';
