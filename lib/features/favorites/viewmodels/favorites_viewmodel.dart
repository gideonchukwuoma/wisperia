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
  });

  /// Display order of favorited quotes — the first entry is the top card.
  final List<Quote> stack;

  /// Horizontal drag offset of the top card during swipe.
  final double dragDx;

  /// Current index tracking which card the user is viewing.
  final int currentIndex;

  FavoritesState copyWith({
    List<Quote>? stack,
    double? dragDx,
    int? currentIndex,
  }) {
    return FavoritesState(
      stack: stack ?? this.stack,
      dragDx: dragDx ?? this.dragDx,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }
}

/// Owns the favorites stack behavior: rotation on swipe, removal, and
/// sharing of the top card.
@riverpod
class FavoritesViewmodel extends _$FavoritesViewmodel {
  static const _swipeThreshold = 120.0;
  static const _imageGenerator = QuoteImageGenerator();

  @override
  FavoritesState build() {
    // Re-seeds the stack whenever the persisted favorites change; rotations
    // only touch local state so they survive between syncs.
    final quotes = ref.watch(favoriteQuotesProvider).value ?? const <Quote>[];
    return FavoritesState(stack: quotes);
  }

  void onDragUpdate(double deltaDx) {
    state = state.copyWith(dragDx: state.dragDx + deltaDx);
  }

  /// Rotates the stack when the drag passed the swipe threshold: a right
  /// swipe sends the top card to the back, a left swipe tucks it just
  /// behind the next two cards.
  ///
  /// Returns true if a rotation happened so the UI can give haptic feedback.
  bool onDragEnd() {
    final rotated =
        state.dragDx.abs() > _swipeThreshold && state.stack.length > 1;
    if (rotated) {
      final stack = [...state.stack];
      final moved = stack.removeAt(0);
      final isRightSwipe = state.dragDx > 0;

      if (isRightSwipe) {
        stack.add(moved);
      } else {
        stack.insert(min(2, stack.length), moved);
      }

      state = state.copyWith(
        stack: stack,
        dragDx: 0,
        currentIndex: isRightSwipe
            ? state.currentIndex - 1
            : state.currentIndex + 1,
      );
    } else {
      state = state.copyWith(dragDx: 0);
    }
    return rotated;
  }

  /// Removes the top card from favorites (persisted).
  Future<void> removeTop() async {
    if (state.stack.isEmpty) return;
    await ref
        .read(favoriteQuoteIdsProvider.notifier)
        .toggle(state.stack.first.id);
  }

  /// Renders the top card under [boundaryKey] to an image and opens the
  /// system share sheet.
  Future<void> shareTop(GlobalKey boundaryKey) {
    final quote = state.stack.first;
    return _imageGenerator.shareCardFromBoundary(
      boundaryKey: boundaryKey,
      quoteText: quote.text,
      author: quote.author,
    );
  }
}
