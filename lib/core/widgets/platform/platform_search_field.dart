import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../utils/extensions.dart';

/// Search input: a liquid glass search bar on iOS, a filled Material
/// [TextField] with a search icon elsewhere.
class PlatformSearchField extends StatelessWidget {
  const PlatformSearchField({
    super.key,
    this.placeholder = 'Search',
    this.onChanged,
  });

  final String placeholder;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      return GlassSearchBar(
        placeholder: placeholder,
        onChanged: onChanged,
        textStyle: context.theme.textTheme.bodyMedium,
      );
    }

    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: placeholder,
        filled: true,
        fillColor: context.colorScheme.surface,
        prefixIcon: const Icon(Icons.search),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: context.colorScheme.onSurface),
        ),
      ),
    );
  }
}
