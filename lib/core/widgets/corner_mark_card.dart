import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/constants/app_colors.dart';
import '../../app/constants/app_pngs.dart';
import 'image_view.dart';

/// Card surface with a faint [AppPngs.appIconAlt] brand mark tucked into a
/// randomly chosen corner, behind the content. The mark fades out from the corner
/// towards the card centre so it reads as texture, not a sticker.
///
/// Drop-in for a padded, decorated [Container]: [decoration] paints the
/// card, the mark is layered over it and partly bleeds past the edge (the
/// card clips it to its rounded shape), then [child] sits on top inside
/// [padding]. [seed] picks the corner and tilt, so pass something
/// stable per card (e.g. the quote id) to keep the same look across
/// rebuilds, hero transitions and the collapsed/expanded variants.
class CornerMarkCard extends StatelessWidget {
  const CornerMarkCard({
    required this.seed,
    required this.decoration,
    required this.child,
    super.key,
    this.padding,
    this.width,
    this.markSize = 96,
  });

  final int seed;
  final BoxDecoration decoration;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final Widget child;

  /// Edge length of the square mark.
  final double markSize;

  static const _corners = [
    Alignment.topLeft,
    Alignment.topRight,
    Alignment.bottomLeft,
    Alignment.bottomRight,
  ];

  /// Share of the mark pushed past the card edge.
  static const _bleed = 0.22;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final random = Random(seed);

    final corner = _corners[random.nextInt(_corners.length)];
    final tilt = (random.nextDouble() - 0.5) * 0.6;
    final offset = -markSize * _bleed;

    return Container(
      width: width,
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        // Content gets the card's constraints exactly as before wrapping.
        fit: StackFit.passthrough,
        children: [
          Positioned(
            left: corner.x < 0 ? offset : null,
            right: corner.x > 0 ? offset : null,
            top: corner.y < 0 ? offset : null,
            bottom: corner.y > 0 ? offset : null,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: isDark ? 0.22 : 0.18,
                  // Solid at the card corner, dissolving towards the inside.
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) => RadialGradient(
                      center: corner,
                      radius: 1.3,
                      colors: const [Colors.white, Colors.transparent],
                    ).createShader(bounds),
                    child: Transform.rotate(
                      angle: tilt,
                      child: ImageView.asset(
                        AppPngs.appIconAlt,
                        // The mark is white; tint it on light cards so it
                        // stays visible.
                        color: isDark ? null : AppColors.kcPrimary,
                        width: markSize,
                        height: markSize,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(padding: padding ?? EdgeInsets.zero, child: child),
        ],
      ),
    );
  }
}
