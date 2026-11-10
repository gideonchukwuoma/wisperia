import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:wisperia/core/utils/extensions.dart';

/// Small activity indicator used as a loading placeholder across the app:
/// Cupertino spinner on iOS, Material circular indicator elsewhere.
class WisperiaLoadingIndicator extends StatelessWidget {
  final Color? color;
  const WisperiaLoadingIndicator({this.color, super.key});

  static const double _materialSize = 20;

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ?? context.colorScheme.primary.withValues(alpha: .2);

    if (context.isIOS) {
      return CupertinoActivityIndicator(color: effectiveColor);
    }

    return SizedBox.square(
      dimension: _materialSize,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: effectiveColor),
    );
  }
}
