import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisperia/core/widgets/app_snackbar.dart';

import '../../app/constants/app_colors.dart';
import '../../app/constants/app_spacing.dart';
import '../../app/providers/ads_providers.dart';
import '../../app/providers/user_preferences_providers.dart';
import '../../core/utils/utils.dart';
import '../../features/quotes/domain/entities/quote.dart';
import '../../features/quotes/providers/quote_share_provider.dart';
import 'platform/platform_button.dart';
import 'platform/platform_icon_button.dart';

/// Share + favorite actions for a quote card, built from platform buttons
/// (liquid glass on iOS). [boundaryKey] must identify the [RepaintBoundary]
/// wrapping the card so sharing captures its pixels.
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

  Future<void> _share(WidgetRef ref) async {
    HapticFeedback.lightImpact();
    // Read before awaiting: the ref is unusable if this card unmounts while
    // the share sheet is open.
    final ads = ref.read(adsControllerProvider.notifier);
    await ref
        .read(quoteShareControllerProvider)
        .shareQuoteCard(boundaryKey: boundaryKey, quote: quote);
    // Returning from the share sheet is a natural break for an interstitial.
    ads.registerActionForInterstitial();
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
          PlatformIconButton(
            onPressed: () => _copy(context),
            icon: const Icon(Icons.copy_all_rounded),
            compact: true,
            tooltip: 'Copy quote',
          ),
          PlatformIconButton(
            onPressed: () => _share(ref),
            icon: const Icon(Icons.ios_share_outlined),
            compact: true,
            tooltip: 'Share card',
          ),
          PlatformIconButton(
            onPressed: () => _toggleFavorite(context, ref),
            icon: favoriteIcon,
            compact: true,
            color: favoriteColor,
            tooltip: favoriteTooltip,
          ),
        ],
      );
    }

    return Row(
      children: [
        PlatformIconButton(
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy_all_rounded),
          tooltip: 'Copy quote',
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: PlatformButton(
            onPressed: () => _share(ref),
            tonal: true,
            icon: const Icon(Icons.ios_share_outlined),
            child: const Text('Share Card'),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        PlatformIconButton(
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
