import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../discover/presentation/screens/discover_screen.dart';
import '../../../favorites/presentation/screens/favorites_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  static const routeName = 'mainShell';
  static const routePath = '/main';

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;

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

  void _onTabSelected(int value) {
    HapticFeedback.selectionClick();
    setState(() => _index = value);
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: isIOS
          ? _LiquidBottomBar(
              currentIndex: _index,
              items: _items,
              onTap: _onTabSelected,
            )
          : _FallbackBottomBar(
              currentIndex: _index,
              items: _items,
              onTap: _onTabSelected,
            ),
    );
  }
}

class _LiquidBottomBar extends StatelessWidget {
  const _LiquidBottomBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  final int currentIndex;
  final List<BottomNavigationBarItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: CupertinoTabBar(
          backgroundColor: AppColors.kcSurfaceDark.withValues(alpha: 0.55),
          activeColor: AppColors.kcPrimary,
          inactiveColor: AppColors.kcTextSecondaryDark,
          currentIndex: currentIndex,
          items: items,
          onTap: onTap,
        ),
      ),
    );
  }
}

class _FallbackBottomBar extends StatelessWidget {
  const _FallbackBottomBar({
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
        elevation: 8,
        selectedIndex: currentIndex,
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: AppColors.kcPrimary.withValues(alpha: 0.16),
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
