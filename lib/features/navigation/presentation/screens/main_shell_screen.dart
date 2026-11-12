import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/widgets/app_snackbar.dart';

import '../../../../app/providers/app_update_providers.dart';
import '../../../../core/widgets/banner_ad_frame.dart';
import '../../../../core/widgets/platform/platform_dialog.dart';
import '../../../../core/widgets/platform/platform_navigation_bar.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../../core/widgets/platform/platform_side_navigation.dart';
import '../../../discover/presentation/screens/discover_screen.dart';
import '../../../favorites/presentation/screens/favorites_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../viewmodels/main_shell_viewmodel.dart';

/// Root tab shell. Tab selection state lives in [MainShellViewmodel];
/// screens are kept alive in an [IndexedStack] under a platform tab bar
/// (floating liquid glass on iOS, Material navigation bar elsewhere), with
/// an AdMob banner anchored just above the bar. On wide screens (tablets,
/// unfolded foldables) the tab bar becomes an expandable side navigation.
/// Once the shell is on
/// screen it checks the stores for an app update and shows the prompts.
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  static const routeName = 'mainShell';
  static const routePath = '/main';

  static const _screens = <Widget>[
    HomeScreen(),
    DiscoverScreen(),
    FavoritesScreen(),
    SettingsScreen(),
  ];

  static const _items = <BottomNavigationBarItem>[
    BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.house_fill),
      label: 'Home',
    ),
    BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.compass_fill),
      label: 'Discover',
    ),
    BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.heart_fill),
      label: 'Favorites',
    ),
    BottomNavigationBarItem(icon: Icon(CupertinoIcons.gear), label: 'Settings'),
  ];

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  /// Material window size classes: side navigation from "medium" (600dp),
  /// starting expanded from "expanded" (840dp).
  static const _sideNavBreakpoint = 600.0;
  static const _sideNavExpandedBreakpoint = 840.0;

  /// Keeps the tab screens (and their scroll/state) alive when folding or
  /// unfolding moves them between the two layouts.
  final _contentKey = GlobalKey();

  /// User's expand/collapse choice; null follows the screen width.
  bool? _sideNavExpanded;

  void _onTabSelected(int value) {
    HapticFeedback.selectionClick();
    ref.read(mainShellViewmodelProvider.notifier).setTab(value);
  }

  @override
  void initState() {
    super.initState();
    // After the first frame so prompts appear over the app, not the splash.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appUpdateControllerProvider.notifier).checkForUpdate();
    });
  }

  Future<void> _promptIosUpdate(String storeVersion) async {
    final update = await showPlatformConfirmDialog(
      context: context,
      title: 'Update available',
      message:
          'Wisperia $storeVersion is on the App Store with the latest '
          'improvements and fixes.',
      confirmLabel: 'Update',
      cancelLabel: 'Later',
    );
    final controller = ref.read(appUpdateControllerProvider.notifier);
    update ? await controller.openIosUpdate() : controller.snoozeIosUpdate();
  }

  Future<void> _promptAndroidRestart() async {
    final restart = await showPlatformConfirmDialog(
      context: context,
      title: 'Update ready',
      message:
          'A new version of Wisperia has been downloaded. Restart now to '
          'finish installing it.',
      confirmLabel: 'Restart',
      cancelLabel: 'Later',
    );
    final controller = ref.read(appUpdateControllerProvider.notifier);
    restart
        ? await controller.completeAndroidUpdate()
        : controller.dismissAndroidRestart();
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(mainShellViewmodelProvider);
    final width = MediaQuery.sizeOf(context).width;
    final useSideNav = width >= _sideNavBreakpoint;

    final content = BannerAdFrame(
      key: _contentKey,
      child: IndexedStack(index: index, children: MainShellScreen._screens),
    );

    ref.listen(appUpdateControllerProvider, (previous, next) {
      final iosUpdate = next.iosUpdate;
      if (iosUpdate != null && previous?.iosUpdate == null) {
        _promptIosUpdate(iosUpdate.storeVersion);
      }
      if (next.isAndroidUpdateDownloaded &&
          previous?.isAndroidUpdateDownloaded != true) {
        _promptAndroidRestart();
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ref
              .read(mainShellViewmodelProvider.notifier)
              .handleBackNavigation(
                snackbarFunction: () => AppSnackbar.show(
                  context,
                  title: 'Alert!',
                  message: 'Press again to exit the app',
                  type: AlertType.warning,
                ),
              );
        }
      },
      child: PlatformScaffold(
        body: useSideNav
            ? Row(
                children: [
                  PlatformSideNavigation(
                    currentIndex: index,
                    items: MainShellScreen._items,
                    onTap: _onTabSelected,
                    expanded:
                        _sideNavExpanded ?? width >= _sideNavExpandedBreakpoint,
                    onExpandedChanged: (value) {
                      HapticFeedback.lightImpact();
                      setState(() => _sideNavExpanded = value);
                    },
                  ),
                  Expanded(child: content),
                ],
              )
            : content,
        bottomNavigationBar: useSideNav
            ? null
            : PlatformNavigationBar(
                currentIndex: index,
                items: MainShellScreen._items,
                onTap: _onTabSelected,
              ),
      ),
    );
  }
}
