import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/utils/extensions.dart';
import 'package:wisperia/core/widgets/wisperia_loading_indicator.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_radius.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/widgets/corner_mark_card.dart';
import '../../../../core/widgets/expandable_quote_card.dart';
import '../../../../core/widgets/platform/platform_button.dart';
import '../../../../core/widgets/platform/platform_chip.dart';
import '../../../../core/widgets/platform/platform_modal_sheet.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../../core/widgets/quote_card_actions.dart';
import '../../../../core/widgets/typewriter_text.dart';
import '../../../../features/quotes/domain/entities/quote.dart';
import '../../../../features/quotes/providers/quote_ui_providers.dart';
import '../../viewmodels/daily_quote_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';

/// Daily quote home tab. Quote loading, greeting timing, and share
/// orchestration live in viewmodels; this widget is purely declarative.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const routeName = 'home';
  static const routePath = '/home';

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Identifies the share card render boundary; must survive rebuilds, which
  // is why the screen stays stateful.
  final GlobalKey _shareBoundaryKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quoteState = ref.watch(dailyQuoteViewmodelProvider);
    final streakStats = ref.watch(streakStatsProvider);
    final calendarQuote = ref.watch(calendarQuoteProvider);
    final selectedDate = ref.watch(selectedCalendarDateProvider);

    return PlatformScaffold(
      appBarTitle: 'Wisperia',
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: quoteState.when(
          data: (quote) => _QuoteContent(
            quote: quote,
            selectedDate: selectedDate,
            streakStats: streakStats,
            calendarQuote: calendarQuote,
            shareBoundaryKey: _shareBoundaryKey,
            scrollController: _scrollController,
          ),
          loading: () => const Center(child: WisperiaLoadingIndicator()),
          error: (error, stackTrace) {
            return Center(
              child: Text(
                'Unable to load today\'s quote.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QuoteContent extends ConsumerWidget {
  const _QuoteContent({
    required this.quote,
    required this.selectedDate,
    required this.streakStats,
    required this.calendarQuote,
    required this.shareBoundaryKey,
    required this.scrollController,
  });

  final Quote quote;
  final DateTime selectedDate;
  final StreakStats streakStats;
  final AsyncValue<Quote> calendarQuote;
  final GlobalKey shareBoundaryKey;
  final ScrollController scrollController;

  static const _scrollDuration = Duration(milliseconds: 600);

  /// Brings [_TodayQuoteCard] into view; [shareBoundaryKey] already marks it.
  /// Runs after the frame so the hidden calendar card has left the layout.
  void _scrollToTodayCard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cardContext = shareBoundaryKey.currentContext;
      if (cardContext == null) return;
      Scrollable.ensureVisible(
        cardContext,
        // Centered so the card stays clear of the iOS glass app bar.
        alignment: 0.5,
        duration: _scrollDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  /// Scrolls to the end so the selected day's card sits fully in view
  /// (the bottom padding already clears the tab bar and banner). Runs after
  /// the frame so the freshly loaded card is part of the scroll extent.
  void _scrollToCalendarCard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      final position = scrollController.position;
      position.animateTo(
        position.maxScrollExtent,
        duration: _scrollDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDarkMode
        ? AppColors.kcBorderDark
        : AppColors.kcBorderLight;

    // Bar insets clear the floating glass bars on iOS; zero on Android.
    final barInsets = context.barInsets;

    // A past day's quote finished loading after a chip tap: bring it in view.
    ref.listen(calendarQuoteProvider, (previous, next) {
      final finishedLoading =
          previous?.isLoading == true && !next.isLoading && next.hasValue;
      final isPastDay = !isSameDay(
        ref.read(selectedCalendarDateProvider),
        DateTime.now(),
      );
      if (finishedLoading && isPastDay) _scrollToCalendarCard();
    });

    return CustomScrollView(
      controller: scrollController,
      slivers: [
        // Today: greeting, streaks, and the shareable daily quote card.
        SliverPadding(
          padding: EdgeInsets.only(top: barInsets.top),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  const Expanded(child: _GreetingTitle()),
                  PlatformTextButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      showPlatformModalSheet(
                        context: context,
                        builder: (context) => const _YesterdayQuoteSheet(),
                      );
                    },
                    icon: const Icon(Icons.history_edu_rounded),
                    label: const Text('Yesterday'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _StreakCards(streakStats: streakStats),
              const SizedBox(height: AppSpacing.lg),
              RepaintBoundary(
                key: shareBoundaryKey,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.92, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(scale: value, child: child);
                  },
                  child: _TodayQuoteCard(quote: quote),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              QuoteCardActions(quote: quote, boundaryKey: shareBoundaryKey),
            ],
          ),
        ),
        // Calendar: title, day picker strip, and the selected day's quote.
        SliverPadding(
          padding: EdgeInsets.only(
            top: AppSpacing.xl,
            bottom: AppSpacing.xxl + barInsets.bottom,
          ),
          sliver: SliverList.list(
            children: [
              Text(
                'Daily Quote Calendar',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: daysInMonth(now),
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final day = index + 1;
                    final date = DateTime(now.year, now.month, day);
                    final isFutureDay = day > now.day;

                    return PlatformChip(
                      selected: isSameDay(selectedDate, date),
                      label: '${monthAbbreviation(date.month)} $day',
                      onSelected: isFutureDay
                          ? null
                          : (_) {
                              HapticFeedback.selectionClick();
                              final isReselect = isSameDay(date, selectedDate);
                              ref
                                  .read(selectedCalendarDateProvider.notifier)
                                  .setDate(date);
                              if (isSameDay(date, now)) {
                                _scrollToTodayCard();
                              } else if (isReselect && calendarQuote.hasValue) {
                                // Same day again: no reload fires, so scroll
                                // to the already loaded card directly.
                                _scrollToCalendarCard();
                              }
                            },
                    );
                  },
                ),
              ),
              // Today's quote is already shown above, so the calendar card
              // only appears for past days.
              if (!isSameDay(selectedDate, now)) ...[
                const SizedBox(height: AppSpacing.md),
                calendarQuote.when(
                  data: (item) => QuoteCardWithActions(
                    quote: item,
                    compact: true,
                    card: ExpandableCard(
                      heroTag: 'calendar-quote-${item.id}-${selectedDate.day}',
                      card: _CalendarQuoteCard(
                        quote: item,
                        selectedDate: selectedDate,
                        borderColor: borderColor,
                      ),
                      expandedCard: _CalendarQuoteCard(
                        quote: item,
                        selectedDate: selectedDate,
                        borderColor: borderColor,
                        expanded: true,
                      ),
                      expandedFooterBuilder: (boundaryKey) => QuoteCardActions(
                        quote: item,
                        boundaryKey: boundaryKey,
                      ),
                    ),
                  ),
                  loading: () =>
                      const Center(child: WisperiaLoadingIndicator()),
                  error: (error, stack) => Text('Unable to load quote: $error'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GreetingTitle extends ConsumerWidget {
  const _GreetingTitle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(greetingTitleProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      // Incoming child fades in sliding down; outgoing child plays the same
      // animation in reverse, fading out while sliding up.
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
        alignment: Alignment.centerLeft,
        children: [...previousChildren, ?currentChild],
      ),
      child: Text(
        title,
        key: ValueKey(title),
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}

class _TodayQuoteCard extends StatelessWidget {
  const _TodayQuoteCard({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final quoteStyle = Theme.of(context).textTheme.headlineSmall;

    return CornerMarkCard(
      seed: quote.id,
      markSize: 128,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppColors.cardAccentGradient(
          isDarkMode: isDarkMode,
          base: isDarkMode ? AppColors.kcSurfaceDark : AppColors.kcQuoteCard,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: isDarkMode ? Border.all(color: AppColors.kcBorderDark) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('"${quote.text}"', style: quoteStyle),
          const SizedBox(height: AppSpacing.xl),
          Text(
            '- ${quote.author}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            quote.category,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDarkMode
                  ? AppColors.kcTextSecondaryDark
                  : AppColors.kcTextSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

/// Eases [child] in when [enabled]; renders it directly otherwise.
class _MaybeEaseIn extends StatelessWidget {
  const _MaybeEaseIn({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return enabled ? EaseIn(child: child) : child;
  }
}

class _CalendarQuoteCard extends StatelessWidget {
  const _CalendarQuoteCard({
    required this.quote,
    required this.selectedDate,
    required this.borderColor,
    this.expanded = false,
  });

  final Quote quote;
  final DateTime selectedDate;
  final Color borderColor;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final quoteStyle = Theme.of(context).textTheme.bodyLarge;

    return CornerMarkCard(
      // Day mixed in so revisiting a repeated quote on another day varies.
      seed: quote.id * 31 + selectedDate.day,
      width: expanded ? double.infinity : null,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
        gradient: AppColors.cardAccentGradient(
          isDarkMode: isDarkMode,
          base: Theme.of(context).colorScheme.surface,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MaybeEaseIn(
            enabled: expanded,
            child: Text(
              '${monthAbbreviation(selectedDate.month)} ${selectedDate.day} Quote',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (expanded)
            TypewriterText(quote.text, style: quoteStyle)
          else
            Text(quote.text, style: quoteStyle),
          const SizedBox(height: AppSpacing.sm),
          _MaybeEaseIn(
            enabled: expanded,
            child: Text(
              '- ${quote.author}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCards extends StatelessWidget {
  const _StreakCards({required this.streakStats});

  final StreakStats streakStats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StreakTile(
            label: 'Current Streak',
            value: '${streakStats.current} Days',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StreakTile(
            label: 'Best Streak',
            value: '${streakStats.best} Days',
          ),
        ),
      ],
    );
  }
}

class _StreakTile extends StatelessWidget {
  const _StreakTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDarkMode ? AppColors.kcBorderDark : AppColors.kcBorderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _YesterdayQuoteSheet extends ConsumerWidget {
  const _YesterdayQuoteSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteAsync = ref.watch(yesterdayQuoteProvider);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Horizontal sheet padding comes from showPlatformModalSheet.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: quoteAsync.when(
        data: (quote) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Yesterday', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            QuoteCardWithActions(
              quote: quote,
              card: CornerMarkCard(
                seed: quote.id,
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: AppColors.cardAccentGradient(
                    isDarkMode: isDarkMode,
                    base: isDarkMode
                        ? AppColors.kcSurfaceDark
                        : AppColors.kcQuoteCard,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: isDarkMode
                      ? Border.all(color: AppColors.kcBorderDark)
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quote.text,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('- ${quote.author}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: WisperiaLoadingIndicator()),
        ),
        error: (error, stack) => Text('Unable to load yesterday quote: $error'),
      ),
    );
  }
}
