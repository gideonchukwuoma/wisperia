// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_record.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetQuoteRecordCollection on Isar {
  IsarCollection<QuoteRecord> get quoteRecords => this.collection();
}

const QuoteRecordSchema = CollectionSchema(
  name: r'QuoteRecord',
  id: -4487846403669667355,
  properties: {
    r'author': PropertySchema(id: 0, name: r'author', type: IsarType.string),
    r'category': PropertySchema(
      id: 1,
      name: r'category',
      type: IsarType.string,
    ),
    r'quoteId': PropertySchema(id: 2, name: r'quoteId', type: IsarType.long),
    r'text': PropertySchema(id: 3, name: r'text', type: IsarType.string),
  },

  estimateSize: _quoteRecordEstimateSize,
  serialize: _quoteRecordSerialize,
  deserialize: _quoteRecordDeserialize,
  deserializeProp: _quoteRecordDeserializeProp,
  idName: r'id',
  indexes: {
    r'quoteId': IndexSchema(
      id: -8613099003942434395,
      name: r'quoteId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'quoteId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _quoteRecordGetId,
  getLinks: _quoteRecordGetLinks,
  attach: _quoteRecordAttach,
  version: '3.3.2',
);

int _quoteRecordEstimateSize(
  QuoteRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.author.length * 3;
  bytesCount += 3 + object.category.length * 3;
  bytesCount += 3 + object.text.length * 3;
  return bytesCount;
}

void _quoteRecordSerialize(
  QuoteRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.author);
  writer.writeString(offsets[1], object.category);
  writer.writeLong(offsets[2], object.quoteId);
  writer.writeString(offsets[3], object.text);
}

QuoteRecord _quoteRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = QuoteRecord();
  object.author = reader.readString(offsets[0]);
  object.category = reader.readString(offsets[1]);
  object.id = id;
  object.quoteId = reader.readLong(offsets[2]);
  object.text = reader.readString(offsets[3]);
  return object;
}

P _quoteRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _quoteRecordGetId(QuoteRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _quoteRecordGetLinks(QuoteRecord object) {
  return [];
}

void _quoteRecordAttach(
  IsarCollection<dynamic> col,
  Id id,
  QuoteRecord object,
) {
  object.id = id;
}

extension QuoteRecordByIndex on IsarCollection<QuoteRecord> {
  Future<QuoteRecord?> getByQuoteId(int quoteId) {
    return getByIndex(r'quoteId', [quoteId]);
  }

  QuoteRecord? getByQuoteIdSync(int quoteId) {
    return getByIndexSync(r'quoteId', [quoteId]);
  }

  Future<bool> deleteByQuoteId(int quoteId) {
    return deleteByIndex(r'quoteId', [quoteId]);
  }

  bool deleteByQuoteIdSync(int quoteId) {
    return deleteByIndexSync(r'quoteId', [quoteId]);
  }

  Future<List<QuoteRecord?>> getAllByQuoteId(List<int> quoteIdValues) {
    final values = quoteIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'quoteId', values);
  }

  List<QuoteRecord?> getAllByQuoteIdSync(List<int> quoteIdValues) {
    final values = quoteIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'quoteId', values);
  }

  Future<int> deleteAllByQuoteId(List<int> quoteIdValues) {
    final values = quoteIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'quoteId', values);
  }

  int deleteAllByQuoteIdSync(List<int> quoteIdValues) {
    final values = quoteIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'quoteId', values);
  }

  Future<Id> putByQuoteId(QuoteRecord object) {
    return putByIndex(r'quoteId', object);
  }

  Id putByQuoteIdSync(QuoteRecord object, {bool saveLinks = true}) {
    return putByIndexSync(r'quoteId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByQuoteId(List<QuoteRecord> objects) {
    return putAllByIndex(r'quoteId', objects);
  }

  List<Id> putAllByQuoteIdSync(
    List<QuoteRecord> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'quoteId', objects, saveLinks: saveLinks);
  }
}

extension QuoteRecordQueryWhereSort
    on QueryBuilder<QuoteRecord, QuoteRecord, QWhere> {
  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhere> anyQuoteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'quoteId'),
      );
    });
  }
}

