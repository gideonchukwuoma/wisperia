import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../utils/extensions.dart';

/// Shows a bottom sheet: a liquid glass sheet with detents on iOS, Material
/// modal bottom sheet elsewhere.
Future<void> showPlatformModalSheet({
  required BuildContext context,
  required WidgetBuilder builder,
}) async {
  if (context.isIOS) {
    await GlassModalSheet.show<void>(
      context: context,
      useRootNavigator: true,
      // Material supplies the app's text styles inside the Cupertino-based
      // sheet; scrolling keeps tall content reachable at the half detent.
      builder: (sheetContext) => Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(child: builder(sheetContext)),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: builder,
  );
}
