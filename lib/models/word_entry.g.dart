// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word_entry.dart';

// **************************************************************************
// _IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

extension GetWordEntryCollection on Isar {
  IsarCollection<int, WordEntry> get wordEntrys => this.collection();
}

const WordEntrySchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'WordEntry',
    idName: 'id',
    embedded: false,
    properties: [
      IsarPropertySchema(
        name: 'entri',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'idKamus',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'homonimKe',
        type: IsarType.long,
      ),
      IsarPropertySchema(
        name: 'dialek',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'kelasKata',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'definisi',
        type: IsarType.objectList,
        target: 'Definisi',
      ),
      IsarPropertySchema(
        name: 'subEntri',
        type: IsarType.objectList,
        target: 'SubEntri',
      ),
      IsarPropertySchema(
        name: 'isFavorite',
        type: IsarType.bool,
      ),
    ],
    indexes: [
      IsarIndexSchema(
        name: 'entri',
        properties: [
          "entri",
        ],
        unique: false,
        hash: false,
      ),
    ],
  ),
  converter: IsarObjectConverter<int, WordEntry>(
    serialize: serializeWordEntry,
    deserialize: deserializeWordEntry,
    deserializeProperty: deserializeWordEntryProp,
  ),
  embeddedSchemas: [DefinisiSchema, ContohPenggunaanSchema, SubEntriSchema],
);

@isarProtected
int serializeWordEntry(IsarWriter writer, WordEntry object) {
  IsarCore.writeString(writer, 1, object.entri);
  {
    final value = object.idKamus;
    if (value == null) {
      IsarCore.writeNull(writer, 2);
    } else {
      IsarCore.writeString(writer, 2, value);
    }
  }
  IsarCore.writeLong(writer, 3, object.homonimKe ?? -9223372036854775808);
  IsarCore.writeString(writer, 4, object.dialek);
  IsarCore.writeString(writer, 5, object.kelasKata);
  {
    final list = object.definisi;
    final listWriter = IsarCore.beginList(writer, 6, list.length);
    for (var i = 0; i < list.length; i++) {
      {
        final value = list[i];
        final objectWriter = IsarCore.beginObject(listWriter, i);
        serializeDefinisi(objectWriter, value);
        IsarCore.endObject(listWriter, objectWriter);
      }
    }
    IsarCore.endList(writer, listWriter);
  }
  {
    final list = object.subEntri;
    final listWriter = IsarCore.beginList(writer, 7, list.length);
    for (var i = 0; i < list.length; i++) {
      {
        final value = list[i];
        final objectWriter = IsarCore.beginObject(listWriter, i);
        serializeSubEntri(objectWriter, value);
        IsarCore.endObject(listWriter, objectWriter);
      }
    }
    IsarCore.endList(writer, listWriter);
  }
  IsarCore.writeBool(writer, 8, object.isFavorite);
  return object.id;
}

@isarProtected
WordEntry deserializeWordEntry(IsarReader reader) {
  final int _id;
  _id = IsarCore.readId(reader);
  final object = WordEntry(
    id: _id,
  );
  object.entri = IsarCore.readString(reader, 1) ?? '';
  object.idKamus = IsarCore.readString(reader, 2);
  {
    final value = IsarCore.readLong(reader, 3);
    if (value == -9223372036854775808) {
      object.homonimKe = null;
    } else {
      object.homonimKe = value;
    }
  }
  object.dialek = IsarCore.readString(reader, 4) ?? '';
  object.kelasKata = IsarCore.readString(reader, 5) ?? '';
  {
    final length = IsarCore.readList(reader, 6, IsarCore.readerPtrPtr);
    {
      final reader = IsarCore.readerPtr;
      if (reader.isNull) {
        object.definisi = const <Definisi>[];
      } else {
        final list = List<Definisi>.filled(length, Definisi(), growable: true);
        for (var i = 0; i < length; i++) {
          {
            final objectReader = IsarCore.readObject(reader, i);
            if (objectReader.isNull) {
              list[i] = Definisi();
            } else {
              final embedded = deserializeDefinisi(objectReader);
              IsarCore.freeReader(objectReader);
              list[i] = embedded;
            }
          }
        }
        IsarCore.freeReader(reader);
        object.definisi = list;
      }
    }
  }
  {
    final length = IsarCore.readList(reader, 7, IsarCore.readerPtrPtr);
    {
      final reader = IsarCore.readerPtr;
      if (reader.isNull) {
        object.subEntri = const <SubEntri>[];
      } else {
        final list = List<SubEntri>.filled(length, SubEntri(), growable: true);
        for (var i = 0; i < length; i++) {
          {
            final objectReader = IsarCore.readObject(reader, i);
            if (objectReader.isNull) {
              list[i] = SubEntri();
            } else {
              final embedded = deserializeSubEntri(objectReader);
              IsarCore.freeReader(objectReader);
              list[i] = embedded;
            }
          }
        }
        IsarCore.freeReader(reader);
        object.subEntri = list;
      }
    }
  }
  object.isFavorite = IsarCore.readBool(reader, 8);
  return object;
}

