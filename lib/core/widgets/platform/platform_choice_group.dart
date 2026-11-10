import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../app/constants/app_spacing.dart';
import '../../utils/extensions.dart';

/// Single choice between a few options: a liquid glass segmented control
/// on iOS, a Material radio list elsewhere.
class PlatformChoiceGroup<T> extends StatelessWidget {
  const PlatformChoiceGroup({
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final T value;

  /// Option values mapped to their display labels, in display order.
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final values = options.keys.toList(growable: false);

    if (context.isIOS) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: GlassSegmentedControl(
          selectedIndex: values.indexOf(value),
          onSegmentSelected: (index) => onChanged(values[index]),
          selectedTextStyle: context.theme.textTheme.labelLarge,
          unselectedTextStyle: context.theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          segments: [
            for (final label in options.values) GlassSegment(label: label),
          ],
        ),
      );
    }

    return RadioGroup<T>(
      groupValue: value,
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
      child: Column(
        children: [
          for (final entry in options.entries)
            RadioListTile<T>(value: entry.key, title: Text(entry.value)),
        ],
      ),
    );
  }
}
