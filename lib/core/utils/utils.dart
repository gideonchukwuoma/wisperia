import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_snackbar.dart';

/// Opens [uri] outside the app (browser, mail client, store), with an error
/// snackbar when nothing on the device can handle it.
Future<void> openExternalLink(BuildContext context, Uri uri) async {
  final opened = await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  ).catchError((_) => false);
  if (opened || !context.mounted) return;
  AppSnackbar.show(
    context,
    title: 'Unable to open link',
    message: 'Please try again later',
    type: AlertType.error,
  );
}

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
