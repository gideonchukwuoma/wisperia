import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PlatformNavigationBar extends StatelessWidget {
  const PlatformNavigationBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final List<BottomNavigationBarItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    if (isIOS) {
      return CupertinoTabBar(
        currentIndex: currentIndex,
        items: items,
        onTap: onTap,
      );
    }

    return NavigationBar(
      selectedIndex: currentIndex,
      destinations: items
          .map(
            (item) =>
                NavigationDestination(icon: item.icon, label: item.label ?? ''),
          )
          .toList(growable: false),
      onDestinationSelected: onTap,
    );
  }
}
