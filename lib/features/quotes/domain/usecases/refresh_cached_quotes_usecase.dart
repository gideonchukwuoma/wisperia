import '../repositories/quote_repository.dart';

class RefreshCachedQuotesUseCase {
  const RefreshCachedQuotesUseCase(this._repository);

  final QuoteRepository _repository;

  Future<int> call() => _repository.refreshCachedQuotes();
}
