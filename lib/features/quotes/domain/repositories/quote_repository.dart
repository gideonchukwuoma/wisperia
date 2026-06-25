import '../entities/quote.dart';

abstract interface class QuoteRepository {
  Future<void> seedQuotesIfNeeded();
  Future<int> refreshCachedQuotes();
  Future<Quote> getDailyQuote(DateTime date);
  Future<List<Quote>> getAllQuotes();
  Future<Quote?> getQuoteById(int id);
}
