// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'splash_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Decides the post-splash destination.
///
/// Emits `null` while the splash animation plays, then resolves to a
/// [SplashDestination] based on whether onboarding was already completed.

@ProviderFor(SplashViewmodel)
const splashViewmodelProvider = SplashViewmodelProvider._();

/// Decides the post-splash destination.
///
/// Emits `null` while the splash animation plays, then resolves to a
/// [SplashDestination] based on whether onboarding was already completed.
final class SplashViewmodelProvider
    extends $NotifierProvider<SplashViewmodel, SplashDestination?> {
  /// Decides the post-splash destination.
  ///
  /// Emits `null` while the splash animation plays, then resolves to a
  /// [SplashDestination] based on whether onboarding was already completed.
  const SplashViewmodelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splashViewmodelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splashViewmodelHash();

  @$internal
  @override
  SplashViewmodel create() => SplashViewmodel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SplashDestination? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SplashDestination?>(value),
    );
  }
}

String _$splashViewmodelHash() => r'acce7df6bac0c8c35f41ab20a4e8e94a1489ae78';

/// Decides the post-splash destination.
///
/// Emits `null` while the splash animation plays, then resolves to a
/// [SplashDestination] based on whether onboarding was already completed.

abstract class _$SplashViewmodel extends $Notifier<SplashDestination?> {
  SplashDestination? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<SplashDestination?, SplashDestination?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SplashDestination?, SplashDestination?>,
              SplashDestination?,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
