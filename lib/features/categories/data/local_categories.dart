import '../domain/entities/quote_category.dart';

abstract final class LocalCategories {
  static const all = <QuoteCategory>[
    QuoteCategory(name: 'Discipline'),
    QuoteCategory(name: 'Success'),
    QuoteCategory(name: 'Leadership'),
    QuoteCategory(name: 'Business'),
    QuoteCategory(name: 'Wealth'),
    QuoteCategory(name: 'Faith'),
    QuoteCategory(name: 'Stoicism'),
    QuoteCategory(name: 'Productivity'),
    QuoteCategory(name: 'Focus'),
    QuoteCategory(name: 'Relationships'),
    QuoteCategory(name: 'Purpose'),
    QuoteCategory(name: 'Growth'),
  ];
}
