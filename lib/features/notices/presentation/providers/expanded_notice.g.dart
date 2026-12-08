// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expanded_notice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Id of the notice currently expanded in place, or `null` when collapsed.
///
/// Only one notice can be expanded at a time, matching the single-screen
/// "open in place" interaction.

@ProviderFor(ExpandedNoticeController)
final expandedNoticeControllerProvider = ExpandedNoticeControllerProvider._();

/// Id of the notice currently expanded in place, or `null` when collapsed.
///
/// Only one notice can be expanded at a time, matching the single-screen
/// "open in place" interaction.
final class ExpandedNoticeControllerProvider
    extends $NotifierProvider<ExpandedNoticeController, String?> {
  /// Id of the notice currently expanded in place, or `null` when collapsed.
  ///
  /// Only one notice can be expanded at a time, matching the single-screen
  /// "open in place" interaction.
  ExpandedNoticeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeControllerHash();

  @$internal
  @override
  ExpandedNoticeController create() => ExpandedNoticeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeControllerHash() =>
    r'8230576a0bb923dc85b84c09374ef204b27ba0ff';

/// Id of the notice currently expanded in place, or `null` when collapsed.
///
/// Only one notice can be expanded at a time, matching the single-screen
/// "open in place" interaction.

abstract class _$ExpandedNoticeController extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
