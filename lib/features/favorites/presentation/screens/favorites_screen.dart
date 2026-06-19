import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../core/widgets/expandable_quote_card.dart';
import '../../../../core/widgets/quote_card_actions.dart';
import '../../../../core/widgets/typewriter_text.dart';
import '../../../quotes/domain/entities/quote.dart';
import '../../viewmodels/favorites_viewmodel.dart';

/// Favorites tab: a premium layered card deck swiper experience.
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  static const routeName = 'favorites';
  static const routePath = '/favorites';

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen>
    with TickerProviderStateMixin {
  late AnimationController _cardExitController;
  final GlobalKey _shareBoundaryKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _cardExitController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _cardExitController.addStatusListener(_onAnimationStatusChanged);
  }

  @override
  void dispose() {
    _cardExitController.removeStatusListener(_onAnimationStatusChanged);
    _cardExitController.dispose();
    super.dispose();
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      ref.read(favoritesViewmodelProvider.notifier).completeAnimation();
      _cardExitController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritesAsync = ref.watch(favoriteQuotesProvider);
    final state = ref.watch(favoritesViewmodelProvider);
    final viewmodel = ref.read(favoritesViewmodelProvider.notifier);

    return favoritesAsync.when(
      data: (_) {
        if (state.stack.isEmpty) {
          return const Center(
            child: Text('No favorite quotes yet. Tap heart on quotes to save.'),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Favorites',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: _LayeredCardDeck(
                    quotes: state.stack,
                    dragDx: state.dragDx,
                    cardExitAnimation: _cardExitController,
                    isAnimating: state.isAnimating,
                    onDragUpdate: (delta) => viewmodel.onDragUpdate(delta),
                    onDragEnd: () {
                      if (viewmodel.onDragEnd()) {
                        HapticFeedback.mediumImpact();
                        _cardExitController.forward();
                      }
                    },
                    shareBoundaryKey: _shareBoundaryKey,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SwipeHint(),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          viewmodel.shareTop(_shareBoundaryKey);
                        },
                        icon: const Icon(Icons.ios_share_outlined),
                        label: const Text('Share Card'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    IconButton.filledTonal(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        viewmodel.removeTop();
                      },
                      icon: const Icon(Icons.favorite),
                      color: AppColors.kcFavorite,
                      tooltip: 'Remove from favorites',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Unable to load favorites: $error')),
    );
  }
}

/// Swipe hint widget with fade transition.
class _SwipeHint extends ConsumerWidget {
  const _SwipeHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(swipeHintVisibleProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.6),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.center,
        children: [...previousChildren, ?currentChild],
      ),
      child: visible
          ? Text(
              'Swipe left or right to cycle through favorites',
              key: const ValueKey('swipe-hint'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            )
          : const SizedBox.shrink(key: ValueKey('swipe-hint-hidden')),
    );
  }
}

/// Custom layered card deck widget with premium stacking and swipe animations.
class _LayeredCardDeck extends StatelessWidget {
  const _LayeredCardDeck({
    required this.quotes,
    required this.dragDx,
    required this.cardExitAnimation,
    required this.isAnimating,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.shareBoundaryKey,
  });

  static const _stackDepth = 4;

  final List<Quote> quotes;
  final double dragDx;
  final AnimationController cardExitAnimation;
  final bool isAnimating;
  final Function(double) onDragUpdate;
  final VoidCallback onDragEnd;
  final GlobalKey shareBoundaryKey;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) => onDragUpdate(details.delta.dx),
      onHorizontalDragEnd: (_) => onDragEnd(),
      child: Stack(
        children: [
          for (int i = min(quotes.length, _stackDepth) - 1; i >= 0; i--)
            _StackedCard(
              quote: quotes[i],
              depth: i,
              totalDepth: min(quotes.length, _stackDepth),
              dragDx: i == 0 ? dragDx : 0,
              cardExitAnimation: cardExitAnimation,
              isAnimating: isAnimating && i == 0,
              shareBoundaryKey: i == 0 ? shareBoundaryKey : null,
            ),
        ],
      ),
    );
  }
}

/// An individual card within the [_LayeredCardDeck].
///
/// This widget manages its position and appearance based on its depth in the stack,
/// user drag gestures, and exit animations.
class _StackedCard extends StatefulWidget {
  const _StackedCard({
    required this.quote,
    required this.depth,
    required this.totalDepth,
    required this.dragDx,
    required this.cardExitAnimation,
    required this.isAnimating,
    this.shareBoundaryKey,
  });

  static const _cardSpacing = 12.0;
  static const _scaleDecrement = 0.045;
  static const _rightPeekOffset = 20.0;

  final Quote quote;
  final int depth;
  final int totalDepth;
  final double dragDx;
  final AnimationController cardExitAnimation;
  final bool isAnimating;
  final GlobalKey? shareBoundaryKey;

