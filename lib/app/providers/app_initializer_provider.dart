import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../features/quotes/providers/quote_providers.dart';

final appInitializerProvider = FutureProvider<void>((ref) async {
  await ref.read(seedQuotesUseCaseProvider).call();
});

/// Installed app version, formatted as `version (build)` for Settings.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});
