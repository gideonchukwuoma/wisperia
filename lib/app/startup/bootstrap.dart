import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/isar_service.dart';
import '../providers/app_initializer_provider.dart';
import '../providers/preferences_provider.dart';
import '../providers/storage_providers.dart';

/// Opens async resources (Isar, SharedPreferences) before runApp so
/// providers can expose them synchronously via overrides.
Future<ProviderContainer> bootstrap() async {
  final isar = await IsarService.open();
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      isarProvider.overrideWithValue(isar),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  await container.read(appInitializerProvider.future);
  return container;
}
