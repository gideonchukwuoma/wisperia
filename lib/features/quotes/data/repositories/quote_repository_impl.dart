import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';
import '../datasources/quote_asset_datasource.dart';
import '../datasources/quote_local_datasource.dart';

class QuoteRepositoryImpl implements QuoteRepository {
  const QuoteRepositoryImpl({
    required QuoteLocalDataSource localDataSource,
    required QuoteAssetDataSource assetDataSource,
  }) : _localDataSource = localDataSource,
       _assetDataSource = assetDataSource;

  final QuoteLocalDataSource _localDataSource;
  final QuoteAssetDataSource _assetDataSource;

  @override
  Future<void> seedQuotesIfNeeded() async {
    final currentCount = await _localDataSource.count();
    if (currentCount > 0) {
      return;
    }

    final seededQuotes = await _assetDataSource.loadQuotesFromAsset();
    await _localDataSource.saveAll(seededQuotes);
  }

  @override
  Future<Quote> getDailyQuote(DateTime date) async {
    final localQuote = await _localDataSource.getDailyQuote(date);
    return Quote(
      id: localQuote.quoteId,
      text: localQuote.text,
      author: localQuote.author,
      category: localQuote.category,
    );
  }
}
