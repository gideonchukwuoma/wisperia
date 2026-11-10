import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../app/constants/app_colors.dart';
import '../../../app/constants/app_spacing.dart';
import '../../utils/extensions.dart';

/// Full-width capable action button: a liquid glass pill on iOS, Material
/// [FilledButton] elsewhere.
class PlatformButton extends StatelessWidget {
  const PlatformButton({
    required this.onPressed,
    required this.child,
    super.key,
    this.icon,
    this.tonal = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;

  /// Secondary emphasis: a clear glass pill on iOS, a tonal button on
  /// Android. Otherwise the button is a brand-tinted primary action.
  final bool tonal;

  static const double _glassButtonHeight = 48;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      final foreground = tonal
          ? context.colorScheme.onSurface
          : AppColors.kcSurfaceLight;

      // Fill tight constraints (Expanded, full-width SizedBox) like Material
      // buttons do; otherwise hug the content.
      return LayoutBuilder(
        builder: (context, constraints) => GlassButton.custom(
          onTap: onPressed ?? () {},
          enabled: onPressed != null,
          width: constraints.hasTightWidth ? constraints.maxWidth : null,
          height: _glassButtonHeight,
          shape: const LiquidRoundedSuperellipse(
            borderRadius: _glassButtonHeight / 2,
          ),
          style: tonal ? GlassButtonStyle.filled : GlassButtonStyle.prominent,
          settings: tonal
              ? null
              : LiquidGlassSettings(
                  glassColor: AppColors.kcPrimary.withValues(alpha: 0.8),
                ),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground, size: 20),
            child: DefaultTextStyle.merge(
              style: context.theme.textTheme.labelLarge?.copyWith(
                color: foreground,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  child,
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (tonal) {
      return icon == null
          ? FilledButton.tonal(onPressed: onPressed, child: child)
          : FilledButton.tonalIcon(
              onPressed: onPressed,
              icon: icon,
              label: child,
            );
    }

    return icon == null
        ? FilledButton(onPressed: onPressed, child: child)
        : FilledButton.icon(onPressed: onPressed, icon: icon, label: child);
  }
}

/// Low-emphasis inline button: a plain Cupertino button on iOS, Material
/// [TextButton] elsewhere. Sits in content, so it carries no glass.
class PlatformTextButton extends StatelessWidget {
  const PlatformTextButton({
    required this.onPressed,
    required this.label,
    super.key,
    this.icon,
  });

  final VoidCallback? onPressed;
  final Widget label;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      return CupertinoButton(
        onPressed: onPressed,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: AppSpacing.xs)],
            label,
          ],
        ),
      );
    }

    return icon == null
        ? TextButton(onPressed: onPressed, child: label)
        : TextButton.icon(onPressed: onPressed, icon: icon, label: label);
  }
}
