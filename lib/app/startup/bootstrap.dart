import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/isar_service.dart';
import '../providers/preferences_provider.dart';
import '../providers/storage_providers.dart';

/// Whether the app renders with liquid glass widgets (iOS only).
bool get usesLiquidGlass => defaultTargetPlatform == TargetPlatform.iOS;

/// Opens async resources (Isar, SharedPreferences) before runApp so
/// providers can expose them synchronously via overrides. On iOS it also
/// pre-warms the liquid glass shaders to avoid first-frame jank.
Future<ProviderContainer> bootstrap() async {
  final isar = await IsarService.open();
  final prefs = await SharedPreferences.getInstance();
  if (usesLiquidGlass) {
    await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);
  }
  return ProviderContainer(
    overrides: [
      isarProvider.overrideWithValue(isar),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );
}
