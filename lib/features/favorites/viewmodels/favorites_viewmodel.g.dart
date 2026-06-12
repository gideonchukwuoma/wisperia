// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the "swipe to rotate" hint is visible; flips to false after a
/// short display window, mirroring the home greeting behavior.

@ProviderFor(SwipeHintVisible)
const swipeHintVisibleProvider = SwipeHintVisibleProvider._();

/// Whether the "swipe to rotate" hint is visible; flips to false after a
/// short display window, mirroring the home greeting behavior.
final class SwipeHintVisibleProvider
    extends $NotifierProvider<SwipeHintVisible, bool> {
  /// Whether the "swipe to rotate" hint is visible; flips to false after a
  /// short display window, mirroring the home greeting behavior.
  const SwipeHintVisibleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'swipeHintVisibleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$swipeHintVisibleHash();

  @$internal
  @override
  SwipeHintVisible create() => SwipeHintVisible();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$swipeHintVisibleHash() => r'1f0b33037d844b295a54ef389650ab6c96d6fd4c';

/// Whether the "swipe to rotate" hint is visible; flips to false after a
/// short display window, mirroring the home greeting behavior.

abstract class _$SwipeHintVisible extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// Owns the favorites stack behavior: rotation on swipe, removal, and
/// sharing of the top card.

@ProviderFor(FavoritesViewmodel)
const favoritesViewmodelProvider = FavoritesViewmodelProvider._();

/// Owns the favorites stack behavior: rotation on swipe, removal, and
/// sharing of the top card.
final class FavoritesViewmodelProvider
    extends $NotifierProvider<FavoritesViewmodel, FavoritesState> {
  /// Owns the favorites stack behavior: rotation on swipe, removal, and
  /// sharing of the top card.
  const FavoritesViewmodelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoritesViewmodelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoritesViewmodelHash();

  @$internal
  @override
  FavoritesViewmodel create() => FavoritesViewmodel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FavoritesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FavoritesState>(value),
    );
  }
}

String _$favoritesViewmodelHash() =>
    r'0a10a9feb2dc664f1f24be69acc0462383e662cf';

/// Owns the favorites stack behavior: rotation on swipe, removal, and
/// sharing of the top card.

abstract class _$FavoritesViewmodel extends $Notifier<FavoritesState> {
  FavoritesState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<FavoritesState, FavoritesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FavoritesState, FavoritesState>,
              FavoritesState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
