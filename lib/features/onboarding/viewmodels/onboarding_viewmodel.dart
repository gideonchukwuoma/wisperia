import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/providers/user_preferences_providers.dart';

part 'onboarding_viewmodel.g.dart';

/// Immutable UI state for the stacked onboarding slides.
class OnboardingState {
  const OnboardingState({
    required this.order,
    this.dragDx = 0,
    this.isDismissing = false,
    this.slideEpoch = 0,
  });

  /// Stack order of slide indices — the first entry is the top card.
  final List<int> order;

  /// Horizontal drag offset of the top card.
  final double dragDx;

  /// True while the top card is animating off-screen during auto-advance.
  final bool isDismissing;

  /// Increments whenever a new slide becomes current, so the UI can restart
  /// its progress animation.
  final int slideEpoch;

  int get currentPage => order.first;

  bool get isLastSlide => order.first == order.length - 1;

  OnboardingState copyWith({
    List<int>? order,
    double? dragDx,
    bool? isDismissing,
    int? slideEpoch,
  }) {
    return OnboardingState(
      order: order ?? this.order,
      dragDx: dragDx ?? this.dragDx,
      isDismissing: isDismissing ?? this.isDismissing,
      slideEpoch: slideEpoch ?? this.slideEpoch,
    );
  }
}

/// Owns all onboarding behavior: infinite auto-cycling, manual swipe
/// rotation, and completion persistence. The screen only renders state and
/// drives animations.
@riverpod
class OnboardingViewmodel extends _$OnboardingViewmodel {
  static const slideCount = 3;
  static const slideDuration = Duration(seconds: 5);
  static const dismissDuration = Duration(milliseconds: 320);
  static const _swipeThreshold = 120.0;

  Timer? _autoAdvanceTimer;
  Timer? _dismissTimer;

  // Fallback only matters before the first frame reports the real width.
  double _viewportWidth = 400;

  @override
  OnboardingState build() {
    ref.onDispose(() {
      _autoAdvanceTimer?.cancel();
      _dismissTimer?.cancel();
    });
    _scheduleAutoAdvance();
    return OnboardingState(order: List<int>.generate(slideCount, (i) => i));
  }

  /// Lets the dismiss animation slide the card fully off-screen regardless
  /// of device size.
  void attachViewportWidth(double width) {
    _viewportWidth = width;
  }

  void _scheduleAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer(slideDuration, _autoAdvance);
  }

  // Slides the top card off-screen, then rotates it to the back once the
  // dismiss animation has had time to play.
  void _autoAdvance() {
    if (state.isDismissing) return;
    state = state.copyWith(isDismissing: true, dragDx: -(_viewportWidth * 1.2));
    _dismissTimer = Timer(dismissDuration, () {
      final order = [...state.order];
      order.add(order.removeAt(0));
      state = state.copyWith(
        order: order,
        dragDx: 0,
        isDismissing: false,
        slideEpoch: state.slideEpoch + 1,
      );
      _scheduleAutoAdvance();
    });
  }

  void onDragUpdate(double deltaDx) {
    if (state.isDismissing) return;
    state = state.copyWith(dragDx: state.dragDx + deltaDx);
  }

  /// Rotates the stack when the drag passed the swipe threshold:
  /// left → next slide (wraps infinitely), right → previous slide.
  /// Swiping back from the first slide is blocked so the stack cannot wrap
  /// backwards onto the last slide.
  ///
  /// Returns true if a rotation happened so the UI can give haptic feedback.
  bool onDragEnd() {
    if (state.isDismissing) return false;
    final dx = state.dragDx;
    final isBackSwipeBlocked = dx > 0 && state.currentPage == 0;
    if (dx.abs() <= _swipeThreshold || isBackSwipeBlocked) {
      state = state.copyWith(dragDx: 0);
      return false;
    }

    final order = [...state.order];
    if (dx < 0) {
      order.add(order.removeAt(0));
    } else {
      order.insert(0, order.removeLast());
    }
    state = state.copyWith(
      order: order,
      dragDx: 0,
      slideEpoch: state.slideEpoch + 1,
    );
    _scheduleAutoAdvance();
    return true;
  }

  /// Persists onboarding completion and stops all cycling.
  Future<void> complete() async {
    _autoAdvanceTimer?.cancel();
    _dismissTimer?.cancel();
    await ref.read(onboardingCompletedProvider.notifier).complete();
  }
}
