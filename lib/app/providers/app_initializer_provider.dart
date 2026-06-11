import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/quotes/providers/quote_providers.dart';

final appInitializerProvider = FutureProvider<void>((ref) async {
  await ref.read(seedQuotesUseCaseProvider).call();
});
