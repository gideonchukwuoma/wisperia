import '../repositories/quote_repository.dart';

class SeedQuotesUseCase {
  const SeedQuotesUseCase(this._repository);

  final QuoteRepository _repository;

  Future<void> call() => _repository.seedQuotesIfNeeded();
}
