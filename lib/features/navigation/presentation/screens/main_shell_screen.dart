import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/utils/extensions.dart';
import 'package:wisperia/core/widgets/app_snackbar.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../discover/presentation/screens/discover_screen.dart';
import '../../../favorites/presentation/screens/favorites_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../viewmodels/main_shell_viewmodel.dart';

/// Root tab shell. Tab selection state lives in [MainShellViewmodel];
/// screens are kept alive in an [IndexedStack].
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
      child: Scaffold(
        body: IndexedStack(index: index, children: _screens),
        bottomNavigationBar: _BottomNavigationBar(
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

class _BottomNavigationBar extends StatelessWidget {
  const _BottomNavigationBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  final int currentIndex;
  final List<BottomNavigationBarItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const IconThemeData(color: AppColors.kcPrimary)
              : null,
        ),
      ),
      child: NavigationBar(
        elevation: 10,
        selectedIndex: currentIndex,
        backgroundColor: context.colorScheme.surface,
        indicatorColor: AppColors.kcPrimary.withValues(alpha: 0.16),
        animationDuration: const Duration(milliseconds: 300),
        onDestinationSelected: onTap,
        destinations: items
            .map(
              (item) => NavigationDestination(
                icon: item.icon,
                selectedIcon: item.activeIcon,
                label: item.label ?? '',
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
