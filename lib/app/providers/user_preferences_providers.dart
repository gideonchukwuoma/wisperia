import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/quotes/domain/entities/quote.dart';
import '../../features/quotes/providers/quote_providers.dart';
import 'preferences_provider.dart';

const _onboardingCompleteKey = 'onboarding_complete';
const _favoriteQuoteIdsKey = 'favorite_quote_ids';
const _currentStreakKey = 'current_streak_days';
const _bestStreakKey = 'best_streak_days';
const _notificationsEnabledKey = 'notifications_enabled';
const _fontScaleKey = 'font_scale';

/// Current and best daily-visit streaks, in days.
class StreakStats {
  const StreakStats({required this.current, required this.best});

  final int current;
  final int best;
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);

/// Whether the user has finished the onboarding flow (persisted).
class OnboardingController extends Notifier<bool> {
  @override
  bool build() {
    return ref
            .read(sharedPreferencesProvider)
            .getBool(_onboardingCompleteKey) ??
        false;
  }

  Future<void> complete() async {
    state = true;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(_onboardingCompleteKey, true);
  }
}

final favoriteQuoteIdsProvider =
    NotifierProvider<FavoriteQuotesController, Set<int>>(
      FavoriteQuotesController.new,
    );

/// Set of favorited quote ids, persisted as a string list.
class FavoriteQuotesController extends Notifier<Set<int>> {
  @override
  Set<int> build() {
    final ids =
        ref
            .read(sharedPreferencesProvider)
            .getStringList(_favoriteQuoteIdsKey) ??
        <String>[];
    return ids.map(int.parse).toSet();
  }

  Future<void> toggle(int id) async {
    final next = <int>{...state};
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = next;
    await _persist();
  }

  Future<void> _persist() async {
    final serialized = state.map((id) => id.toString()).toList(growable: false);
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(_favoriteQuoteIdsKey, serialized);
  }
}

/// Resolves favorited ids to full [Quote] entities, sorted by id.
final favoriteQuotesProvider = FutureProvider<List<Quote>>((ref) async {
  final ids = ref.watch(favoriteQuoteIdsProvider);
  final repository = ref.read(quoteRepositoryProvider);

  final quotes = <Quote>[];
  for (final id in ids) {
    final quote = await repository.getQuoteById(id);
    if (quote != null) {
      quotes.add(quote);
    }
  }

  quotes.sort((a, b) => a.id.compareTo(b.id));
  return quotes;
});

final streakStatsProvider = NotifierProvider<StreakController, StreakStats>(
  StreakController.new,
);

class StreakController extends Notifier<StreakStats> {
  @override
  StreakStats build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final current = prefs.getInt(_currentStreakKey) ?? 0;
    final best = prefs.getInt(_bestStreakKey) ?? 0;
    return StreakStats(current: current, best: best);
  }

  Future<void> setCurrent(int days) async {
    final best = days > state.best ? days : state.best;
    state = StreakStats(current: days, best: best);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_currentStreakKey, days);
    await prefs.setInt(_bestStreakKey, best);
  }
}

final remindersEnabledProvider = NotifierProvider<RemindersController, bool>(
  RemindersController.new,
);

class RemindersController extends Notifier<bool> {
  @override
  bool build() {
    return ref
            .read(sharedPreferencesProvider)
            .getBool(_notificationsEnabledKey) ??
        true;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(_notificationsEnabledKey, value);
  }
}

final fontScaleProvider = NotifierProvider<FontScaleController, double>(
  FontScaleController.new,
);

class FontScaleController extends Notifier<double> {
  @override
  double build() {
    return ref.read(sharedPreferencesProvider).getDouble(_fontScaleKey) ?? 1.0;
  }

  Future<void> setScale(double value) async {
    state = value;
    await ref.read(sharedPreferencesProvider).setDouble(_fontScaleKey, value);
  }
}
