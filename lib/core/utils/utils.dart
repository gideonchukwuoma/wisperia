import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../widgets/app_snackbar.dart';

void copyValue(
  BuildContext context, {
  required String message,
  required String value,
}) async {
  if (value.isEmpty) {
    AppSnackbar.show(
      context,
      title: 'Error!',
      message: 'No text to copy',
      type: AlertType.error,
    );
  } else {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    AppSnackbar.show(
      context,
      title: 'Success!',
      message: message,
      type: AlertType.success,
    );
  }
}
