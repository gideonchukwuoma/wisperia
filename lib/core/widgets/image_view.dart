import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'wisperia_loading_indicator.dart';

enum ImageType { svg, network, networkCached, asset, file, svgNetwork }

/// Unified image renderer for SVG/raster assets, files, and network images
/// (plain or cached), with consistent loading and error fallbacks.
class ImageView extends StatelessWidget {
  final String? url;
  final String? placeholder;
  final Widget Function(BuildContext, String)? placeholderWidget;
  final Color? color;
  final String? semanticsLabel;
  final double? height;
  final double? width;
  final ImageType type;
  final double? scale;
  final BoxFit? fit;
  final File? imageFile;
  final Widget? errorWidget;

  const ImageView.svg(
    this.url, {
    this.color,
    this.semanticsLabel,
    this.height,
    this.scale,
    this.fit,
    this.width,
    this.placeholderWidget,
    super.key,
  }) : type = ImageType.svg,
       placeholder = null,
       errorWidget = null,
       imageFile = null;

  const ImageView.svgNetwork(
    this.url, {
    this.color,
    this.semanticsLabel,
    this.height,
    this.scale,
    this.fit,
    this.width,
    this.placeholderWidget,
    super.key,
  }) : type = ImageType.svgNetwork,
       placeholder = null,
       errorWidget = null,
       imageFile = null;

  const ImageView.network(
    this.url, {
    this.color,
    this.semanticsLabel,
    this.height,
    this.scale,
    this.fit,
    this.width,
    this.errorWidget,
    this.placeholder,
    this.placeholderWidget,
    super.key,
  }) : type = ImageType.network,
       imageFile = null;

  const ImageView.networkCached(
    this.url, {
    this.color,
    this.semanticsLabel,
    this.height,
    this.scale,
    this.fit,
    this.width,
    this.errorWidget,
    this.placeholderWidget,
    super.key,
  }) : type = ImageType.networkCached,
       placeholder = null,
       imageFile = null;

  const ImageView.asset(
    this.url, {
    this.color,
    this.semanticsLabel,
    this.height,
    this.scale,
    this.fit,
    this.width,
    this.placeholderWidget,
    super.key,
  }) : type = ImageType.asset,
       placeholder = null,
       errorWidget = null,
       imageFile = null;

  const ImageView.file(
    this.imageFile, {
    this.color,
    this.semanticsLabel,
    this.height,
    this.scale = 1,
    this.fit,
    this.width,
    this.placeholderWidget,
    super.key,
  }) : type = ImageType.file,
       placeholder = null,
       errorWidget = null,
       url = null;

  Widget get _errorFallback =>
      errorWidget ?? const Icon(Icons.error, color: Colors.red, size: 30);

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case ImageType.svg:
        return SvgPicture.asset(
          url!,
          semanticsLabel: semanticsLabel,
          height: height,
          width: width,
          fit: fit ?? BoxFit.contain,
          colorFilter: color != null
              ? ColorFilter.mode(color!, BlendMode.srcIn)
              : null,
          errorBuilder: (context, error, stackTrace) => _errorFallback,
        );
      case ImageType.network:
        // Fades in from an asset placeholder when one is given, otherwise
        // shows a spinner while loading.
        if (placeholder != null) {
          return FadeInImage.assetNetwork(
            placeholderScale: scale,
            fit: fit,
            height: height,
            width: width,
            fadeInDuration: const Duration(seconds: 1),
            fadeInCurve: Curves.easeInCirc,
            placeholder: placeholder!,
            image: url!,
            imageErrorBuilder: (context, error, stackTrace) => _errorFallback,
          );
        }
        return Image.network(
          url!,
          fit: fit,
          height: height,
          width: width,
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const Center(child: WisperiaLoadingIndicator()),
          errorBuilder: (context, error, stackTrace) => _errorFallback,
        );
      case ImageType.networkCached:
        return CachedNetworkImage(
          imageUrl: url ?? "",
          fit: fit,
          height: height,
          width: width,
          fadeInDuration: const Duration(seconds: 1),
          fadeInCurve: Curves.easeInCirc,
          progressIndicatorBuilder: (context, url, downloadProgress) =>
              const Center(child: WisperiaLoadingIndicator()),
          errorWidget: (context, url, error) => _errorFallback,
        );
      case ImageType.asset:
        return Image.asset(
          url!,
          height: height,
          width: width,
          color: color,
          fit: fit,
          scale: scale,
          semanticLabel: semanticsLabel,
          errorBuilder: (context, url, error) => _errorFallback,
        );
      case ImageType.file:
        return Image.file(
          imageFile!,
          height: height,
          width: width,
          color: color,
          fit: fit,
          scale: scale!,
          semanticLabel: semanticsLabel,
          errorBuilder: (context, url, error) => _errorFallback,
        );
      case ImageType.svgNetwork:
        return SvgPicture.network(
          url!,
          semanticsLabel: semanticsLabel,
          height: height,
          width: width,
          placeholderBuilder: (context) =>
              const Center(child: WisperiaLoadingIndicator()),
          fit: fit ?? BoxFit.contain,
          colorFilter: color != null
              ? ColorFilter.mode(color!, BlendMode.srcIn)
              : null,
          errorBuilder: (context, url, error) => _errorFallback,
        );
    }
  }
}
