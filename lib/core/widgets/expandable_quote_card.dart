import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/constants/app_spacing.dart';

/// Wraps a card so tapping it expands a hero preview overlay.
/// Tapping outside the expanded card returns it to its original position.
class ExpandableCard extends StatelessWidget {
  const ExpandableCard({
    super.key,
    required this.heroTag,
    required this.card,
    this.expandedCard,
  });

  final Object heroTag;
  final Widget card;
  final Widget? expandedCard;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context, rootNavigator: true).push(
          _CardPreviewRoute(heroTag: heroTag, child: expandedCard ?? card),
        );
      },
      child: Hero(
        tag: heroTag,
        child: Material(type: MaterialType.transparency, child: card),
      ),
    );
  }
}

class _CardPreviewRoute extends PageRouteBuilder<void> {
  _CardPreviewRoute({required Object heroTag, required Widget child})
    : super(
        opaque: false,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) =>
            _CardPreviewPage(heroTag: heroTag, child: child),
      );
}

class _CardPreviewPage extends StatelessWidget {
  const _CardPreviewPage({required this.heroTag, required this.child});

  final Object heroTag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: GestureDetector(
              // Absorb taps on the card itself so they don't dismiss.
              onTap: () {},
              child: Hero(
                tag: heroTag,
                child: Material(
                  type: MaterialType.transparency,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 480,
                      maxHeight: size.height * 0.72,
                    ),
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
