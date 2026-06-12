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
    this.expandedFooterBuilder,
  });

  final Object heroTag;
  final Widget card;
  final Widget? expandedCard;

  /// Builds actions shown under the expanded card. Receives the key of the
  /// [RepaintBoundary] wrapping the expanded card so it can be shared.
  final Widget Function(GlobalKey boundaryKey)? expandedFooterBuilder;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context, rootNavigator: true).push(
          _CardPreviewRoute(
            heroTag: heroTag,
            footerBuilder: expandedFooterBuilder,
            child: expandedCard ?? card,
          ),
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
  _CardPreviewRoute({
    required Object heroTag,
    required Widget child,
    Widget Function(GlobalKey boundaryKey)? footerBuilder,
  }) : super(
         opaque: false,
         barrierColor: Colors.black54,
         transitionDuration: const Duration(milliseconds: 320),
         reverseTransitionDuration: const Duration(milliseconds: 260),
         pageBuilder: (context, animation, secondaryAnimation) =>
             _CardPreviewPage(
               heroTag: heroTag,
               footerBuilder: footerBuilder,
               child: child,
             ),
       );
}

class _CardPreviewPage extends StatefulWidget {
  const _CardPreviewPage({
    required this.heroTag,
    required this.child,
    this.footerBuilder,
  });

  final Object heroTag;
  final Widget child;
  final Widget Function(GlobalKey boundaryKey)? footerBuilder;

  @override
  State<_CardPreviewPage> createState() => _CardPreviewPageState();
}

class _CardPreviewPageState extends State<_CardPreviewPage> {
  // Identifies the expanded card for share captures; must survive rebuilds.
  final GlobalKey _boundaryKey = GlobalKey();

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
              // Absorb taps on the card/actions so they don't dismiss.
              onTap: () {},
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 480,
                  maxHeight: size.height * 0.72,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                      child: Hero(
                        tag: widget.heroTag,
                        child: Material(
                          type: MaterialType.transparency,
                          child: RepaintBoundary(
                            key: _boundaryKey,
                            child: SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              child: widget.child,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.footerBuilder != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      widget.footerBuilder!(_boundaryKey),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
