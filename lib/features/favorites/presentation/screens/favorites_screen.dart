import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../quotes/domain/entities/quote.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  static const routeName = 'favorites';
  static const routePath = '/favorites';

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  final List<Quote> _stack = <Quote>[];
  double _dragDx = 0;

  @override
  Widget build(BuildContext context) {
    final favoritesAsync = ref.watch(favoriteQuotesProvider);

    return favoritesAsync.when(
      data: (quotes) {
        if (_stack.length != quotes.length ||
            _stack.any((item) => !quotes.contains(item))) {
          _stack
            ..clear()
            ..addAll(quotes);
        }

        if (_stack.isEmpty) {
          return const Center(
            child: Text('No favorite quotes yet. Tap heart on quotes to save.'),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: GestureDetector(
            onPanUpdate: (details) =>
                setState(() => _dragDx += details.delta.dx),
            onPanEnd: (_) {
              if (_dragDx.abs() > 120) {
                final moved = _stack.removeAt(0);
                if (_dragDx > 0) {
                  _stack.add(moved);
                } else {
                  _stack.insert(min(2, _stack.length), moved);
                }
              }
              setState(() => _dragDx = 0);
            },
            child: Stack(
              children: [
                for (int i = min(_stack.length, 5) - 1; i >= 0; i--)
                  _FavoriteCard(
                    quote: _stack[i],
                    depth: i,
                    dragDx: i == 0 ? _dragDx : 0,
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

class _FavoriteCard extends ConsumerWidget {
  const _FavoriteCard({
    required this.quote,
    required this.depth,
    required this.dragDx,
  });

  final Quote quote;
  final int depth;
  final double dragDx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offsetY = depth * 16.0;
    final scale = 1 - (depth * 0.04);

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      left: 0 + (depth == 0 ? dragDx : 0),
      right: 0 - (depth == 0 ? dragDx : 0),
      top: offsetY,
      bottom: 0,
      child: Transform.scale(
        scale: scale,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [Color(0xFFF7F2FF), Color(0xFFEFE7FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A0F172A),
                blurRadius: 20,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(label: Text(quote.category)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => ref
                        .read(favoriteQuoteIdsProvider.notifier)
                        .toggle(quote.id),
                    icon: const Icon(Icons.favorite),
                    color: AppColors.kcFavorite,
                    tooltip: 'Remove from favorites',
                  ),
                ],
              ),
              const Spacer(),
              Text(
                quote.text,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                quote.author,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.kcTextSecondaryLight,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Swipe left or right to rotate stack',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
