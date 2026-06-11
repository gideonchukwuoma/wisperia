import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_radius.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../../features/categories/data/local_categories.dart';
import '../../../../features/categories/presentation/screens/categories_screen.dart';
import '../../../../features/quotes/domain/entities/quote.dart';
import '../../../../features/settings/presentation/screens/settings_screen.dart';
import '../../viewmodels/daily_quote_viewmodel.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const routeName = 'home';
  static const routePath = '/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteState = ref.watch(dailyQuoteViewmodelProvider);

    return PlatformScaffold(
      appBarTitle: 'Wisperia',
      trailing: IconButton(
        onPressed: () => context.push(SettingsScreen.routePath),
        icon: const Icon(Icons.settings_outlined),
        tooltip: 'Settings',
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: quoteState.when(
          data: (quote) => _QuoteContent(quote: quote),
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

class _QuoteContent extends StatelessWidget {
  const _QuoteContent({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final categories = LocalCategories.all.take(6).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Today\'s Quote', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutBack,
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
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: Text(
                'Categories',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => context.push(CategoriesScreen.routePath),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final category in categories)
              Chip(
                label: Text(category.name),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ],
    );
  }
}