extension QuoteRecordQueryWhere
    on QueryBuilder<QuoteRecord, QuoteRecord, QWhereClause> {
  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> quoteIdEqualTo(
    int quoteId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'quoteId', value: [quoteId]),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> quoteIdNotEqualTo(
    int quoteId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'quoteId',
                lower: [],
                upper: [quoteId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'quoteId',
                lower: [quoteId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'quoteId',
                lower: [quoteId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'quoteId',
                lower: [],
                upper: [quoteId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> quoteIdGreaterThan(
    int quoteId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'quoteId',
          lower: [quoteId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> quoteIdLessThan(
    int quoteId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'quoteId',
          lower: [],
          upper: [quoteId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterWhereClause> quoteIdBetween(
    int lowerQuoteId,
    int upperQuoteId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'quoteId',
          lower: [lowerQuoteId],
          includeLower: includeLower,
          upper: [upperQuoteId],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension QuoteRecordQueryFilter
    on QueryBuilder<QuoteRecord, QuoteRecord, QFilterCondition> {
  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> authorEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'author',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  authorGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'author',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> authorLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'author',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> authorBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'author',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  authorStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'author',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> authorEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'author',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> authorContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'author',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> authorMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'author',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  authorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'author', value: ''),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  authorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'author', value: ''),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> categoryEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'category',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  categoryGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'category',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  categoryLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'category',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> categoryBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'category',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  categoryStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'category',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  categoryEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'category',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  categoryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'category',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> categoryMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'category',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  categoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'category', value: ''),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  categoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'category', value: ''),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> quoteIdEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'quoteId', value: value),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  quoteIdGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'quoteId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> quoteIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'quoteId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> quoteIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'quoteId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'text',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'text',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition> textIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'text', value: ''),
      );
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterFilterCondition>
  textIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'text', value: ''),
      );
    });
  }
}

extension QuoteRecordQueryObject
    on QueryBuilder<QuoteRecord, QuoteRecord, QFilterCondition> {}

extension QuoteRecordQueryLinks
    on QueryBuilder<QuoteRecord, QuoteRecord, QFilterCondition> {}

extension QuoteRecordQuerySortBy
    on QueryBuilder<QuoteRecord, QuoteRecord, QSortBy> {
  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByAuthor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'author', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByAuthorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'author', Sort.desc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByQuoteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quoteId', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByQuoteIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quoteId', Sort.desc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'text', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> sortByTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'text', Sort.desc);
    });
  }
}

extension QuoteRecordQuerySortThenBy
    on QueryBuilder<QuoteRecord, QuoteRecord, QSortThenBy> {
  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByAuthor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'author', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByAuthorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'author', Sort.desc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByQuoteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quoteId', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByQuoteIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quoteId', Sort.desc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByText() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'text', Sort.asc);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QAfterSortBy> thenByTextDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'text', Sort.desc);
    });
  }
}

extension QuoteRecordQueryWhereDistinct
    on QueryBuilder<QuoteRecord, QuoteRecord, QDistinct> {
  QueryBuilder<QuoteRecord, QuoteRecord, QDistinct> distinctByAuthor({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'author', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QDistinct> distinctByCategory({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'category', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QDistinct> distinctByQuoteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quoteId');
    });
  }

  QueryBuilder<QuoteRecord, QuoteRecord, QDistinct> distinctByText({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'text', caseSensitive: caseSensitive);
    });
  }
}

extension QuoteRecordQueryProperty
    on QueryBuilder<QuoteRecord, QuoteRecord, QQueryProperty> {
  QueryBuilder<QuoteRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<QuoteRecord, String, QQueryOperations> authorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'author');
    });
  }

  QueryBuilder<QuoteRecord, String, QQueryOperations> categoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'category');
    });
  }

  QueryBuilder<QuoteRecord, int, QQueryOperations> quoteIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quoteId');
    });
  }

  QueryBuilder<QuoteRecord, String, QQueryOperations> textProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'text');
    });
  }
}
