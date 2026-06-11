import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_radius.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../../features/quotes/domain/entities/quote.dart';
import '../../../../features/quotes/providers/quote_ui_providers.dart';
import '../../../../features/quotes/services/quote_image_generator.dart';
import '../../viewmodels/daily_quote_viewmodel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const routeName = 'home';
  static const routePath = '/home';

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey _shareBoundaryKey = GlobalKey();
  final QuoteImageGenerator _imageGenerator = const QuoteImageGenerator();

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
            onShare: () => _imageGenerator.shareCardFromBoundary(
              boundaryKey: _shareBoundaryKey,
              quoteText: quote.text,
              author: quote.author,
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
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
    required this.onShare,
  });

  final Quote quote;
  final DateTime selectedDate;
  final StreakStats streakStats;
  final AsyncValue<Quote> calendarQuote;
  final GlobalKey shareBoundaryKey;
  final Future<void> Function() onShare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    return ListView(
      children: [
        Row(
          children: [
            Text(
              'Today\'s Quote',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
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
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.kcQuoteCard,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '"${quote.text}"',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    '- ${quote.author}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    quote.category,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.kcTextSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: onShare,
                icon: const Icon(Icons.ios_share_outlined),
                label: const Text('Share Card'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            _FavoriteButton(quoteId: quote.id),
          ],
        ),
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
            itemCount: daysInMonth,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final day = index + 1;
              final date = DateTime(now.year, now.month, day);
              final selected =
                  selectedDate.year == date.year &&
                  selectedDate.month == date.month &&
                  selectedDate.day == date.day;

              return ChoiceChip(
                selected: selected,
                label: Text('${_monthName(date.month)} $day'),
                onSelected: (_) {
                  ref.read(selectedCalendarDateProvider.notifier).setDate(date);
                },
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        calendarQuote.when(
          data: (item) => Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.kcBorderLight),
              color: Theme.of(context).colorScheme.surface,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_monthName(selectedDate.month)} ${selectedDate.day} Quote',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(item.text, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '- ${item.author}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          loading: () => const LinearProgressIndicator(),
          error: (error, stack) => Text('Unable to load quote: $error'),
        ),
      ],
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.kcBorderLight),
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

class _FavoriteButton extends ConsumerWidget {
  const _FavoriteButton({required this.quoteId});

  final int quoteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoriteQuoteIdsProvider);
    final isFavorite = favoriteIds.contains(quoteId);

    return IconButton.filledTonal(
      onPressed: () =>
          ref.read(favoriteQuoteIdsProvider.notifier).toggle(quoteId),
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_outline),
      color: isFavorite ? AppColors.kcFavorite : null,
      tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
    );
  }
}

class _YesterdayQuoteSheet extends ConsumerWidget {
  const _YesterdayQuoteSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteAsync = ref.watch(yesterdayQuoteProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: quoteAsync.when(
        data: (quote) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Yesterday', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            Text(quote.text, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            Text('- ${quote.author}'),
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

String _monthName(int month) {
  const names = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return names[month - 1];
}
