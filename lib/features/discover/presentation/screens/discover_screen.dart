import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../quotes/domain/entities/quote.dart';
import '../../../quotes/providers/quote_ui_providers.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  static const routeName = 'discover';
  static const routePath = '/discover';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(quoteCategoriesProvider);
    final selectedCategories = ref.watch(selectedCategoryFiltersProvider);
    final quotesAsync = ref.watch(shuffledDiscoverQuotesProvider);

    return CustomScrollView(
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 56,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = selectedCategories.contains(category);

                return FilterChip(
                  selected: selected,
                  label: Text(category),
                  onSelected: (enabled) {
                    ref
                        .read(selectedCategoryFiltersProvider.notifier)
                        .toggle(category, enabled);
                  },
                );
              },
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemCount: categories.length,
            ),
          ),
        ),
        quotesAsync.when(
          data: (quotes) {
            if (quotes.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('No quotes match your filters.')),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      _ScatterQuoteCard(quote: quotes[index], seed: index),
                  childCount: quotes.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.lg,
                  crossAxisSpacing: AppSpacing.lg,
                  childAspectRatio: 0.9,
                ),
              ),
            );
          },
          loading: () => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stack) => SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Unable to load quotes: $error')),
          ),
        ),
      ],
    );
  }
}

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
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.kcQuoteCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.kcBorderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                quote.category,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.kcPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: Text(
                  quote.text,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                quote.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.kcTextSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
