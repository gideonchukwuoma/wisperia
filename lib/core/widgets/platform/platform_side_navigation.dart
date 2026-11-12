import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../app/constants/app_colors.dart';
import '../../../app/constants/app_durations.dart';
import '../../../app/constants/app_spacing.dart';
import '../../utils/extensions.dart';

/// Expandable side navigation for wide layouts (tablets, unfolded
/// foldables): a floating liquid glass sidebar on iOS, Material
/// [NavigationRail] elsewhere. Takes the same items as
/// [PlatformNavigationBar] so the shell can swap one for the other.
///
/// Collapsed it shows icons only; expanded it adds labels beside them. The
/// toggle at the top reports the requested state through
/// [onExpandedChanged]; the parent owns [expanded].
class PlatformSideNavigation extends StatelessWidget {
  const PlatformSideNavigation({
    required this.currentIndex,
    required this.items,
    required this.onTap,
    required this.expanded,
    required this.onExpandedChanged,
    super.key,
  });

  final int currentIndex;
  final List<BottomNavigationBarItem> items;
  final ValueChanged<int> onTap;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  static const double collapsedWidth = 72;
  static const double expandedWidth = 232;

  @override
  Widget build(BuildContext context) {
    final toggleTooltip = expanded ? 'Collapse menu' : 'Expand menu';

    if (context.isIOS) {
      return SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: expanded ? expandedWidth : collapsedWidth),
            duration: AppDurations.medium,
            curve: Curves.easeInOutCubic,
            builder: (context, width, _) => GlassContainer(
              width: width,
              useOwnLayer: true,
              shape: const LiquidRoundedSuperellipse(borderRadius: 28),
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GlassSideItem(
                    icon: const Icon(CupertinoIcons.sidebar_left),
                    label: 'Wisperia',
                    tooltip: toggleTooltip,
                    // Labels only once there is room, so they never squeeze
                    // mid-animation.
                    showLabel: width > expandedWidth * 0.8,
                    onTap: () => onExpandedChanged(!expanded),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < items.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: _GlassSideItem(
                        icon: i == currentIndex
                            ? items[i].activeIcon
                            : items[i].icon,
                        label: items[i].label ?? '',
                        selected: i == currentIndex,
                        showLabel: width > expandedWidth * 0.8,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      right: false,
      child: NavigationRail(
        extended: expanded,
        minExtendedWidth: expandedWidth,
        backgroundColor: context.colorScheme.surface,
        indicatorColor: AppColors.kcPrimary.withValues(alpha: 0.16),
        selectedIconTheme: const IconThemeData(color: AppColors.kcPrimary),
        // Collapsed rail keeps labels under the icons; extended shows them
        // beside the icons instead.
        labelType: expanded
            ? NavigationRailLabelType.none
            : NavigationRailLabelType.all,
        leading: IconButton(
          tooltip: toggleTooltip,
          icon: Icon(expanded ? Icons.menu_open : Icons.menu),
          onPressed: () => onExpandedChanged(!expanded),
        ),
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        destinations: items
            .map(
              (item) => NavigationRailDestination(
                icon: item.icon,
                selectedIcon: item.activeIcon,
                label: Text(item.label ?? ''),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

/// Sidebar row inside the glass panel. Kept glass-free (the panel is the
/// glass layer) and highlighted with a tinted pill when [selected].
class _GlassSideItem extends StatelessWidget {
  const _GlassSideItem({
    required this.icon,
    required this.label,
    required this.showLabel,
    required this.onTap,
    this.selected = false,
    this.tooltip,
  });

  final Widget icon;
  final String label;
  final bool showLabel;
  final bool selected;
  final String? tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.kcPrimary
        : context.colorScheme.onSurface;

    return Semantics(
      label: tooltip ?? label,
      button: true,
      selected: selected,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        onPressed: onTap,
        child: AnimatedContainer(
          duration: AppDurations.short,
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.kcPrimary.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color, size: 24),
                child: icon,
              ),
              if (showLabel) ...[
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    style: context.theme.textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
