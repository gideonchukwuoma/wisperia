import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/quotes/data/models/quote_record.dart';

abstract final class IsarService {
  static Future<Isar> open() async {
    final directory = await getApplicationSupportDirectory();
    return Isar.open(
      [QuoteRecordSchema],
      directory: directory.path,
      name: 'wisperia',
    );
  }
}
