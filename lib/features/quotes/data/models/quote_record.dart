import 'package:isar_community/isar.dart';

part 'quote_record.g.dart';

@collection
class QuoteRecord {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late int quoteId;

  late String text;
  late String author;
  late String category;
}
