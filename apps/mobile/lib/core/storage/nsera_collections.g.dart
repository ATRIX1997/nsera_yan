// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nsera_collections.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetFavoriteDestinationLocalCollection on Isar {
  IsarCollection<FavoriteDestinationLocal> get favoriteDestinationLocals =>
      this.collection();
}

const FavoriteDestinationLocalSchema = CollectionSchema(
  name: r'FavoriteDestinationLocal',
  id: -1430011305544619808,
  properties: {
    r'createdAtRemote': PropertySchema(
      id: 0,
      name: r'createdAtRemote',
      type: IsarType.dateTime,
    ),
    r'lastSyncedAt': PropertySchema(
      id: 1,
      name: r'lastSyncedAt',
      type: IsarType.dateTime,
    ),
    r'lat': PropertySchema(
      id: 2,
      name: r'lat',
      type: IsarType.double,
    ),
    r'lng': PropertySchema(
      id: 3,
      name: r'lng',
      type: IsarType.double,
    ),
    r'name': PropertySchema(
      id: 4,
      name: r'name',
      type: IsarType.string,
    ),
    r'serverId': PropertySchema(
      id: 5,
      name: r'serverId',
      type: IsarType.string,
    ),
    r'updatedAtRemote': PropertySchema(
      id: 6,
      name: r'updatedAtRemote',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _favoriteDestinationLocalEstimateSize,
  serialize: _favoriteDestinationLocalSerialize,
  deserialize: _favoriteDestinationLocalDeserialize,
  deserializeProp: _favoriteDestinationLocalDeserializeProp,
  idName: r'id',
  indexes: {
    r'serverId': IndexSchema(
      id: -7950187970872907662,
      name: r'serverId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'serverId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _favoriteDestinationLocalGetId,
  getLinks: _favoriteDestinationLocalGetLinks,
  attach: _favoriteDestinationLocalAttach,
  version: '3.1.0+1',
);

int _favoriteDestinationLocalEstimateSize(
  FavoriteDestinationLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.serverId.length * 3;
  return bytesCount;
}

void _favoriteDestinationLocalSerialize(
  FavoriteDestinationLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAtRemote);
  writer.writeDateTime(offsets[1], object.lastSyncedAt);
  writer.writeDouble(offsets[2], object.lat);
  writer.writeDouble(offsets[3], object.lng);
  writer.writeString(offsets[4], object.name);
  writer.writeString(offsets[5], object.serverId);
  writer.writeDateTime(offsets[6], object.updatedAtRemote);
}

FavoriteDestinationLocal _favoriteDestinationLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = FavoriteDestinationLocal();
  object.createdAtRemote = reader.readDateTime(offsets[0]);
  object.id = id;
  object.lastSyncedAt = reader.readDateTimeOrNull(offsets[1]);
  object.lat = reader.readDouble(offsets[2]);
  object.lng = reader.readDouble(offsets[3]);
  object.name = reader.readString(offsets[4]);
  object.serverId = reader.readString(offsets[5]);
  object.updatedAtRemote = reader.readDateTime(offsets[6]);
  return object;
}

P _favoriteDestinationLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _favoriteDestinationLocalGetId(FavoriteDestinationLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _favoriteDestinationLocalGetLinks(
    FavoriteDestinationLocal object) {
  return [];
}

void _favoriteDestinationLocalAttach(
    IsarCollection<dynamic> col, Id id, FavoriteDestinationLocal object) {
  object.id = id;
}

extension FavoriteDestinationLocalByIndex
    on IsarCollection<FavoriteDestinationLocal> {
  Future<FavoriteDestinationLocal?> getByServerId(String serverId) {
    return getByIndex(r'serverId', [serverId]);
  }

  FavoriteDestinationLocal? getByServerIdSync(String serverId) {
    return getByIndexSync(r'serverId', [serverId]);
  }

  Future<bool> deleteByServerId(String serverId) {
    return deleteByIndex(r'serverId', [serverId]);
  }

  bool deleteByServerIdSync(String serverId) {
    return deleteByIndexSync(r'serverId', [serverId]);
  }

  Future<List<FavoriteDestinationLocal?>> getAllByServerId(
      List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'serverId', values);
  }

  List<FavoriteDestinationLocal?> getAllByServerIdSync(
      List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'serverId', values);
  }

  Future<int> deleteAllByServerId(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'serverId', values);
  }

  int deleteAllByServerIdSync(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'serverId', values);
  }

  Future<Id> putByServerId(FavoriteDestinationLocal object) {
    return putByIndex(r'serverId', object);
  }

  Id putByServerIdSync(FavoriteDestinationLocal object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'serverId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByServerId(List<FavoriteDestinationLocal> objects) {
    return putAllByIndex(r'serverId', objects);
  }

  List<Id> putAllByServerIdSync(List<FavoriteDestinationLocal> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'serverId', objects, saveLinks: saveLinks);
  }
}

