import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/storage_providers.dart';
import '../data/datasources/quote_asset_datasource.dart';
import '../data/datasources/quote_local_datasource.dart';
import '../data/models/quote_record.dart';
import '../data/repositories/quote_repository_impl.dart';
import '../domain/repositories/quote_repository.dart';
import '../domain/usecases/get_daily_quote_usecase.dart';
import '../domain/usecases/refresh_cached_quotes_usecase.dart';
import '../domain/usecases/seed_quotes_usecase.dart';

final quoteAssetDataSourceProvider = Provider<QuoteAssetDataSource>(
  (ref) => QuoteAssetDataSource(),
);

final quoteLocalDataSourceProvider = Provider<QuoteLocalDataSource>(
  (ref) => QuoteLocalDataSource(ref.watch(isarProvider)),
);

final quoteRepositoryProvider = Provider<QuoteRepository>(
  (ref) => QuoteRepositoryImpl(
    localDataSource: ref.watch(quoteLocalDataSourceProvider),
    assetDataSource: ref.watch(quoteAssetDataSourceProvider),
  ),
);

final seedQuotesUseCaseProvider = Provider<SeedQuotesUseCase>(
  (ref) => SeedQuotesUseCase(ref.watch(quoteRepositoryProvider)),
);

final refreshCachedQuotesUseCaseProvider = Provider<RefreshCachedQuotesUseCase>(
  (ref) => RefreshCachedQuotesUseCase(ref.watch(quoteRepositoryProvider)),
);

final getDailyQuoteUseCaseProvider = Provider<GetDailyQuoteUseCase>(
  (ref) => GetDailyQuoteUseCase(ref.watch(quoteRepositoryProvider)),
);

/// Loads quotes in an isolate to avoid blocking the UI.
/// Parses JSON in isolate, then saves to Isar in main thread.
final quotesLoadingProvider = FutureProvider<int>((ref) async {
  final localDataSource = ref.watch(quoteLocalDataSourceProvider);
  final currentCount = await localDataSource.count();

  if (currentCount > 0) {
    if (kDebugMode) {
      log('✅ Quotes already loaded: $currentCount quotes');
    }
    return currentCount;
  }

  if (kDebugMode) {
    log('📚 Loading quotes from JSON...');
  }

  final jsonString = await rootBundle.loadString('assets/data/quotes.json');
  final quotes = await compute(_parseQuotesInIsolate, jsonString);

  if (kDebugMode) {
    log('🔄 Parsed ${quotes.length} quotes in isolate, saving to database...');
  }

  await localDataSource.saveAll(quotes);

  final finalCount = await localDataSource.count();
  if (kDebugMode) {
    log('✅ Successfully loaded and cached $finalCount quotes');
  }

  return finalCount;
});

/// Parses quotes from JSON string in an isolate.
Future<List<QuoteRecord>> _parseQuotesInIsolate(String jsonString) async {
  return QuoteAssetDataSource.loadQuotesInIsolate(jsonString);
}
