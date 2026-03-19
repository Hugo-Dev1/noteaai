// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_usage_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetAiUsageModelCollection on Isar {
  IsarCollection<AiUsageModel> get aiUsageModels => this.collection();
}

const AiUsageModelSchema = CollectionSchema(
  name: r'AiUsageModel',
  id: -6918423570452173833,
  properties: {
    r'month': PropertySchema(
      id: 0,
      name: r'month',
      type: IsarType.long,
    ),
    r'requestCount': PropertySchema(
      id: 1,
      name: r'requestCount',
      type: IsarType.long,
    ),
    r'totalCostUsd': PropertySchema(
      id: 2,
      name: r'totalCostUsd',
      type: IsarType.double,
    ),
    r'totalInputTokens': PropertySchema(
      id: 3,
      name: r'totalInputTokens',
      type: IsarType.long,
    ),
    r'totalOutputTokens': PropertySchema(
      id: 4,
      name: r'totalOutputTokens',
      type: IsarType.long,
    ),
    r'year': PropertySchema(
      id: 5,
      name: r'year',
      type: IsarType.long,
    )
  },
  estimateSize: _aiUsageModelEstimateSize,
  serialize: _aiUsageModelSerialize,
  deserialize: _aiUsageModelDeserialize,
  deserializeProp: _aiUsageModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'month_year': IndexSchema(
      id: 9018924667056050055,
      name: r'month_year',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'month',
          type: IndexType.value,
          caseSensitive: false,
        ),
        IndexPropertySchema(
          name: r'year',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _aiUsageModelGetId,
  getLinks: _aiUsageModelGetLinks,
  attach: _aiUsageModelAttach,
  version: '3.1.0+1',
);

int _aiUsageModelEstimateSize(
  AiUsageModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _aiUsageModelSerialize(
  AiUsageModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.month);
  writer.writeLong(offsets[1], object.requestCount);
  writer.writeDouble(offsets[2], object.totalCostUsd);
  writer.writeLong(offsets[3], object.totalInputTokens);
  writer.writeLong(offsets[4], object.totalOutputTokens);
  writer.writeLong(offsets[5], object.year);
}

AiUsageModel _aiUsageModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AiUsageModel();
  object.id = id;
  object.month = reader.readLong(offsets[0]);
  object.requestCount = reader.readLong(offsets[1]);
  object.totalCostUsd = reader.readDouble(offsets[2]);
  object.totalInputTokens = reader.readLong(offsets[3]);
  object.totalOutputTokens = reader.readLong(offsets[4]);
  object.year = reader.readLong(offsets[5]);
  return object;
}

P _aiUsageModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _aiUsageModelGetId(AiUsageModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _aiUsageModelGetLinks(AiUsageModel object) {
  return [];
}

void _aiUsageModelAttach(
    IsarCollection<dynamic> col, Id id, AiUsageModel object) {
  object.id = id;
}

extension AiUsageModelByIndex on IsarCollection<AiUsageModel> {
  Future<AiUsageModel?> getByMonthYear(int month, int year) {
    return getByIndex(r'month_year', [month, year]);
  }

  AiUsageModel? getByMonthYearSync(int month, int year) {
    return getByIndexSync(r'month_year', [month, year]);
  }

  Future<bool> deleteByMonthYear(int month, int year) {
    return deleteByIndex(r'month_year', [month, year]);
  }

  bool deleteByMonthYearSync(int month, int year) {
    return deleteByIndexSync(r'month_year', [month, year]);
  }

  Future<List<AiUsageModel?>> getAllByMonthYear(
      List<int> monthValues, List<int> yearValues) {
    final len = monthValues.length;
    assert(
        yearValues.length == len, 'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([monthValues[i], yearValues[i]]);
    }

    return getAllByIndex(r'month_year', values);
  }

  List<AiUsageModel?> getAllByMonthYearSync(
      List<int> monthValues, List<int> yearValues) {
    final len = monthValues.length;
    assert(
        yearValues.length == len, 'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([monthValues[i], yearValues[i]]);
    }

    return getAllByIndexSync(r'month_year', values);
  }

  Future<int> deleteAllByMonthYear(
      List<int> monthValues, List<int> yearValues) {
    final len = monthValues.length;
    assert(
        yearValues.length == len, 'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([monthValues[i], yearValues[i]]);
    }

    return deleteAllByIndex(r'month_year', values);
  }

  int deleteAllByMonthYearSync(List<int> monthValues, List<int> yearValues) {
    final len = monthValues.length;
    assert(
        yearValues.length == len, 'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([monthValues[i], yearValues[i]]);
    }

    return deleteAllByIndexSync(r'month_year', values);
  }

  Future<Id> putByMonthYear(AiUsageModel object) {
    return putByIndex(r'month_year', object);
  }

  Id putByMonthYearSync(AiUsageModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'month_year', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByMonthYear(List<AiUsageModel> objects) {
    return putAllByIndex(r'month_year', objects);
  }

  List<Id> putAllByMonthYearSync(List<AiUsageModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'month_year', objects, saveLinks: saveLinks);
  }
}

extension AiUsageModelQueryWhereSort
    on QueryBuilder<AiUsageModel, AiUsageModel, QWhere> {
  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhere> anyMonthYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'month_year'),
      );
    });
  }
}