extension FavoriteDestinationLocalQueryWhereSort on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QWhere> {
  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension FavoriteDestinationLocalQueryWhere on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QWhereClause> {
  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterWhereClause> idBetween(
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

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterWhereClause> serverIdEqualTo(String serverId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'serverId',
        value: [serverId],
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterWhereClause> serverIdNotEqualTo(String serverId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [],
              upper: [serverId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [serverId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [serverId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [],
              upper: [serverId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension FavoriteDestinationLocalQueryFilter on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QFilterCondition> {
  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> createdAtRemoteEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> createdAtRemoteGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> createdAtRemoteLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> createdAtRemoteBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAtRemote',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> idLessThan(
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

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> idBetween(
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

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lastSyncedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastSyncedAt',
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lastSyncedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastSyncedAt',
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lastSyncedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lastSyncedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lastSyncedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lastSyncedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastSyncedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> latEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lat',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> latGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lat',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> latLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lat',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> latBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lat',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lngEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lng',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lngGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lng',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lngLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lng',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> lngBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lng',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
          QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
          QAfterFilterCondition>
      nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'serverId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
          QAfterFilterCondition>
      serverIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
          QAfterFilterCondition>
      serverIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'serverId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serverId',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> serverIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'serverId',
        value: '',
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> updatedAtRemoteEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> updatedAtRemoteGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> updatedAtRemoteLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal,
      QAfterFilterCondition> updatedAtRemoteBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAtRemote',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension FavoriteDestinationLocalQueryObject on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QFilterCondition> {}

extension FavoriteDestinationLocalQueryLinks on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QFilterCondition> {}

extension FavoriteDestinationLocalQuerySortBy on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QSortBy> {
  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByCreatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByLastSyncedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByLat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lat', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByLatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lat', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByLng() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lng', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByLngDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lng', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      sortByUpdatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.desc);
    });
  }
}

extension FavoriteDestinationLocalQuerySortThenBy on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QSortThenBy> {
  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByCreatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByLastSyncedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByLat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lat', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByLatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lat', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByLng() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lng', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByLngDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lng', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.desc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.asc);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QAfterSortBy>
      thenByUpdatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.desc);
    });
  }
}

extension FavoriteDestinationLocalQueryWhereDistinct on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct> {
  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct>
      distinctByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAtRemote');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct>
      distinctByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSyncedAt');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct>
      distinctByLat() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lat');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct>
      distinctByLng() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lng');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct>
      distinctByName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct>
      distinctByServerId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'serverId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FavoriteDestinationLocal, FavoriteDestinationLocal, QDistinct>
      distinctByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAtRemote');
    });
  }
}

extension FavoriteDestinationLocalQueryProperty on QueryBuilder<
    FavoriteDestinationLocal, FavoriteDestinationLocal, QQueryProperty> {
  QueryBuilder<FavoriteDestinationLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, DateTime, QQueryOperations>
      createdAtRemoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAtRemote');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, DateTime?, QQueryOperations>
      lastSyncedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSyncedAt');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, double, QQueryOperations>
      latProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lat');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, double, QQueryOperations>
      lngProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lng');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, String, QQueryOperations>
      nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, String, QQueryOperations>
      serverIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'serverId');
    });
  }

  QueryBuilder<FavoriteDestinationLocal, DateTime, QQueryOperations>
      updatedAtRemoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAtRemote');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetTrustedContactLocalCollection on Isar {
  IsarCollection<TrustedContactLocal> get trustedContactLocals =>
      this.collection();
}

const TrustedContactLocalSchema = CollectionSchema(
  name: r'TrustedContactLocal',
  id: 8130370746582283448,
  properties: {
    r'channel': PropertySchema(
      id: 0,
      name: r'channel',
      type: IsarType.string,
    ),
    r'createdAtRemote': PropertySchema(
      id: 1,
      name: r'createdAtRemote',
      type: IsarType.dateTime,
    ),
    r'lastSyncedAt': PropertySchema(
      id: 2,
      name: r'lastSyncedAt',
      type: IsarType.dateTime,
    ),
    r'name': PropertySchema(
      id: 3,
      name: r'name',
      type: IsarType.string,
    ),
    r'serverId': PropertySchema(
      id: 4,
      name: r'serverId',
      type: IsarType.string,
    ),
    r'updatedAtRemote': PropertySchema(
      id: 5,
      name: r'updatedAtRemote',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _trustedContactLocalEstimateSize,
  serialize: _trustedContactLocalSerialize,
  deserialize: _trustedContactLocalDeserialize,
  deserializeProp: _trustedContactLocalDeserializeProp,
  idName: r'id',
  indexes: {
    r'serverId': IndexSchema(
      id: -7950187970872907662,
      name: r'serverId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'serverId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _trustedContactLocalGetId,
  getLinks: _trustedContactLocalGetLinks,
  attach: _trustedContactLocalAttach,
  version: '3.1.0+1',
);

int _trustedContactLocalEstimateSize(
  TrustedContactLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.channel.length * 3;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.serverId.length * 3;
  return bytesCount;
}

void _trustedContactLocalSerialize(
  TrustedContactLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.channel);
  writer.writeDateTime(offsets[1], object.createdAtRemote);
  writer.writeDateTime(offsets[2], object.lastSyncedAt);
  writer.writeString(offsets[3], object.name);
  writer.writeString(offsets[4], object.serverId);
  writer.writeDateTime(offsets[5], object.updatedAtRemote);
}

TrustedContactLocal _trustedContactLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TrustedContactLocal();
  object.channel = reader.readString(offsets[0]);
  object.createdAtRemote = reader.readDateTime(offsets[1]);
  object.id = id;
  object.lastSyncedAt = reader.readDateTimeOrNull(offsets[2]);
  object.name = reader.readString(offsets[3]);
  object.serverId = reader.readString(offsets[4]);
  object.updatedAtRemote = reader.readDateTime(offsets[5]);
  return object;
}

P _trustedContactLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _trustedContactLocalGetId(TrustedContactLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _trustedContactLocalGetLinks(
    TrustedContactLocal object) {
  return [];
}

void _trustedContactLocalAttach(
    IsarCollection<dynamic> col, Id id, TrustedContactLocal object) {
  object.id = id;
}

extension TrustedContactLocalByIndex on IsarCollection<TrustedContactLocal> {
  Future<TrustedContactLocal?> getByServerId(String serverId) {
    return getByIndex(r'serverId', [serverId]);
  }

  TrustedContactLocal? getByServerIdSync(String serverId) {
    return getByIndexSync(r'serverId', [serverId]);
  }

  Future<bool> deleteByServerId(String serverId) {
    return deleteByIndex(r'serverId', [serverId]);
  }

  bool deleteByServerIdSync(String serverId) {
    return deleteByIndexSync(r'serverId', [serverId]);
  }

  Future<List<TrustedContactLocal?>> getAllByServerId(
      List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'serverId', values);
  }

  List<TrustedContactLocal?> getAllByServerIdSync(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'serverId', values);
  }

  Future<int> deleteAllByServerId(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'serverId', values);
  }

  int deleteAllByServerIdSync(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'serverId', values);
  }

  Future<Id> putByServerId(TrustedContactLocal object) {
    return putByIndex(r'serverId', object);
  }

  Id putByServerIdSync(TrustedContactLocal object, {bool saveLinks = true}) {
    return putByIndexSync(r'serverId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByServerId(List<TrustedContactLocal> objects) {
    return putAllByIndex(r'serverId', objects);
  }

  List<Id> putAllByServerIdSync(List<TrustedContactLocal> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'serverId', objects, saveLinks: saveLinks);
  }
}

