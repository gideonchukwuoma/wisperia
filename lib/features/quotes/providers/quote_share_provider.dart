import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/quote.dart';
import '../services/quote_image_generator.dart';

/// Shares any quote card rendered under a [RepaintBoundary] key; usable from
/// every screen that displays a quote card.
final quoteShareControllerProvider = Provider<QuoteShareController>(
  (ref) => const QuoteShareController(QuoteImageGenerator()),
);

class QuoteShareController {
  const QuoteShareController(this._imageGenerator);

  final QuoteImageGenerator _imageGenerator;

  /// Renders the widget under [boundaryKey] to an image and opens the
  /// system share sheet.
  Future<void> shareQuoteCard({
    required GlobalKey boundaryKey,
    required Quote quote,
  }) {
    return _imageGenerator.shareCardFromBoundary(
      boundaryKey: boundaryKey,
      quoteText: quote.text,
      author: quote.author,
    );
  }
}