@isarProtected
dynamic deserializeWordEntryProp(IsarReader reader, int property) {
  switch (property) {
    case 0:
      return IsarCore.readId(reader);
    case 1:
      return IsarCore.readString(reader, 1) ?? '';
    case 2:
      return IsarCore.readString(reader, 2);
    case 3:
      {
        final value = IsarCore.readLong(reader, 3);
        if (value == -9223372036854775808) {
          return null;
        } else {
          return value;
        }
      }
    case 4:
      return IsarCore.readString(reader, 4) ?? '';
    case 5:
      return IsarCore.readString(reader, 5) ?? '';
    case 6:
      {
        final length = IsarCore.readList(reader, 6, IsarCore.readerPtrPtr);
        {
          final reader = IsarCore.readerPtr;
          if (reader.isNull) {
            return const <Definisi>[];
          } else {
            final list =
                List<Definisi>.filled(length, Definisi(), growable: true);
            for (var i = 0; i < length; i++) {
              {
                final objectReader = IsarCore.readObject(reader, i);
                if (objectReader.isNull) {
                  list[i] = Definisi();
                } else {
                  final embedded = deserializeDefinisi(objectReader);
                  IsarCore.freeReader(objectReader);
                  list[i] = embedded;
                }
              }
            }
            IsarCore.freeReader(reader);
            return list;
          }
        }
      }
    case 7:
      {
        final length = IsarCore.readList(reader, 7, IsarCore.readerPtrPtr);
        {
          final reader = IsarCore.readerPtr;
          if (reader.isNull) {
            return const <SubEntri>[];
          } else {
            final list =
                List<SubEntri>.filled(length, SubEntri(), growable: true);
            for (var i = 0; i < length; i++) {
              {
                final objectReader = IsarCore.readObject(reader, i);
                if (objectReader.isNull) {
                  list[i] = SubEntri();
                } else {
                  final embedded = deserializeSubEntri(objectReader);
                  IsarCore.freeReader(objectReader);
                  list[i] = embedded;
                }
              }
            }
            IsarCore.freeReader(reader);
            return list;
          }
        }
      }
    case 8:
      return IsarCore.readBool(reader, 8);
    default:
      throw ArgumentError('Unknown property: $property');
  }
}

sealed class _WordEntryUpdate {
  bool call({
    required int id,
    String? entri,
    String? idKamus,
    int? homonimKe,
    String? dialek,
    String? kelasKata,
    bool? isFavorite,
  });
}

class _WordEntryUpdateImpl implements _WordEntryUpdate {
  const _WordEntryUpdateImpl(this.collection);

  final IsarCollection<int, WordEntry> collection;

  @override
  bool call({
    required int id,
    Object? entri = ignore,
    Object? idKamus = ignore,
    Object? homonimKe = ignore,
    Object? dialek = ignore,
    Object? kelasKata = ignore,
    Object? isFavorite = ignore,
  }) {
    return collection.updateProperties([
          id
        ], {
          if (entri != ignore) 1: entri as String?,
          if (idKamus != ignore) 2: idKamus as String?,
          if (homonimKe != ignore) 3: homonimKe as int?,
          if (dialek != ignore) 4: dialek as String?,
          if (kelasKata != ignore) 5: kelasKata as String?,
          if (isFavorite != ignore) 8: isFavorite as bool?,
        }) >
        0;
  }
}

sealed class _WordEntryUpdateAll {
  int call({
    required List<int> id,
    String? entri,
    String? idKamus,
    int? homonimKe,
    String? dialek,
    String? kelasKata,
    bool? isFavorite,
  });
}

