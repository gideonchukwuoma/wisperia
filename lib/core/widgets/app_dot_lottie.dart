import 'package:dotlottie_loader/dotlottie_loader.dart';
import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

/// Reusable renderer for dotLottie (`.lottie`) assets.
///
/// Shows [fallback] while the archive is loading and whenever decoding or
/// playback fails, so callers always get a graceful degradation path.
class AppDotLottie extends StatelessWidget {
  const AppDotLottie({
    super.key,
    required this.asset,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.repeat = true,
    this.fallback,
    this.animationBuilder,
  });

  /// Asset path to a `.lottie` file (see `AppAnims`).
  final String asset;

  final double? width;
  final double? height;
  final BoxFit fit;
  final bool repeat;

  /// Rendered while loading or when the animation fails to load.
  final Widget? fallback;

  /// Wraps only the successfully loaded animation (e.g. to rotate or
  /// position it) without affecting [fallback].
  final Widget Function(Widget animation)? animationBuilder;

  Widget get _fallback => fallback ?? const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    return DotLottieLoader.fromAsset(
      asset,
      errorBuilder: (context, error, stackTrace) => _fallback,
      frameBuilder: (context, dotlottie) {
        if (dotlottie == null || dotlottie.animations.isEmpty) {
          return _fallback;
        }
        final animation = Lottie.memory(
          dotlottie.animations.values.first,
          width: width,
          height: height,
          fit: fit,
          repeat: repeat,
          imageProviderFactory: (asset) {
            final bytes = dotlottie.images[asset.fileName];
            return bytes == null ? null : MemoryImage(bytes);
          },
          errorBuilder: (context, error, stackTrace) => _fallback,
        );
        return animationBuilder?.call(animation) ?? animation;
      },
    );
  }
}
