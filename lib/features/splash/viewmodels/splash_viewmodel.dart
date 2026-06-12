import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/providers/user_preferences_providers.dart';

part 'splash_viewmodel.g.dart';

/// Where the app should navigate once the splash delay has elapsed.
enum SplashDestination { onboarding, main }

/// Decides the post-splash destination.
///
/// Emits `null` while the splash animation plays, then resolves to a
/// [SplashDestination] based on whether onboarding was already completed.
@riverpod
class SplashViewmodel extends _$SplashViewmodel {
  static const _splashDuration = Duration(milliseconds: 3200);

  Timer? _timer;

  @override
  SplashDestination? build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer(_splashDuration, () {
      final completed = ref.read(onboardingCompletedProvider);
      state = completed ? SplashDestination.main : SplashDestination.onboarding;
    });
    return null;
  }
}
