import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../quotes/domain/entities/quote.dart';
import '../../quotes/providers/quote_providers.dart';

part 'daily_quote_viewmodel.g.dart';

/// Loads today's quote; [refresh] re-resolves it for the current date.
@riverpod
class DailyQuoteViewmodel extends _$DailyQuoteViewmodel {
  @override
  Future<Quote> build() async {
    return ref.read(getDailyQuoteUseCaseProvider).call(DateTime.now());
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(getDailyQuoteUseCaseProvider).call(DateTime.now()),
    );
  }
}
