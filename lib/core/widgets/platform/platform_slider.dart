import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../app/constants/app_spacing.dart';
import '../../utils/extensions.dart';

/// Value slider: a liquid glass slider on iOS, Material [Slider] elsewhere.
class PlatformSlider extends StatelessWidget {
  const PlatformSlider({
    required this.value,
    required this.onChanged,
    super.key,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.onChangeEnd,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: GlassSlider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: label,
          activeColor: context.colorScheme.primary,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
        ),
      );
    }

    return Slider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      label: label,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    );
  }
}
