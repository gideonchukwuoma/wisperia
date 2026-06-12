import 'package:flutter/cupertino.dart';
import 'package:wisperia/core/utils/extensions.dart';

/// Small activity indicator used as a loading placeholder across the app.
class WisperiaLoadingIndicator extends StatelessWidget {
  final Color? color;
  const WisperiaLoadingIndicator({this.color, super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoActivityIndicator(
      color: color ?? context.colorScheme.primary.withValues(alpha: .2),
    );
  }
}
