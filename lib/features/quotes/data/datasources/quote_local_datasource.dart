import 'package:isar_community/isar.dart';

import '../models/quote_record.dart';

class QuoteLocalDataSource {
  const QuoteLocalDataSource(this._isar);

  final Isar _isar;

  Future<int> count() => _isar.quoteRecords.count();

  Future<void> saveAll(List<QuoteRecord> quotes) async {
    if (quotes.isEmpty) {
      return;
    }

    await _isar.writeTxn(() async {
      await _isar.quoteRecords.putAll(quotes);
    });
  }

  Future<void> replaceAll(List<QuoteRecord> quotes) async {
    await _isar.writeTxn(() async {
      await _isar.quoteRecords.clear();

      if (quotes.isNotEmpty) {
        await _isar.quoteRecords.putAll(quotes);
      }
    });
  }

  Future<QuoteRecord> getDailyQuote(DateTime date) async {
    final records = await _isar.quoteRecords.where().findAll();
    if (records.isEmpty) {
      throw StateError('No quotes found in local storage.');
    }

    records.sort((a, b) => a.quoteId.compareTo(b.quoteId));
    final dayOfYear = date.difference(DateTime(date.year)).inDays + 1;
    final index = (dayOfYear - 1) % records.length;
    return records[index];
  }

  Future<List<QuoteRecord>> getAllQuotes() async {
    final records = await _isar.quoteRecords.where().findAll();
    records.sort((a, b) => a.quoteId.compareTo(b.quoteId));
    return records;
  }

  Future<QuoteRecord?> getQuoteById(int quoteId) {
    return _isar.quoteRecords.filter().quoteIdEqualTo(quoteId).findFirst();
  }
}
