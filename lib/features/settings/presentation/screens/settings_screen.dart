import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants/app_links.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/ads_providers.dart';
import '../../../../app/providers/app_initializer_provider.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../app/theme/theme_service.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/platform/platform_choice_group.dart';
import '../../../../core/widgets/platform/platform_list_section.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../../core/widgets/platform/platform_slider.dart';

/// Settings tab. All state lives in providers (theme, reminders, font
/// scale, ads, app version); the screen only dispatches changes. Rows are platform widgets,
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

  /// Offers the rewarded ad and reports the outcome; a completed view
  /// pauses every ad format for 24 hours.
  Future<void> _watchRewardedAd(BuildContext context, WidgetRef ref) async {
    HapticFeedback.lightImpact();
    final result = await ref
        .read(adsControllerProvider.notifier)
        .showRewardedAdFree();
    if (!context.mounted) return;

    switch (result) {
      case RewardedAdResult.earned:
        AppSnackbar.show(
          context,
          title: 'Ads paused',
          message: 'Enjoy the next 24 hours without ads',
          type: AlertType.success,
        );
      case RewardedAdResult.dismissed:
        AppSnackbar.show(
          context,
          title: 'Video closed early',
          message: 'Watch the full video to pause ads',
          type: AlertType.info,
        );
      case RewardedAdResult.unavailable:
        AppSnackbar.show(
          context,
          title: 'No video available',
          message: 'Please try again in a moment',
          type: AlertType.warning,
        );
    }
  }

  void _openLink(BuildContext context, String url) {
    HapticFeedback.selectionClick();
    openExternalLink(context, Uri.parse(url));
  }

  void _contactSupport(BuildContext context, String version) {
    HapticFeedback.selectionClick();
    openExternalLink(
      context,
      Uri(
        scheme: 'mailto',
        path: AppLinks.supportEmail,
        query: 'subject=${Uri.encodeComponent('Wisperia support ($version)')}',
      ),
    );
  }

  void _showLicenses(BuildContext context, String version) {
    HapticFeedback.selectionClick();
    // Root navigator so the page covers the tab bar.
    showLicensePage(
      context: context,
      applicationName: 'Wisperia',
      applicationVersion: version,
      useRootNavigator: true,
    );
  }

  String _adFreeUntilLabel(BuildContext context, DateTime until) {
    final day = isSameDay(until, DateTime.now()) ? 'today' : 'tomorrow';
    final time = TimeOfDay.fromDateTime(until).format(context);
    return 'Ads return $day at $time';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeServiceProvider);
    final remindersEnabled = ref.watch(remindersEnabledProvider);
    final fontScale = ref.watch(fontScaleProvider);
    final ads = ref.watch(adsControllerProvider);
    final version = ref.watch(appVersionProvider).value ?? '';
    final linkIcon = Icon(
      context.isIOS ? CupertinoIcons.arrow_up_right : Icons.open_in_new,
      size: 18,
      color: context.colorScheme.onSurfaceVariant,
    );
    final chevronIcon = Icon(
      context.isIOS ? CupertinoIcons.chevron_forward : Icons.chevron_right,
      size: 18,
      color: context.colorScheme.onSurfaceVariant,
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
                  if (ads.canRequestAds || ads.privacyOptionsRequired) ...[
                    const SizedBox(height: AppSpacing.xl),
                    PlatformListSection(
                      title: 'Ads',
                      children: [
                        if (ads.canRequestAds)
                          PlatformInfoTile(
                            title: ads.isAdFree
                                ? 'Ads paused'
                                : 'Remove ads for 24 hours',
                            subtitle: ads.isAdFree
                                ? _adFreeUntilLabel(context, ads.adFreeUntil!)
                                : 'Watch a short video to pause all ads',
                            onTap: ads.isAdFree
                                ? null
                                : () => _watchRewardedAd(context, ref),
                          ),
                        // UMP requires a way back into the consent choice in
                        // regions where it applies (e.g. EEA/UK).
                        if (ads.privacyOptionsRequired)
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
                  PlatformListSection(
                    title: 'About',
                    children: [
                      PlatformInfoTile(
                        title: 'Version',
                        trailing: Text(
                          version,
                          style: context.theme.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      PlatformInfoTile(
                        title: 'Rate Wisperia',
                        trailing: linkIcon,
                        onTap: () => _openLink(context, AppLinks.storeListing),
                      ),
                      PlatformInfoTile(
                        title: 'Contact support',
                        trailing: linkIcon,
                        onTap: () => _contactSupport(context, version),
                      ),
                      PlatformInfoTile(
                        title: 'Privacy policy',
                        trailing: linkIcon,
                        onTap: () => _openLink(context, AppLinks.privacyPolicy),
                      ),
                      // PlatformInfoTile(
                      //   title: 'Terms of service',
                      //   trailing: linkIcon,
                      //   onTap: () =>
                      //       _openLink(context, AppLinks.termsOfService),
                      // ),
                      PlatformInfoTile(
                        title: 'Open-source licenses',
                        trailing: chevronIcon,
                        onTap: () => _showLicenses(context, version),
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
