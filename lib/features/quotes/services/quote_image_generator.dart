import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Exports quote cards as shareable images.
class QuoteImageGenerator {
  const QuoteImageGenerator();

  /// Renders the [RenderRepaintBoundary] under [boundaryKey] to a PNG and
  /// opens the system share sheet with the image plus a text fallback.
  Future<void> shareCardFromBoundary({
    required GlobalKey boundaryKey,
    required String quoteText,
    required String author,
  }) async {
    final context = boundaryKey.currentContext;
    if (context == null) {
      throw StateError('Card is not ready to export yet.');
    }

    final boundary = context.findRenderObject() as RenderRepaintBoundary;
    const double sharePixelRatio = 4.0;
    final image = await boundary.toImage(pixelRatio: sharePixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData == null) {
      throw StateError('Unable to convert quote image to PNG bytes.');
    }

    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/wisperia_quote.png');
    await file.writeAsBytes(byteData.buffer.asUint8List());

    await SharePlus.instance.share(
      ShareParams(text: '"$quoteText" - $author', files: [XFile(file.path)]),
    );
  }
}
