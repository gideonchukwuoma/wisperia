import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:wisperia/app/constants/app_colors.dart';
import 'package:wisperia/core/utils/extensions.dart';

enum AlertType { success, error, info, warning }

/// App-wide feedback banner: a liquid glass toast on iOS, an animated
/// awesome snackbar elsewhere.
class AppSnackbar {
  // Dismisses the visible glass toast, mirroring hideCurrentSnackBar.
  static VoidCallback? _dismissCurrentToast;

  static void show(
    BuildContext context, {
    required String title,
    String? message,
    AlertType type = AlertType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (context.isIOS) {
      _showGlassToast(
        context,
        title: title,
        message: message,
        type: type,
        duration: duration,
      );
      return;
    }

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

  static void _showGlassToast(
    BuildContext context, {
    required String title,
    required String? message,
    required AlertType type,
    required Duration duration,
  }) {
    _dismissCurrentToast?.call();
    _dismissCurrentToast = null;

    // Toasts carry one line of text; the message is the informative part.
    final text = (message == null || message.isEmpty) ? title : message;

    final dismiss = GlassToast.show(
      context,
      message: text,
      type: _mapAlertTypeToToastType(type),
      // Top placement keeps the toast clear of the floating tab bar.
      position: GlassToastPosition.top,
      duration: duration,
    );
    _dismissCurrentToast = () {
      // The toast may have already removed itself after [duration].
      try {
        dismiss();
      } catch (_) {
        // Already gone; nothing to dismiss.
      }
    };
  }

  static ContentType _mapAlertTypeToContentType(AlertType type) {
    return switch (type) {
      AlertType.success => ContentType.success,
      AlertType.error => ContentType.failure,
      AlertType.warning => ContentType.warning,
      AlertType.info => ContentType.help,
    };
  }

  static GlassToastType _mapAlertTypeToToastType(AlertType type) {
    return switch (type) {
      AlertType.success => GlassToastType.success,
      AlertType.error => GlassToastType.error,
      AlertType.warning => GlassToastType.warning,
      AlertType.info => GlassToastType.info,
    };
  }
}
