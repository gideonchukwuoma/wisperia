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
import '../domain/usecases/seed_quotes_usecase.dart';

/// Provides the data source for loading quotes from asset files.
final quoteAssetDataSourceProvider = Provider<QuoteAssetDataSource>(
  (ref) => QuoteAssetDataSource(),
);

/// Provides the data source for accessing quotes from the local Isar database.
final quoteLocalDataSourceProvider = Provider<QuoteLocalDataSource>(
  (ref) => QuoteLocalDataSource(ref.watch(isarProvider)),
);

/// Provides the repository for quote-related data operations.
final quoteRepositoryProvider = Provider<QuoteRepository>(
  (ref) => QuoteRepositoryImpl(
    localDataSource: ref.watch(quoteLocalDataSourceProvider),
    assetDataSource: ref.watch(quoteAssetDataSourceProvider),
  ),
);

/// Provides the use case for seeding the local database with quotes from assets.
final seedQuotesUseCaseProvider = Provider<SeedQuotesUseCase>(
  (ref) => SeedQuotesUseCase(ref.watch(quoteRepositoryProvider)),
);

/// Provides the use case for retrieving the daily quote.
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