class _WordEntryUpdateAllImpl implements _WordEntryUpdateAll {
  const _WordEntryUpdateAllImpl(this.collection);

  final IsarCollection<int, WordEntry> collection;

  @override
  int call({
    required List<int> id,
    Object? entri = ignore,
    Object? idKamus = ignore,
    Object? homonimKe = ignore,
    Object? dialek = ignore,
    Object? kelasKata = ignore,
    Object? isFavorite = ignore,
  }) {
    return collection.updateProperties(id, {
      if (entri != ignore) 1: entri as String?,
      if (idKamus != ignore) 2: idKamus as String?,
      if (homonimKe != ignore) 3: homonimKe as int?,
      if (dialek != ignore) 4: dialek as String?,
      if (kelasKata != ignore) 5: kelasKata as String?,
      if (isFavorite != ignore) 8: isFavorite as bool?,
    });
  }
}

extension WordEntryUpdate on IsarCollection<int, WordEntry> {
  _WordEntryUpdate get update => _WordEntryUpdateImpl(this);

  _WordEntryUpdateAll get updateAll => _WordEntryUpdateAllImpl(this);
}

sealed class _WordEntryQueryUpdate {
  int call({
    String? entri,
    String? idKamus,
    int? homonimKe,
    String? dialek,
    String? kelasKata,
    bool? isFavorite,
  });
}

class _WordEntryQueryUpdateImpl implements _WordEntryQueryUpdate {
  const _WordEntryQueryUpdateImpl(this.query, {this.limit});

  final IsarQuery<WordEntry> query;
  final int? limit;

  @override
  int call({
    Object? entri = ignore,
    Object? idKamus = ignore,
    Object? homonimKe = ignore,
    Object? dialek = ignore,
    Object? kelasKata = ignore,
    Object? isFavorite = ignore,
  }) {
    return query.updateProperties(limit: limit, {
      if (entri != ignore) 1: entri as String?,
      if (idKamus != ignore) 2: idKamus as String?,
      if (homonimKe != ignore) 3: homonimKe as int?,
      if (dialek != ignore) 4: dialek as String?,
      if (kelasKata != ignore) 5: kelasKata as String?,
      if (isFavorite != ignore) 8: isFavorite as bool?,
    });
  }
}

extension WordEntryQueryUpdate on IsarQuery<WordEntry> {
  _WordEntryQueryUpdate get updateFirst =>
      _WordEntryQueryUpdateImpl(this, limit: 1);

  _WordEntryQueryUpdate get updateAll => _WordEntryQueryUpdateImpl(this);
}

class _WordEntryQueryBuilderUpdateImpl implements _WordEntryQueryUpdate {
  const _WordEntryQueryBuilderUpdateImpl(this.query, {this.limit});

  final QueryBuilder<WordEntry, WordEntry, QOperations> query;
  final int? limit;

  @override
  int call({
    Object? entri = ignore,
    Object? idKamus = ignore,
    Object? homonimKe = ignore,
    Object? dialek = ignore,
    Object? kelasKata = ignore,
    Object? isFavorite = ignore,
  }) {
    final q = query.build();
    try {
      return q.updateProperties(limit: limit, {
        if (entri != ignore) 1: entri as String?,
        if (idKamus != ignore) 2: idKamus as String?,
        if (homonimKe != ignore) 3: homonimKe as int?,
        if (dialek != ignore) 4: dialek as String?,
        if (kelasKata != ignore) 5: kelasKata as String?,
        if (isFavorite != ignore) 8: isFavorite as bool?,
      });
    } finally {
      q.close();
    }
  }
}

extension WordEntryQueryBuilderUpdate
    on QueryBuilder<WordEntry, WordEntry, QOperations> {
  _WordEntryQueryUpdate get updateFirst =>
      _WordEntryQueryBuilderUpdateImpl(this, limit: 1);

  _WordEntryQueryUpdate get updateAll => _WordEntryQueryBuilderUpdateImpl(this);
}

