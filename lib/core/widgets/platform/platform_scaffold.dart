import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PlatformScaffold extends StatelessWidget {
  const PlatformScaffold({
    required this.body,
    super.key,
    this.appBarTitle,
    this.trailing,
    this.backgroundColor,
  });

  final Widget body;
  final String? appBarTitle;
  final Widget? trailing;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    if (isIOS) {
      return CupertinoPageScaffold(
        backgroundColor: backgroundColor,
        navigationBar: appBarTitle == null
            ? null
            : CupertinoNavigationBar(
                middle: Text(appBarTitle!),
                trailing: trailing,
              ),
        child: SafeArea(child: body),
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
      body: SafeArea(child: body),
    );
  }
}
