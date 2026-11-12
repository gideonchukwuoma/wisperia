import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/utils/extensions.dart';
import 'package:wisperia/core/utils/utils.dart';
import 'package:wisperia/core/widgets/wisperia_loading_indicator.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../core/widgets/corner_mark_card.dart';
import '../../../../core/widgets/platform/platform_button.dart';
import '../../../../core/widgets/platform/platform_icon_button.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../quotes/domain/entities/quote.dart';
import '../../viewmodels/favorites_viewmodel.dart';

/// Favorites tab: a swipeable card stack over share/remove actions. Stack
/// ordering and actions live in [FavoritesViewmodel].
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  static const routeName = 'favorites';
  static const routePath = '/favorites';

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  // Identifies the share card render boundary; must survive rebuilds, which
  // is why the screen stays stateful.
  final GlobalKey _shareBoundaryKey = GlobalKey();

  void _copyQuote(BuildContext context, {required Quote quote}) {
    HapticFeedback.lightImpact();
    copyValue(
      context,
      message: 'This quote has been copied to your clipboard',
      value: quote.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritesAsync = ref.watch(favoriteQuotesProvider);
    final state = ref.watch(favoritesViewmodelProvider);
    final viewmodel = ref.read(favoritesViewmodelProvider.notifier);

    return PlatformScaffold(
      appBarTitle: 'Favorites',
      trailing: state.stack.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _CardCounter(
                currentIndex: state.currentIndex,
                totalCards: state.stack.length,
              ),
            ),
      body: favoritesAsync.when(
        data: (_) {
          if (state.stack.isEmpty) {
            return const Center(
              child: Text(
                'No favorite quotes yet. Tap heart on quotes to save.',
              ),
            );
          }

          // Builder so bar insets resolve inside the scaffold body.
          return Builder(
            builder: (context) => Padding(
              padding:
                  const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.lg,
                  ) +
                  context.barInsets,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        height: constraints.maxHeight * 0.7,
                        child: GestureDetector(
                          onPanUpdate: (details) =>
                              viewmodel.onDragUpdate(details.delta.dx),
                          onPanEnd: (_) {
                            if (viewmodel.onDragEnd()) {
                              HapticFeedback.mediumImpact();
                            }
                          },
                          child: Stack(
                            children: [
                              for (
                                int i = min(state.stack.length, 5) - 1;
                                i >= 0;
                                i--
                              )
                                _FavoriteCard(
                                  quote: state.stack[i],
                                  depth: i,
                                  dragDx: i == 0 ? state.dragDx : 0,
                                  boundaryKey: i == 0
                                      ? _shareBoundaryKey
                                      : null,
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxl),
                      Row(
                        children: [
                          PlatformIconButton(
                            onPressed: () =>
                                _copyQuote(context, quote: state.stack.first),
                            icon: const Icon(Icons.copy_all_rounded),
                            tooltip: 'Copy quote',
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: PlatformButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                viewmodel.shareTop(_shareBoundaryKey);
                              },
                              tonal: true,
                              icon: const Icon(Icons.ios_share_outlined),
                              child: const Text('Share Card'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          PlatformIconButton(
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
                      const Spacer(),

                      const _SwipeHint(),
                    ],
                  );
                },
              ),
            ),
          );
        },
        loading: () => const Center(child: WisperiaLoadingIndicator()),
        error: (error, stack) =>
            Center(child: Text('Unable to load favorites: $error')),
      ),
    );
  }
}

/// Fades the swipe hint in/out with the same transition as the home
/// greeting title; hides after 3 seconds via [SwipeHintVisible].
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
              'Swipe left or right to rotate the stack',
              key: const ValueKey('swipe-hint'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            )
          : const SizedBox.shrink(key: ValueKey('swipe-hint-hidden')),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.quote,
    required this.depth,
    required this.dragDx,
    this.boundaryKey,
  });

  final Quote quote;
  final int depth;
  final double dragDx;

  /// Set on the top card only, so sharing captures the visible quote.
  final GlobalKey? boundaryKey;

  @override
  Widget build(BuildContext context) {
    final offsetY = depth * 14.0;
    final scale = 1 - (depth * 0.04);
    final rotation = (dragDx.abs() / 500).clamp(0.0, 0.3);
    final rotationSign = dragDx > 0 ? 1.0 : -1.0;

    Widget card = _FavoriteCardBody(quote: quote);
    if (boundaryKey != null) {
      card = RepaintBoundary(key: boundaryKey, child: card);
    }

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      left: 0 + (depth == 0 ? dragDx : 0),
      right: 0 - (depth == 0 ? dragDx : 0),
      top: offsetY,
      bottom: 0,
      child: Transform.scale(
        scale: scale,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateZ(rotation * rotationSign),
          child: card,
        ),
      ),
    );
  }
}

class _FavoriteCardBody extends StatelessWidget {
  const _FavoriteCardBody({required this.quote});

  final Quote quote;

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

    return CornerMarkCard(
      seed: quote.id,
      markSize: 140,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        // Accent-blended first stop gives the bottom-left a premium tinted
        // glow consistent with the other quote cards.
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
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          categoryChip,
          const Spacer(),
          Text(
            quote.text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: quoteStyle,
          ),
          const SizedBox(height: AppSpacing.lg),
          authorText,
        ],
      ),
    );
  }
}

/// Animated card counter widget displaying current position and total.
class _CardCounter extends StatelessWidget {
  const _CardCounter({required this.currentIndex, required this.totalCards});

  final int currentIndex;
  final int totalCards;

  String get _counterText {
    if (totalCards == 0) return '';
    // Handle negative indices and wrapping: converts any integer to 1-based position
    final displayIndex =
        ((currentIndex % totalCards) + totalCards) % totalCards + 1;
    final cardLabel = totalCards == 1 ? 'Card' : 'Cards';
    return '$displayIndex/$totalCards $cardLabel';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Text(
        _counterText,
        key: ValueKey<int>(currentIndex),
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
