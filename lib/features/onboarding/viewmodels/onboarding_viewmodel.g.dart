// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns all onboarding behavior: infinite auto-cycling, manual swipe
/// rotation, and completion persistence. The screen only renders state and
/// drives animations.

@ProviderFor(OnboardingViewmodel)
const onboardingViewmodelProvider = OnboardingViewmodelProvider._();

/// Owns all onboarding behavior: infinite auto-cycling, manual swipe
/// rotation, and completion persistence. The screen only renders state and
/// drives animations.
final class OnboardingViewmodelProvider
    extends $NotifierProvider<OnboardingViewmodel, OnboardingState> {
  /// Owns all onboarding behavior: infinite auto-cycling, manual swipe
  /// rotation, and completion persistence. The screen only renders state and
  /// drives animations.
  const OnboardingViewmodelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingViewmodelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingViewmodelHash();

  @$internal
  @override
  OnboardingViewmodel create() => OnboardingViewmodel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingState>(value),
    );
  }
}

String _$onboardingViewmodelHash() =>
    r'60f06ec32c87c9d755538c6898504e3300374953';

/// Owns all onboarding behavior: infinite auto-cycling, manual swipe
/// rotation, and completion persistence. The screen only renders state and
/// drives animations.

abstract class _$OnboardingViewmodel extends $Notifier<OnboardingState> {
  OnboardingState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<OnboardingState, OnboardingState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OnboardingState, OnboardingState>,
              OnboardingState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