extension TrustedContactLocalQueryWhereSort
    on QueryBuilder<TrustedContactLocal, TrustedContactLocal, QWhere> {
  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension TrustedContactLocalQueryWhere
    on QueryBuilder<TrustedContactLocal, TrustedContactLocal, QWhereClause> {
  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhereClause>
      idBetween(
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

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhereClause>
      serverIdEqualTo(String serverId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'serverId',
        value: [serverId],
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterWhereClause>
      serverIdNotEqualTo(String serverId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [],
              upper: [serverId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [serverId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [serverId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [],
              upper: [serverId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension TrustedContactLocalQueryFilter on QueryBuilder<TrustedContactLocal,
    TrustedContactLocal, QFilterCondition> {
  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'channel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'channel',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channel',
        value: '',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      channelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'channel',
        value: '',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      createdAtRemoteEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      createdAtRemoteGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      createdAtRemoteLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      createdAtRemoteBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAtRemote',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      lastSyncedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastSyncedAt',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      lastSyncedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastSyncedAt',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      lastSyncedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      lastSyncedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      lastSyncedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      lastSyncedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastSyncedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'serverId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'serverId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serverId',
        value: '',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      serverIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'serverId',
        value: '',
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      updatedAtRemoteEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      updatedAtRemoteGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      updatedAtRemoteLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterFilterCondition>
      updatedAtRemoteBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAtRemote',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension TrustedContactLocalQueryObject on QueryBuilder<TrustedContactLocal,
    TrustedContactLocal, QFilterCondition> {}

extension TrustedContactLocalQueryLinks on QueryBuilder<TrustedContactLocal,
    TrustedContactLocal, QFilterCondition> {}

extension TrustedContactLocalQuerySortBy
    on QueryBuilder<TrustedContactLocal, TrustedContactLocal, QSortBy> {
  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByChannel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByChannelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByCreatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByLastSyncedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      sortByUpdatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.desc);
    });
  }
}

extension TrustedContactLocalQuerySortThenBy
    on QueryBuilder<TrustedContactLocal, TrustedContactLocal, QSortThenBy> {
  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByChannel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByChannelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByCreatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByLastSyncedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.desc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QAfterSortBy>
      thenByUpdatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.desc);
    });
  }
}

extension TrustedContactLocalQueryWhereDistinct
    on QueryBuilder<TrustedContactLocal, TrustedContactLocal, QDistinct> {
  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QDistinct>
      distinctByChannel({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'channel', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QDistinct>
      distinctByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAtRemote');
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QDistinct>
      distinctByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSyncedAt');
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QDistinct>
      distinctByName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QDistinct>
      distinctByServerId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'serverId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TrustedContactLocal, TrustedContactLocal, QDistinct>
      distinctByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAtRemote');
    });
  }
}

extension TrustedContactLocalQueryProperty
    on QueryBuilder<TrustedContactLocal, TrustedContactLocal, QQueryProperty> {
  QueryBuilder<TrustedContactLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<TrustedContactLocal, String, QQueryOperations>
      channelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'channel');
    });
  }

  QueryBuilder<TrustedContactLocal, DateTime, QQueryOperations>
      createdAtRemoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAtRemote');
    });
  }

  QueryBuilder<TrustedContactLocal, DateTime?, QQueryOperations>
      lastSyncedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSyncedAt');
    });
  }

  QueryBuilder<TrustedContactLocal, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<TrustedContactLocal, String, QQueryOperations>
      serverIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'serverId');
    });
  }

  QueryBuilder<TrustedContactLocal, DateTime, QQueryOperations>
      updatedAtRemoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAtRemote');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetTripLocalCollection on Isar {
  IsarCollection<TripLocal> get tripLocals => this.collection();
}

