import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/providers/user_preferences_providers.dart';
import '../../quotes/providers/quote_providers.dart';

part 'splash_viewmodel.g.dart';

/// Where the app should navigate once the splash delay has elapsed.
enum SplashDestination { onboarding, main }

/// Decides the post-splash destination.
///
/// Emits `null` while the splash animation plays and quotes refresh, then resolves to a
/// [SplashDestination] based on whether onboarding was already completed.
@riverpod
class SplashViewmodel extends _$SplashViewmodel {
  static const _splashDuration = Duration(milliseconds: 3200);

  @override
  SplashDestination? build() {
    _initializeAndNavigate();
    return null;
  }

  void _initializeAndNavigate() {
    Future.wait([
      Future.delayed(_splashDuration),
      refreshCachedQuotesData(),
    ]).then((_) {
      final completed = ref.read(onboardingCompletedProvider);
      state = completed ? SplashDestination.main : SplashDestination.onboarding;
    });
  }

  Future<int> refreshCachedQuotesData() async {
    final count = await ref.read(refreshCachedQuotesUseCaseProvider).call();
    ref.invalidate(quotesLoadingProvider);
    return count;
  }
}
