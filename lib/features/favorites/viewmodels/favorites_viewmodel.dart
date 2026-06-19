import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/providers/user_preferences_providers.dart';
import '../../quotes/domain/entities/quote.dart';
import '../../quotes/services/quote_image_generator.dart';

part 'favorites_viewmodel.g.dart';

/// Whether the "swipe to rotate" hint is visible; flips to false after a
/// short display window, mirroring the home greeting behavior.
@riverpod
class SwipeHintVisible extends _$SwipeHintVisible {
  static const _displayDuration = Duration(seconds: 10);

  Timer? _timer;

  @override
  bool build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer(_displayDuration, () => state = false);
    return true;
  }
}

/// Immutable UI state for the favorites card deck.
class FavoritesState {
  const FavoritesState({
    required this.stack,
    this.dragDx = 0.0,
    this.currentIndex = 0,
    this.isAnimating = false,
  });

  /// Display order of favorited quotes — the first entry is the top card.
  final List<Quote> stack;

  /// Horizontal drag offset of the top card during swipe.
  final double dragDx;

  /// Current index in the stack for animation purposes.
  final int currentIndex;

  /// Whether a card transition animation is in progress.
  final bool isAnimating;

  FavoritesState copyWith({
    List<Quote>? stack,
    double? dragDx,
    int? currentIndex,
    bool? isAnimating,
  }) {
    return FavoritesState(
      stack: stack ?? this.stack,
      dragDx: dragDx ?? this.dragDx,
      currentIndex: currentIndex ?? this.currentIndex,
      isAnimating: isAnimating ?? this.isAnimating,
    );
  }
}

/// Owns the favorites deck behavior: swiping, removal, and sharing.
@riverpod
class FavoritesViewmodel extends _$FavoritesViewmodel {
  static const _swipeThreshold = 120.0;
  static const _imageGenerator = QuoteImageGenerator();

  @override
  FavoritesState build() {
    final quotes = ref.watch(favoriteQuotesProvider).value ?? const <Quote>[];
    return FavoritesState(stack: quotes);
  }

  /// Called on drag updates to track the swipe offset.
  void onDragUpdate(double deltaDx) {
    if (!state.isAnimating) {
      state = state.copyWith(dragDx: state.dragDx + deltaDx);
    }
  }

  /// Completes the drag gesture and decides whether to rotate the stack.
  /// Returns true if a rotation happened (for haptic feedback).
  bool onDragEnd() {
    final shouldSwipe =
        state.dragDx.abs() > _swipeThreshold && state.stack.length > 1;

    if (shouldSwipe) {
      state = state.copyWith(isAnimating: true);
      final stack = [...state.stack];
      final moved = stack.removeAt(0);

      if (state.dragDx > 0) {
        // Right swipe: move to back
        stack.add(moved);
      } else {
        // Left swipe: move to position 2 (behind next card)
        stack.insert(min(2, stack.length), moved);
      }

      state = FavoritesState(
        stack: stack,
        currentIndex: state.currentIndex + 1,
      );
      return true;
    } else {
      // Reset drag if below threshold
      state = state.copyWith(dragDx: 0.0);
      return false;
    }
  }

  /// Completes the card exit animation.
  void completeAnimation() {
    state = state.copyWith(isAnimating: false, dragDx: 0.0);
  }

  /// Removes the top card from favorites (persisted).
  Future<void> removeTop() async {
    if (state.stack.isEmpty) return;
    await ref
        .read(favoriteQuoteIdsProvider.notifier)
        .toggle(state.stack.first.id);
  }

  /// Renders the top card under [boundaryKey] to an image and opens share.
  Future<void> shareTop(GlobalKey boundaryKey) {
    final quote = state.stack.first;
    return _imageGenerator.shareCardFromBoundary(
      boundaryKey: boundaryKey,
      quoteText: quote.text,
      author: quote.author,
    );
  }
}