const TripLocalSchema = CollectionSchema(
  name: r'TripLocal',
  id: 8114255748503771318,
  properties: {
    r'createdAtRemote': PropertySchema(
      id: 0,
      name: r'createdAtRemote',
      type: IsarType.dateTime,
    ),
    r'destinationId': PropertySchema(
      id: 1,
      name: r'destinationId',
      type: IsarType.string,
    ),
    r'destinationLabelCached': PropertySchema(
      id: 2,
      name: r'destinationLabelCached',
      type: IsarType.string,
    ),
    r'expectedArrivalAtRemote': PropertySchema(
      id: 3,
      name: r'expectedArrivalAtRemote',
      type: IsarType.dateTime,
    ),
    r'lastGeofenceEnterAtUtc': PropertySchema(
      id: 4,
      name: r'lastGeofenceEnterAtUtc',
      type: IsarType.dateTime,
    ),
    r'lastGeofenceEnterLat': PropertySchema(
      id: 5,
      name: r'lastGeofenceEnterLat',
      type: IsarType.double,
    ),
    r'lastGeofenceEnterLng': PropertySchema(
      id: 6,
      name: r'lastGeofenceEnterLng',
      type: IsarType.double,
    ),
    r'lastSyncedAt': PropertySchema(
      id: 7,
      name: r'lastSyncedAt',
      type: IsarType.dateTime,
    ),
    r'localDisplayedEtaAt': PropertySchema(
      id: 8,
      name: r'localDisplayedEtaAt',
      type: IsarType.dateTime,
    ),
    r'localDisplayedEtaMinutes': PropertySchema(
      id: 9,
      name: r'localDisplayedEtaMinutes',
      type: IsarType.double,
    ),
    r'marginMinutes': PropertySchema(
      id: 10,
      name: r'marginMinutes',
      type: IsarType.long,
    ),
    r'serverId': PropertySchema(
      id: 11,
      name: r'serverId',
      type: IsarType.string,
    ),
    r'status': PropertySchema(
      id: 12,
      name: r'status',
      type: IsarType.string,
    ),
    r'updatedAtRemote': PropertySchema(
      id: 13,
      name: r'updatedAtRemote',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _tripLocalEstimateSize,
  serialize: _tripLocalSerialize,
  deserialize: _tripLocalDeserialize,
  deserializeProp: _tripLocalDeserializeProp,
  idName: r'id',
  indexes: {
    r'serverId': IndexSchema(
      id: -7950187970872907662,
      name: r'serverId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'serverId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _tripLocalGetId,
  getLinks: _tripLocalGetLinks,
  attach: _tripLocalAttach,
  version: '3.1.0+1',
);

int _tripLocalEstimateSize(
  TripLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.destinationId.length * 3;
  bytesCount += 3 + object.destinationLabelCached.length * 3;
  bytesCount += 3 + object.serverId.length * 3;
  bytesCount += 3 + object.status.length * 3;
  return bytesCount;
}

void _tripLocalSerialize(
  TripLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAtRemote);
  writer.writeString(offsets[1], object.destinationId);
  writer.writeString(offsets[2], object.destinationLabelCached);
  writer.writeDateTime(offsets[3], object.expectedArrivalAtRemote);
  writer.writeDateTime(offsets[4], object.lastGeofenceEnterAtUtc);
  writer.writeDouble(offsets[5], object.lastGeofenceEnterLat);
  writer.writeDouble(offsets[6], object.lastGeofenceEnterLng);
  writer.writeDateTime(offsets[7], object.lastSyncedAt);
  writer.writeDateTime(offsets[8], object.localDisplayedEtaAt);
  writer.writeDouble(offsets[9], object.localDisplayedEtaMinutes);
  writer.writeLong(offsets[10], object.marginMinutes);
  writer.writeString(offsets[11], object.serverId);
  writer.writeString(offsets[12], object.status);
  writer.writeDateTime(offsets[13], object.updatedAtRemote);
}

TripLocal _tripLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TripLocal();
  object.createdAtRemote = reader.readDateTime(offsets[0]);
  object.destinationId = reader.readString(offsets[1]);
  object.destinationLabelCached = reader.readString(offsets[2]);
  object.expectedArrivalAtRemote = reader.readDateTimeOrNull(offsets[3]);
  object.id = id;
  object.lastGeofenceEnterAtUtc = reader.readDateTimeOrNull(offsets[4]);
  object.lastGeofenceEnterLat = reader.readDoubleOrNull(offsets[5]);
  object.lastGeofenceEnterLng = reader.readDoubleOrNull(offsets[6]);
  object.lastSyncedAt = reader.readDateTimeOrNull(offsets[7]);
  object.localDisplayedEtaAt = reader.readDateTimeOrNull(offsets[8]);
  object.localDisplayedEtaMinutes = reader.readDoubleOrNull(offsets[9]);
  object.marginMinutes = reader.readLong(offsets[10]);
  object.serverId = reader.readString(offsets[11]);
  object.status = reader.readString(offsets[12]);
  object.updatedAtRemote = reader.readDateTime(offsets[13]);
  return object;
}

P _tripLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 5:
      return (reader.readDoubleOrNull(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    case 7:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 8:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 9:
      return (reader.readDoubleOrNull(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    case 11:
      return (reader.readString(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    case 13:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _tripLocalGetId(TripLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _tripLocalGetLinks(TripLocal object) {
  return [];
}

void _tripLocalAttach(IsarCollection<dynamic> col, Id id, TripLocal object) {
  object.id = id;
}

extension TripLocalByIndex on IsarCollection<TripLocal> {
  Future<TripLocal?> getByServerId(String serverId) {
    return getByIndex(r'serverId', [serverId]);
  }

  TripLocal? getByServerIdSync(String serverId) {
    return getByIndexSync(r'serverId', [serverId]);
  }

  Future<bool> deleteByServerId(String serverId) {
    return deleteByIndex(r'serverId', [serverId]);
  }

  bool deleteByServerIdSync(String serverId) {
    return deleteByIndexSync(r'serverId', [serverId]);
  }

  Future<List<TripLocal?>> getAllByServerId(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'serverId', values);
  }

  List<TripLocal?> getAllByServerIdSync(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'serverId', values);
  }

  Future<int> deleteAllByServerId(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'serverId', values);
  }

  int deleteAllByServerIdSync(List<String> serverIdValues) {
    final values = serverIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'serverId', values);
  }

  Future<Id> putByServerId(TripLocal object) {
    return putByIndex(r'serverId', object);
  }

  Id putByServerIdSync(TripLocal object, {bool saveLinks = true}) {
    return putByIndexSync(r'serverId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByServerId(List<TripLocal> objects) {
    return putAllByIndex(r'serverId', objects);
  }

  List<Id> putAllByServerIdSync(List<TripLocal> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'serverId', objects, saveLinks: saveLinks);
  }
}

extension TripLocalQueryWhereSort
    on QueryBuilder<TripLocal, TripLocal, QWhere> {
  QueryBuilder<TripLocal, TripLocal, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension TripLocalQueryWhere
    on QueryBuilder<TripLocal, TripLocal, QWhereClause> {
  QueryBuilder<TripLocal, TripLocal, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<TripLocal, TripLocal, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterWhereClause> idBetween(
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

  QueryBuilder<TripLocal, TripLocal, QAfterWhereClause> serverIdEqualTo(
      String serverId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'serverId',
        value: [serverId],
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterWhereClause> serverIdNotEqualTo(
      String serverId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [],
              upper: [serverId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [serverId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [serverId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'serverId',
              lower: [],
              upper: [serverId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension TripLocalQueryFilter
    on QueryBuilder<TripLocal, TripLocal, QFilterCondition> {
  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      createdAtRemoteEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      createdAtRemoteGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      createdAtRemoteLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      createdAtRemoteBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAtRemote',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'destinationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'destinationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'destinationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'destinationId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'destinationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'destinationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'destinationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'destinationId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'destinationId',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'destinationId',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'destinationLabelCached',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'destinationLabelCached',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'destinationLabelCached',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'destinationLabelCached',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'destinationLabelCached',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'destinationLabelCached',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'destinationLabelCached',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'destinationLabelCached',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'destinationLabelCached',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      destinationLabelCachedIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'destinationLabelCached',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      expectedArrivalAtRemoteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'expectedArrivalAtRemote',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      expectedArrivalAtRemoteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'expectedArrivalAtRemote',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      expectedArrivalAtRemoteEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'expectedArrivalAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      expectedArrivalAtRemoteGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'expectedArrivalAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      expectedArrivalAtRemoteLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'expectedArrivalAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      expectedArrivalAtRemoteBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'expectedArrivalAtRemote',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> idBetween(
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

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterAtUtcIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastGeofenceEnterAtUtc',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterAtUtcIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastGeofenceEnterAtUtc',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterAtUtcEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastGeofenceEnterAtUtc',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterAtUtcGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastGeofenceEnterAtUtc',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterAtUtcLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastGeofenceEnterAtUtc',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterAtUtcBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastGeofenceEnterAtUtc',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLatIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastGeofenceEnterLat',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLatIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastGeofenceEnterLat',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLatEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastGeofenceEnterLat',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLatGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastGeofenceEnterLat',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLatLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastGeofenceEnterLat',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLatBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastGeofenceEnterLat',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLngIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastGeofenceEnterLng',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLngIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastGeofenceEnterLng',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLngEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastGeofenceEnterLng',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLngGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastGeofenceEnterLng',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLngLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastGeofenceEnterLng',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastGeofenceEnterLngBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastGeofenceEnterLng',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastSyncedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastSyncedAt',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastSyncedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastSyncedAt',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> lastSyncedAtEqualTo(
      DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastSyncedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      lastSyncedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastSyncedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> lastSyncedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastSyncedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'localDisplayedEtaAt',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'localDisplayedEtaAt',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'localDisplayedEtaAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'localDisplayedEtaAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'localDisplayedEtaAt',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'localDisplayedEtaAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaMinutesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'localDisplayedEtaMinutes',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaMinutesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'localDisplayedEtaMinutes',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaMinutesEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'localDisplayedEtaMinutes',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaMinutesGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'localDisplayedEtaMinutes',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaMinutesLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'localDisplayedEtaMinutes',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      localDisplayedEtaMinutesBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'localDisplayedEtaMinutes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      marginMinutesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'marginMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      marginMinutesGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'marginMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      marginMinutesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'marginMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      marginMinutesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'marginMinutes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'serverId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'serverId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'serverId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> serverIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'serverId',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      serverIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'serverId',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition> statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      updatedAtRemoteEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      updatedAtRemoteGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      updatedAtRemoteLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAtRemote',
        value: value,
      ));
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterFilterCondition>
      updatedAtRemoteBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAtRemote',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension TripLocalQueryObject
    on QueryBuilder<TripLocal, TripLocal, QFilterCondition> {}

extension TripLocalQueryLinks
    on QueryBuilder<TripLocal, TripLocal, QFilterCondition> {}

extension TripLocalQuerySortBy on QueryBuilder<TripLocal, TripLocal, QSortBy> {
  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByCreatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByDestinationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationId', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByDestinationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationId', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByDestinationLabelCached() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationLabelCached', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByDestinationLabelCachedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationLabelCached', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByExpectedArrivalAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedArrivalAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByExpectedArrivalAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedArrivalAtRemote', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLastGeofenceEnterAtUtc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterAtUtc', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLastGeofenceEnterAtUtcDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterAtUtc', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLastGeofenceEnterLat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLat', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLastGeofenceEnterLatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLat', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLastGeofenceEnterLng() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLng', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLastGeofenceEnterLngDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLng', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByLastSyncedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByLocalDisplayedEtaAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaAt', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLocalDisplayedEtaAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaAt', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLocalDisplayedEtaMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaMinutes', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      sortByLocalDisplayedEtaMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaMinutes', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByMarginMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginMinutes', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByMarginMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginMinutes', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> sortByUpdatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.desc);
    });
  }
}

extension TripLocalQuerySortThenBy
    on QueryBuilder<TripLocal, TripLocal, QSortThenBy> {
  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByCreatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtRemote', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByDestinationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationId', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByDestinationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationId', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByDestinationLabelCached() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationLabelCached', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByDestinationLabelCachedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationLabelCached', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByExpectedArrivalAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedArrivalAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByExpectedArrivalAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expectedArrivalAtRemote', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLastGeofenceEnterAtUtc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterAtUtc', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLastGeofenceEnterAtUtcDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterAtUtc', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLastGeofenceEnterLat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLat', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLastGeofenceEnterLatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLat', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLastGeofenceEnterLng() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLng', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLastGeofenceEnterLngDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastGeofenceEnterLng', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByLastSyncedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncedAt', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByLocalDisplayedEtaAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaAt', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLocalDisplayedEtaAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaAt', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLocalDisplayedEtaMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaMinutes', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy>
      thenByLocalDisplayedEtaMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localDisplayedEtaMinutes', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByMarginMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginMinutes', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByMarginMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginMinutes', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'serverId', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.asc);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QAfterSortBy> thenByUpdatedAtRemoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtRemote', Sort.desc);
    });
  }
}

extension TripLocalQueryWhereDistinct
    on QueryBuilder<TripLocal, TripLocal, QDistinct> {
  QueryBuilder<TripLocal, TripLocal, QDistinct> distinctByCreatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAtRemote');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct> distinctByDestinationId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'destinationId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct>
      distinctByDestinationLabelCached({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'destinationLabelCached',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct>
      distinctByExpectedArrivalAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'expectedArrivalAtRemote');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct>
      distinctByLastGeofenceEnterAtUtc() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastGeofenceEnterAtUtc');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct>
      distinctByLastGeofenceEnterLat() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastGeofenceEnterLat');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct>
      distinctByLastGeofenceEnterLng() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastGeofenceEnterLng');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct> distinctByLastSyncedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSyncedAt');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct>
      distinctByLocalDisplayedEtaAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'localDisplayedEtaAt');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct>
      distinctByLocalDisplayedEtaMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'localDisplayedEtaMinutes');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct> distinctByMarginMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'marginMinutes');
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct> distinctByServerId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'serverId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct> distinctByStatus(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<TripLocal, TripLocal, QDistinct> distinctByUpdatedAtRemote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAtRemote');
    });
  }
}

extension TripLocalQueryProperty
    on QueryBuilder<TripLocal, TripLocal, QQueryProperty> {
  QueryBuilder<TripLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<TripLocal, DateTime, QQueryOperations>
      createdAtRemoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAtRemote');
    });
  }

  QueryBuilder<TripLocal, String, QQueryOperations> destinationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'destinationId');
    });
  }

  QueryBuilder<TripLocal, String, QQueryOperations>
      destinationLabelCachedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'destinationLabelCached');
    });
  }

  QueryBuilder<TripLocal, DateTime?, QQueryOperations>
      expectedArrivalAtRemoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'expectedArrivalAtRemote');
    });
  }

  QueryBuilder<TripLocal, DateTime?, QQueryOperations>
      lastGeofenceEnterAtUtcProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastGeofenceEnterAtUtc');
    });
  }

  QueryBuilder<TripLocal, double?, QQueryOperations>
      lastGeofenceEnterLatProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastGeofenceEnterLat');
    });
  }

  QueryBuilder<TripLocal, double?, QQueryOperations>
      lastGeofenceEnterLngProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastGeofenceEnterLng');
    });
  }

  QueryBuilder<TripLocal, DateTime?, QQueryOperations> lastSyncedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSyncedAt');
    });
  }

  QueryBuilder<TripLocal, DateTime?, QQueryOperations>
      localDisplayedEtaAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'localDisplayedEtaAt');
    });
  }

  QueryBuilder<TripLocal, double?, QQueryOperations>
      localDisplayedEtaMinutesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'localDisplayedEtaMinutes');
    });
  }

  QueryBuilder<TripLocal, int, QQueryOperations> marginMinutesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'marginMinutes');
    });
  }

  QueryBuilder<TripLocal, String, QQueryOperations> serverIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'serverId');
    });
  }

  QueryBuilder<TripLocal, String, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<TripLocal, DateTime, QQueryOperations>
      updatedAtRemoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAtRemote');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetAppSettingsLocalCollection on Isar {
  IsarCollection<AppSettingsLocal> get appSettingsLocals => this.collection();
}

