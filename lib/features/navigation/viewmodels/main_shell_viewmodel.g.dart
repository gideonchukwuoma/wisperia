// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'main_shell_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the selected bottom-navigation tab index.

@ProviderFor(MainShellViewmodel)
const mainShellViewmodelProvider = MainShellViewmodelProvider._();

/// Holds the selected bottom-navigation tab index.
final class MainShellViewmodelProvider
    extends $NotifierProvider<MainShellViewmodel, int> {
  /// Holds the selected bottom-navigation tab index.
  const MainShellViewmodelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mainShellViewmodelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mainShellViewmodelHash();

  @$internal
  @override
  MainShellViewmodel create() => MainShellViewmodel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$mainShellViewmodelHash() =>
    r'c0ef628db84c5a74ee016090b1840c2a875b7aa4';

/// Holds the selected bottom-navigation tab index.

abstract class _$MainShellViewmodel extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
