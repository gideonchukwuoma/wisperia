import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../utils/extensions.dart';

/// Selectable chip: a liquid glass chip on iOS, Material [ChoiceChip] (or
/// [FilterChip] when [filter] is set) elsewhere.
class PlatformChip extends StatelessWidget {
  const PlatformChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.filter = false,
  });

  final String label;
  final bool selected;

  /// Receives the requested selection; null disables the chip.
  final ValueChanged<bool>? onSelected;

  /// Multi-select semantics on Android (checkmark + [FilterChip]).
  final bool filter;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      final enabled = onSelected != null;

      // GlassChip has no disabled state; dim it and drop the tap instead.
      return Center(
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: GlassChip(
            label: label,
            selected: selected,
            selectedColor: context.colorScheme.primary.withValues(alpha: 0.24),
            labelStyle: context.theme.textTheme.labelLarge,
            onTap: enabled ? () => onSelected!(!selected) : null,
          ),
        ),
      );
    }

    if (filter) {
      return FilterChip(
        selected: selected,
        label: Text(label),
        onSelected: onSelected,
      );
    }

    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: onSelected,
    );
  }
}