  @override
  State<_StackedCard> createState() => _StackedCardState();
}

class _StackedCardState extends State<_StackedCard> {
  @override
  void initState() {
    super.initState();
    if (widget.isAnimating) {
      widget.cardExitAnimation.addListener(_onAnimationTick);
    }
  }

  @override
  void didUpdateWidget(covariant _StackedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating && !oldWidget.isAnimating) {
      widget.cardExitAnimation.addListener(_onAnimationTick);
    } else if (!widget.isAnimating && oldWidget.isAnimating) {
      widget.cardExitAnimation.removeListener(_onAnimationTick);
    }
  }

  @override
  void dispose() {
    widget.cardExitAnimation.removeListener(_onAnimationTick);
    super.dispose();
  }

  void _onAnimationTick() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isTopCard = widget.depth == 0;
    final peekOffset = _StackedCard._cardSpacing + (widget.depth * 4.0);
    final scale = max(
      0.85,
      1.0 - (widget.depth * _StackedCard._scaleDecrement),
    );

    Widget card = _CardBody(
      quote: widget.quote,
      shareBoundaryKey: widget.shareBoundaryKey,
    );

    if (isTopCard && widget.isAnimating) {
      final progress = widget.cardExitAnimation.value;
      final exitDx = widget.dragDx > 0
          ? widget.dragDx + (progress * 400)
          : widget.dragDx - (progress * 400);
      final opacity = 1.0 - (progress * 0.3);
      final rotation = (widget.dragDx.sign * progress * 0.2);

      return Positioned(
        left: exitDx,
        right: -exitDx,
        top: 0,
        bottom: 0,
        child: Opacity(
          opacity: opacity,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateZ(rotation),
            child: card,
          ),
        ),
      );
    }

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      left: isTopCard ? widget.dragDx : -peekOffset,
      right: isTopCard ? -widget.dragDx : _StackedCard._rightPeekOffset,
      top: peekOffset,
      bottom: 0,
      child: AnimatedOpacity(
        opacity: isTopCard ? 1.0 : 0.9,
        duration: const Duration(milliseconds: 300),
        child: Transform.scale(scale: scale, child: card),
      ),
    );
  }
}

/// The main body of a favorite card.
///
/// It wraps the content in an [ExpandableCard] and a [RepaintBoundary] if it's the top card, to enable sharing.
class _CardBody extends StatelessWidget {
  const _CardBody({required this.quote, this.shareBoundaryKey});

  final Quote quote;
  final GlobalKey? shareBoundaryKey;

  @override
  Widget build(BuildContext context) {
    Widget card = ExpandableCard(
      heroTag: 'favorite-quote-${quote.id}',
      card: _FavoriteCardContent(quote: quote),
      expandedCard: _FavoriteCardContent(quote: quote, expanded: true),
      expandedFooterBuilder: (expandedBoundaryKey) =>
          QuoteCardActions(quote: quote, boundaryKey: expandedBoundaryKey),
    );

    if (shareBoundaryKey != null) {
      card = RepaintBoundary(key: shareBoundaryKey, child: card);
    }

    return card;
  }
}

/// The visual content of a favorite card, displayed in both compact and expanded states.
///
/// Features a gradient background and styles for the quote, author, and category.
class _FavoriteCardContent extends StatelessWidget {
  const _FavoriteCardContent({required this.quote, this.expanded = false});

  final Quote quote;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.kcSecondary : AppColors.kcPrimary;
    final baseColors = isDark
        ? const [Color(0xFF1E293B), Color(0xFF2D2A55)]
        : const [Color(0xFFF7F2FF), Color(0xFFEFE7FF)];
    final quoteStyle = Theme.of(
      context,
    ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700);
    final authorText = Text(
      quote.author,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: isDark
            ? AppColors.kcTextSecondaryDark
            : AppColors.kcTextSecondaryLight,
      ),
    );
    final categoryChip = Chip(label: Text(quote.category));

    return Container(
      width: expanded ? double.infinity : null,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            Color.alphaBlend(
              accent.withValues(alpha: isDark ? 0.24 : 0.14),
              baseColors[0],
            ),
            baseColors[1],
          ],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        border: isDark ? Border.all(color: AppColors.kcBorderDark) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 20,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: expanded ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (expanded) EaseIn(child: categoryChip) else categoryChip,
          if (expanded)
            const SizedBox(height: AppSpacing.xl)
          else
            const Spacer(),
          if (expanded)
            TypewriterText(quote.text, style: quoteStyle)
          else
            Text(
              quote.text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: quoteStyle,
            ),
          const SizedBox(height: AppSpacing.lg),
          if (expanded) EaseIn(child: authorText) else authorText,
        ],
      ),
    );
  }
}