extension WordEntryQueryFilter
    on QueryBuilder<WordEntry, WordEntry, QFilterCondition> {
  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idGreaterThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      idGreaterThanOrEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idLessThan(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idLessThanOrEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 0,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idBetween(
    int lower,
    int upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 0,
          lower: lower,
          upper: upper,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      entriGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      entriLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 1,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 1,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> entriIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusGreaterThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      idKamusGreaterThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusLessThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      idKamusLessThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusBetween(
    String? lower,
    String? upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 2,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 2,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> idKamusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 2,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      idKamusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 2,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> homonimKeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 3));
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      homonimKeIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 3));
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> homonimKeEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 3,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      homonimKeGreaterThan(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 3,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      homonimKeGreaterThanOrEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 3,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> homonimKeLessThan(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 3,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      homonimKeLessThanOrEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 3,
          value: value,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> homonimKeBetween(
    int? lower,
    int? upper,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 3,
          lower: lower,
          upper: upper,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      dialekGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      dialekLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 4,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 4,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 4,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 4,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> dialekIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 4,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      kelasKataGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      kelasKataGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      kelasKataLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 5,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 5,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 5,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> kelasKataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 5,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      kelasKataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 5,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> definisiIsEmpty() {
    return not().definisiIsNotEmpty();
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      definisiIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterOrEqualCondition(property: 6, value: null),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> subEntriIsEmpty() {
    return not().subEntriIsNotEmpty();
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition>
      subEntriIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterOrEqualCondition(property: 7, value: null),
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterFilterCondition> isFavoriteEqualTo(
    bool value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 8,
          value: value,
        ),
      );
    });
  }
}

extension WordEntryQueryObject
    on QueryBuilder<WordEntry, WordEntry, QFilterCondition> {}

extension WordEntryQuerySortBy on QueryBuilder<WordEntry, WordEntry, QSortBy> {
  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByEntri(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        1,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByEntriDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        1,
        sort: Sort.desc,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByIdKamus(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        2,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByIdKamusDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        2,
        sort: Sort.desc,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByHomonimKe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByHomonimKeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByDialek(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        4,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByDialekDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        4,
        sort: Sort.desc,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByKelasKata(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        5,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByKelasKataDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(
        5,
        sort: Sort.desc,
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> sortByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }
}

extension WordEntryQuerySortThenBy
    on QueryBuilder<WordEntry, WordEntry, QSortThenBy> {
  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(0, sort: Sort.desc);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByEntri(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByEntriDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(1, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByIdKamus(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByIdKamusDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(2, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByHomonimKe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByHomonimKeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(3, sort: Sort.desc);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByDialek(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByDialekDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(4, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByKelasKata(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByKelasKataDesc(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(5, sort: Sort.desc, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterSortBy> thenByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(8, sort: Sort.desc);
    });
  }
}

extension WordEntryQueryWhereDistinct
    on QueryBuilder<WordEntry, WordEntry, QDistinct> {
  QueryBuilder<WordEntry, WordEntry, QAfterDistinct> distinctByEntri(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(1, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterDistinct> distinctByIdKamus(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(2, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterDistinct> distinctByHomonimKe() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(3);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterDistinct> distinctByDialek(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(4, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterDistinct> distinctByKelasKata(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(5, caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WordEntry, WordEntry, QAfterDistinct> distinctByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(8);
    });
  }
}

extension WordEntryQueryProperty1
    on QueryBuilder<WordEntry, WordEntry, QProperty> {
  QueryBuilder<WordEntry, int, QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<WordEntry, String, QAfterProperty> entriProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<WordEntry, String?, QAfterProperty> idKamusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<WordEntry, int?, QAfterProperty> homonimKeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<WordEntry, String, QAfterProperty> dialekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<WordEntry, String, QAfterProperty> kelasKataProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<WordEntry, List<Definisi>, QAfterProperty> definisiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<WordEntry, List<SubEntri>, QAfterProperty> subEntriProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<WordEntry, bool, QAfterProperty> isFavoriteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }
}

extension WordEntryQueryProperty2<R>
    on QueryBuilder<WordEntry, R, QAfterProperty> {
  QueryBuilder<WordEntry, (R, int), QAfterProperty> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<WordEntry, (R, String), QAfterProperty> entriProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<WordEntry, (R, String?), QAfterProperty> idKamusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<WordEntry, (R, int?), QAfterProperty> homonimKeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<WordEntry, (R, String), QAfterProperty> dialekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<WordEntry, (R, String), QAfterProperty> kelasKataProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<WordEntry, (R, List<Definisi>), QAfterProperty>
      definisiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<WordEntry, (R, List<SubEntri>), QAfterProperty>
      subEntriProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<WordEntry, (R, bool), QAfterProperty> isFavoriteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }
}

extension WordEntryQueryProperty3<R1, R2>
    on QueryBuilder<WordEntry, (R1, R2), QAfterProperty> {
  QueryBuilder<WordEntry, (R1, R2, int), QOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(0);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, String), QOperations> entriProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(1);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, String?), QOperations> idKamusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(2);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, int?), QOperations> homonimKeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(3);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, String), QOperations> dialekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(4);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, String), QOperations> kelasKataProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(5);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, List<Definisi>), QOperations>
      definisiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(6);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, List<SubEntri>), QOperations>
      subEntriProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(7);
    });
  }

  QueryBuilder<WordEntry, (R1, R2, bool), QOperations> isFavoriteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addProperty(8);
    });
  }
}