extension AiUsageModelQueryWhere
    on QueryBuilder<AiUsageModel, AiUsageModel, QWhereClause> {
  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause> idNotEqualTo(
      Id id) {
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

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthEqualToAnyYear(int month) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'month_year',
        value: [month],
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthNotEqualToAnyYear(int month) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [],
              upper: [month],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [month],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [month],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [],
              upper: [month],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthGreaterThanAnyYear(
    int month, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'month_year',
        lower: [month],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthLessThanAnyYear(
    int month, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'month_year',
        lower: [],
        upper: [month],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthBetweenAnyYear(
    int lowerMonth,
    int upperMonth, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'month_year',
        lower: [lowerMonth],
        includeLower: includeLower,
        upper: [upperMonth],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause> monthYearEqualTo(
      int month, int year) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'month_year',
        value: [month, year],
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthEqualToYearNotEqualTo(int month, int year) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [month],
              upper: [month, year],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [month, year],
              includeLower: false,
              upper: [month],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [month, year],
              includeLower: false,
              upper: [month],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'month_year',
              lower: [month],
              upper: [month, year],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthEqualToYearGreaterThan(
    int month,
    int year, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'month_year',
        lower: [month, year],
        includeLower: include,
        upper: [month],
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthEqualToYearLessThan(
    int month,
    int year, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'month_year',
        lower: [month],
        upper: [month, year],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterWhereClause>
      monthEqualToYearBetween(
    int month,
    int lowerYear,
    int upperYear, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'month_year',
        lower: [month, lowerYear],
        includeLower: includeLower,
        upper: [month, upperYear],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension AiUsageModelQueryFilter
    on QueryBuilder<AiUsageModel, AiUsageModel, QFilterCondition> {
  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> monthEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'month',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      monthGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'month',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> monthLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'month',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> monthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'month',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      requestCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'requestCount',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      requestCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'requestCount',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      requestCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'requestCount',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      requestCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'requestCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalCostUsdEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalCostUsd',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalCostUsdGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalCostUsd',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalCostUsdLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalCostUsd',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalCostUsdBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalCostUsd',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalInputTokensEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalInputTokens',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalInputTokensGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalInputTokens',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalInputTokensLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalInputTokens',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalInputTokensBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalInputTokens',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalOutputTokensEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalOutputTokens',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalOutputTokensGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalOutputTokens',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalOutputTokensLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalOutputTokens',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      totalOutputTokensBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalOutputTokens',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> yearEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'year',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition>
      yearGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'year',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> yearLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'year',
        value: value,
      ));
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterFilterCondition> yearBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'year',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension AiUsageModelQueryObject
    on QueryBuilder<AiUsageModel, AiUsageModel, QFilterCondition> {}

extension AiUsageModelQueryLinks
    on QueryBuilder<AiUsageModel, AiUsageModel, QFilterCondition> {}

extension AiUsageModelQuerySortBy
    on QueryBuilder<AiUsageModel, AiUsageModel, QSortBy> {
  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> sortByMonth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> sortByMonthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> sortByRequestCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requestCount', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      sortByRequestCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requestCount', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> sortByTotalCostUsd() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalCostUsd', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      sortByTotalCostUsdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalCostUsd', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      sortByTotalInputTokens() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalInputTokens', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      sortByTotalInputTokensDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalInputTokens', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      sortByTotalOutputTokens() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOutputTokens', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      sortByTotalOutputTokensDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOutputTokens', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> sortByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> sortByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension AiUsageModelQuerySortThenBy
    on QueryBuilder<AiUsageModel, AiUsageModel, QSortThenBy> {
  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenByMonth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenByMonthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'month', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenByRequestCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requestCount', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      thenByRequestCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requestCount', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenByTotalCostUsd() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalCostUsd', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      thenByTotalCostUsdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalCostUsd', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      thenByTotalInputTokens() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalInputTokens', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      thenByTotalInputTokensDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalInputTokens', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      thenByTotalOutputTokens() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOutputTokens', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy>
      thenByTotalOutputTokensDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOutputTokens', Sort.desc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.asc);
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QAfterSortBy> thenByYearDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'year', Sort.desc);
    });
  }
}

extension AiUsageModelQueryWhereDistinct
    on QueryBuilder<AiUsageModel, AiUsageModel, QDistinct> {
  QueryBuilder<AiUsageModel, AiUsageModel, QDistinct> distinctByMonth() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'month');
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QDistinct> distinctByRequestCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'requestCount');
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QDistinct> distinctByTotalCostUsd() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalCostUsd');
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QDistinct>
      distinctByTotalInputTokens() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalInputTokens');
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QDistinct>
      distinctByTotalOutputTokens() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalOutputTokens');
    });
  }

  QueryBuilder<AiUsageModel, AiUsageModel, QDistinct> distinctByYear() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'year');
    });
  }
}

extension AiUsageModelQueryProperty
    on QueryBuilder<AiUsageModel, AiUsageModel, QQueryProperty> {
  QueryBuilder<AiUsageModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AiUsageModel, int, QQueryOperations> monthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'month');
    });
  }

  QueryBuilder<AiUsageModel, int, QQueryOperations> requestCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'requestCount');
    });
  }

  QueryBuilder<AiUsageModel, double, QQueryOperations> totalCostUsdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalCostUsd');
    });
  }

  QueryBuilder<AiUsageModel, int, QQueryOperations> totalInputTokensProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalInputTokens');
    });
  }

  QueryBuilder<AiUsageModel, int, QQueryOperations>
      totalOutputTokensProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalOutputTokens');
    });
  }

  QueryBuilder<AiUsageModel, int, QQueryOperations> yearProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'year');
    });
  }
}
