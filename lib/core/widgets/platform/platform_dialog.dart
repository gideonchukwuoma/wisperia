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

/// Shows a two-action prompt: a liquid glass dialog on iOS, Material
/// [AlertDialog] elsewhere. Resolves to true only when [confirmLabel] is
/// chosen; dismissing or [cancelLabel] resolves to false.
Future<bool> showPlatformConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
}) async {
  if (context.isIOS) {
    final confirmed = await GlassDialog.show<bool>(
      context: context,
      title: title,
      message: message,
      actions: [
        GlassDialogAction(
          label: cancelLabel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GlassDialogAction(
          label: confirmLabel,
          isPrimary: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    return confirmed ?? false;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
