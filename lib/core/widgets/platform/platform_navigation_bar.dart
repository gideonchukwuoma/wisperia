import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../app/constants/app_colors.dart';
import '../../utils/extensions.dart';

/// Bottom tab bar: a floating liquid glass tab bar on iOS, Material
/// [NavigationBar] elsewhere.
class PlatformNavigationBar extends StatelessWidget
    implements PreferredSizeWidget {
  const PlatformNavigationBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final List<BottomNavigationBarItem> items;
  final ValueChanged<int> onTap;

  static const double _glassBarHeight = 64;
  static const double _glassBarVerticalPadding = 20;

  /// Area the floating glass bar covers; [PlatformScaffold] reserves it at
  /// the bottom of the body on iOS. Unused by the Material scaffold.
  @override
  Size get preferredSize =>
      const Size.fromHeight(_glassBarHeight + _glassBarVerticalPadding * 2);

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      return GlassTabBar.bottom(
        selectedIndex: currentIndex,
        onTabSelected: onTap,
        barHeight: _glassBarHeight,
        verticalPadding: _glassBarVerticalPadding,
        selectedIconColor: AppColors.kcPrimary,
        selectedLabelColor: AppColors.kcPrimary,
        tabs: items
            .map(
              (item) => GlassTab(
                icon: item.icon,
                activeIcon: item.activeIcon,
                label: item.label,
              ),
            )
            .toList(growable: false),
      );
    }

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
