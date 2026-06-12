import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/widgets/wisperia_loading_indicator.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_radius.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/widgets/expandable_quote_card.dart';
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

  @override
  Widget build(BuildContext context) {
    final quoteState = ref.watch(dailyQuoteViewmodelProvider);
    final streakStats = ref.watch(streakStatsProvider);
    final calendarQuote = ref.watch(calendarQuoteProvider);
    final selectedDate = ref.watch(selectedCalendarDateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wisperia')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: quoteState.when(
          data: (quote) => _QuoteContent(
            quote: quote,
            selectedDate: selectedDate,
            streakStats: streakStats,
            calendarQuote: calendarQuote,
            shareBoundaryKey: _shareBoundaryKey,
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
  });

  final Quote quote;
  final DateTime selectedDate;
  final StreakStats streakStats;
  final AsyncValue<Quote> calendarQuote;
  final GlobalKey shareBoundaryKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? AppColors.kcBorderDark
        : AppColors.kcBorderLight;

    return ListView(
      children: [
        Row(
          children: [
            const Expanded(child: _GreetingTitle()),
            TextButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => const _YesterdayQuoteSheet(),
                );
              },
              icon: const Icon(Icons.history_edu_outlined),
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
            child: ExpandableCard(
              heroTag: 'today-quote-${quote.id}',
              card: _TodayQuoteCard(quote: quote),
              expandedCard: _TodayQuoteCard(quote: quote, expanded: true),
              expandedFooterBuilder: (boundaryKey) =>
                  QuoteCardActions(quote: quote, boundaryKey: boundaryKey),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        QuoteCardActions(quote: quote, boundaryKey: shareBoundaryKey),
        const SizedBox(height: AppSpacing.xl),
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
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final day = index + 1;
              final date = DateTime(now.year, now.month, day);
              final isFutureDay = day > now.day;
              final selected =
                  selectedDate.year == date.year &&
                  selectedDate.month == date.month &&
                  selectedDate.day == date.day;

              return ChoiceChip(
                selected: selected,
                label: Text('${monthAbbreviation(date.month)} $day'),
                onSelected: isFutureDay
                    ? null
                    : (_) {
                        HapticFeedback.selectionClick();
                        ref
                            .read(selectedCalendarDateProvider.notifier)
                            .setDate(date);
                      },
              );
            },
          ),
        ),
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
              expandedFooterBuilder: (boundaryKey) =>
                  QuoteCardActions(quote: item, boundaryKey: boundaryKey),
            ),
          ),
          loading: () => const LinearProgressIndicator(),
          error: (error, stack) => Text('Unable to load quote: $error'),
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
  const _TodayQuoteCard({required this.quote, this.expanded = false});

  final Quote quote;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final quoteStyle = Theme.of(context).textTheme.headlineSmall;

    return Container(
      width: expanded ? double.infinity : null,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppColors.cardAccentGradient(
          isDark: isDark,
          base: isDark ? AppColors.kcSurfaceDark : AppColors.kcQuoteCard,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: isDark ? Border.all(color: AppColors.kcBorderDark) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (expanded)
            TypewriterText('"${quote.text}"', style: quoteStyle)
          else
            Text('"${quote.text}"', style: quoteStyle),
          const SizedBox(height: AppSpacing.xl),
          _MaybeEaseIn(
            enabled: expanded,
            child: Text(
              '- ${quote.author}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _MaybeEaseIn(
            enabled: expanded,
            child: Text(
              quote.category,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.kcTextSecondaryDark
                    : AppColors.kcTextSecondaryLight,
              ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final quoteStyle = Theme.of(context).textTheme.bodyLarge;

    return Container(
      width: expanded ? double.infinity : null,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
        gradient: AppColors.cardAccentGradient(
          isDark: isDark,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDark ? AppColors.kcBorderDark : AppColors.kcBorderLight,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: quoteAsync.when(
        data: (quote) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Yesterday', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            QuoteCardWithActions(
              quote: quote,
              card: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: AppColors.cardAccentGradient(
                    isDark: isDark,
                    base: isDark
                        ? AppColors.kcSurfaceDark
                        : AppColors.kcQuoteCard,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: isDark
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
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => Text('Unable to load yesterday quote: $error'),
      ),
    );
  }
}
