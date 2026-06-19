import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/widgets/app_snackbar.dart';

import '../../app/constants/app_colors.dart';
import '../../app/constants/app_spacing.dart';
import '../../app/providers/user_preferences_providers.dart';
import '../../core/utils/utils.dart';
import '../../features/quotes/domain/entities/quote.dart';
import '../../features/quotes/providers/quote_share_provider.dart';

/// Share + favorite actions for a quote card. [boundaryKey] must identify
/// the [RepaintBoundary] wrapping the card so sharing captures its pixels.
class QuoteCardActions extends ConsumerWidget {
  const QuoteCardActions({
    super.key,
    required this.quote,
    required this.boundaryKey,
    this.compact = false,
  });

  final Quote quote;
  final GlobalKey boundaryKey;

  /// Icon-only layout for tight spots like grid tiles.
  final bool compact;

  void _share(WidgetRef ref) {
    HapticFeedback.lightImpact();
    ref
        .read(quoteShareControllerProvider)
        .shareQuoteCard(boundaryKey: boundaryKey, quote: quote);
  }

  void _copy(BuildContext context) {
    HapticFeedback.lightImpact();
    copyValue(
      context,
      message: 'This quote has been copied to your clipboard',
      value: quote.text,
    );
  }

  void _toggleFavorite(BuildContext context, WidgetRef ref) {
    HapticFeedback.mediumImpact();
    final isFavorite = ref.read(favoriteQuoteIdsProvider).contains(quote.id);
    AppSnackbar.show(
      context,
      title: isFavorite ? 'Removed from favorites' : 'Added to favorites',
      message: isFavorite
          ? 'Oh no!, This quote has been removed from favorites'
          : 'Yay!, This quote has been added to favorites',
      type: isFavorite ? AlertType.error : AlertType.success,
    );
    ref.read(favoriteQuoteIdsProvider.notifier).toggle(quote.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoriteQuoteIdsProvider).contains(quote.id);
    final favoriteIcon = Icon(
      isFavorite ? Icons.favorite : Icons.favorite_outline,
    );
    final favoriteColor = isFavorite ? AppColors.kcFavorite : null;
    final favoriteTooltip = isFavorite ? 'Remove favorite' : 'Add favorite';

    if (compact) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            onPressed: () => _copy(context),
            icon: const Icon(Icons.copy_all_rounded),
            iconSize: 20,
            visualDensity: VisualDensity.compact,
            tooltip: 'Copy quote',
          ),
          IconButton(
            onPressed: () => _share(ref),
            icon: const Icon(Icons.ios_share_outlined),
            iconSize: 20,
            visualDensity: VisualDensity.compact,
            tooltip: 'Share card',
          ),
          IconButton(
            onPressed: () => _toggleFavorite(context, ref),
            icon: favoriteIcon,
            iconSize: 20,
            visualDensity: VisualDensity.compact,
            color: favoriteColor,
            tooltip: favoriteTooltip,
          ),
        ],
      );
    }

    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy_all_rounded),
          tooltip: 'Copy quote',
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: () => _share(ref),
            icon: const Icon(Icons.ios_share_outlined),
            label: const Text('Share Card'),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        IconButton.filledTonal(
          onPressed: () => _toggleFavorite(context, ref),
          icon: favoriteIcon,
          color: favoriteColor,
          tooltip: favoriteTooltip,
        ),
      ],
    );
  }
}

/// Wraps a card in a [RepaintBoundary] (owning the share key) and renders
/// [QuoteCardActions] underneath it.
class QuoteCardWithActions extends StatefulWidget {
  const QuoteCardWithActions({
    super.key,
    required this.quote,
    required this.card,
    this.compact = false,
    this.fillCard = false,
  });

  final Quote quote;
  final Widget card;
  final bool compact;

  /// Expands the card to fill remaining height; for fixed-height contexts
  /// like grid tiles.
  final bool fillCard;

  @override
  State<QuoteCardWithActions> createState() => _QuoteCardWithActionsState();
}

class _QuoteCardWithActionsState extends State<QuoteCardWithActions> {
  final GlobalKey _boundaryKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final card = RepaintBoundary(key: _boundaryKey, child: widget.card);

    return Column(
      mainAxisSize: widget.fillCard ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.fillCard) Expanded(child: card) else card,
        const SizedBox(height: AppSpacing.sm),
        QuoteCardActions(
          quote: widget.quote,
          boundaryKey: _boundaryKey,
          compact: widget.compact,
        ),
      ],
    );
  }
}
