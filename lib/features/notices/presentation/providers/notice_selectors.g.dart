// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_selectors.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Notices after applying the active filter.
///
/// This is pure local derivation: switching filters never hits the API.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// Notices after applying the active filter.
///
/// This is pure local derivation: switching filters never hits the API.

final class VisibleNoticesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Notice>>,
          AsyncValue<List<Notice>>,
          AsyncValue<List<Notice>>
        >
    with $Provider<AsyncValue<List<Notice>>> {
  /// Notices after applying the active filter.
  ///
  /// This is pure local derivation: switching filters never hits the API.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Notice>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Notice>> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Notice>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Notice>>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'f02d01fb1a35205a0fc059fe1f497ff558416b6f';

/// Unread count derived from the current notice data.
///
/// Optimistic updates change the controller state immediately, so the badge
/// counts down at once. Returns 0 while loading or on error.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// Unread count derived from the current notice data.
///
/// Optimistic updates change the controller state immediately, so the badge
/// counts down at once. Returns 0 while loading or on error.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Unread count derived from the current notice data.
  ///
  /// Optimistic updates change the controller state immediately, so the badge
  /// counts down at once. Returns 0 while loading or on error.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'1cdb0cbfba50209a886ef4fb7f1c46b0f59dc1cc';
