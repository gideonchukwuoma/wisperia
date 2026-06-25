import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';
import '../datasources/quote_asset_datasource.dart';
import '../datasources/quote_local_datasource.dart';
import '../models/quote_record.dart';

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
  Future<int> refreshCachedQuotes() async {
    final quotes = await _assetDataSource.loadQuotesFromAsset();
    await _localDataSource.replaceAll(quotes);
    return _localDataSource.count();
  }

  @override
  Future<Quote> getDailyQuote(DateTime date) async {
    final localQuote = await _localDataSource.getDailyQuote(date);
    return _mapRecord(localQuote);
  }

  @override
  Future<List<Quote>> getAllQuotes() async {
    final records = await _localDataSource.getAllQuotes();
    return records.map(_mapRecord).toList(growable: false);
  }

  @override
  Future<Quote?> getQuoteById(int id) async {
    final record = await _localDataSource.getQuoteById(id);
    if (record == null) {
      return null;
    }
    return _mapRecord(record);
  }

  Quote _mapRecord(QuoteRecord localQuote) {
    return Quote(
      id: localQuote.quoteId,
      text: localQuote.text,
      author: localQuote.author,
      category: localQuote.category,
    );
  }
}
