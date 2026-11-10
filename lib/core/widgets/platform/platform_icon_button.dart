import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../utils/extensions.dart';

/// Icon action: a liquid glass circle on iOS, Material tonal [IconButton]
/// elsewhere.
class PlatformIconButton extends StatelessWidget {
  const PlatformIconButton({
    required this.icon,
    required this.onPressed,
    super.key,
    this.tooltip,
    this.color,
    this.compact = false,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;

  /// Small, surface-less layout for dense spots like grid tiles. Stays
  /// glass-free on iOS so scrolling lists don't mount a shader per button.
  final bool compact;

  static const double _compactIconSize = 20;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      final iconColor = color ?? context.colorScheme.onSurface;

      if (compact) {
        return Semantics(
          label: tooltip,
          button: true,
          child: CupertinoButton(
            onPressed: onPressed,
            padding: const EdgeInsets.all(6),
            minimumSize: const Size.square(32),
            child: IconTheme.merge(
              data: IconThemeData(color: iconColor, size: _compactIconSize),
              child: icon,
            ),
          ),
        );
      }

      return GlassIconButton(
        onPressed: onPressed,
        semanticLabel: tooltip,
        icon: IconTheme.merge(
          data: IconThemeData(color: iconColor),
          child: icon,
        ),
      );
    }

    if (compact) {
      return IconButton(
        onPressed: onPressed,
        icon: icon,
        iconSize: _compactIconSize,
        visualDensity: VisualDensity.compact,
        color: color,
        tooltip: tooltip,
      );
    }

    return IconButton.filledTonal(
      onPressed: onPressed,
      icon: icon,
      color: color,
      tooltip: tooltip,
    );
  }
}

/// Floating action: a free-standing liquid glass circle on iOS, Material
/// [FloatingActionButton] elsewhere.
class PlatformFloatingButton extends StatelessWidget {
  const PlatformFloatingButton({
    required this.icon,
    required this.onPressed,
    super.key,
    this.tooltip,
  });

  final Widget icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      return GlassIconButton(
        onPressed: onPressed,
        semanticLabel: tooltip,
        size: 52,
        // Floats above scrolling content, so it refracts on its own layer.
        useOwnLayer: true,
        icon: IconTheme.merge(
          data: IconThemeData(color: context.colorScheme.primary),
          child: icon,
        ),
      );
    }

    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      child: IconTheme.merge(
        data: IconThemeData(color: context.colorScheme.onPrimary),
        child: icon,
      ),
    );
  }
}
