import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../quotes/domain/entities/quote.dart';
import '../../quotes/providers/quote_providers.dart';

part 'daily_quote_viewmodel.g.dart';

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
