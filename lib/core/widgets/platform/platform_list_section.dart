import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../app/constants/app_spacing.dart';
import '../../utils/extensions.dart';

/// Titled group of rows: an iOS inset-grouped section on iOS, a heading
/// followed by its rows elsewhere.
class PlatformListSection extends StatelessWidget {
  const PlatformListSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      // Solid surface: flat inset-grouped card like iOS Settings; switches,
      // sliders and segmented controls inside it only turn glass on touch.
      return GlassGroupedSection(
        surfaceStyle: GlassSurfaceStyle.solid,
        margin: EdgeInsets.zero,
        header: Text(
          title.toUpperCase(),
          style: context.theme.textTheme.labelMedium,
        ),
        children: children,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        ...children,
      ],
    );
  }
}

/// Row with a trailing toggle: a glass list tile + switch on iOS, Material
/// [SwitchListTile] elsewhere. Place inside a [PlatformListSection].
class PlatformSwitchTile extends StatelessWidget {
  const PlatformSwitchTile({
    required this.value,
    required this.title,
    required this.onChanged,
    super.key,
    this.subtitle,
  });

  final bool value;
  final String title;
  final String? subtitle;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      return GlassListTile(
        title: Text(title, style: context.theme.textTheme.bodyLarge),
        subtitle: subtitle == null
            ? null
            : Text(subtitle!, style: context.theme.textTheme.bodySmall),
        trailing: GlassSwitch(
          value: value,
          onChanged: onChanged,
          activeColor: context.colorScheme.primary,
        ),
        onTap: () => onChanged(!value),
      );
    }

    return SwitchListTile(
      value: value,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      onChanged: onChanged,
    );
  }
}

/// Plain informational row: a glass list tile on iOS, Material [ListTile]
/// elsewhere. Place inside a [PlatformListSection].
class PlatformInfoTile extends StatelessWidget {
  const PlatformInfoTile({
    required this.title,
    super.key,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;

  /// Trailing accessory, e.g. a value or an external-link icon.
  final Widget? trailing;

  /// Makes the row tappable (e.g. to open a form); read-only when null.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.theme.textTheme;

    if (context.isIOS) {
      return GlassListTile(
        title: Text(title, style: textTheme.bodyLarge),
        subtitle: subtitle == null
            ? null
            : Text(subtitle!, style: textTheme.bodySmall),
        trailing: trailing,
        onTap: onTap,
      );
    }

    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// Selectable row: a glass list tile with a trailing checkmark on iOS. On
/// Android a [CheckboxListTile] when [multiSelect] is set, otherwise a
/// selected [ListTile] with a check. Place inside a [PlatformListSection].
class PlatformCheckTile extends StatelessWidget {
  const PlatformCheckTile({
    required this.title,
    required this.checked,
    required this.onChanged,
    super.key,
    this.multiSelect = false,
  });

  final String title;
  final bool checked;

  /// Receives the requested checked state.
  final ValueChanged<bool> onChanged;

  /// Independent toggles (e.g. filters) rather than one-of-many (e.g. sort).
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;

    if (context.isIOS) {
      return GlassListTile(
        title: Text(title, style: context.theme.textTheme.bodyLarge),
        trailing: checked
            ? Icon(CupertinoIcons.checkmark_alt, color: primary, size: 20)
            : null,
        onTap: () => onChanged(!checked),
      );
    }

    if (multiSelect) {
      return CheckboxListTile(
        value: checked,
        title: Text(title),
        onChanged: (value) => onChanged(value ?? false),
      );
    }

    return ListTile(
      selected: checked,
      title: Text(title),
      trailing: checked ? Icon(Icons.check, color: primary) : null,
      onTap: () => onChanged(!checked),
    );
  }
}
