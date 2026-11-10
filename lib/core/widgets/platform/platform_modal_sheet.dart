import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../app/constants/app_spacing.dart';
import '../../utils/extensions.dart';

/// Shows a bottom sheet: a liquid glass sheet with detents on iOS, Material
/// modal bottom sheet elsewhere.
///
/// Content is wrapped in a scrollbar-backed scroll view with the app-wide
/// [AppSpacing.sheet] horizontal padding, so builders only lay out their
/// rows and tall content (e.g. long option lists) stays reachable.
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
        child: _SheetScrollBody(child: builder(sheetContext)),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    // Scroll-controlled so the sheet sizes to its content, capped below.
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: (sheetContext) => _SheetScrollBody(child: builder(sheetContext)),
  );
}

/// Scrollable sheet body with a visible scrollbar and sheet padding.
///
/// On iOS the glass sheet draws its grabber over the content and extends
/// under the home indicator, so the body adds clearance at the top and the
/// device's bottom inset at the end, keeping the first row clear of the
/// grabber and the last row reachable.
class _SheetScrollBody extends StatefulWidget {
  const _SheetScrollBody({required this.child});

  final Widget child;

  @override
  State<_SheetScrollBody> createState() => _SheetScrollBodyState();
}

class _SheetScrollBodyState extends State<_SheetScrollBody> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var padding = const EdgeInsets.symmetric(horizontal: AppSpacing.sheet);
    if (context.isIOS) {
      // Read from the window: the sheet route zeroes MediaQuery insets.
      final bottomInset = MediaQueryData.fromView(
        View.of(context),
      ).padding.bottom;
      padding = padding.copyWith(
        top: AppSpacing.xl,
        bottom: bottomInset + AppSpacing.xxxl,
      );
    }

    return Scrollbar(
      controller: _scrollController,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: padding,
        child: widget.child,
      ),
    );
  }
}