// **************************************************************************
// _IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

const DefinisiSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'Definisi',
    embedded: true,
    properties: [
      IsarPropertySchema(
        name: 'arti',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'contohPenggunaan',
        type: IsarType.object,
        target: 'ContohPenggunaan',
      ),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<void, Definisi>(
    serialize: serializeDefinisi,
    deserialize: deserializeDefinisi,
  ),
);

@isarProtected
int serializeDefinisi(IsarWriter writer, Definisi object) {
  IsarCore.writeString(writer, 1, object.arti);
  {
    final value = object.contohPenggunaan;
    if (value == null) {
      IsarCore.writeNull(writer, 2);
    } else {
      final objectWriter = IsarCore.beginObject(writer, 2);
      serializeContohPenggunaan(objectWriter, value);
      IsarCore.endObject(writer, objectWriter);
    }
  }
  return 0;
}

@isarProtected
Definisi deserializeDefinisi(IsarReader reader) {
  final object = Definisi();
  object.arti = IsarCore.readString(reader, 1) ?? '';
  {
    final objectReader = IsarCore.readObject(reader, 2);
    if (objectReader.isNull) {
      object.contohPenggunaan = null;
    } else {
      final embedded = deserializeContohPenggunaan(objectReader);
      IsarCore.freeReader(objectReader);
      object.contohPenggunaan = embedded;
    }
  }
  return object;
}

extension DefinisiQueryFilter
    on QueryBuilder<Definisi, Definisi, QFilterCondition> {
  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition>
      artiGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 1,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 1,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> artiIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition>
      contohPenggunaanIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<Definisi, Definisi, QAfterFilterCondition>
      contohPenggunaanIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }
}

extension DefinisiQueryObject
    on QueryBuilder<Definisi, Definisi, QFilterCondition> {
  QueryBuilder<Definisi, Definisi, QAfterFilterCondition> contohPenggunaan(
      FilterQuery<ContohPenggunaan> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, 2);
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

const ContohPenggunaanSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'ContohPenggunaan',
    embedded: true,
    properties: [
      IsarPropertySchema(
        name: 'kalimatBiak',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'terjemahanIndonesia',
        type: IsarType.string,
      ),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<void, ContohPenggunaan>(
    serialize: serializeContohPenggunaan,
    deserialize: deserializeContohPenggunaan,
  ),
);

@isarProtected
int serializeContohPenggunaan(IsarWriter writer, ContohPenggunaan object) {
  {
    final value = object.kalimatBiak;
    if (value == null) {
      IsarCore.writeNull(writer, 1);
    } else {
      IsarCore.writeString(writer, 1, value);
    }
  }
  {
    final value = object.terjemahanIndonesia;
    if (value == null) {
      IsarCore.writeNull(writer, 2);
    } else {
      IsarCore.writeString(writer, 2, value);
    }
  }
  return 0;
}

@isarProtected
ContohPenggunaan deserializeContohPenggunaan(IsarReader reader) {
  final object = ContohPenggunaan();
  object.kalimatBiak = IsarCore.readString(reader, 1);
  object.terjemahanIndonesia = IsarCore.readString(reader, 2);
  return object;
}

extension ContohPenggunaanQueryFilter
    on QueryBuilder<ContohPenggunaan, ContohPenggunaan, QFilterCondition> {
  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 1));
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 1));
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakGreaterThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakGreaterThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakLessThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakLessThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakBetween(
    String? lower,
    String? upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 1,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 1,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      kalimatBiakIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaGreaterThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaGreaterThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaLessThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaLessThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaBetween(
    String? lower,
    String? upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 2,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 2,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 2,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<ContohPenggunaan, ContohPenggunaan, QAfterFilterCondition>
      terjemahanIndonesiaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 2,
          value: '',
        ),
      );
    });
  }
}

