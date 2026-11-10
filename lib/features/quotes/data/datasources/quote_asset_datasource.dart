import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/quote_record.dart';

class QuoteAssetDataSource {
  Future<List<QuoteRecord>> loadQuotesFromAsset() async {
    final jsonString = await rootBundle.loadString('assets/data/quotes.json');
    return _parseQuotesFromJson(jsonString);
  }

  /// Static method suitable for use with compute() in an isolate.
  /// Loads and parses quotes from JSON string without needing rootBundle.
  static Future<List<QuoteRecord>> loadQuotesInIsolate(
    String jsonString,
  ) async {
    return _parseQuotesFromJson(jsonString);
  }

  static List<QuoteRecord> _parseQuotesFromJson(String jsonString) {
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final record = QuoteRecord()
            ..quoteId = item['id'] as int
            ..text = item['text'] as String
            ..author = item['author'] as String
            ..category = item['category'] as String;
          return record;
        })
        .toList(growable: false);
  }
}
