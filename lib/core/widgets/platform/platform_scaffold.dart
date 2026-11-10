import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../utils/extensions.dart';

/// Screen scaffold: a liquid glass scaffold on iOS, Material [Scaffold]
/// elsewhere.
///
/// On iOS the body extends behind the glass bars, and the space they cover
/// is published through [MediaQuery] padding; scrollable bodies add
/// `context.barInsets` to their padding so content starts clear of them.
class PlatformScaffold extends StatelessWidget {
  const PlatformScaffold({
    required this.body,
    super.key,
    this.appBarTitle,
    this.trailing,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  final Widget body;
  final String? appBarTitle;
  final Widget? trailing;

  /// Typically a [PlatformNavigationBar]; its preferred height is reserved
  /// at the bottom of the body on iOS.
  final PreferredSizeWidget? bottomNavigationBar;
  final Color? backgroundColor;

  static const double _glassAppBarHeight = 44;

  @override
  Widget build(BuildContext context) {
    if (context.isIOS) {
      final media = MediaQuery.of(context);
      final hasAppBar = appBarTitle != null;
      final bottomBarHeight = bottomNavigationBar?.preferredSize.height;

      // Material gives descendants the app's text styles and ink; the glass
      // scaffold is Cupertino-based and provides neither on its own.
      return Material(
        type: MaterialType.transparency,
        child: GlassScaffold(
          backgroundColor:
              backgroundColor ?? context.theme.scaffoldBackgroundColor,
          statusBarStyle: GlassStatusBarStyle.auto,
          // Fade content only while it is under the bar itself, keeping
          // pinned headers right below the bar crisp.
          topEdgeFadeExtent: 0,
          appBar: hasAppBar
              ? GlassAppBar(
                  title: Text(
                    appBarTitle!,
                    style: context.theme.textTheme.titleMedium,
                  ),
                  actions: trailing == null ? null : [trailing!],
                )
              : null,
          bottomBar: bottomNavigationBar,
          body: MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(
                top: media.padding.top + (hasAppBar ? _glassAppBarHeight : 0),
                bottom: bottomBarHeight ?? media.padding.bottom,
              ),
            ),
            child: body,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBarTitle == null
          ? null
          : AppBar(
              title: Text(appBarTitle!),
              actions: trailing == null ? null : [trailing!],
            ),
      // Tab shells leave the top inset to the app bars of their tab screens.
      body: SafeArea(top: bottomNavigationBar == null, child: body),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
