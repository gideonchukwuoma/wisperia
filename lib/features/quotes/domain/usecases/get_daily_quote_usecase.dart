import '../entities/quote.dart';
import '../repositories/quote_repository.dart';

class GetDailyQuoteUseCase {
  const GetDailyQuoteUseCase(this._repository);

  final QuoteRepository _repository;

  Future<Quote> call(DateTime date) => _repository.getDailyQuote(date);
}