extension ContohPenggunaanQueryObject
    on QueryBuilder<ContohPenggunaan, ContohPenggunaan, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, invalid_use_of_protected_member, lines_longer_than_80_chars, constant_identifier_names, avoid_js_rounded_ints, no_leading_underscores_for_local_identifiers, require_trailing_commas, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_in_if_null_operators, library_private_types_in_public_api, prefer_const_constructors
// ignore_for_file: type=lint

const SubEntriSchema = IsarGeneratedSchema(
  schema: IsarSchema(
    name: 'SubEntri',
    embedded: true,
    properties: [
      IsarPropertySchema(
        name: 'frasa',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'kelasKata',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'arti',
        type: IsarType.string,
      ),
      IsarPropertySchema(
        name: 'contohPenggunaan',
        type: IsarType.object,
        target: 'ContohPenggunaan',
      ),
    ],
    indexes: [],
  ),
  converter: IsarObjectConverter<void, SubEntri>(
    serialize: serializeSubEntri,
    deserialize: deserializeSubEntri,
  ),
);

@isarProtected
int serializeSubEntri(IsarWriter writer, SubEntri object) {
  IsarCore.writeString(writer, 1, object.frasa);
  {
    final value = object.kelasKata;
    if (value == null) {
      IsarCore.writeNull(writer, 2);
    } else {
      IsarCore.writeString(writer, 2, value);
    }
  }
  IsarCore.writeString(writer, 3, object.arti);
  {
    final value = object.contohPenggunaan;
    if (value == null) {
      IsarCore.writeNull(writer, 4);
    } else {
      final objectWriter = IsarCore.beginObject(writer, 4);
      serializeContohPenggunaan(objectWriter, value);
      IsarCore.endObject(writer, objectWriter);
    }
  }
  return 0;
}

@isarProtected
SubEntri deserializeSubEntri(IsarReader reader) {
  final object = SubEntri();
  object.frasa = IsarCore.readString(reader, 1) ?? '';
  object.kelasKata = IsarCore.readString(reader, 2);
  object.arti = IsarCore.readString(reader, 3) ?? '';
  {
    final objectReader = IsarCore.readObject(reader, 4);
    if (objectReader.isNull) {
      object.contohPenggunaan = null;
    } else {
      final embedded = deserializeContohPenggunaan(objectReader);
      IsarCore.freeReader(objectReader);
      object.contohPenggunaan = embedded;
    }
  }
  return object;
}

extension SubEntriQueryFilter
    on QueryBuilder<SubEntri, SubEntri, QFilterCondition> {
  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      frasaGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      frasaLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 1,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 1,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 1,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> frasaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 1,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 2));
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataGreaterThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      kelasKataGreaterThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataLessThan(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      kelasKataLessThanOrEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataBetween(
    String? lower,
    String? upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 2,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 2,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 2,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> kelasKataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 2,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      kelasKataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 2,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiGreaterThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      artiGreaterThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        GreaterOrEqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiLessThan(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiLessThanOrEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        LessOrEqualCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiBetween(
    String lower,
    String upper, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        BetweenCondition(
          property: 3,
          lower: lower,
          upper: upper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        StartsWithCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        EndsWithCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        ContainsCondition(
          property: 3,
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        MatchesCondition(
          property: 3,
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const EqualCondition(
          property: 3,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> artiIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const GreaterCondition(
          property: 3,
          value: '',
        ),
      );
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      contohPenggunaanIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const IsNullCondition(property: 4));
    });
  }

  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition>
      contohPenggunaanIsNotNull() {
    return QueryBuilder.apply(not(), (query) {
      return query.addFilterCondition(const IsNullCondition(property: 4));
    });
  }
}

extension SubEntriQueryObject
    on QueryBuilder<SubEntri, SubEntri, QFilterCondition> {
  QueryBuilder<SubEntri, SubEntri, QAfterFilterCondition> contohPenggunaan(
      FilterQuery<ContohPenggunaan> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, 4);
    });
  }
}
