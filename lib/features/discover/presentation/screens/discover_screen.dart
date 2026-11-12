import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/utils/extensions.dart';
import 'package:wisperia/core/widgets/wisperia_loading_indicator.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../core/widgets/corner_mark_card.dart';
import '../../../../core/widgets/expandable_quote_card.dart';
import '../../../../core/widgets/native_ad_card.dart';
import '../../../../core/widgets/platform/platform_button.dart';
import '../../../../core/widgets/platform/platform_icon_button.dart';
import '../../../../core/widgets/platform/platform_list_section.dart';
import '../../../../core/widgets/platform/platform_modal_sheet.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../../core/widgets/platform/platform_search_field.dart';
import '../../../../core/widgets/quote_card_actions.dart';
import '../../../../core/widgets/typewriter_text.dart';
import '../../../quotes/domain/entities/quote.dart';
import '../../../quotes/providers/quote_ui_providers.dart';

/// Browse/search tab. All filtering and sorting logic lives in
/// quote_ui_providers; the screen only renders provider state through
/// platform widgets (liquid glass on iOS). Sort and category filters live in
/// a platform bottom sheet opened from the button beside the search bar.
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  static const routeName = 'discover';
  static const routePath = '/discover';

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen>
    with TickerProviderStateMixin {
  /// A full-width native ad follows every [_quotesPerAd] quotes, capped at
  /// [_maxNativeAds] so a long scroll isn't saturated with ads.
  static const _quotesPerAd = 12;
  static const _maxNativeAds = 4;

  static const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: AppSpacing.lg,
    crossAxisSpacing: AppSpacing.lg,
    childAspectRatio: 0.72,
  );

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

  /// Splits the grid into chunks of [_quotesPerAd] with a native ad between
  /// them; quotes after the last ad stay in one lazily built grid.
  List<Widget> _quoteGridWithAds(List<Quote> quotes) {
    Widget grid(int start, int end) => SliverGrid(
      delegate: SliverChildBuilderDelegate(
        (context, index) => _ScatterQuoteCard(
          quote: quotes[start + index],
          seed: start + index,
        ),
        childCount: end - start,
      ),
      gridDelegate: _gridDelegate,
    );

    final slivers = <Widget>[];
    var start = 0;
    for (var ad = 0; ad < _maxNativeAds; ad++) {
      final end = start + _quotesPerAd;
      if (end >= quotes.length) break;
      slivers
        ..add(grid(start, end))
        ..add(SliverToBoxAdapter(child: NativeAdCard(key: ValueKey(ad))));
      start = end;
    }
    return slivers..add(grid(start, quotes.length));
  }

  void _openFilterSheet() {
    HapticFeedback.lightImpact();
    FocusScope.of(context).unfocus();
    showPlatformModalSheet(
      context: context,
      builder: (context) => const _DiscoverFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quotesAsync = ref.watch(sortedDiscoverQuotesProvider);
    final activeFilterCount = ref.watch(activeDiscoverFilterCountProvider);

    // New sort/filter results start from the top rather than mid-scroll.
    void jumpToTop(Object? previous, Object? next) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    }

    ref.listen(discoverSortOrderProvider, jumpToTop);
    ref.listen(selectedCategoryFiltersProvider, jumpToTop);

    return PlatformScaffold(
      appBarTitle: 'Discover',
      // Builder so bar insets resolve inside the scaffold body.
      body: Builder(
        builder: (context) {
          final barInsets = context.barInsets;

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
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SearchFiltersHeaderDelegate(
                          topInset: barInsets.top,
                          backgroundColor: Theme.of(
                            context,
                          ).scaffoldBackgroundColor,
                          searchRow: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.lg,
                              AppSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: PlatformSearchField(
                                    placeholder:
                                        'Search quotes, authors, categories',
                                    onChanged: (value) => ref
                                        .read(
                                          discoverSearchQueryProvider.notifier,
                                        )
                                        .setQuery(value),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                // Badge counts choices that differ from the
                                // defaults so active filters stay visible.
                                Badge(
                                  isLabelVisible: activeFilterCount > 0,
                                  label: Text('$activeFilterCount'),
                                  backgroundColor: AppColors.kcPrimary,
                                  child: PlatformIconButton(
                                    onPressed: _openFilterSheet,
                                    tooltip: 'Sort & filter',
                                    icon: Icon(
                                      context.isIOS
                                          ? CupertinoIcons.slider_horizontal_3
                                          : Icons.tune,
                                    ),
                                  ),
                                ),
                              ],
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
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.lg + barInsets.bottom,
                            ),
                            sliver: SliverMainAxisGroup(
                              slivers: _quoteGridWithAds(quotes),
                            ),
                          );
                        },
                        loading: () => const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: WisperiaLoadingIndicator()),
                        ),
                        error: (error, stack) => SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text('Unable to load quotes: $error'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: AppSpacing.xl + barInsets.bottom,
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
                          final scaledBreath =
                              (sin(breathValue * pi * 2) + 1) / 2;
                          final scale = 0.95 + (scaledBreath * 0.08);
                          final slideY = sin(breathValue * pi * 2) * -0.15;

                          return Transform.translate(
                            offset: Offset(0, slideY),
                            child: Transform.scale(scale: scale, child: child),
                          );
                        },
                        child: PlatformFloatingButton(
                          onPressed: _scrollToTop,
                          tooltip: 'Scroll to top',
                          icon: const Icon(Icons.arrow_upward),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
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

/// Pins the search row (search field + filter button) below the app bar so
/// it stays visible while the quote grid scrolls. [topInset] reserves the area
/// under the floating iOS glass app bar (zero on Android).
class _SearchFiltersHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _SearchFiltersHeaderDelegate({
    required this.topInset,
    required this.backgroundColor,
    required this.searchRow,
  });

  static const double searchRowHeight = 64;

  final double topInset;
  final Color backgroundColor;
  final Widget searchRow;

  double get _extent => topInset + searchRowHeight;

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
      child: Column(
        children: [
          SizedBox(height: topInset),
          SizedBox(
            height: searchRowHeight,
            child: Center(child: searchRow),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_SearchFiltersHeaderDelegate oldDelegate) {
    return oldDelegate.topInset != topInset ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.searchRow != searchRow;
  }
}

/// Sort order (single choice) and category filters (multi-select) for the
/// Discover grid. Changes apply live; Reset restores the defaults.
class _DiscoverFilterSheet extends ConsumerWidget {
  const _DiscoverFilterSheet();

  static const _sortLabels = <DiscoverSortOrder, String>{
    DiscoverSortOrder.dailyMix: 'Daily mix',
    DiscoverSortOrder.authorAscending: 'Author (A–Z)',
    DiscoverSortOrder.authorDescending: 'Author (Z–A)',
    DiscoverSortOrder.shortestFirst: 'Shortest first',
    DiscoverSortOrder.longestFirst: 'Longest first',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(quoteCategoriesProvider);
    final selectedCategories = ref.watch(selectedCategoryFiltersProvider);
    final sortOrder = ref.watch(discoverSortOrderProvider);
    final activeFilterCount = ref.watch(activeDiscoverFilterCountProvider);

    // Horizontal sheet padding comes from showPlatformModalSheet.
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sort & Filter',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              PlatformTextButton(
                onPressed: activeFilterCount == 0
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(discoverSortOrderProvider.notifier)
                            .setOrder(DiscoverSortOrder.dailyMix);
                        ref
                            .read(selectedCategoryFiltersProvider.notifier)
                            .clear();
                      },
                label: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PlatformListSection(
            title: 'Sort by',
            children: [
              for (final entry in _sortLabels.entries)
                PlatformCheckTile(
                  title: entry.value,
                  checked: sortOrder == entry.key,
                  onChanged: (_) {
                    HapticFeedback.selectionClick();
                    ref
                        .read(discoverSortOrderProvider.notifier)
                        .setOrder(entry.key);
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          PlatformListSection(
            title: 'Categories',
            children: [
              for (final category in categories)
                PlatformCheckTile(
                  title: category,
                  multiSelect: true,
                  checked: selectedCategories.contains(category),
                  onChanged: (enabled) {
                    HapticFeedback.selectionClick();
                    ref
                        .read(selectedCategoryFiltersProvider.notifier)
                        .toggle(category, enabled);
                  },
                ),
            ],
          ),
        ],
      ),
    );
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

    return CornerMarkCard(
      seed: quote.id,
      markSize: expanded ? 120 : 72,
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
