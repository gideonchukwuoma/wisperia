import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/user_preferences_providers.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_service.dart';

class WisperiaApp extends ConsumerWidget {
  const WisperiaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeServiceProvider);
    final fontScale = ref.watch(fontScaleProvider);

    return MaterialApp.router(
      title: 'Wisperia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(fontScale)),
          // App text style for content inserted straight into the overlay
          // without a Material ancestor (e.g. iOS glass toasts), which would
          // otherwise inherit the underlined debug fallback style.
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.bodyMedium!,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