const AppSettingsLocalSchema = CollectionSchema(
  name: r'AppSettingsLocal',
  id: -1435930688633106090,
  properties: {
    r'key': PropertySchema(
      id: 0,
      name: r'key',
      type: IsarType.string,
    ),
    r'permissionsOnboardingDone': PropertySchema(
      id: 1,
      name: r'permissionsOnboardingDone',
      type: IsarType.bool,
    )
  },
  estimateSize: _appSettingsLocalEstimateSize,
  serialize: _appSettingsLocalSerialize,
  deserialize: _appSettingsLocalDeserialize,
  deserializeProp: _appSettingsLocalDeserializeProp,
  idName: r'id',
  indexes: {
    r'key': IndexSchema(
      id: -4906094122524121629,
      name: r'key',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'key',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _appSettingsLocalGetId,
  getLinks: _appSettingsLocalGetLinks,
  attach: _appSettingsLocalAttach,
  version: '3.1.0+1',
);

int _appSettingsLocalEstimateSize(
  AppSettingsLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.key.length * 3;
  return bytesCount;
}

void _appSettingsLocalSerialize(
  AppSettingsLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.key);
  writer.writeBool(offsets[1], object.permissionsOnboardingDone);
}

AppSettingsLocal _appSettingsLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AppSettingsLocal();
  object.id = id;
  object.key = reader.readString(offsets[0]);
  object.permissionsOnboardingDone = reader.readBool(offsets[1]);
  return object;
}

