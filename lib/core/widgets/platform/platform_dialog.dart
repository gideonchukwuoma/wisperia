import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../utils/extensions.dart';

/// Shows a single-action alert: a liquid glass dialog on iOS, Material
/// [AlertDialog] elsewhere.
Future<void> showPlatformDialog({
  required BuildContext context,
  required String title,
  required String message,
}) async {
  if (context.isIOS) {
    await GlassDialog.show<void>(
      context: context,
      title: title,
      message: message,
      actions: [
        GlassDialogAction(
          label: 'OK',
          isPrimary: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
