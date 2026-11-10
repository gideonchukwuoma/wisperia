import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/widgets/app_snackbar.dart';

import '../../../../core/widgets/banner_ad_frame.dart';
import '../../../../core/widgets/platform/platform_navigation_bar.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../discover/presentation/screens/discover_screen.dart';
import '../../../favorites/presentation/screens/favorites_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../viewmodels/main_shell_viewmodel.dart';

/// Root tab shell. Tab selection state lives in [MainShellViewmodel];
/// screens are kept alive in an [IndexedStack] under a platform tab bar
/// (floating liquid glass on iOS, Material navigation bar elsewhere), with
/// an AdMob banner anchored just above the bar.
class MainShellScreen extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(mainShellViewmodelProvider);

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
        body: BannerAdFrame(
          child: IndexedStack(index: index, children: _screens),
        ),
        bottomNavigationBar: PlatformNavigationBar(
          currentIndex: index,
          items: _items,
          onTap: (value) {
            HapticFeedback.selectionClick();
            ref.read(mainShellViewmodelProvider.notifier).setTab(value);
          },
        ),
      ),
    );
  }
}
