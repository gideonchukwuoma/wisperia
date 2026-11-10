import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'app/startup/bootstrap.dart';
import 'app/wisperia_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final container = await bootstrap();

  const app = WisperiaApp();
  runApp(
    UncontrolledProviderScope(
      container: container,
      // Glass widgets resolve brightness from the Material ThemeMode rather
      // than the raw OS setting, so in-app theme switches apply to them.
      child: usesLiquidGlass
          ? LiquidGlassWidgets.wrap(
              brightnessResolver: Theme.maybeBrightnessOf,
              child: app,
            )
          : app,
    ),
  );
}
