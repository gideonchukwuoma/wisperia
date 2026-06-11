import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/quote_record.dart';

class QuoteAssetDataSource {
  Future<List<QuoteRecord>> loadQuotesFromAsset() async {
    final jsonString = await rootBundle.loadString('assets/data/quotes.json');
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
