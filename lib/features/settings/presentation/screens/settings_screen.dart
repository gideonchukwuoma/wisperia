import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../app/theme/theme_service.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';

/// Settings tab. All state lives in providers (theme, reminders, font
/// scale); the screen only dispatches changes.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routeName = 'settings';
  static const routePath = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeServiceProvider);
    final remindersEnabled = ref.watch(remindersEnabledProvider);
    final fontScale = ref.watch(fontScaleProvider);

    return PlatformScaffold(
      appBarTitle: 'Settings',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (value) {
              if (value != null) {
                HapticFeedback.selectionClick();
                ref.read(themeServiceProvider.notifier).setThemeMode(value);
              }
            },
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  title: const Text('System'),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  title: const Text('Light'),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  title: const Text('Dark'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SwitchListTile(
            value: remindersEnabled,
            title: const Text('Daily reminder'),
            subtitle: const Text('Receive a local daily quote reminder'),
            onChanged: (value) {
              HapticFeedback.selectionClick();
              ref.read(remindersEnabledProvider.notifier).setEnabled(value);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Font Size', style: Theme.of(context).textTheme.titleMedium),
          Slider(
            value: fontScale,
            min: 0.9,
            max: 1.25,
            divisions: 7,
            label: '${(fontScale * 100).round()}%',
            onChanged: (value) =>
                ref.read(fontScaleProvider.notifier).setScale(value),
            onChangeEnd: (_) => HapticFeedback.selectionClick(),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.kcBorderDark
                    : AppColors.kcBorderLight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Offline-first defaults'),
                SizedBox(height: AppSpacing.sm),
                Text('Quotes, favorites, and streak stats are stored locally.'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Planned Extensions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'AI quote explanation, journaling, widgets, backend sync, '
            'premium subscription, audio quotes, user accounts, and cloud favorites.',
          ),
        ],
      ),
    );
  }
}
