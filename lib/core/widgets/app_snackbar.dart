import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:wisperia/app/constants/app_colors.dart';

enum AlertType { success, error, info, warning }

class AppSnackbar {
  static void show(
    BuildContext context, {
    required String title,
    String? message,
    AlertType type = AlertType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final contentType = _mapAlertTypeToContentType(type);

    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      duration: duration,
      content: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.elasticOut,
        builder: (context, scale, child) {
          return ScaleTransition(
            scale: AlwaysStoppedAnimation(scale),
            child: child,
          );
        },

        child: AwesomeSnackbarContent(
          title: title,
          message: message ?? '',
          contentType: contentType,
          titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.kcSurfaceLight,
            fontWeight: FontWeight.w800,
          ),
          messageTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.kcSurfaceLight,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  static ContentType _mapAlertTypeToContentType(AlertType type) {
    return switch (type) {
      AlertType.success => ContentType.success,
      AlertType.error => ContentType.failure,
      AlertType.warning => ContentType.warning,
      AlertType.info => ContentType.help,
    };
  }
}
