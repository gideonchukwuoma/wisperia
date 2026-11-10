import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../categories/data/local_categories.dart';
import '../domain/entities/quote.dart';
import 'quote_providers.dart';

final selectedCalendarDateProvider =
    NotifierProvider<SelectedCalendarDateController, DateTime>(
      SelectedCalendarDateController.new,
    );

class SelectedCalendarDateController extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void setDate(DateTime value) {
    state = value;
  }
}

final calendarQuoteProvider = FutureProvider<Quote>((ref) async {
  final date = ref.watch(selectedCalendarDateProvider);
  return ref.read(getDailyQuoteUseCaseProvider).call(date);
});

final yesterdayQuoteProvider = FutureProvider<Quote>((ref) async {
  final yesterday = DateTime.now().subtract(const Duration(days: 1));
  return ref.read(getDailyQuoteUseCaseProvider).call(yesterday);
});

final allQuotesProvider = FutureProvider<List<Quote>>((ref) async {
  return ref.read(quoteRepositoryProvider).getAllQuotes();
});

final discoverSearchQueryProvider =
    NotifierProvider<DiscoverSearchQueryController, String>(
      DiscoverSearchQueryController.new,
    );

class DiscoverSearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }
}

final selectedCategoryFiltersProvider =
    NotifierProvider<SelectedCategoryFiltersController, Set<String>>(
      SelectedCategoryFiltersController.new,
    );

class SelectedCategoryFiltersController extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String category, bool enabled) {
    final next = <String>{...state};
    if (enabled) {
      next.add(category);
    } else {
      next.remove(category);
    }
    state = next;
  }

  void clear() {
    state = <String>{};
  }
}

/// How Discover orders its (filtered) quotes.
enum DiscoverSortOrder {
  /// Seeded shuffle that stays stable for the day.
  dailyMix,
  authorAscending,
  authorDescending,
  shortestFirst,
  longestFirst,
}

final discoverSortOrderProvider =
    NotifierProvider<DiscoverSortOrderController, DiscoverSortOrder>(
      DiscoverSortOrderController.new,
    );

class DiscoverSortOrderController extends Notifier<DiscoverSortOrder> {
  @override
  DiscoverSortOrder build() => DiscoverSortOrder.dailyMix;

  void setOrder(DiscoverSortOrder value) {
    state = value;
  }
}

/// Number of sort/filter choices that differ from the defaults; drives the
/// badge on the Discover filter button.
final activeDiscoverFilterCountProvider = Provider<int>((ref) {
  final categories = ref.watch(selectedCategoryFiltersProvider);
  final sortOrder = ref.watch(discoverSortOrderProvider);
  return categories.length + (sortOrder == DiscoverSortOrder.dailyMix ? 0 : 1);
});

/// Applies category filters and free-text search to the full quote list.
final filteredDiscoverQuotesProvider = Provider<AsyncValue<List<Quote>>>((ref) {
  final quotesAsync = ref.watch(allQuotesProvider);
  final query = ref.watch(discoverSearchQueryProvider).trim().toLowerCase();
  final selectedCategories = ref.watch(selectedCategoryFiltersProvider);

  return quotesAsync.whenData((quotes) {
    var filtered = quotes;

    if (selectedCategories.isNotEmpty) {
      filtered = filtered
          .where((quote) => selectedCategories.contains(quote.category))
          .toList(growable: false);
    }

    if (query.isEmpty) {
      return filtered;
    }

    return filtered
        .where(
          (quote) =>
              quote.text.toLowerCase().contains(query) ||
              quote.author.toLowerCase().contains(query) ||
              quote.category.toLowerCase().contains(query),
        )
        .toList(growable: false);
  });
});

final quoteCategoriesProvider = Provider<List<String>>(
  (ref) => LocalCategories.all.map((item) => item.name).toList(growable: false),
);

/// Date-derived seed so the Discover shuffle stays stable within a day but
/// changes daily.
final discoverSeedProvider = Provider<int>((ref) {
  final now = DateTime.now();
  return now.year * 1000 + now.month * 100 + now.day;
});

/// Filtered quotes in the selected [DiscoverSortOrder]; ties keep the
/// daily shuffle so equal authors/lengths still vary day to day.
final sortedDiscoverQuotesProvider = Provider<AsyncValue<List<Quote>>>((ref) {
  final filteredAsync = ref.watch(filteredDiscoverQuotesProvider);
  final seed = ref.watch(discoverSeedProvider);
  final sortOrder = ref.watch(discoverSortOrderProvider);

  return filteredAsync.whenData((quotes) {
    final sorted = [...quotes]..shuffle(Random(seed));

    int byAuthor(Quote a, Quote b) =>
        a.author.toLowerCase().compareTo(b.author.toLowerCase());
    int byLength(Quote a, Quote b) => a.text.length.compareTo(b.text.length);

    // List.sort isn't stable; mergeSort keeps the shuffled order for ties.
    switch (sortOrder) {
      case DiscoverSortOrder.dailyMix:
        break;
      case DiscoverSortOrder.authorAscending:
        mergeSort(sorted, compare: byAuthor);
      case DiscoverSortOrder.authorDescending:
        mergeSort(sorted, compare: (a, b) => byAuthor(b, a));
      case DiscoverSortOrder.shortestFirst:
        mergeSort(sorted, compare: byLength);
      case DiscoverSortOrder.longestFirst:
        mergeSort(sorted, compare: (a, b) => byLength(b, a));
    }
    return sorted;
  });
});
