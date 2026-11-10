import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/ads_providers.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../app/theme/theme_service.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/platform/platform_choice_group.dart';
import '../../../../core/widgets/platform/platform_list_section.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../../core/widgets/platform/platform_slider.dart';

/// Settings tab. All state lives in providers (theme, reminders, font
/// scale); the screen only dispatches changes. Rows are platform widgets,
/// so iOS renders inset-grouped liquid glass sections.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routeName = 'settings';
  static const routePath = '/settings';

  static const _themeModeLabels = <ThemeMode, String>{
    ThemeMode.system: 'System',
    ThemeMode.light: 'Light',
    ThemeMode.dark: 'Dark',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeServiceProvider);
    final remindersEnabled = ref.watch(remindersEnabledProvider);
    final fontScale = ref.watch(fontScaleProvider);
    final privacyOptionsRequired = ref.watch(
      adsControllerProvider.select((ads) => ads.privacyOptionsRequired),
    );

    return PlatformScaffold(
      appBarTitle: 'Settings',
      // Builder so bar insets resolve inside the scaffold body.
      body: Builder(
        builder: (context) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.xl) + context.barInsets,
              sliver: SliverList.list(
                children: [
                  PlatformListSection(
                    title: 'Appearance',
                    children: [
                      PlatformChoiceGroup<ThemeMode>(
                        value: themeMode,
                        options: _themeModeLabels,
                        onChanged: (value) {
                          HapticFeedback.selectionClick();
                          ref
                              .read(themeServiceProvider.notifier)
                              .setThemeMode(value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PlatformListSection(
                    title: 'Reminders',
                    children: [
                      PlatformSwitchTile(
                        value: remindersEnabled,
                        title: 'Daily reminder',
                        subtitle: 'Receive a local daily quote reminder',
                        onChanged: (value) {
                          HapticFeedback.selectionClick();
                          ref
                              .read(remindersEnabledProvider.notifier)
                              .setEnabled(value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PlatformListSection(
                    title: 'Font Size',
                    children: [
                      PlatformSlider(
                        value: fontScale,
                        min: 0.9,
                        max: 1.25,
                        divisions: 7,
                        label: '${(fontScale * 100).round()}%',
                        onChanged: (value) => ref
                            .read(fontScaleProvider.notifier)
                            .setScale(value),
                        onChangeEnd: (_) => HapticFeedback.selectionClick(),
                      ),
                    ],
                  ),
                  // UMP requires a way back into the consent choice in
                  // regions where it applies (e.g. EEA/UK).
                  if (privacyOptionsRequired) ...[
                    const SizedBox(height: AppSpacing.xl),
                    PlatformListSection(
                      title: 'Privacy',
                      children: [
                        PlatformInfoTile(
                          title: 'Ad privacy options',
                          subtitle: 'Review how ads use your data',
                          onTap: () => ref
                              .read(adsControllerProvider.notifier)
                              .showPrivacyOptions(),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  const PlatformListSection(
                    title: 'About',
                    children: [
                      PlatformInfoTile(
                        title: 'Offline-first defaults',
                        subtitle:
                            'Quotes, favorites, and streak stats are stored locally.',
                      ),
                      PlatformInfoTile(
                        title: 'Planned Extensions',
                        subtitle:
                            'AI quote explanation, journaling, widgets, backend sync, '
                            'premium subscription, audio quotes, user accounts, and '
                            'cloud favorites.',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
