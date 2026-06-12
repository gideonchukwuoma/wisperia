import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/startup/bootstrap.dart';
import 'app/wisperia_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final container = await bootstrap();
  runApp(
    UncontrolledProviderScope(container: container, child: const WisperiaApp()),
  );
}
