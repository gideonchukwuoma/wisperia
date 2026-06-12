import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/constants/app_colors.dart';
import 'image_view.dart';

/// Extension to load logos/icons/images with smart image type detection.
extension NetworkImageExtension on String {
  /// Loads this URL as an image.
  ///
  /// Automatically detects:
  /// - SVG URLs → SVG network loader
  /// - Other URLs → CachedNetworkImage
  /// - Empty URL → [errorWidget] (or a fallback icon)
  Widget toNetworkImage({
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    if (isEmpty) {
      return errorWidget ??
          Icon(
            Icons.error_outline,
            size: width ?? height ?? 24,
            color: AppColors.kcPrimary,
          );
    }

    if (contains("svg")) {
      return ImageView.svgNetwork(this, width: width, height: height);
    }

    return CachedNetworkImage(
      imageUrl: this,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) =>
          placeholder ??
          Container(
            color: AppColors.kcPrimary.withValues(alpha: 0.1),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.kcPrimary,
              ),
            ),
          ),
      errorWidget: (context, url, error) =>
          errorWidget ??
          Container(
            color: AppColors.kcPrimary.withValues(alpha: 0.1),
            child: const Icon(
              Icons.error_outline,
              color: AppColors.kcPrimary,
              size: 24,
            ),
          ),
    );
  }
}