P _appSettingsLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _appSettingsLocalGetId(AppSettingsLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _appSettingsLocalGetLinks(AppSettingsLocal object) {
  return [];
}

void _appSettingsLocalAttach(
    IsarCollection<dynamic> col, Id id, AppSettingsLocal object) {
  object.id = id;
}

extension AppSettingsLocalByIndex on IsarCollection<AppSettingsLocal> {
  Future<AppSettingsLocal?> getByKey(String key) {
    return getByIndex(r'key', [key]);
  }

  AppSettingsLocal? getByKeySync(String key) {
    return getByIndexSync(r'key', [key]);
  }

  Future<bool> deleteByKey(String key) {
    return deleteByIndex(r'key', [key]);
  }

  bool deleteByKeySync(String key) {
    return deleteByIndexSync(r'key', [key]);
  }

  Future<List<AppSettingsLocal?>> getAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndex(r'key', values);
  }

  List<AppSettingsLocal?> getAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'key', values);
  }

  Future<int> deleteAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'key', values);
  }

  int deleteAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'key', values);
  }

  Future<Id> putByKey(AppSettingsLocal object) {
    return putByIndex(r'key', object);
  }

  Id putByKeySync(AppSettingsLocal object, {bool saveLinks = true}) {
    return putByIndexSync(r'key', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByKey(List<AppSettingsLocal> objects) {
    return putAllByIndex(r'key', objects);
  }

  List<Id> putAllByKeySync(List<AppSettingsLocal> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'key', objects, saveLinks: saveLinks);
  }
}

