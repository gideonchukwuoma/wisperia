import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/storage_providers.dart';
import '../data/datasources/quote_asset_datasource.dart';
import '../data/datasources/quote_local_datasource.dart';
import '../data/repositories/quote_repository_impl.dart';
import '../domain/repositories/quote_repository.dart';
import '../domain/usecases/get_daily_quote_usecase.dart';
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

final getDailyQuoteUseCaseProvider = Provider<GetDailyQuoteUseCase>(
  (ref) => GetDailyQuoteUseCase(ref.watch(quoteRepositoryProvider)),
);
