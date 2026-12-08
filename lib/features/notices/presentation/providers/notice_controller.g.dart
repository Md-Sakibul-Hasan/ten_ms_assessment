// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notices list and all notice business logic.
///
/// The public state is `AsyncValue<NoticeState>`, so loading, data and error
/// are first-class. Filtering, expanded state and the unread count live in
/// separate providers derived from this data.

@ProviderFor(NoticeController)
final noticeControllerProvider = NoticeControllerProvider._();

/// Owns the notices list and all notice business logic.
///
/// The public state is `AsyncValue<NoticeState>`, so loading, data and error
/// are first-class. Filtering, expanded state and the unread count live in
/// separate providers derived from this data.
final class NoticeControllerProvider
    extends $AsyncNotifierProvider<NoticeController, NoticeState> {
  /// Owns the notices list and all notice business logic.
  ///
  /// The public state is `AsyncValue<NoticeState>`, so loading, data and error
  /// are first-class. Filtering, expanded state and the unread count live in
  /// separate providers derived from this data.
  NoticeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeControllerHash();

  @$internal
  @override
  NoticeController create() => NoticeController();
}

String _$noticeControllerHash() => r'a589bc2ff8e33c1307200fc63447dd666286a3c2';

/// Owns the notices list and all notice business logic.
///
/// The public state is `AsyncValue<NoticeState>`, so loading, data and error
/// are first-class. Filtering, expanded state and the unread count live in
/// separate providers derived from this data.

abstract class _$NoticeController extends $AsyncNotifier<NoticeState> {
  FutureOr<NoticeState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticeState>, NoticeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeState>, NoticeState>,
              AsyncValue<NoticeState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
