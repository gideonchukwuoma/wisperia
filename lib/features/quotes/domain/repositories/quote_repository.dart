import '../entities/quote.dart';

abstract interface class QuoteRepository {
  Future<void> seedQuotesIfNeeded();
  Future<Quote> getDailyQuote(DateTime date);
}