extension AppSettingsLocalQueryWhereSort
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QWhere> {
  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension AppSettingsLocalQueryWhere
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QWhereClause> {
  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhereClause> idBetween(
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

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhereClause>
      keyEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'key',
        value: [key],
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterWhereClause>
      keyNotEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'key',
              lower: [],
              upper: [key],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'key',
              lower: [key],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'key',
              lower: [key],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'key',
              lower: [],
              upper: [key],
              includeUpper: false,
            ));
      }
    });
  }
}

extension AppSettingsLocalQueryFilter
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QFilterCondition> {
  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'key',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'key',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'key',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'key',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'key',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'key',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'key',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'key',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'key',
        value: '',
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      keyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'key',
        value: '',
      ));
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterFilterCondition>
      permissionsOnboardingDoneEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'permissionsOnboardingDone',
        value: value,
      ));
    });
  }
}

extension AppSettingsLocalQueryObject
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QFilterCondition> {}

extension AppSettingsLocalQueryLinks
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QFilterCondition> {}

extension AppSettingsLocalQuerySortBy
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QSortBy> {
  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy> sortByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy>
      sortByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy>
      sortByPermissionsOnboardingDone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permissionsOnboardingDone', Sort.asc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy>
      sortByPermissionsOnboardingDoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permissionsOnboardingDone', Sort.desc);
    });
  }
}

extension AppSettingsLocalQuerySortThenBy
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QSortThenBy> {
  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy> thenByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy>
      thenByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy>
      thenByPermissionsOnboardingDone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permissionsOnboardingDone', Sort.asc);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QAfterSortBy>
      thenByPermissionsOnboardingDoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'permissionsOnboardingDone', Sort.desc);
    });
  }
}

extension AppSettingsLocalQueryWhereDistinct
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QDistinct> {
  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QDistinct> distinctByKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'key', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AppSettingsLocal, AppSettingsLocal, QDistinct>
      distinctByPermissionsOnboardingDone() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'permissionsOnboardingDone');
    });
  }
}

extension AppSettingsLocalQueryProperty
    on QueryBuilder<AppSettingsLocal, AppSettingsLocal, QQueryProperty> {
  QueryBuilder<AppSettingsLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AppSettingsLocal, String, QQueryOperations> keyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'key');
    });
  }

  QueryBuilder<AppSettingsLocal, bool, QQueryOperations>
      permissionsOnboardingDoneProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'permissionsOnboardingDone');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPendingApiActionLocalCollection on Isar {
  IsarCollection<PendingApiActionLocal> get pendingApiActionLocals =>
      this.collection();
}

