import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/widgets/wisperia_loading_indicator.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../core/widgets/expandable_quote_card.dart';
import '../../../../core/widgets/quote_card_actions.dart';
import '../../../../core/widgets/typewriter_text.dart';
import '../../../quotes/domain/entities/quote.dart';
import '../../../quotes/providers/quote_ui_providers.dart';

/// Browse/search tab. All filtering and shuffling logic lives in
/// quote_ui_providers; the screen only renders provider state.
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  static const routeName = 'discover';
  static const routePath = '/discover';

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen>
    with TickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _fabAnimationController;
  bool _showFab = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow = _scrollController.offset > 100;
    if (shouldShow != _showFab) {
      setState(() {
        _showFab = shouldShow;
      });
    }
  }

  void _scrollToTop() {
    HapticFeedback.lightImpact();
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(quoteCategoriesProvider);
    final selectedCategories = ref.watch(selectedCategoryFiltersProvider);
    final quotesAsync = ref.watch(shuffledDiscoverQuotesProvider);

    return Stack(
      children: [
        GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scrollbar(
            controller: _scrollController,
            interactive: true,
            thumbVisibility: true,
            trackVisibility: true,
            thickness: 10,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverAppBar(
                  pinned: true,
                  title: const Text('Discover'),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(72),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: TextField(
                        onChanged: (value) => ref
                            .read(discoverSearchQueryProvider.notifier)
                            .setQuery(value),
                        decoration: InputDecoration(
                          hintText: 'Search quotes, authors, categories',
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                          prefixIcon: const Icon(Icons.search),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _CategoryChipsHeaderDelegate(
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    child: SizedBox(
                      height: _CategoryChipsHeaderDelegate.chipRowHeight,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final selected = selectedCategories.contains(
                            category,
                          );

                          return FilterChip(
                            selected: selected,
                            label: Text(category),
                            onSelected: (enabled) {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(
                                    selectedCategoryFiltersProvider.notifier,
                                  )
                                  .toggle(category, enabled);
                            },
                          );
                        },
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemCount: categories.length,
                      ),
                    ),
                  ),
                ),
                quotesAsync.when(
                  data: (quotes) {
                    if (quotes.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text('No quotes match your filters.'),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _ScatterQuoteCard(
                            quote: quotes[index],
                            seed: index,
                          ),
                          childCount: quotes.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: AppSpacing.lg,
                              crossAxisSpacing: AppSpacing.lg,
                              childAspectRatio: 0.72,
                            ),
                      ),
                    );
                  },
                  loading: () => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: WisperiaLoadingIndicator()),
                  ),
                  error: (error, stack) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('Unable to load quotes: $error')),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: AppSpacing.xl,
          left: 0,
          right: 0,
          child: AnimatedOpacity(
            opacity: _showFab ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: !_showFab,
              child: Center(
                child: AnimatedBuilder(
                  animation: _fabAnimationController,
                  builder: (context, child) {
                    final breathValue = _fabAnimationController.value;
                    final scaledBreath = (sin(breathValue * pi * 2) + 1) / 2;
                    final scale = 0.95 + (scaledBreath * 0.08);
                    final slideY = sin(breathValue * pi * 2) * -0.15;

                    return Transform.translate(
                      offset: Offset(0, slideY),
                      child: Transform.scale(scale: scale, child: child),
                    );
                  },
                  child: FloatingActionButton(
                    onPressed: _scrollToTop,
                    child: const Icon(
                      Icons.arrow_upward,
                      color: AppColors.kcSurfaceLight,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Grid tile with a deterministic, per-index scatter (slight rotation and
/// vertical offset) for a hand-placed look.
class _ScatterQuoteCard extends StatelessWidget {
  const _ScatterQuoteCard({required this.quote, required this.seed});

  final Quote quote;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final random = Random(seed * 37 + 11);
    final rotate = (random.nextDouble() - 0.5) * 0.06;
    final dy = (random.nextDouble() - 0.5) * 14;

    return Transform.translate(
      offset: Offset(0, dy),
      child: Transform.rotate(
        angle: rotate,
        child: QuoteCardWithActions(
          quote: quote,
          compact: true,
          fillCard: true,
          card: ExpandableCard(
            heroTag: 'discover-quote-${quote.id}',
            card: _DiscoverCardBody(quote: quote),
            expandedCard: _DiscoverCardBody(quote: quote, expanded: true),
            expandedFooterBuilder: (boundaryKey) =>
                QuoteCardActions(quote: quote, boundaryKey: boundaryKey),
          ),
        ),
      ),
    );
  }
}

/// Pins the category chips row below the app bar so it stays visible while
/// the quote grid scrolls.
class _CategoryChipsHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _CategoryChipsHeaderDelegate({
    required this.backgroundColor,
    required this.child,
  });

  static const double chipRowHeight = 56;
  static const double _extent = chipRowHeight + AppSpacing.sm;

  final Color backgroundColor;
  final Widget child;

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: backgroundColor,
      child: Align(alignment: Alignment.topCenter, child: child),
    );
  }

  @override
  bool shouldRebuild(_CategoryChipsHeaderDelegate oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.child != child;
  }
}

class _DiscoverCardBody extends StatelessWidget {
  const _DiscoverCardBody({required this.quote, this.expanded = false});

  final Quote quote;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final categoryText = Text(
      quote.category,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: isDark ? AppColors.kcSecondary : AppColors.kcPrimary,
        fontWeight: FontWeight.w700,
      ),
    );
    final authorText = Text(
      quote.author,
      maxLines: expanded ? null : 1,
      overflow: expanded ? null : TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: isDark
            ? AppColors.kcTextSecondaryDark
            : AppColors.kcTextSecondaryLight,
      ),
    );

    return Container(
      width: expanded ? double.infinity : null,
      padding: EdgeInsets.all(expanded ? AppSpacing.xl : AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.cardAccentGradient(
          isDarkMode: isDark,
          base: isDark ? AppColors.kcSurfaceDark : AppColors.kcQuoteCard,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.kcBorderDark : AppColors.kcBorderLight,
        ),
      ),
      child: Column(
        mainAxisSize: expanded ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (expanded) EaseIn(child: categoryText) else categoryText,
          const SizedBox(height: AppSpacing.sm),
          if (expanded)
            TypewriterText(
              quote.text,
              style: Theme.of(context).textTheme.bodyLarge,
            )
          else
            Expanded(
              child: Text(
                quote.text,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          if (expanded) EaseIn(child: authorText) else authorText,
        ],
      ),
    );
  }
}