const PendingApiActionLocalSchema = CollectionSchema(
  name: r'PendingApiActionLocal',
  id: 4655867414568422415,
  properties: {
    r'actionKind': PropertySchema(
      id: 0,
      name: r'actionKind',
      type: IsarType.string,
    ),
    r'attemptCount': PropertySchema(
      id: 1,
      name: r'attemptCount',
      type: IsarType.long,
    ),
    r'createdAtUtc': PropertySchema(
      id: 2,
      name: r'createdAtUtc',
      type: IsarType.dateTime,
    ),
    r'lastError': PropertySchema(
      id: 3,
      name: r'lastError',
      type: IsarType.string,
    ),
    r'tripServerId': PropertySchema(
      id: 4,
      name: r'tripServerId',
      type: IsarType.string,
    )
  },
  estimateSize: _pendingApiActionLocalEstimateSize,
  serialize: _pendingApiActionLocalSerialize,
  deserialize: _pendingApiActionLocalDeserialize,
  deserializeProp: _pendingApiActionLocalDeserializeProp,
  idName: r'id',
  indexes: {
    r'tripServerId': IndexSchema(
      id: 4246779108816993494,
      name: r'tripServerId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'tripServerId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _pendingApiActionLocalGetId,
  getLinks: _pendingApiActionLocalGetLinks,
  attach: _pendingApiActionLocalAttach,
  version: '3.1.0+1',
);

int _pendingApiActionLocalEstimateSize(
  PendingApiActionLocal object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.actionKind.length * 3;
  {
    final value = object.lastError;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.tripServerId.length * 3;
  return bytesCount;
}

void _pendingApiActionLocalSerialize(
  PendingApiActionLocal object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.actionKind);
  writer.writeLong(offsets[1], object.attemptCount);
  writer.writeDateTime(offsets[2], object.createdAtUtc);
  writer.writeString(offsets[3], object.lastError);
  writer.writeString(offsets[4], object.tripServerId);
}

PendingApiActionLocal _pendingApiActionLocalDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PendingApiActionLocal();
  object.actionKind = reader.readString(offsets[0]);
  object.attemptCount = reader.readLong(offsets[1]);
  object.createdAtUtc = reader.readDateTime(offsets[2]);
  object.id = id;
  object.lastError = reader.readStringOrNull(offsets[3]);
  object.tripServerId = reader.readString(offsets[4]);
  return object;
}

P _pendingApiActionLocalDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _pendingApiActionLocalGetId(PendingApiActionLocal object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _pendingApiActionLocalGetLinks(
    PendingApiActionLocal object) {
  return [];
}

void _pendingApiActionLocalAttach(
    IsarCollection<dynamic> col, Id id, PendingApiActionLocal object) {
  object.id = id;
}

extension PendingApiActionLocalQueryWhereSort
    on QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QWhere> {
  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PendingApiActionLocalQueryWhere on QueryBuilder<PendingApiActionLocal,
    PendingApiActionLocal, QWhereClause> {
  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhereClause>
      idBetween(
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

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhereClause>
      tripServerIdEqualTo(String tripServerId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'tripServerId',
        value: [tripServerId],
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterWhereClause>
      tripServerIdNotEqualTo(String tripServerId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'tripServerId',
              lower: [],
              upper: [tripServerId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'tripServerId',
              lower: [tripServerId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'tripServerId',
              lower: [tripServerId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'tripServerId',
              lower: [],
              upper: [tripServerId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension PendingApiActionLocalQueryFilter on QueryBuilder<
    PendingApiActionLocal, PendingApiActionLocal, QFilterCondition> {
  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actionKind',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'actionKind',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'actionKind',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'actionKind',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'actionKind',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'actionKind',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
          QAfterFilterCondition>
      actionKindContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'actionKind',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
          QAfterFilterCondition>
      actionKindMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'actionKind',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'actionKind',
        value: '',
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> actionKindIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'actionKind',
        value: '',
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> attemptCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'attemptCount',
        value: value,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> attemptCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'attemptCount',
        value: value,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> attemptCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'attemptCount',
        value: value,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> attemptCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'attemptCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> createdAtUtcEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAtUtc',
        value: value,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> createdAtUtcGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAtUtc',
        value: value,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> createdAtUtcLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAtUtc',
        value: value,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> createdAtUtcBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAtUtc',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> idLessThan(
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

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> idBetween(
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

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastError',
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastError',
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastError',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'lastError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'lastError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
          QAfterFilterCondition>
      lastErrorContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'lastError',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
          QAfterFilterCondition>
      lastErrorMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'lastError',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastError',
        value: '',
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> lastErrorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'lastError',
        value: '',
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tripServerId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tripServerId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tripServerId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tripServerId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tripServerId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tripServerId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
          QAfterFilterCondition>
      tripServerIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tripServerId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
          QAfterFilterCondition>
      tripServerIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tripServerId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tripServerId',
        value: '',
      ));
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal,
      QAfterFilterCondition> tripServerIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tripServerId',
        value: '',
      ));
    });
  }
}

extension PendingApiActionLocalQueryObject on QueryBuilder<
    PendingApiActionLocal, PendingApiActionLocal, QFilterCondition> {}

extension PendingApiActionLocalQueryLinks on QueryBuilder<PendingApiActionLocal,
    PendingApiActionLocal, QFilterCondition> {}

extension PendingApiActionLocalQuerySortBy
    on QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QSortBy> {
  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByActionKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionKind', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByActionKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionKind', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByAttemptCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByAttemptCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByCreatedAtUtc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtUtc', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByCreatedAtUtcDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtUtc', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByLastError() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastError', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByLastErrorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastError', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByTripServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tripServerId', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      sortByTripServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tripServerId', Sort.desc);
    });
  }
}

extension PendingApiActionLocalQuerySortThenBy
    on QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QSortThenBy> {
  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByActionKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionKind', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByActionKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionKind', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByAttemptCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByAttemptCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attemptCount', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByCreatedAtUtc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtUtc', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByCreatedAtUtcDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAtUtc', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByLastError() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastError', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByLastErrorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastError', Sort.desc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByTripServerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tripServerId', Sort.asc);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QAfterSortBy>
      thenByTripServerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tripServerId', Sort.desc);
    });
  }
}

extension PendingApiActionLocalQueryWhereDistinct
    on QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QDistinct> {
  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QDistinct>
      distinctByActionKind({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actionKind', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QDistinct>
      distinctByAttemptCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'attemptCount');
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QDistinct>
      distinctByCreatedAtUtc() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAtUtc');
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QDistinct>
      distinctByLastError({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastError', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingApiActionLocal, PendingApiActionLocal, QDistinct>
      distinctByTripServerId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tripServerId', caseSensitive: caseSensitive);
    });
  }
}

extension PendingApiActionLocalQueryProperty on QueryBuilder<
    PendingApiActionLocal, PendingApiActionLocal, QQueryProperty> {
  QueryBuilder<PendingApiActionLocal, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PendingApiActionLocal, String, QQueryOperations>
      actionKindProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actionKind');
    });
  }

  QueryBuilder<PendingApiActionLocal, int, QQueryOperations>
      attemptCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'attemptCount');
    });
  }

  QueryBuilder<PendingApiActionLocal, DateTime, QQueryOperations>
      createdAtUtcProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAtUtc');
    });
  }

  QueryBuilder<PendingApiActionLocal, String?, QQueryOperations>
      lastErrorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastError');
    });
  }

  QueryBuilder<PendingApiActionLocal, String, QQueryOperations>
      tripServerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tripServerId');
    });
  }
}
