// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wafferly_database.dart';

// ignore_for_file: type=lint
class Currencies extends Table with TableInfo<Currencies, Currency> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Currencies(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'PRIMARY KEY NOT NULL CHECK (code = upper(code) AND length(code) = 3 AND code GLOB \'[A-Z][A-Z][A-Z]\')',
  );
  static const VerificationMeta _minorUnitScaleMeta = const VerificationMeta(
    'minorUnitScale',
  );
  late final GeneratedColumn<int> minorUnitScale = GeneratedColumn<int>(
    'minor_unit_scale',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(minor_unit_scale) = \'integer\' AND minor_unit_scale BETWEEN 0 AND 3)',
  );
  static const VerificationMeta _inputEnabledMeta = const VerificationMeta(
    'inputEnabled',
  );
  late final GeneratedColumn<int> inputEnabled = GeneratedColumn<int>(
    'input_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 0 CHECK (typeof(input_enabled) = \'integer\' AND input_enabled IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [code, minorUnitScale, inputEnabled];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'currencies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Currency> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('minor_unit_scale')) {
      context.handle(
        _minorUnitScaleMeta,
        minorUnitScale.isAcceptableOrUnknown(
          data['minor_unit_scale']!,
          _minorUnitScaleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minorUnitScaleMeta);
    }
    if (data.containsKey('input_enabled')) {
      context.handle(
        _inputEnabledMeta,
        inputEnabled.isAcceptableOrUnknown(
          data['input_enabled']!,
          _inputEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Currency map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Currency(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      minorUnitScale: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minor_unit_scale'],
      )!,
      inputEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}input_enabled'],
      )!,
    );
  }

  @override
  Currencies createAlias(String alias) {
    return Currencies(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Currency extends DataClass implements Insertable<Currency> {
  final String code;
  final int minorUnitScale;
  final int inputEnabled;
  const Currency({
    required this.code,
    required this.minorUnitScale,
    required this.inputEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['minor_unit_scale'] = Variable<int>(minorUnitScale);
    map['input_enabled'] = Variable<int>(inputEnabled);
    return map;
  }

  CurrenciesCompanion toCompanion(bool nullToAbsent) {
    return CurrenciesCompanion(
      code: Value(code),
      minorUnitScale: Value(minorUnitScale),
      inputEnabled: Value(inputEnabled),
    );
  }

  factory Currency.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Currency(
      code: serializer.fromJson<String>(json['code']),
      minorUnitScale: serializer.fromJson<int>(json['minor_unit_scale']),
      inputEnabled: serializer.fromJson<int>(json['input_enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'minor_unit_scale': serializer.toJson<int>(minorUnitScale),
      'input_enabled': serializer.toJson<int>(inputEnabled),
    };
  }

  Currency copyWith({String? code, int? minorUnitScale, int? inputEnabled}) =>
      Currency(
        code: code ?? this.code,
        minorUnitScale: minorUnitScale ?? this.minorUnitScale,
        inputEnabled: inputEnabled ?? this.inputEnabled,
      );
  Currency copyWithCompanion(CurrenciesCompanion data) {
    return Currency(
      code: data.code.present ? data.code.value : this.code,
      minorUnitScale: data.minorUnitScale.present
          ? data.minorUnitScale.value
          : this.minorUnitScale,
      inputEnabled: data.inputEnabled.present
          ? data.inputEnabled.value
          : this.inputEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Currency(')
          ..write('code: $code, ')
          ..write('minorUnitScale: $minorUnitScale, ')
          ..write('inputEnabled: $inputEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, minorUnitScale, inputEnabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Currency &&
          other.code == this.code &&
          other.minorUnitScale == this.minorUnitScale &&
          other.inputEnabled == this.inputEnabled);
}

class CurrenciesCompanion extends UpdateCompanion<Currency> {
  final Value<String> code;
  final Value<int> minorUnitScale;
  final Value<int> inputEnabled;
  final Value<int> rowid;
  const CurrenciesCompanion({
    this.code = const Value.absent(),
    this.minorUnitScale = const Value.absent(),
    this.inputEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CurrenciesCompanion.insert({
    required String code,
    required int minorUnitScale,
    this.inputEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       minorUnitScale = Value(minorUnitScale);
  static Insertable<Currency> custom({
    Expression<String>? code,
    Expression<int>? minorUnitScale,
    Expression<int>? inputEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (minorUnitScale != null) 'minor_unit_scale': minorUnitScale,
      if (inputEnabled != null) 'input_enabled': inputEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CurrenciesCompanion copyWith({
    Value<String>? code,
    Value<int>? minorUnitScale,
    Value<int>? inputEnabled,
    Value<int>? rowid,
  }) {
    return CurrenciesCompanion(
      code: code ?? this.code,
      minorUnitScale: minorUnitScale ?? this.minorUnitScale,
      inputEnabled: inputEnabled ?? this.inputEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (minorUnitScale.present) {
      map['minor_unit_scale'] = Variable<int>(minorUnitScale.value);
    }
    if (inputEnabled.present) {
      map['input_enabled'] = Variable<int>(inputEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CurrenciesCompanion(')
          ..write('code: $code, ')
          ..write('minorUnitScale: $minorUnitScale, ')
          ..write('inputEnabled: $inputEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Principals extends Table with TableInfo<Principals, Principal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Principals(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _principalIdMeta = const VerificationMeta(
    'principalId',
  );
  late final GeneratedColumn<String> principalId = GeneratedColumn<String>(
    'principal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'PRIMARY KEY NOT NULL CHECK (length(trim(principal_id)) > 0)',
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [principalId, createdAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'principals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Principal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('principal_id')) {
      context.handle(
        _principalIdMeta,
        principalId.isAcceptableOrUnknown(
          data['principal_id']!,
          _principalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalIdMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {principalId};
  @override
  Principal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Principal(
      principalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}principal_id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  Principals createAlias(String alias) {
    return Principals(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Principal extends DataClass implements Insertable<Principal> {
  final String principalId;
  final String createdAtUtc;
  const Principal({required this.principalId, required this.createdAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['principal_id'] = Variable<String>(principalId);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  PrincipalsCompanion toCompanion(bool nullToAbsent) {
    return PrincipalsCompanion(
      principalId: Value(principalId),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Principal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Principal(
      principalId: serializer.fromJson<String>(json['principal_id']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'principal_id': serializer.toJson<String>(principalId),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  Principal copyWith({String? principalId, String? createdAtUtc}) => Principal(
    principalId: principalId ?? this.principalId,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Principal copyWithCompanion(PrincipalsCompanion data) {
    return Principal(
      principalId: data.principalId.present
          ? data.principalId.value
          : this.principalId,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Principal(')
          ..write('principalId: $principalId, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(principalId, createdAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Principal &&
          other.principalId == this.principalId &&
          other.createdAtUtc == this.createdAtUtc);
}

class PrincipalsCompanion extends UpdateCompanion<Principal> {
  final Value<String> principalId;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const PrincipalsCompanion({
    this.principalId = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrincipalsCompanion.insert({
    required String principalId,
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : principalId = Value(principalId),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Principal> custom({
    Expression<String>? principalId,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (principalId != null) 'principal_id': principalId,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrincipalsCompanion copyWith({
    Value<String>? principalId,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return PrincipalsCompanion(
      principalId: principalId ?? this.principalId,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (principalId.present) {
      map['principal_id'] = Variable<String>(principalId.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrincipalsCompanion(')
          ..write('principalId: $principalId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Books extends Table with TableInfo<Books, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Books(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'PRIMARY KEY NOT NULL CHECK (length(trim(book_id)) > 0)',
  );
  static const VerificationMeta _ownerPrincipalIdMeta = const VerificationMeta(
    'ownerPrincipalId',
  );
  late final GeneratedColumn<String> ownerPrincipalId = GeneratedColumn<String>(
    'owner_principal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _baseCurrencyCodeMeta = const VerificationMeta(
    'baseCurrencyCode',
  );
  late final GeneratedColumn<String> baseCurrencyCode = GeneratedColumn<String>(
    'base_currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'Africa/Cairo\' CHECK (length(trim(time_zone_id)) > 0)',
    defaultValue: const CustomExpression('\'Africa/Cairo\''),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    ownerPrincipalId,
    name,
    baseCurrencyCode,
    timeZoneId,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(
    Insertable<Book> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('owner_principal_id')) {
      context.handle(
        _ownerPrincipalIdMeta,
        ownerPrincipalId.isAcceptableOrUnknown(
          data['owner_principal_id']!,
          _ownerPrincipalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerPrincipalIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_currency_code')) {
      context.handle(
        _baseCurrencyCodeMeta,
        baseCurrencyCode.isAcceptableOrUnknown(
          data['base_currency_code']!,
          _baseCurrencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseCurrencyCodeMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      ownerPrincipalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_principal_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baseCurrencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_currency_code'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  Books createAlias(String alias) {
    return Books(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(owner_principal_id)REFERENCES principals(principal_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Book extends DataClass implements Insertable<Book> {
  final String bookId;
  final String ownerPrincipalId;
  final String name;
  final String baseCurrencyCode;
  final String timeZoneId;
  final String createdAtUtc;
  const Book({
    required this.bookId,
    required this.ownerPrincipalId,
    required this.name,
    required this.baseCurrencyCode,
    required this.timeZoneId,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['owner_principal_id'] = Variable<String>(ownerPrincipalId);
    map['name'] = Variable<String>(name);
    map['base_currency_code'] = Variable<String>(baseCurrencyCode);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      bookId: Value(bookId),
      ownerPrincipalId: Value(ownerPrincipalId),
      name: Value(name),
      baseCurrencyCode: Value(baseCurrencyCode),
      timeZoneId: Value(timeZoneId),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Book.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      bookId: serializer.fromJson<String>(json['book_id']),
      ownerPrincipalId: serializer.fromJson<String>(json['owner_principal_id']),
      name: serializer.fromJson<String>(json['name']),
      baseCurrencyCode: serializer.fromJson<String>(json['base_currency_code']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'owner_principal_id': serializer.toJson<String>(ownerPrincipalId),
      'name': serializer.toJson<String>(name),
      'base_currency_code': serializer.toJson<String>(baseCurrencyCode),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  Book copyWith({
    String? bookId,
    String? ownerPrincipalId,
    String? name,
    String? baseCurrencyCode,
    String? timeZoneId,
    String? createdAtUtc,
  }) => Book(
    bookId: bookId ?? this.bookId,
    ownerPrincipalId: ownerPrincipalId ?? this.ownerPrincipalId,
    name: name ?? this.name,
    baseCurrencyCode: baseCurrencyCode ?? this.baseCurrencyCode,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      ownerPrincipalId: data.ownerPrincipalId.present
          ? data.ownerPrincipalId.value
          : this.ownerPrincipalId,
      name: data.name.present ? data.name.value : this.name,
      baseCurrencyCode: data.baseCurrencyCode.present
          ? data.baseCurrencyCode.value
          : this.baseCurrencyCode,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('bookId: $bookId, ')
          ..write('ownerPrincipalId: $ownerPrincipalId, ')
          ..write('name: $name, ')
          ..write('baseCurrencyCode: $baseCurrencyCode, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    ownerPrincipalId,
    name,
    baseCurrencyCode,
    timeZoneId,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.bookId == this.bookId &&
          other.ownerPrincipalId == this.ownerPrincipalId &&
          other.name == this.name &&
          other.baseCurrencyCode == this.baseCurrencyCode &&
          other.timeZoneId == this.timeZoneId &&
          other.createdAtUtc == this.createdAtUtc);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<String> bookId;
  final Value<String> ownerPrincipalId;
  final Value<String> name;
  final Value<String> baseCurrencyCode;
  final Value<String> timeZoneId;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const BooksCompanion({
    this.bookId = const Value.absent(),
    this.ownerPrincipalId = const Value.absent(),
    this.name = const Value.absent(),
    this.baseCurrencyCode = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BooksCompanion.insert({
    required String bookId,
    required String ownerPrincipalId,
    required String name,
    required String baseCurrencyCode,
    this.timeZoneId = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       ownerPrincipalId = Value(ownerPrincipalId),
       name = Value(name),
       baseCurrencyCode = Value(baseCurrencyCode),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Book> custom({
    Expression<String>? bookId,
    Expression<String>? ownerPrincipalId,
    Expression<String>? name,
    Expression<String>? baseCurrencyCode,
    Expression<String>? timeZoneId,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (ownerPrincipalId != null) 'owner_principal_id': ownerPrincipalId,
      if (name != null) 'name': name,
      if (baseCurrencyCode != null) 'base_currency_code': baseCurrencyCode,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BooksCompanion copyWith({
    Value<String>? bookId,
    Value<String>? ownerPrincipalId,
    Value<String>? name,
    Value<String>? baseCurrencyCode,
    Value<String>? timeZoneId,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return BooksCompanion(
      bookId: bookId ?? this.bookId,
      ownerPrincipalId: ownerPrincipalId ?? this.ownerPrincipalId,
      name: name ?? this.name,
      baseCurrencyCode: baseCurrencyCode ?? this.baseCurrencyCode,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (ownerPrincipalId.present) {
      map['owner_principal_id'] = Variable<String>(ownerPrincipalId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseCurrencyCode.present) {
      map['base_currency_code'] = Variable<String>(baseCurrencyCode.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('bookId: $bookId, ')
          ..write('ownerPrincipalId: $ownerPrincipalId, ')
          ..write('name: $name, ')
          ..write('baseCurrencyCode: $baseCurrencyCode, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Members extends Table with TableInfo<Members, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Members(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(display_name)) > 0)',
  );
  static const VerificationMeta _lifecycleStateMeta = const VerificationMeta(
    'lifecycleState',
  );
  late final GeneratedColumn<String> lifecycleState = GeneratedColumn<String>(
    'lifecycle_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'active\' CHECK (lifecycle_state IN (\'active\', \'archived\'))',
    defaultValue: const CustomExpression('\'active\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    memberId,
    displayName,
    lifecycleState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<Member> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('lifecycle_state')) {
      context.handle(
        _lifecycleStateMeta,
        lifecycleState.isAcceptableOrUnknown(
          data['lifecycle_state']!,
          _lifecycleStateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, memberId};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      lifecycleState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lifecycle_state'],
      )!,
    );
  }

  @override
  Members createAlias(String alias) {
    return Members(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, member_id)',
    'FOREIGN KEY(book_id)REFERENCES books(book_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Member extends DataClass implements Insertable<Member> {
  final String bookId;
  final String memberId;
  final String displayName;
  final String lifecycleState;
  const Member({
    required this.bookId,
    required this.memberId,
    required this.displayName,
    required this.lifecycleState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['member_id'] = Variable<String>(memberId);
    map['display_name'] = Variable<String>(displayName);
    map['lifecycle_state'] = Variable<String>(lifecycleState);
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      bookId: Value(bookId),
      memberId: Value(memberId),
      displayName: Value(displayName),
      lifecycleState: Value(lifecycleState),
    );
  }

  factory Member.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      bookId: serializer.fromJson<String>(json['book_id']),
      memberId: serializer.fromJson<String>(json['member_id']),
      displayName: serializer.fromJson<String>(json['display_name']),
      lifecycleState: serializer.fromJson<String>(json['lifecycle_state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'member_id': serializer.toJson<String>(memberId),
      'display_name': serializer.toJson<String>(displayName),
      'lifecycle_state': serializer.toJson<String>(lifecycleState),
    };
  }

  Member copyWith({
    String? bookId,
    String? memberId,
    String? displayName,
    String? lifecycleState,
  }) => Member(
    bookId: bookId ?? this.bookId,
    memberId: memberId ?? this.memberId,
    displayName: displayName ?? this.displayName,
    lifecycleState: lifecycleState ?? this.lifecycleState,
  );
  Member copyWithCompanion(MembersCompanion data) {
    return Member(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      lifecycleState: data.lifecycleState.present
          ? data.lifecycleState.value
          : this.lifecycleState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('bookId: $bookId, ')
          ..write('memberId: $memberId, ')
          ..write('displayName: $displayName, ')
          ..write('lifecycleState: $lifecycleState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(bookId, memberId, displayName, lifecycleState);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.bookId == this.bookId &&
          other.memberId == this.memberId &&
          other.displayName == this.displayName &&
          other.lifecycleState == this.lifecycleState);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<String> bookId;
  final Value<String> memberId;
  final Value<String> displayName;
  final Value<String> lifecycleState;
  final Value<int> rowid;
  const MembersCompanion({
    this.bookId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembersCompanion.insert({
    required String bookId,
    required String memberId,
    required String displayName,
    this.lifecycleState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       memberId = Value(memberId),
       displayName = Value(displayName);
  static Insertable<Member> custom({
    Expression<String>? bookId,
    Expression<String>? memberId,
    Expression<String>? displayName,
    Expression<String>? lifecycleState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (memberId != null) 'member_id': memberId,
      if (displayName != null) 'display_name': displayName,
      if (lifecycleState != null) 'lifecycle_state': lifecycleState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembersCompanion copyWith({
    Value<String>? bookId,
    Value<String>? memberId,
    Value<String>? displayName,
    Value<String>? lifecycleState,
    Value<int>? rowid,
  }) {
    return MembersCompanion(
      bookId: bookId ?? this.bookId,
      memberId: memberId ?? this.memberId,
      displayName: displayName ?? this.displayName,
      lifecycleState: lifecycleState ?? this.lifecycleState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (lifecycleState.present) {
      map['lifecycle_state'] = Variable<String>(lifecycleState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('bookId: $bookId, ')
          ..write('memberId: $memberId, ')
          ..write('displayName: $displayName, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Categories extends Table with TableInfo<Categories, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Categories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _categoryOriginMeta = const VerificationMeta(
    'categoryOrigin',
  );
  late final GeneratedColumn<String> categoryOrigin = GeneratedColumn<String>(
    'category_origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'user\' CHECK (category_origin IN (\'user\', \'system\'))',
    defaultValue: const CustomExpression('\'user\''),
  );
  static const VerificationMeta _systemKeyMeta = const VerificationMeta(
    'systemKey',
  );
  late final GeneratedColumn<String> systemKey = GeneratedColumn<String>(
    'system_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _lifecycleStateMeta = const VerificationMeta(
    'lifecycleState',
  );
  late final GeneratedColumn<String> lifecycleState = GeneratedColumn<String>(
    'lifecycle_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'active\' CHECK (lifecycle_state IN (\'active\', \'archived\'))',
    defaultValue: const CustomExpression('\'active\''),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    categoryId,
    name,
    categoryOrigin,
    systemKey,
    lifecycleState,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_origin')) {
      context.handle(
        _categoryOriginMeta,
        categoryOrigin.isAcceptableOrUnknown(
          data['category_origin']!,
          _categoryOriginMeta,
        ),
      );
    }
    if (data.containsKey('system_key')) {
      context.handle(
        _systemKeyMeta,
        systemKey.isAcceptableOrUnknown(data['system_key']!, _systemKeyMeta),
      );
    }
    if (data.containsKey('lifecycle_state')) {
      context.handle(
        _lifecycleStateMeta,
        lifecycleState.isAcceptableOrUnknown(
          data['lifecycle_state']!,
          _lifecycleStateMeta,
        ),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, categoryId};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_origin'],
      )!,
      systemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_key'],
      ),
      lifecycleState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lifecycle_state'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  Categories createAlias(String alias) {
    return Categories(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, category_id)',
    'FOREIGN KEY(book_id)REFERENCES books(book_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'CHECK((category_origin = \'system\' AND system_key = \'uncategorized\' AND lifecycle_state = \'active\' AND archived_at_utc IS NULL)OR(category_origin = \'user\' AND system_key IS NULL AND((lifecycle_state = \'active\' AND archived_at_utc IS NULL)OR(lifecycle_state = \'archived\' AND archived_at_utc IS NOT NULL))))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Category extends DataClass implements Insertable<Category> {
  final String bookId;
  final String categoryId;
  final String name;
  final String categoryOrigin;
  final String? systemKey;
  final String lifecycleState;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const Category({
    required this.bookId,
    required this.categoryId,
    required this.name,
    required this.categoryOrigin,
    this.systemKey,
    required this.lifecycleState,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['category_id'] = Variable<String>(categoryId);
    map['name'] = Variable<String>(name);
    map['category_origin'] = Variable<String>(categoryOrigin);
    if (!nullToAbsent || systemKey != null) {
      map['system_key'] = Variable<String>(systemKey);
    }
    map['lifecycle_state'] = Variable<String>(lifecycleState);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      bookId: Value(bookId),
      categoryId: Value(categoryId),
      name: Value(name),
      categoryOrigin: Value(categoryOrigin),
      systemKey: systemKey == null && nullToAbsent
          ? const Value.absent()
          : Value(systemKey),
      lifecycleState: Value(lifecycleState),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      bookId: serializer.fromJson<String>(json['book_id']),
      categoryId: serializer.fromJson<String>(json['category_id']),
      name: serializer.fromJson<String>(json['name']),
      categoryOrigin: serializer.fromJson<String>(json['category_origin']),
      systemKey: serializer.fromJson<String?>(json['system_key']),
      lifecycleState: serializer.fromJson<String>(json['lifecycle_state']),
      archivedAtUtc: serializer.fromJson<String?>(json['archived_at_utc']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'category_id': serializer.toJson<String>(categoryId),
      'name': serializer.toJson<String>(name),
      'category_origin': serializer.toJson<String>(categoryOrigin),
      'system_key': serializer.toJson<String?>(systemKey),
      'lifecycle_state': serializer.toJson<String>(lifecycleState),
      'archived_at_utc': serializer.toJson<String?>(archivedAtUtc),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  Category copyWith({
    String? bookId,
    String? categoryId,
    String? name,
    String? categoryOrigin,
    Value<String?> systemKey = const Value.absent(),
    String? lifecycleState,
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => Category(
    bookId: bookId ?? this.bookId,
    categoryId: categoryId ?? this.categoryId,
    name: name ?? this.name,
    categoryOrigin: categoryOrigin ?? this.categoryOrigin,
    systemKey: systemKey.present ? systemKey.value : this.systemKey,
    lifecycleState: lifecycleState ?? this.lifecycleState,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
      categoryOrigin: data.categoryOrigin.present
          ? data.categoryOrigin.value
          : this.categoryOrigin,
      systemKey: data.systemKey.present ? data.systemKey.value : this.systemKey,
      lifecycleState: data.lifecycleState.present
          ? data.lifecycleState.value
          : this.lifecycleState,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('categoryOrigin: $categoryOrigin, ')
          ..write('systemKey: $systemKey, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    categoryId,
    name,
    categoryOrigin,
    systemKey,
    lifecycleState,
    archivedAtUtc,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.bookId == this.bookId &&
          other.categoryId == this.categoryId &&
          other.name == this.name &&
          other.categoryOrigin == this.categoryOrigin &&
          other.systemKey == this.systemKey &&
          other.lifecycleState == this.lifecycleState &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> bookId;
  final Value<String> categoryId;
  final Value<String> name;
  final Value<String> categoryOrigin;
  final Value<String?> systemKey;
  final Value<String> lifecycleState;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.bookId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryOrigin = const Value.absent(),
    this.systemKey = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String bookId,
    required String categoryId,
    required String name,
    this.categoryOrigin = const Value.absent(),
    this.systemKey = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       categoryId = Value(categoryId),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Category> custom({
    Expression<String>? bookId,
    Expression<String>? categoryId,
    Expression<String>? name,
    Expression<String>? categoryOrigin,
    Expression<String>? systemKey,
    Expression<String>? lifecycleState,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
      if (categoryOrigin != null) 'category_origin': categoryOrigin,
      if (systemKey != null) 'system_key': systemKey,
      if (lifecycleState != null) 'lifecycle_state': lifecycleState,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? bookId,
    Value<String>? categoryId,
    Value<String>? name,
    Value<String>? categoryOrigin,
    Value<String?>? systemKey,
    Value<String>? lifecycleState,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      bookId: bookId ?? this.bookId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      categoryOrigin: categoryOrigin ?? this.categoryOrigin,
      systemKey: systemKey ?? this.systemKey,
      lifecycleState: lifecycleState ?? this.lifecycleState,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryOrigin.present) {
      map['category_origin'] = Variable<String>(categoryOrigin.value);
    }
    if (systemKey.present) {
      map['system_key'] = Variable<String>(systemKey.value);
    }
    if (lifecycleState.present) {
      map['lifecycle_state'] = Variable<String>(lifecycleState.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('categoryOrigin: $categoryOrigin, ')
          ..write('systemKey: $systemKey, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Subcategories extends Table with TableInfo<Subcategories, Subcategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Subcategories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _subcategoryIdMeta = const VerificationMeta(
    'subcategoryId',
  );
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
    'subcategory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _lifecycleStateMeta = const VerificationMeta(
    'lifecycleState',
  );
  late final GeneratedColumn<String> lifecycleState = GeneratedColumn<String>(
    'lifecycle_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'active\' CHECK (lifecycle_state IN (\'active\', \'archived\'))',
    defaultValue: const CustomExpression('\'active\''),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    categoryId,
    subcategoryId,
    name,
    lifecycleState,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subcategories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subcategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('subcategory_id')) {
      context.handle(
        _subcategoryIdMeta,
        subcategoryId.isAcceptableOrUnknown(
          data['subcategory_id']!,
          _subcategoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subcategoryIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lifecycle_state')) {
      context.handle(
        _lifecycleStateMeta,
        lifecycleState.isAcceptableOrUnknown(
          data['lifecycle_state']!,
          _lifecycleStateMeta,
        ),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, categoryId, subcategoryId};
  @override
  Subcategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subcategory(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      subcategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lifecycleState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lifecycle_state'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  Subcategories createAlias(String alias) {
    return Subcategories(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, category_id, subcategory_id)',
    'FOREIGN KEY(book_id, category_id)REFERENCES categories(book_id, category_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'CHECK((lifecycle_state = \'active\' AND archived_at_utc IS NULL)OR(lifecycle_state = \'archived\' AND archived_at_utc IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Subcategory extends DataClass implements Insertable<Subcategory> {
  final String bookId;
  final String categoryId;
  final String subcategoryId;
  final String name;
  final String lifecycleState;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const Subcategory({
    required this.bookId,
    required this.categoryId,
    required this.subcategoryId,
    required this.name,
    required this.lifecycleState,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['category_id'] = Variable<String>(categoryId);
    map['subcategory_id'] = Variable<String>(subcategoryId);
    map['name'] = Variable<String>(name);
    map['lifecycle_state'] = Variable<String>(lifecycleState);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  SubcategoriesCompanion toCompanion(bool nullToAbsent) {
    return SubcategoriesCompanion(
      bookId: Value(bookId),
      categoryId: Value(categoryId),
      subcategoryId: Value(subcategoryId),
      name: Value(name),
      lifecycleState: Value(lifecycleState),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Subcategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subcategory(
      bookId: serializer.fromJson<String>(json['book_id']),
      categoryId: serializer.fromJson<String>(json['category_id']),
      subcategoryId: serializer.fromJson<String>(json['subcategory_id']),
      name: serializer.fromJson<String>(json['name']),
      lifecycleState: serializer.fromJson<String>(json['lifecycle_state']),
      archivedAtUtc: serializer.fromJson<String?>(json['archived_at_utc']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'category_id': serializer.toJson<String>(categoryId),
      'subcategory_id': serializer.toJson<String>(subcategoryId),
      'name': serializer.toJson<String>(name),
      'lifecycle_state': serializer.toJson<String>(lifecycleState),
      'archived_at_utc': serializer.toJson<String?>(archivedAtUtc),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  Subcategory copyWith({
    String? bookId,
    String? categoryId,
    String? subcategoryId,
    String? name,
    String? lifecycleState,
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => Subcategory(
    bookId: bookId ?? this.bookId,
    categoryId: categoryId ?? this.categoryId,
    subcategoryId: subcategoryId ?? this.subcategoryId,
    name: name ?? this.name,
    lifecycleState: lifecycleState ?? this.lifecycleState,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Subcategory copyWithCompanion(SubcategoriesCompanion data) {
    return Subcategory(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      name: data.name.present ? data.name.value : this.name,
      lifecycleState: data.lifecycleState.present
          ? data.lifecycleState.value
          : this.lifecycleState,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subcategory(')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('name: $name, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    categoryId,
    subcategoryId,
    name,
    lifecycleState,
    archivedAtUtc,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subcategory &&
          other.bookId == this.bookId &&
          other.categoryId == this.categoryId &&
          other.subcategoryId == this.subcategoryId &&
          other.name == this.name &&
          other.lifecycleState == this.lifecycleState &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class SubcategoriesCompanion extends UpdateCompanion<Subcategory> {
  final Value<String> bookId;
  final Value<String> categoryId;
  final Value<String> subcategoryId;
  final Value<String> name;
  final Value<String> lifecycleState;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const SubcategoriesCompanion({
    this.bookId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubcategoriesCompanion.insert({
    required String bookId,
    required String categoryId,
    required String subcategoryId,
    required String name,
    this.lifecycleState = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       categoryId = Value(categoryId),
       subcategoryId = Value(subcategoryId),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Subcategory> custom({
    Expression<String>? bookId,
    Expression<String>? categoryId,
    Expression<String>? subcategoryId,
    Expression<String>? name,
    Expression<String>? lifecycleState,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (categoryId != null) 'category_id': categoryId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (name != null) 'name': name,
      if (lifecycleState != null) 'lifecycle_state': lifecycleState,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubcategoriesCompanion copyWith({
    Value<String>? bookId,
    Value<String>? categoryId,
    Value<String>? subcategoryId,
    Value<String>? name,
    Value<String>? lifecycleState,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return SubcategoriesCompanion(
      bookId: bookId ?? this.bookId,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      name: name ?? this.name,
      lifecycleState: lifecycleState ?? this.lifecycleState,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lifecycleState.present) {
      map['lifecycle_state'] = Variable<String>(lifecycleState.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubcategoriesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('name: $name, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ChartAccounts extends Table with TableInfo<ChartAccounts, ChartAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ChartAccounts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chartAccountIdMeta = const VerificationMeta(
    'chartAccountId',
  );
  late final GeneratedColumn<String> chartAccountId = GeneratedColumn<String>(
    'chart_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _accountClassMeta = const VerificationMeta(
    'accountClass',
  );
  late final GeneratedColumn<String> accountClass = GeneratedColumn<String>(
    'account_class',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (account_class IN (\'asset\', \'liability\', \'expense\', \'income\', \'equity\', \'system\'))',
  );
  static const VerificationMeta _normalSideMeta = const VerificationMeta(
    'normalSide',
  );
  late final GeneratedColumn<String> normalSide = GeneratedColumn<String>(
    'normal_side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (normal_side IN (\'debit\', \'credit\'))',
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  late final GeneratedColumn<int> isSystem = GeneratedColumn<int>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(is_system) = \'integer\' AND is_system IN (0, 1))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    chartAccountId,
    accountClass,
    normalSide,
    isSystem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chart_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChartAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chart_account_id')) {
      context.handle(
        _chartAccountIdMeta,
        chartAccountId.isAcceptableOrUnknown(
          data['chart_account_id']!,
          _chartAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chartAccountIdMeta);
    }
    if (data.containsKey('account_class')) {
      context.handle(
        _accountClassMeta,
        accountClass.isAcceptableOrUnknown(
          data['account_class']!,
          _accountClassMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountClassMeta);
    }
    if (data.containsKey('normal_side')) {
      context.handle(
        _normalSideMeta,
        normalSide.isAcceptableOrUnknown(data['normal_side']!, _normalSideMeta),
      );
    } else if (isInserting) {
      context.missing(_normalSideMeta);
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    } else if (isInserting) {
      context.missing(_isSystemMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chartAccountId};
  @override
  ChartAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChartAccount(
      chartAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chart_account_id'],
      )!,
      accountClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_class'],
      )!,
      normalSide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normal_side'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_system'],
      )!,
    );
  }

  @override
  ChartAccounts createAlias(String alias) {
    return ChartAccounts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((account_class IN (\'asset\', \'expense\') AND normal_side = \'debit\')OR(account_class IN (\'liability\', \'income\', \'equity\') AND normal_side = \'credit\')OR account_class = \'system\')',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ChartAccount extends DataClass implements Insertable<ChartAccount> {
  final String chartAccountId;
  final String accountClass;
  final String normalSide;
  final int isSystem;
  const ChartAccount({
    required this.chartAccountId,
    required this.accountClass,
    required this.normalSide,
    required this.isSystem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chart_account_id'] = Variable<String>(chartAccountId);
    map['account_class'] = Variable<String>(accountClass);
    map['normal_side'] = Variable<String>(normalSide);
    map['is_system'] = Variable<int>(isSystem);
    return map;
  }

  ChartAccountsCompanion toCompanion(bool nullToAbsent) {
    return ChartAccountsCompanion(
      chartAccountId: Value(chartAccountId),
      accountClass: Value(accountClass),
      normalSide: Value(normalSide),
      isSystem: Value(isSystem),
    );
  }

  factory ChartAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChartAccount(
      chartAccountId: serializer.fromJson<String>(json['chart_account_id']),
      accountClass: serializer.fromJson<String>(json['account_class']),
      normalSide: serializer.fromJson<String>(json['normal_side']),
      isSystem: serializer.fromJson<int>(json['is_system']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chart_account_id': serializer.toJson<String>(chartAccountId),
      'account_class': serializer.toJson<String>(accountClass),
      'normal_side': serializer.toJson<String>(normalSide),
      'is_system': serializer.toJson<int>(isSystem),
    };
  }

  ChartAccount copyWith({
    String? chartAccountId,
    String? accountClass,
    String? normalSide,
    int? isSystem,
  }) => ChartAccount(
    chartAccountId: chartAccountId ?? this.chartAccountId,
    accountClass: accountClass ?? this.accountClass,
    normalSide: normalSide ?? this.normalSide,
    isSystem: isSystem ?? this.isSystem,
  );
  ChartAccount copyWithCompanion(ChartAccountsCompanion data) {
    return ChartAccount(
      chartAccountId: data.chartAccountId.present
          ? data.chartAccountId.value
          : this.chartAccountId,
      accountClass: data.accountClass.present
          ? data.accountClass.value
          : this.accountClass,
      normalSide: data.normalSide.present
          ? data.normalSide.value
          : this.normalSide,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChartAccount(')
          ..write('chartAccountId: $chartAccountId, ')
          ..write('accountClass: $accountClass, ')
          ..write('normalSide: $normalSide, ')
          ..write('isSystem: $isSystem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(chartAccountId, accountClass, normalSide, isSystem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChartAccount &&
          other.chartAccountId == this.chartAccountId &&
          other.accountClass == this.accountClass &&
          other.normalSide == this.normalSide &&
          other.isSystem == this.isSystem);
}

class ChartAccountsCompanion extends UpdateCompanion<ChartAccount> {
  final Value<String> chartAccountId;
  final Value<String> accountClass;
  final Value<String> normalSide;
  final Value<int> isSystem;
  final Value<int> rowid;
  const ChartAccountsCompanion({
    this.chartAccountId = const Value.absent(),
    this.accountClass = const Value.absent(),
    this.normalSide = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChartAccountsCompanion.insert({
    required String chartAccountId,
    required String accountClass,
    required String normalSide,
    required int isSystem,
    this.rowid = const Value.absent(),
  }) : chartAccountId = Value(chartAccountId),
       accountClass = Value(accountClass),
       normalSide = Value(normalSide),
       isSystem = Value(isSystem);
  static Insertable<ChartAccount> custom({
    Expression<String>? chartAccountId,
    Expression<String>? accountClass,
    Expression<String>? normalSide,
    Expression<int>? isSystem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chartAccountId != null) 'chart_account_id': chartAccountId,
      if (accountClass != null) 'account_class': accountClass,
      if (normalSide != null) 'normal_side': normalSide,
      if (isSystem != null) 'is_system': isSystem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChartAccountsCompanion copyWith({
    Value<String>? chartAccountId,
    Value<String>? accountClass,
    Value<String>? normalSide,
    Value<int>? isSystem,
    Value<int>? rowid,
  }) {
    return ChartAccountsCompanion(
      chartAccountId: chartAccountId ?? this.chartAccountId,
      accountClass: accountClass ?? this.accountClass,
      normalSide: normalSide ?? this.normalSide,
      isSystem: isSystem ?? this.isSystem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chartAccountId.present) {
      map['chart_account_id'] = Variable<String>(chartAccountId.value);
    }
    if (accountClass.present) {
      map['account_class'] = Variable<String>(accountClass.value);
    }
    if (normalSide.present) {
      map['normal_side'] = Variable<String>(normalSide.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<int>(isSystem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChartAccountsCompanion(')
          ..write('chartAccountId: $chartAccountId, ')
          ..write('accountClass: $accountClass, ')
          ..write('normalSide: $normalSide, ')
          ..write('isSystem: $isSystem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AccountTypes extends Table with TableInfo<AccountTypes, AccountTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AccountTypes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _typeCodeMeta = const VerificationMeta(
    'typeCode',
  );
  late final GeneratedColumn<String> typeCode = GeneratedColumn<String>(
    'type_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _groupCodeMeta = const VerificationMeta(
    'groupCode',
  );
  late final GeneratedColumn<String> groupCode = GeneratedColumn<String>(
    'group_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _natureCodeMeta = const VerificationMeta(
    'natureCode',
  );
  late final GeneratedColumn<String> natureCode = GeneratedColumn<String>(
    'nature_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [typeCode, groupCode, natureCode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('type_code')) {
      context.handle(
        _typeCodeMeta,
        typeCode.isAcceptableOrUnknown(data['type_code']!, _typeCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeCodeMeta);
    }
    if (data.containsKey('group_code')) {
      context.handle(
        _groupCodeMeta,
        groupCode.isAcceptableOrUnknown(data['group_code']!, _groupCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_groupCodeMeta);
    }
    if (data.containsKey('nature_code')) {
      context.handle(
        _natureCodeMeta,
        natureCode.isAcceptableOrUnknown(data['nature_code']!, _natureCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_natureCodeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {typeCode};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {typeCode, groupCode, natureCode},
  ];
  @override
  AccountTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountTypeRow(
      typeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_code'],
      )!,
      groupCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_code'],
      )!,
      natureCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nature_code'],
      )!,
    );
  }

  @override
  AccountTypes createAlias(String alias) {
    return AccountTypes(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(type_code, group_code, nature_code)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AccountTypeRow extends DataClass implements Insertable<AccountTypeRow> {
  final String typeCode;
  final String groupCode;
  final String natureCode;
  const AccountTypeRow({
    required this.typeCode,
    required this.groupCode,
    required this.natureCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['type_code'] = Variable<String>(typeCode);
    map['group_code'] = Variable<String>(groupCode);
    map['nature_code'] = Variable<String>(natureCode);
    return map;
  }

  AccountTypesCompanion toCompanion(bool nullToAbsent) {
    return AccountTypesCompanion(
      typeCode: Value(typeCode),
      groupCode: Value(groupCode),
      natureCode: Value(natureCode),
    );
  }

  factory AccountTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountTypeRow(
      typeCode: serializer.fromJson<String>(json['type_code']),
      groupCode: serializer.fromJson<String>(json['group_code']),
      natureCode: serializer.fromJson<String>(json['nature_code']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'type_code': serializer.toJson<String>(typeCode),
      'group_code': serializer.toJson<String>(groupCode),
      'nature_code': serializer.toJson<String>(natureCode),
    };
  }

  AccountTypeRow copyWith({
    String? typeCode,
    String? groupCode,
    String? natureCode,
  }) => AccountTypeRow(
    typeCode: typeCode ?? this.typeCode,
    groupCode: groupCode ?? this.groupCode,
    natureCode: natureCode ?? this.natureCode,
  );
  AccountTypeRow copyWithCompanion(AccountTypesCompanion data) {
    return AccountTypeRow(
      typeCode: data.typeCode.present ? data.typeCode.value : this.typeCode,
      groupCode: data.groupCode.present ? data.groupCode.value : this.groupCode,
      natureCode: data.natureCode.present
          ? data.natureCode.value
          : this.natureCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountTypeRow(')
          ..write('typeCode: $typeCode, ')
          ..write('groupCode: $groupCode, ')
          ..write('natureCode: $natureCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(typeCode, groupCode, natureCode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountTypeRow &&
          other.typeCode == this.typeCode &&
          other.groupCode == this.groupCode &&
          other.natureCode == this.natureCode);
}

class AccountTypesCompanion extends UpdateCompanion<AccountTypeRow> {
  final Value<String> typeCode;
  final Value<String> groupCode;
  final Value<String> natureCode;
  final Value<int> rowid;
  const AccountTypesCompanion({
    this.typeCode = const Value.absent(),
    this.groupCode = const Value.absent(),
    this.natureCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountTypesCompanion.insert({
    required String typeCode,
    required String groupCode,
    required String natureCode,
    this.rowid = const Value.absent(),
  }) : typeCode = Value(typeCode),
       groupCode = Value(groupCode),
       natureCode = Value(natureCode);
  static Insertable<AccountTypeRow> custom({
    Expression<String>? typeCode,
    Expression<String>? groupCode,
    Expression<String>? natureCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (typeCode != null) 'type_code': typeCode,
      if (groupCode != null) 'group_code': groupCode,
      if (natureCode != null) 'nature_code': natureCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountTypesCompanion copyWith({
    Value<String>? typeCode,
    Value<String>? groupCode,
    Value<String>? natureCode,
    Value<int>? rowid,
  }) {
    return AccountTypesCompanion(
      typeCode: typeCode ?? this.typeCode,
      groupCode: groupCode ?? this.groupCode,
      natureCode: natureCode ?? this.natureCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (typeCode.present) {
      map['type_code'] = Variable<String>(typeCode.value);
    }
    if (groupCode.present) {
      map['group_code'] = Variable<String>(groupCode.value);
    }
    if (natureCode.present) {
      map['nature_code'] = Variable<String>(natureCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountTypesCompanion(')
          ..write('typeCode: $typeCode, ')
          ..write('groupCode: $groupCode, ')
          ..write('natureCode: $natureCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class LedgerAccounts extends Table
    with TableInfo<LedgerAccounts, LedgerAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  LedgerAccounts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ledgerAccountIdMeta = const VerificationMeta(
    'ledgerAccountId',
  );
  late final GeneratedColumn<String> ledgerAccountId = GeneratedColumn<String>(
    'ledger_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _chartAccountIdMeta = const VerificationMeta(
    'chartAccountId',
  );
  late final GeneratedColumn<String> chartAccountId = GeneratedColumn<String>(
    'chart_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES chart_accounts(chart_account_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _linkedAccountIdMeta = const VerificationMeta(
    'linkedAccountId',
  );
  late final GeneratedColumn<String> linkedAccountId = GeneratedColumn<String>(
    'linked_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _linkedAccountNatureMeta =
      const VerificationMeta('linkedAccountNature');
  late final GeneratedColumn<String> linkedAccountNature =
      GeneratedColumn<String>(
        'linked_account_nature',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints:
            'CHECK (linked_account_nature IN (\'asset\', \'liability\'))',
      );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    ledgerAccountId,
    chartAccountId,
    currencyCode,
    linkedAccountId,
    linkedAccountNature,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('ledger_account_id')) {
      context.handle(
        _ledgerAccountIdMeta,
        ledgerAccountId.isAcceptableOrUnknown(
          data['ledger_account_id']!,
          _ledgerAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ledgerAccountIdMeta);
    }
    if (data.containsKey('chart_account_id')) {
      context.handle(
        _chartAccountIdMeta,
        chartAccountId.isAcceptableOrUnknown(
          data['chart_account_id']!,
          _chartAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chartAccountIdMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('linked_account_id')) {
      context.handle(
        _linkedAccountIdMeta,
        linkedAccountId.isAcceptableOrUnknown(
          data['linked_account_id']!,
          _linkedAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('linked_account_nature')) {
      context.handle(
        _linkedAccountNatureMeta,
        linkedAccountNature.isAcceptableOrUnknown(
          data['linked_account_nature']!,
          _linkedAccountNatureMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, ledgerAccountId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, ledgerAccountId, linkedAccountNature},
    {bookId, linkedAccountId},
  ];
  @override
  LedgerAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerAccount(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      ledgerAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_account_id'],
      )!,
      chartAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chart_account_id'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      linkedAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_account_id'],
      ),
      linkedAccountNature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_account_nature'],
      ),
    );
  }

  @override
  LedgerAccounts createAlias(String alias) {
    return LedgerAccounts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, ledger_account_id)',
    'UNIQUE(book_id, ledger_account_id, linked_account_nature)',
    'UNIQUE(book_id, linked_account_id)',
    'FOREIGN KEY(book_id)REFERENCES books(book_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, linked_account_id)REFERENCES accounts(book_id, account_id)DEFERRABLE INITIALLY DEFERRED',
    'CHECK((linked_account_id IS NULL AND linked_account_nature IS NULL)OR(linked_account_id IS NOT NULL AND linked_account_nature IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class LedgerAccount extends DataClass implements Insertable<LedgerAccount> {
  final String bookId;
  final String ledgerAccountId;
  final String chartAccountId;
  final String currencyCode;
  final String? linkedAccountId;
  final String? linkedAccountNature;
  const LedgerAccount({
    required this.bookId,
    required this.ledgerAccountId,
    required this.chartAccountId,
    required this.currencyCode,
    this.linkedAccountId,
    this.linkedAccountNature,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['ledger_account_id'] = Variable<String>(ledgerAccountId);
    map['chart_account_id'] = Variable<String>(chartAccountId);
    map['currency_code'] = Variable<String>(currencyCode);
    if (!nullToAbsent || linkedAccountId != null) {
      map['linked_account_id'] = Variable<String>(linkedAccountId);
    }
    if (!nullToAbsent || linkedAccountNature != null) {
      map['linked_account_nature'] = Variable<String>(linkedAccountNature);
    }
    return map;
  }

  LedgerAccountsCompanion toCompanion(bool nullToAbsent) {
    return LedgerAccountsCompanion(
      bookId: Value(bookId),
      ledgerAccountId: Value(ledgerAccountId),
      chartAccountId: Value(chartAccountId),
      currencyCode: Value(currencyCode),
      linkedAccountId: linkedAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedAccountId),
      linkedAccountNature: linkedAccountNature == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedAccountNature),
    );
  }

  factory LedgerAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerAccount(
      bookId: serializer.fromJson<String>(json['book_id']),
      ledgerAccountId: serializer.fromJson<String>(json['ledger_account_id']),
      chartAccountId: serializer.fromJson<String>(json['chart_account_id']),
      currencyCode: serializer.fromJson<String>(json['currency_code']),
      linkedAccountId: serializer.fromJson<String?>(json['linked_account_id']),
      linkedAccountNature: serializer.fromJson<String?>(
        json['linked_account_nature'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'ledger_account_id': serializer.toJson<String>(ledgerAccountId),
      'chart_account_id': serializer.toJson<String>(chartAccountId),
      'currency_code': serializer.toJson<String>(currencyCode),
      'linked_account_id': serializer.toJson<String?>(linkedAccountId),
      'linked_account_nature': serializer.toJson<String?>(linkedAccountNature),
    };
  }

  LedgerAccount copyWith({
    String? bookId,
    String? ledgerAccountId,
    String? chartAccountId,
    String? currencyCode,
    Value<String?> linkedAccountId = const Value.absent(),
    Value<String?> linkedAccountNature = const Value.absent(),
  }) => LedgerAccount(
    bookId: bookId ?? this.bookId,
    ledgerAccountId: ledgerAccountId ?? this.ledgerAccountId,
    chartAccountId: chartAccountId ?? this.chartAccountId,
    currencyCode: currencyCode ?? this.currencyCode,
    linkedAccountId: linkedAccountId.present
        ? linkedAccountId.value
        : this.linkedAccountId,
    linkedAccountNature: linkedAccountNature.present
        ? linkedAccountNature.value
        : this.linkedAccountNature,
  );
  LedgerAccount copyWithCompanion(LedgerAccountsCompanion data) {
    return LedgerAccount(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      ledgerAccountId: data.ledgerAccountId.present
          ? data.ledgerAccountId.value
          : this.ledgerAccountId,
      chartAccountId: data.chartAccountId.present
          ? data.chartAccountId.value
          : this.chartAccountId,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      linkedAccountId: data.linkedAccountId.present
          ? data.linkedAccountId.value
          : this.linkedAccountId,
      linkedAccountNature: data.linkedAccountNature.present
          ? data.linkedAccountNature.value
          : this.linkedAccountNature,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerAccount(')
          ..write('bookId: $bookId, ')
          ..write('ledgerAccountId: $ledgerAccountId, ')
          ..write('chartAccountId: $chartAccountId, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('linkedAccountNature: $linkedAccountNature')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    ledgerAccountId,
    chartAccountId,
    currencyCode,
    linkedAccountId,
    linkedAccountNature,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerAccount &&
          other.bookId == this.bookId &&
          other.ledgerAccountId == this.ledgerAccountId &&
          other.chartAccountId == this.chartAccountId &&
          other.currencyCode == this.currencyCode &&
          other.linkedAccountId == this.linkedAccountId &&
          other.linkedAccountNature == this.linkedAccountNature);
}

class LedgerAccountsCompanion extends UpdateCompanion<LedgerAccount> {
  final Value<String> bookId;
  final Value<String> ledgerAccountId;
  final Value<String> chartAccountId;
  final Value<String> currencyCode;
  final Value<String?> linkedAccountId;
  final Value<String?> linkedAccountNature;
  final Value<int> rowid;
  const LedgerAccountsCompanion({
    this.bookId = const Value.absent(),
    this.ledgerAccountId = const Value.absent(),
    this.chartAccountId = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.linkedAccountId = const Value.absent(),
    this.linkedAccountNature = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerAccountsCompanion.insert({
    required String bookId,
    required String ledgerAccountId,
    required String chartAccountId,
    required String currencyCode,
    this.linkedAccountId = const Value.absent(),
    this.linkedAccountNature = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       ledgerAccountId = Value(ledgerAccountId),
       chartAccountId = Value(chartAccountId),
       currencyCode = Value(currencyCode);
  static Insertable<LedgerAccount> custom({
    Expression<String>? bookId,
    Expression<String>? ledgerAccountId,
    Expression<String>? chartAccountId,
    Expression<String>? currencyCode,
    Expression<String>? linkedAccountId,
    Expression<String>? linkedAccountNature,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (ledgerAccountId != null) 'ledger_account_id': ledgerAccountId,
      if (chartAccountId != null) 'chart_account_id': chartAccountId,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (linkedAccountId != null) 'linked_account_id': linkedAccountId,
      if (linkedAccountNature != null)
        'linked_account_nature': linkedAccountNature,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerAccountsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? ledgerAccountId,
    Value<String>? chartAccountId,
    Value<String>? currencyCode,
    Value<String?>? linkedAccountId,
    Value<String?>? linkedAccountNature,
    Value<int>? rowid,
  }) {
    return LedgerAccountsCompanion(
      bookId: bookId ?? this.bookId,
      ledgerAccountId: ledgerAccountId ?? this.ledgerAccountId,
      chartAccountId: chartAccountId ?? this.chartAccountId,
      currencyCode: currencyCode ?? this.currencyCode,
      linkedAccountId: linkedAccountId ?? this.linkedAccountId,
      linkedAccountNature: linkedAccountNature ?? this.linkedAccountNature,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (ledgerAccountId.present) {
      map['ledger_account_id'] = Variable<String>(ledgerAccountId.value);
    }
    if (chartAccountId.present) {
      map['chart_account_id'] = Variable<String>(chartAccountId.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (linkedAccountId.present) {
      map['linked_account_id'] = Variable<String>(linkedAccountId.value);
    }
    if (linkedAccountNature.present) {
      map['linked_account_nature'] = Variable<String>(
        linkedAccountNature.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerAccountsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('ledgerAccountId: $ledgerAccountId, ')
          ..write('chartAccountId: $chartAccountId, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('linkedAccountNature: $linkedAccountNature, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OperationNamespaces extends Table
    with TableInfo<OperationNamespaces, OperationNamespaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OperationNamespaces(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationNamespaceMeta =
      const VerificationMeta('operationNamespace');
  late final GeneratedColumn<String>
  operationNamespace = GeneratedColumn<String>(
    'operation_namespace',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'PRIMARY KEY NOT NULL CHECK (length(trim(operation_namespace)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [operationNamespace];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operation_namespaces';
  @override
  VerificationContext validateIntegrity(
    Insertable<OperationNamespaceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_namespace')) {
      context.handle(
        _operationNamespaceMeta,
        operationNamespace.isAcceptableOrUnknown(
          data['operation_namespace']!,
          _operationNamespaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationNamespaceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationNamespace};
  @override
  OperationNamespaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OperationNamespaceRow(
      operationNamespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_namespace'],
      )!,
    );
  }

  @override
  OperationNamespaces createAlias(String alias) {
    return OperationNamespaces(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class OperationNamespaceRow extends DataClass
    implements Insertable<OperationNamespaceRow> {
  final String operationNamespace;
  const OperationNamespaceRow({required this.operationNamespace});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_namespace'] = Variable<String>(operationNamespace);
    return map;
  }

  OperationNamespacesCompanion toCompanion(bool nullToAbsent) {
    return OperationNamespacesCompanion(
      operationNamespace: Value(operationNamespace),
    );
  }

  factory OperationNamespaceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OperationNamespaceRow(
      operationNamespace: serializer.fromJson<String>(
        json['operation_namespace'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operation_namespace': serializer.toJson<String>(operationNamespace),
    };
  }

  OperationNamespaceRow copyWith({String? operationNamespace}) =>
      OperationNamespaceRow(
        operationNamespace: operationNamespace ?? this.operationNamespace,
      );
  OperationNamespaceRow copyWithCompanion(OperationNamespacesCompanion data) {
    return OperationNamespaceRow(
      operationNamespace: data.operationNamespace.present
          ? data.operationNamespace.value
          : this.operationNamespace,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OperationNamespaceRow(')
          ..write('operationNamespace: $operationNamespace')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => operationNamespace.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OperationNamespaceRow &&
          other.operationNamespace == this.operationNamespace);
}

class OperationNamespacesCompanion
    extends UpdateCompanion<OperationNamespaceRow> {
  final Value<String> operationNamespace;
  final Value<int> rowid;
  const OperationNamespacesCompanion({
    this.operationNamespace = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OperationNamespacesCompanion.insert({
    required String operationNamespace,
    this.rowid = const Value.absent(),
  }) : operationNamespace = Value(operationNamespace);
  static Insertable<OperationNamespaceRow> custom({
    Expression<String>? operationNamespace,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationNamespace != null) 'operation_namespace': operationNamespace,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OperationNamespacesCompanion copyWith({
    Value<String>? operationNamespace,
    Value<int>? rowid,
  }) {
    return OperationNamespacesCompanion(
      operationNamespace: operationNamespace ?? this.operationNamespace,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationNamespace.present) {
      map['operation_namespace'] = Variable<String>(operationNamespace.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationNamespacesCompanion(')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class FinancialIdempotencyReceipts extends Table
    with TableInfo<FinancialIdempotencyReceipts, FinancialIdempotencyReceipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FinancialIdempotencyReceipts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _operationNamespaceMeta =
      const VerificationMeta('operationNamespace');
  late final GeneratedColumn<String> operationNamespace =
      GeneratedColumn<String>(
        'operation_namespace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints:
            'NOT NULL CHECK (length(trim(operation_namespace)) > 0)',
      );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(operation_id)) > 0)',
  );
  static const VerificationMeta _fingerprintVersionMeta =
      const VerificationMeta('fingerprintVersion');
  late final GeneratedColumn<int> fingerprintVersion = GeneratedColumn<int>(
    'fingerprint_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(fingerprint_version) = \'integer\' AND fingerprint_version > 0)',
  );
  static const VerificationMeta _requestFingerprintMeta =
      const VerificationMeta('requestFingerprint');
  late final GeneratedColumn<String> requestFingerprint =
      GeneratedColumn<String>(
        'request_fingerprint',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints:
            'NOT NULL CHECK (length(trim(request_fingerprint)) > 0)',
      );
  static const VerificationMeta _initiatedByPrincipalIdMeta =
      const VerificationMeta('initiatedByPrincipalId');
  late final GeneratedColumn<String> initiatedByPrincipalId =
      GeneratedColumn<String>(
        'initiated_by_principal_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _resultVersionMeta = const VerificationMeta(
    'resultVersion',
  );
  late final GeneratedColumn<int> resultVersion = GeneratedColumn<int>(
    'result_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(result_version) = \'integer\' AND result_version > 0)',
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    operationNamespace,
    operationId,
    fingerprintVersion,
    requestFingerprint,
    initiatedByPrincipalId,
    resultVersion,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_idempotency_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialIdempotencyReceipt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('operation_namespace')) {
      context.handle(
        _operationNamespaceMeta,
        operationNamespace.isAcceptableOrUnknown(
          data['operation_namespace']!,
          _operationNamespaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationNamespaceMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('fingerprint_version')) {
      context.handle(
        _fingerprintVersionMeta,
        fingerprintVersion.isAcceptableOrUnknown(
          data['fingerprint_version']!,
          _fingerprintVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintVersionMeta);
    }
    if (data.containsKey('request_fingerprint')) {
      context.handle(
        _requestFingerprintMeta,
        requestFingerprint.isAcceptableOrUnknown(
          data['request_fingerprint']!,
          _requestFingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestFingerprintMeta);
    }
    if (data.containsKey('initiated_by_principal_id')) {
      context.handle(
        _initiatedByPrincipalIdMeta,
        initiatedByPrincipalId.isAcceptableOrUnknown(
          data['initiated_by_principal_id']!,
          _initiatedByPrincipalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initiatedByPrincipalIdMeta);
    }
    if (data.containsKey('result_version')) {
      context.handle(
        _resultVersionMeta,
        resultVersion.isAcceptableOrUnknown(
          data['result_version']!,
          _resultVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resultVersionMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    bookId,
    operationNamespace,
    operationId,
  };
  @override
  FinancialIdempotencyReceipt map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialIdempotencyReceipt(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      operationNamespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_namespace'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      fingerprintVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fingerprint_version'],
      )!,
      requestFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request_fingerprint'],
      )!,
      initiatedByPrincipalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initiated_by_principal_id'],
      )!,
      resultVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}result_version'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  FinancialIdempotencyReceipts createAlias(String alias) {
    return FinancialIdempotencyReceipts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, operation_namespace, operation_id)',
    'FOREIGN KEY(book_id)REFERENCES books(book_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(operation_namespace)REFERENCES operation_namespaces(operation_namespace)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(initiated_by_principal_id)REFERENCES principals(principal_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class FinancialIdempotencyReceipt extends DataClass
    implements Insertable<FinancialIdempotencyReceipt> {
  final String bookId;
  final String operationNamespace;
  final String operationId;
  final int fingerprintVersion;
  final String requestFingerprint;
  final String initiatedByPrincipalId;
  final int resultVersion;
  final String createdAtUtc;
  const FinancialIdempotencyReceipt({
    required this.bookId,
    required this.operationNamespace,
    required this.operationId,
    required this.fingerprintVersion,
    required this.requestFingerprint,
    required this.initiatedByPrincipalId,
    required this.resultVersion,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['operation_namespace'] = Variable<String>(operationNamespace);
    map['operation_id'] = Variable<String>(operationId);
    map['fingerprint_version'] = Variable<int>(fingerprintVersion);
    map['request_fingerprint'] = Variable<String>(requestFingerprint);
    map['initiated_by_principal_id'] = Variable<String>(initiatedByPrincipalId);
    map['result_version'] = Variable<int>(resultVersion);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  FinancialIdempotencyReceiptsCompanion toCompanion(bool nullToAbsent) {
    return FinancialIdempotencyReceiptsCompanion(
      bookId: Value(bookId),
      operationNamespace: Value(operationNamespace),
      operationId: Value(operationId),
      fingerprintVersion: Value(fingerprintVersion),
      requestFingerprint: Value(requestFingerprint),
      initiatedByPrincipalId: Value(initiatedByPrincipalId),
      resultVersion: Value(resultVersion),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory FinancialIdempotencyReceipt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialIdempotencyReceipt(
      bookId: serializer.fromJson<String>(json['book_id']),
      operationNamespace: serializer.fromJson<String>(
        json['operation_namespace'],
      ),
      operationId: serializer.fromJson<String>(json['operation_id']),
      fingerprintVersion: serializer.fromJson<int>(json['fingerprint_version']),
      requestFingerprint: serializer.fromJson<String>(
        json['request_fingerprint'],
      ),
      initiatedByPrincipalId: serializer.fromJson<String>(
        json['initiated_by_principal_id'],
      ),
      resultVersion: serializer.fromJson<int>(json['result_version']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'operation_namespace': serializer.toJson<String>(operationNamespace),
      'operation_id': serializer.toJson<String>(operationId),
      'fingerprint_version': serializer.toJson<int>(fingerprintVersion),
      'request_fingerprint': serializer.toJson<String>(requestFingerprint),
      'initiated_by_principal_id': serializer.toJson<String>(
        initiatedByPrincipalId,
      ),
      'result_version': serializer.toJson<int>(resultVersion),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  FinancialIdempotencyReceipt copyWith({
    String? bookId,
    String? operationNamespace,
    String? operationId,
    int? fingerprintVersion,
    String? requestFingerprint,
    String? initiatedByPrincipalId,
    int? resultVersion,
    String? createdAtUtc,
  }) => FinancialIdempotencyReceipt(
    bookId: bookId ?? this.bookId,
    operationNamespace: operationNamespace ?? this.operationNamespace,
    operationId: operationId ?? this.operationId,
    fingerprintVersion: fingerprintVersion ?? this.fingerprintVersion,
    requestFingerprint: requestFingerprint ?? this.requestFingerprint,
    initiatedByPrincipalId:
        initiatedByPrincipalId ?? this.initiatedByPrincipalId,
    resultVersion: resultVersion ?? this.resultVersion,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  FinancialIdempotencyReceipt copyWithCompanion(
    FinancialIdempotencyReceiptsCompanion data,
  ) {
    return FinancialIdempotencyReceipt(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      operationNamespace: data.operationNamespace.present
          ? data.operationNamespace.value
          : this.operationNamespace,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      fingerprintVersion: data.fingerprintVersion.present
          ? data.fingerprintVersion.value
          : this.fingerprintVersion,
      requestFingerprint: data.requestFingerprint.present
          ? data.requestFingerprint.value
          : this.requestFingerprint,
      initiatedByPrincipalId: data.initiatedByPrincipalId.present
          ? data.initiatedByPrincipalId.value
          : this.initiatedByPrincipalId,
      resultVersion: data.resultVersion.present
          ? data.resultVersion.value
          : this.resultVersion,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialIdempotencyReceipt(')
          ..write('bookId: $bookId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('fingerprintVersion: $fingerprintVersion, ')
          ..write('requestFingerprint: $requestFingerprint, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('resultVersion: $resultVersion, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    operationNamespace,
    operationId,
    fingerprintVersion,
    requestFingerprint,
    initiatedByPrincipalId,
    resultVersion,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialIdempotencyReceipt &&
          other.bookId == this.bookId &&
          other.operationNamespace == this.operationNamespace &&
          other.operationId == this.operationId &&
          other.fingerprintVersion == this.fingerprintVersion &&
          other.requestFingerprint == this.requestFingerprint &&
          other.initiatedByPrincipalId == this.initiatedByPrincipalId &&
          other.resultVersion == this.resultVersion &&
          other.createdAtUtc == this.createdAtUtc);
}

class FinancialIdempotencyReceiptsCompanion
    extends UpdateCompanion<FinancialIdempotencyReceipt> {
  final Value<String> bookId;
  final Value<String> operationNamespace;
  final Value<String> operationId;
  final Value<int> fingerprintVersion;
  final Value<String> requestFingerprint;
  final Value<String> initiatedByPrincipalId;
  final Value<int> resultVersion;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const FinancialIdempotencyReceiptsCompanion({
    this.bookId = const Value.absent(),
    this.operationNamespace = const Value.absent(),
    this.operationId = const Value.absent(),
    this.fingerprintVersion = const Value.absent(),
    this.requestFingerprint = const Value.absent(),
    this.initiatedByPrincipalId = const Value.absent(),
    this.resultVersion = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialIdempotencyReceiptsCompanion.insert({
    required String bookId,
    required String operationNamespace,
    required String operationId,
    required int fingerprintVersion,
    required String requestFingerprint,
    required String initiatedByPrincipalId,
    required int resultVersion,
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       operationNamespace = Value(operationNamespace),
       operationId = Value(operationId),
       fingerprintVersion = Value(fingerprintVersion),
       requestFingerprint = Value(requestFingerprint),
       initiatedByPrincipalId = Value(initiatedByPrincipalId),
       resultVersion = Value(resultVersion),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<FinancialIdempotencyReceipt> custom({
    Expression<String>? bookId,
    Expression<String>? operationNamespace,
    Expression<String>? operationId,
    Expression<int>? fingerprintVersion,
    Expression<String>? requestFingerprint,
    Expression<String>? initiatedByPrincipalId,
    Expression<int>? resultVersion,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (operationNamespace != null) 'operation_namespace': operationNamespace,
      if (operationId != null) 'operation_id': operationId,
      if (fingerprintVersion != null) 'fingerprint_version': fingerprintVersion,
      if (requestFingerprint != null) 'request_fingerprint': requestFingerprint,
      if (initiatedByPrincipalId != null)
        'initiated_by_principal_id': initiatedByPrincipalId,
      if (resultVersion != null) 'result_version': resultVersion,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialIdempotencyReceiptsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? operationNamespace,
    Value<String>? operationId,
    Value<int>? fingerprintVersion,
    Value<String>? requestFingerprint,
    Value<String>? initiatedByPrincipalId,
    Value<int>? resultVersion,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return FinancialIdempotencyReceiptsCompanion(
      bookId: bookId ?? this.bookId,
      operationNamespace: operationNamespace ?? this.operationNamespace,
      operationId: operationId ?? this.operationId,
      fingerprintVersion: fingerprintVersion ?? this.fingerprintVersion,
      requestFingerprint: requestFingerprint ?? this.requestFingerprint,
      initiatedByPrincipalId:
          initiatedByPrincipalId ?? this.initiatedByPrincipalId,
      resultVersion: resultVersion ?? this.resultVersion,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (operationNamespace.present) {
      map['operation_namespace'] = Variable<String>(operationNamespace.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (fingerprintVersion.present) {
      map['fingerprint_version'] = Variable<int>(fingerprintVersion.value);
    }
    if (requestFingerprint.present) {
      map['request_fingerprint'] = Variable<String>(requestFingerprint.value);
    }
    if (initiatedByPrincipalId.present) {
      map['initiated_by_principal_id'] = Variable<String>(
        initiatedByPrincipalId.value,
      );
    }
    if (resultVersion.present) {
      map['result_version'] = Variable<int>(resultVersion.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialIdempotencyReceiptsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('fingerprintVersion: $fingerprintVersion, ')
          ..write('requestFingerprint: $requestFingerprint, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('resultVersion: $resultVersion, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Transactions extends Table with TableInfo<Transactions, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Transactions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _operationNamespaceMeta =
      const VerificationMeta('operationNamespace');
  late final GeneratedColumn<String> operationNamespace =
      GeneratedColumn<String>(
        'operation_namespace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints:
            'NOT NULL CHECK (length(trim(operation_namespace)) > 0)',
      );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(operation_id)) > 0)',
  );
  static const VerificationMeta _transactionTypeMeta = const VerificationMeta(
    'transactionType',
  );
  late final GeneratedColumn<String> transactionType = GeneratedColumn<String>(
    'transaction_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (transaction_type IN (\'expense\', \'income\', \'transfer\', \'credit_card_charge\', \'initial_balance\', \'balance_reconciliation\', \'debt\', \'balance_adjustment\'))',
  );
  static const VerificationMeta _sourceCodeMeta = const VerificationMeta(
    'sourceCode',
  );
  late final GeneratedColumn<String> sourceCode = GeneratedColumn<String>(
    'source_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fromAccountIdMeta = const VerificationMeta(
    'fromAccountId',
  );
  late final GeneratedColumn<String> fromAccountId = GeneratedColumn<String>(
    'from_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta(
    'toAccountId',
  );
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
    'to_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(amount_minor) = \'integer\' AND amount_minor BETWEEN -9000000000000000 AND 9000000000000000 AND amount_minor > 0)',
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _subcategoryIdMeta = const VerificationMeta(
    'subcategoryId',
  );
  late final GeneratedColumn<String> subcategoryId = GeneratedColumn<String>(
    'subcategory_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isExceptionalMeta = const VerificationMeta(
    'isExceptional',
  );
  late final GeneratedColumn<int> isExceptional = GeneratedColumn<int>(
    'is_exceptional',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 0 CHECK (typeof(is_exceptional) = \'integer\' AND is_exceptional IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _actorMemberIdMeta = const VerificationMeta(
    'actorMemberId',
  );
  late final GeneratedColumn<String> actorMemberId = GeneratedColumn<String>(
    'actor_member_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _initiatedByPrincipalIdMeta =
      const VerificationMeta('initiatedByPrincipalId');
  late final GeneratedColumn<String> initiatedByPrincipalId =
      GeneratedColumn<String>(
        'initiated_by_principal_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _commitmentIdMeta = const VerificationMeta(
    'commitmentId',
  );
  late final GeneratedColumn<String> commitmentId = GeneratedColumn<String>(
    'commitment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _scheduleRuleIdMeta = const VerificationMeta(
    'scheduleRuleId',
  );
  late final GeneratedColumn<String> scheduleRuleId = GeneratedColumn<String>(
    'schedule_rule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _originReferenceMeta = const VerificationMeta(
    'originReference',
  );
  late final GeneratedColumn<String> originReference = GeneratedColumn<String>(
    'origin_reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  late final GeneratedColumn<String> occurredAtUtc = GeneratedColumn<String>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') = local_date)',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(time_zone_id)) > 0)',
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _postingStateMeta = const VerificationMeta(
    'postingState',
  );
  late final GeneratedColumn<String> postingState = GeneratedColumn<String>(
    'posting_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'draft\' CHECK (posting_state IN (\'draft\', \'posted\'))',
    defaultValue: const CustomExpression('\'draft\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    transactionId,
    operationNamespace,
    operationId,
    transactionType,
    sourceCode,
    fromAccountId,
    toAccountId,
    amountMinor,
    currencyCode,
    categoryId,
    subcategoryId,
    paymentMethod,
    note,
    isExceptional,
    actorMemberId,
    initiatedByPrincipalId,
    commitmentId,
    scheduleRuleId,
    occurrenceId,
    originReference,
    occurredAtUtc,
    localDate,
    timeZoneId,
    createdAtUtc,
    postingState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('operation_namespace')) {
      context.handle(
        _operationNamespaceMeta,
        operationNamespace.isAcceptableOrUnknown(
          data['operation_namespace']!,
          _operationNamespaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationNamespaceMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('transaction_type')) {
      context.handle(
        _transactionTypeMeta,
        transactionType.isAcceptableOrUnknown(
          data['transaction_type']!,
          _transactionTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionTypeMeta);
    }
    if (data.containsKey('source_code')) {
      context.handle(
        _sourceCodeMeta,
        sourceCode.isAcceptableOrUnknown(data['source_code']!, _sourceCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceCodeMeta);
    }
    if (data.containsKey('from_account_id')) {
      context.handle(
        _fromAccountIdMeta,
        fromAccountId.isAcceptableOrUnknown(
          data['from_account_id']!,
          _fromAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
        _toAccountIdMeta,
        toAccountId.isAcceptableOrUnknown(
          data['to_account_id']!,
          _toAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('subcategory_id')) {
      context.handle(
        _subcategoryIdMeta,
        subcategoryId.isAcceptableOrUnknown(
          data['subcategory_id']!,
          _subcategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_exceptional')) {
      context.handle(
        _isExceptionalMeta,
        isExceptional.isAcceptableOrUnknown(
          data['is_exceptional']!,
          _isExceptionalMeta,
        ),
      );
    }
    if (data.containsKey('actor_member_id')) {
      context.handle(
        _actorMemberIdMeta,
        actorMemberId.isAcceptableOrUnknown(
          data['actor_member_id']!,
          _actorMemberIdMeta,
        ),
      );
    }
    if (data.containsKey('initiated_by_principal_id')) {
      context.handle(
        _initiatedByPrincipalIdMeta,
        initiatedByPrincipalId.isAcceptableOrUnknown(
          data['initiated_by_principal_id']!,
          _initiatedByPrincipalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initiatedByPrincipalIdMeta);
    }
    if (data.containsKey('commitment_id')) {
      context.handle(
        _commitmentIdMeta,
        commitmentId.isAcceptableOrUnknown(
          data['commitment_id']!,
          _commitmentIdMeta,
        ),
      );
    }
    if (data.containsKey('schedule_rule_id')) {
      context.handle(
        _scheduleRuleIdMeta,
        scheduleRuleId.isAcceptableOrUnknown(
          data['schedule_rule_id']!,
          _scheduleRuleIdMeta,
        ),
      );
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    }
    if (data.containsKey('origin_reference')) {
      context.handle(
        _originReferenceMeta,
        originReference.isAcceptableOrUnknown(
          data['origin_reference']!,
          _originReferenceMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('posting_state')) {
      context.handle(
        _postingStateMeta,
        postingState.isAcceptableOrUnknown(
          data['posting_state']!,
          _postingStateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, transactionId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, operationNamespace, operationId, transactionId},
  ];
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      operationNamespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_namespace'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      transactionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_type'],
      )!,
      sourceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_code'],
      )!,
      fromAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_account_id'],
      ),
      toAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_account_id'],
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      subcategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory_id'],
      ),
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isExceptional: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_exceptional'],
      )!,
      actorMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_member_id'],
      ),
      initiatedByPrincipalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initiated_by_principal_id'],
      )!,
      commitmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}commitment_id'],
      ),
      scheduleRuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_rule_id'],
      ),
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      ),
      originReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_reference'],
      ),
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
      postingState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posting_state'],
      )!,
    );
  }

  @override
  Transactions createAlias(String alias) {
    return Transactions(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, transaction_id)',
    'UNIQUE(book_id, operation_namespace, operation_id, transaction_id)',
    'FOREIGN KEY(book_id)REFERENCES books(book_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, operation_namespace, operation_id)REFERENCES financial_idempotency_receipts(book_id, operation_namespace, operation_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, from_account_id)REFERENCES accounts(book_id, account_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, to_account_id)REFERENCES accounts(book_id, account_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, actor_member_id)REFERENCES members(book_id, member_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(initiated_by_principal_id)REFERENCES principals(principal_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, category_id)REFERENCES categories(book_id, category_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, category_id, subcategory_id)REFERENCES subcategories(book_id, category_id, subcategory_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'CHECK((transaction_type = \'expense\' AND from_account_id IS NOT NULL AND to_account_id IS NULL AND category_id IS NOT NULL)OR(transaction_type = \'income\' AND from_account_id IS NULL AND to_account_id IS NOT NULL AND category_id IS NULL AND subcategory_id IS NULL)OR(transaction_type = \'transfer\' AND from_account_id IS NOT NULL AND to_account_id IS NOT NULL AND from_account_id <> to_account_id AND category_id IS NULL AND subcategory_id IS NULL)OR(transaction_type = \'credit_card_charge\' AND from_account_id IS NULL AND to_account_id IS NOT NULL AND category_id IS NULL AND subcategory_id IS NULL)OR(transaction_type IN (\'initial_balance\', \'balance_reconciliation\') AND from_account_id IS NULL AND to_account_id IS NULL AND category_id IS NULL AND subcategory_id IS NULL)OR(transaction_type IN (\'debt\', \'balance_adjustment\') AND category_id IS NULL AND subcategory_id IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String bookId;
  final String transactionId;
  final String operationNamespace;
  final String operationId;
  final String transactionType;
  final String sourceCode;
  final String? fromAccountId;
  final String? toAccountId;
  final int amountMinor;
  final String currencyCode;
  final String? categoryId;
  final String? subcategoryId;
  final String? paymentMethod;
  final String? note;
  final int isExceptional;
  final String? actorMemberId;
  final String initiatedByPrincipalId;
  final String? commitmentId;
  final String? scheduleRuleId;
  final String? occurrenceId;
  final String? originReference;
  final String occurredAtUtc;
  final String localDate;
  final String timeZoneId;
  final String createdAtUtc;
  final String postingState;
  const Transaction({
    required this.bookId,
    required this.transactionId,
    required this.operationNamespace,
    required this.operationId,
    required this.transactionType,
    required this.sourceCode,
    this.fromAccountId,
    this.toAccountId,
    required this.amountMinor,
    required this.currencyCode,
    this.categoryId,
    this.subcategoryId,
    this.paymentMethod,
    this.note,
    required this.isExceptional,
    this.actorMemberId,
    required this.initiatedByPrincipalId,
    this.commitmentId,
    this.scheduleRuleId,
    this.occurrenceId,
    this.originReference,
    required this.occurredAtUtc,
    required this.localDate,
    required this.timeZoneId,
    required this.createdAtUtc,
    required this.postingState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['transaction_id'] = Variable<String>(transactionId);
    map['operation_namespace'] = Variable<String>(operationNamespace);
    map['operation_id'] = Variable<String>(operationId);
    map['transaction_type'] = Variable<String>(transactionType);
    map['source_code'] = Variable<String>(sourceCode);
    if (!nullToAbsent || fromAccountId != null) {
      map['from_account_id'] = Variable<String>(fromAccountId);
    }
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<String>(toAccountId);
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency_code'] = Variable<String>(currencyCode);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || subcategoryId != null) {
      map['subcategory_id'] = Variable<String>(subcategoryId);
    }
    if (!nullToAbsent || paymentMethod != null) {
      map['payment_method'] = Variable<String>(paymentMethod);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_exceptional'] = Variable<int>(isExceptional);
    if (!nullToAbsent || actorMemberId != null) {
      map['actor_member_id'] = Variable<String>(actorMemberId);
    }
    map['initiated_by_principal_id'] = Variable<String>(initiatedByPrincipalId);
    if (!nullToAbsent || commitmentId != null) {
      map['commitment_id'] = Variable<String>(commitmentId);
    }
    if (!nullToAbsent || scheduleRuleId != null) {
      map['schedule_rule_id'] = Variable<String>(scheduleRuleId);
    }
    if (!nullToAbsent || occurrenceId != null) {
      map['occurrence_id'] = Variable<String>(occurrenceId);
    }
    if (!nullToAbsent || originReference != null) {
      map['origin_reference'] = Variable<String>(originReference);
    }
    map['occurred_at_utc'] = Variable<String>(occurredAtUtc);
    map['local_date'] = Variable<String>(localDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    map['posting_state'] = Variable<String>(postingState);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      bookId: Value(bookId),
      transactionId: Value(transactionId),
      operationNamespace: Value(operationNamespace),
      operationId: Value(operationId),
      transactionType: Value(transactionType),
      sourceCode: Value(sourceCode),
      fromAccountId: fromAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(fromAccountId),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      amountMinor: Value(amountMinor),
      currencyCode: Value(currencyCode),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      subcategoryId: subcategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryId),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isExceptional: Value(isExceptional),
      actorMemberId: actorMemberId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorMemberId),
      initiatedByPrincipalId: Value(initiatedByPrincipalId),
      commitmentId: commitmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(commitmentId),
      scheduleRuleId: scheduleRuleId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleRuleId),
      occurrenceId: occurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceId),
      originReference: originReference == null && nullToAbsent
          ? const Value.absent()
          : Value(originReference),
      occurredAtUtc: Value(occurredAtUtc),
      localDate: Value(localDate),
      timeZoneId: Value(timeZoneId),
      createdAtUtc: Value(createdAtUtc),
      postingState: Value(postingState),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      bookId: serializer.fromJson<String>(json['book_id']),
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      operationNamespace: serializer.fromJson<String>(
        json['operation_namespace'],
      ),
      operationId: serializer.fromJson<String>(json['operation_id']),
      transactionType: serializer.fromJson<String>(json['transaction_type']),
      sourceCode: serializer.fromJson<String>(json['source_code']),
      fromAccountId: serializer.fromJson<String?>(json['from_account_id']),
      toAccountId: serializer.fromJson<String?>(json['to_account_id']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
      currencyCode: serializer.fromJson<String>(json['currency_code']),
      categoryId: serializer.fromJson<String?>(json['category_id']),
      subcategoryId: serializer.fromJson<String?>(json['subcategory_id']),
      paymentMethod: serializer.fromJson<String?>(json['payment_method']),
      note: serializer.fromJson<String?>(json['note']),
      isExceptional: serializer.fromJson<int>(json['is_exceptional']),
      actorMemberId: serializer.fromJson<String?>(json['actor_member_id']),
      initiatedByPrincipalId: serializer.fromJson<String>(
        json['initiated_by_principal_id'],
      ),
      commitmentId: serializer.fromJson<String?>(json['commitment_id']),
      scheduleRuleId: serializer.fromJson<String?>(json['schedule_rule_id']),
      occurrenceId: serializer.fromJson<String?>(json['occurrence_id']),
      originReference: serializer.fromJson<String?>(json['origin_reference']),
      occurredAtUtc: serializer.fromJson<String>(json['occurred_at_utc']),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
      postingState: serializer.fromJson<String>(json['posting_state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'transaction_id': serializer.toJson<String>(transactionId),
      'operation_namespace': serializer.toJson<String>(operationNamespace),
      'operation_id': serializer.toJson<String>(operationId),
      'transaction_type': serializer.toJson<String>(transactionType),
      'source_code': serializer.toJson<String>(sourceCode),
      'from_account_id': serializer.toJson<String?>(fromAccountId),
      'to_account_id': serializer.toJson<String?>(toAccountId),
      'amount_minor': serializer.toJson<int>(amountMinor),
      'currency_code': serializer.toJson<String>(currencyCode),
      'category_id': serializer.toJson<String?>(categoryId),
      'subcategory_id': serializer.toJson<String?>(subcategoryId),
      'payment_method': serializer.toJson<String?>(paymentMethod),
      'note': serializer.toJson<String?>(note),
      'is_exceptional': serializer.toJson<int>(isExceptional),
      'actor_member_id': serializer.toJson<String?>(actorMemberId),
      'initiated_by_principal_id': serializer.toJson<String>(
        initiatedByPrincipalId,
      ),
      'commitment_id': serializer.toJson<String?>(commitmentId),
      'schedule_rule_id': serializer.toJson<String?>(scheduleRuleId),
      'occurrence_id': serializer.toJson<String?>(occurrenceId),
      'origin_reference': serializer.toJson<String?>(originReference),
      'occurred_at_utc': serializer.toJson<String>(occurredAtUtc),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
      'posting_state': serializer.toJson<String>(postingState),
    };
  }

  Transaction copyWith({
    String? bookId,
    String? transactionId,
    String? operationNamespace,
    String? operationId,
    String? transactionType,
    String? sourceCode,
    Value<String?> fromAccountId = const Value.absent(),
    Value<String?> toAccountId = const Value.absent(),
    int? amountMinor,
    String? currencyCode,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> subcategoryId = const Value.absent(),
    Value<String?> paymentMethod = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? isExceptional,
    Value<String?> actorMemberId = const Value.absent(),
    String? initiatedByPrincipalId,
    Value<String?> commitmentId = const Value.absent(),
    Value<String?> scheduleRuleId = const Value.absent(),
    Value<String?> occurrenceId = const Value.absent(),
    Value<String?> originReference = const Value.absent(),
    String? occurredAtUtc,
    String? localDate,
    String? timeZoneId,
    String? createdAtUtc,
    String? postingState,
  }) => Transaction(
    bookId: bookId ?? this.bookId,
    transactionId: transactionId ?? this.transactionId,
    operationNamespace: operationNamespace ?? this.operationNamespace,
    operationId: operationId ?? this.operationId,
    transactionType: transactionType ?? this.transactionType,
    sourceCode: sourceCode ?? this.sourceCode,
    fromAccountId: fromAccountId.present
        ? fromAccountId.value
        : this.fromAccountId,
    toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
    amountMinor: amountMinor ?? this.amountMinor,
    currencyCode: currencyCode ?? this.currencyCode,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    subcategoryId: subcategoryId.present
        ? subcategoryId.value
        : this.subcategoryId,
    paymentMethod: paymentMethod.present
        ? paymentMethod.value
        : this.paymentMethod,
    note: note.present ? note.value : this.note,
    isExceptional: isExceptional ?? this.isExceptional,
    actorMemberId: actorMemberId.present
        ? actorMemberId.value
        : this.actorMemberId,
    initiatedByPrincipalId:
        initiatedByPrincipalId ?? this.initiatedByPrincipalId,
    commitmentId: commitmentId.present ? commitmentId.value : this.commitmentId,
    scheduleRuleId: scheduleRuleId.present
        ? scheduleRuleId.value
        : this.scheduleRuleId,
    occurrenceId: occurrenceId.present ? occurrenceId.value : this.occurrenceId,
    originReference: originReference.present
        ? originReference.value
        : this.originReference,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    postingState: postingState ?? this.postingState,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      operationNamespace: data.operationNamespace.present
          ? data.operationNamespace.value
          : this.operationNamespace,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      transactionType: data.transactionType.present
          ? data.transactionType.value
          : this.transactionType,
      sourceCode: data.sourceCode.present
          ? data.sourceCode.value
          : this.sourceCode,
      fromAccountId: data.fromAccountId.present
          ? data.fromAccountId.value
          : this.fromAccountId,
      toAccountId: data.toAccountId.present
          ? data.toAccountId.value
          : this.toAccountId,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      subcategoryId: data.subcategoryId.present
          ? data.subcategoryId.value
          : this.subcategoryId,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      note: data.note.present ? data.note.value : this.note,
      isExceptional: data.isExceptional.present
          ? data.isExceptional.value
          : this.isExceptional,
      actorMemberId: data.actorMemberId.present
          ? data.actorMemberId.value
          : this.actorMemberId,
      initiatedByPrincipalId: data.initiatedByPrincipalId.present
          ? data.initiatedByPrincipalId.value
          : this.initiatedByPrincipalId,
      commitmentId: data.commitmentId.present
          ? data.commitmentId.value
          : this.commitmentId,
      scheduleRuleId: data.scheduleRuleId.present
          ? data.scheduleRuleId.value
          : this.scheduleRuleId,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      originReference: data.originReference.present
          ? data.originReference.value
          : this.originReference,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      postingState: data.postingState.present
          ? data.postingState.value
          : this.postingState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('bookId: $bookId, ')
          ..write('transactionId: $transactionId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('transactionType: $transactionType, ')
          ..write('sourceCode: $sourceCode, ')
          ..write('fromAccountId: $fromAccountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('note: $note, ')
          ..write('isExceptional: $isExceptional, ')
          ..write('actorMemberId: $actorMemberId, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('scheduleRuleId: $scheduleRuleId, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('originReference: $originReference, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('postingState: $postingState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    bookId,
    transactionId,
    operationNamespace,
    operationId,
    transactionType,
    sourceCode,
    fromAccountId,
    toAccountId,
    amountMinor,
    currencyCode,
    categoryId,
    subcategoryId,
    paymentMethod,
    note,
    isExceptional,
    actorMemberId,
    initiatedByPrincipalId,
    commitmentId,
    scheduleRuleId,
    occurrenceId,
    originReference,
    occurredAtUtc,
    localDate,
    timeZoneId,
    createdAtUtc,
    postingState,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.bookId == this.bookId &&
          other.transactionId == this.transactionId &&
          other.operationNamespace == this.operationNamespace &&
          other.operationId == this.operationId &&
          other.transactionType == this.transactionType &&
          other.sourceCode == this.sourceCode &&
          other.fromAccountId == this.fromAccountId &&
          other.toAccountId == this.toAccountId &&
          other.amountMinor == this.amountMinor &&
          other.currencyCode == this.currencyCode &&
          other.categoryId == this.categoryId &&
          other.subcategoryId == this.subcategoryId &&
          other.paymentMethod == this.paymentMethod &&
          other.note == this.note &&
          other.isExceptional == this.isExceptional &&
          other.actorMemberId == this.actorMemberId &&
          other.initiatedByPrincipalId == this.initiatedByPrincipalId &&
          other.commitmentId == this.commitmentId &&
          other.scheduleRuleId == this.scheduleRuleId &&
          other.occurrenceId == this.occurrenceId &&
          other.originReference == this.originReference &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId &&
          other.createdAtUtc == this.createdAtUtc &&
          other.postingState == this.postingState);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> bookId;
  final Value<String> transactionId;
  final Value<String> operationNamespace;
  final Value<String> operationId;
  final Value<String> transactionType;
  final Value<String> sourceCode;
  final Value<String?> fromAccountId;
  final Value<String?> toAccountId;
  final Value<int> amountMinor;
  final Value<String> currencyCode;
  final Value<String?> categoryId;
  final Value<String?> subcategoryId;
  final Value<String?> paymentMethod;
  final Value<String?> note;
  final Value<int> isExceptional;
  final Value<String?> actorMemberId;
  final Value<String> initiatedByPrincipalId;
  final Value<String?> commitmentId;
  final Value<String?> scheduleRuleId;
  final Value<String?> occurrenceId;
  final Value<String?> originReference;
  final Value<String> occurredAtUtc;
  final Value<String> localDate;
  final Value<String> timeZoneId;
  final Value<String> createdAtUtc;
  final Value<String> postingState;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.bookId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.operationNamespace = const Value.absent(),
    this.operationId = const Value.absent(),
    this.transactionType = const Value.absent(),
    this.sourceCode = const Value.absent(),
    this.fromAccountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.note = const Value.absent(),
    this.isExceptional = const Value.absent(),
    this.actorMemberId = const Value.absent(),
    this.initiatedByPrincipalId = const Value.absent(),
    this.commitmentId = const Value.absent(),
    this.scheduleRuleId = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.originReference = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.postingState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String bookId,
    required String transactionId,
    required String operationNamespace,
    required String operationId,
    required String transactionType,
    required String sourceCode,
    this.fromAccountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    required int amountMinor,
    required String currencyCode,
    this.categoryId = const Value.absent(),
    this.subcategoryId = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.note = const Value.absent(),
    this.isExceptional = const Value.absent(),
    this.actorMemberId = const Value.absent(),
    required String initiatedByPrincipalId,
    this.commitmentId = const Value.absent(),
    this.scheduleRuleId = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.originReference = const Value.absent(),
    required String occurredAtUtc,
    required String localDate,
    required String timeZoneId,
    required String createdAtUtc,
    this.postingState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       transactionId = Value(transactionId),
       operationNamespace = Value(operationNamespace),
       operationId = Value(operationId),
       transactionType = Value(transactionType),
       sourceCode = Value(sourceCode),
       amountMinor = Value(amountMinor),
       currencyCode = Value(currencyCode),
       initiatedByPrincipalId = Value(initiatedByPrincipalId),
       occurredAtUtc = Value(occurredAtUtc),
       localDate = Value(localDate),
       timeZoneId = Value(timeZoneId),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Transaction> custom({
    Expression<String>? bookId,
    Expression<String>? transactionId,
    Expression<String>? operationNamespace,
    Expression<String>? operationId,
    Expression<String>? transactionType,
    Expression<String>? sourceCode,
    Expression<String>? fromAccountId,
    Expression<String>? toAccountId,
    Expression<int>? amountMinor,
    Expression<String>? currencyCode,
    Expression<String>? categoryId,
    Expression<String>? subcategoryId,
    Expression<String>? paymentMethod,
    Expression<String>? note,
    Expression<int>? isExceptional,
    Expression<String>? actorMemberId,
    Expression<String>? initiatedByPrincipalId,
    Expression<String>? commitmentId,
    Expression<String>? scheduleRuleId,
    Expression<String>? occurrenceId,
    Expression<String>? originReference,
    Expression<String>? occurredAtUtc,
    Expression<String>? localDate,
    Expression<String>? timeZoneId,
    Expression<String>? createdAtUtc,
    Expression<String>? postingState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (operationNamespace != null) 'operation_namespace': operationNamespace,
      if (operationId != null) 'operation_id': operationId,
      if (transactionType != null) 'transaction_type': transactionType,
      if (sourceCode != null) 'source_code': sourceCode,
      if (fromAccountId != null) 'from_account_id': fromAccountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (categoryId != null) 'category_id': categoryId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (note != null) 'note': note,
      if (isExceptional != null) 'is_exceptional': isExceptional,
      if (actorMemberId != null) 'actor_member_id': actorMemberId,
      if (initiatedByPrincipalId != null)
        'initiated_by_principal_id': initiatedByPrincipalId,
      if (commitmentId != null) 'commitment_id': commitmentId,
      if (scheduleRuleId != null) 'schedule_rule_id': scheduleRuleId,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (originReference != null) 'origin_reference': originReference,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (localDate != null) 'local_date': localDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (postingState != null) 'posting_state': postingState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? transactionId,
    Value<String>? operationNamespace,
    Value<String>? operationId,
    Value<String>? transactionType,
    Value<String>? sourceCode,
    Value<String?>? fromAccountId,
    Value<String?>? toAccountId,
    Value<int>? amountMinor,
    Value<String>? currencyCode,
    Value<String?>? categoryId,
    Value<String?>? subcategoryId,
    Value<String?>? paymentMethod,
    Value<String?>? note,
    Value<int>? isExceptional,
    Value<String?>? actorMemberId,
    Value<String>? initiatedByPrincipalId,
    Value<String?>? commitmentId,
    Value<String?>? scheduleRuleId,
    Value<String?>? occurrenceId,
    Value<String?>? originReference,
    Value<String>? occurredAtUtc,
    Value<String>? localDate,
    Value<String>? timeZoneId,
    Value<String>? createdAtUtc,
    Value<String>? postingState,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      bookId: bookId ?? this.bookId,
      transactionId: transactionId ?? this.transactionId,
      operationNamespace: operationNamespace ?? this.operationNamespace,
      operationId: operationId ?? this.operationId,
      transactionType: transactionType ?? this.transactionType,
      sourceCode: sourceCode ?? this.sourceCode,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      amountMinor: amountMinor ?? this.amountMinor,
      currencyCode: currencyCode ?? this.currencyCode,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      note: note ?? this.note,
      isExceptional: isExceptional ?? this.isExceptional,
      actorMemberId: actorMemberId ?? this.actorMemberId,
      initiatedByPrincipalId:
          initiatedByPrincipalId ?? this.initiatedByPrincipalId,
      commitmentId: commitmentId ?? this.commitmentId,
      scheduleRuleId: scheduleRuleId ?? this.scheduleRuleId,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      originReference: originReference ?? this.originReference,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      localDate: localDate ?? this.localDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      postingState: postingState ?? this.postingState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (operationNamespace.present) {
      map['operation_namespace'] = Variable<String>(operationNamespace.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (transactionType.present) {
      map['transaction_type'] = Variable<String>(transactionType.value);
    }
    if (sourceCode.present) {
      map['source_code'] = Variable<String>(sourceCode.value);
    }
    if (fromAccountId.present) {
      map['from_account_id'] = Variable<String>(fromAccountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (subcategoryId.present) {
      map['subcategory_id'] = Variable<String>(subcategoryId.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isExceptional.present) {
      map['is_exceptional'] = Variable<int>(isExceptional.value);
    }
    if (actorMemberId.present) {
      map['actor_member_id'] = Variable<String>(actorMemberId.value);
    }
    if (initiatedByPrincipalId.present) {
      map['initiated_by_principal_id'] = Variable<String>(
        initiatedByPrincipalId.value,
      );
    }
    if (commitmentId.present) {
      map['commitment_id'] = Variable<String>(commitmentId.value);
    }
    if (scheduleRuleId.present) {
      map['schedule_rule_id'] = Variable<String>(scheduleRuleId.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (originReference.present) {
      map['origin_reference'] = Variable<String>(originReference.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<String>(occurredAtUtc.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (postingState.present) {
      map['posting_state'] = Variable<String>(postingState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('transactionId: $transactionId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('transactionType: $transactionType, ')
          ..write('sourceCode: $sourceCode, ')
          ..write('fromAccountId: $fromAccountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('categoryId: $categoryId, ')
          ..write('subcategoryId: $subcategoryId, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('note: $note, ')
          ..write('isExceptional: $isExceptional, ')
          ..write('actorMemberId: $actorMemberId, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('scheduleRuleId: $scheduleRuleId, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('originReference: $originReference, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('postingState: $postingState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class IdempotencyTransactions extends Table
    with TableInfo<IdempotencyTransactions, IdempotencyTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  IdempotencyTransactions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _operationNamespaceMeta =
      const VerificationMeta('operationNamespace');
  late final GeneratedColumn<String> operationNamespace =
      GeneratedColumn<String>(
        'operation_namespace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta(
    'ordinal',
  );
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(ordinal) = \'integer\' AND ordinal >= 1)',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    operationNamespace,
    operationId,
    ordinal,
    transactionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'idempotency_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<IdempotencyTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('operation_namespace')) {
      context.handle(
        _operationNamespaceMeta,
        operationNamespace.isAcceptableOrUnknown(
          data['operation_namespace']!,
          _operationNamespaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationNamespaceMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(
        _ordinalMeta,
        ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta),
      );
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    bookId,
    operationNamespace,
    operationId,
    ordinal,
  };
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, transactionId},
  ];
  @override
  IdempotencyTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IdempotencyTransaction(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      operationNamespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_namespace'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
    );
  }

  @override
  IdempotencyTransactions createAlias(String alias) {
    return IdempotencyTransactions(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, operation_namespace, operation_id, ordinal)',
    'UNIQUE(book_id, transaction_id)',
    'FOREIGN KEY(book_id, operation_namespace, operation_id)REFERENCES financial_idempotency_receipts(book_id, operation_namespace, operation_id)ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, operation_namespace, operation_id, transaction_id)REFERENCES transactions(book_id, operation_namespace, operation_id, transaction_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class IdempotencyTransaction extends DataClass
    implements Insertable<IdempotencyTransaction> {
  final String bookId;
  final String operationNamespace;
  final String operationId;
  final int ordinal;
  final String transactionId;
  const IdempotencyTransaction({
    required this.bookId,
    required this.operationNamespace,
    required this.operationId,
    required this.ordinal,
    required this.transactionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['operation_namespace'] = Variable<String>(operationNamespace);
    map['operation_id'] = Variable<String>(operationId);
    map['ordinal'] = Variable<int>(ordinal);
    map['transaction_id'] = Variable<String>(transactionId);
    return map;
  }

  IdempotencyTransactionsCompanion toCompanion(bool nullToAbsent) {
    return IdempotencyTransactionsCompanion(
      bookId: Value(bookId),
      operationNamespace: Value(operationNamespace),
      operationId: Value(operationId),
      ordinal: Value(ordinal),
      transactionId: Value(transactionId),
    );
  }

  factory IdempotencyTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IdempotencyTransaction(
      bookId: serializer.fromJson<String>(json['book_id']),
      operationNamespace: serializer.fromJson<String>(
        json['operation_namespace'],
      ),
      operationId: serializer.fromJson<String>(json['operation_id']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      transactionId: serializer.fromJson<String>(json['transaction_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'operation_namespace': serializer.toJson<String>(operationNamespace),
      'operation_id': serializer.toJson<String>(operationId),
      'ordinal': serializer.toJson<int>(ordinal),
      'transaction_id': serializer.toJson<String>(transactionId),
    };
  }

  IdempotencyTransaction copyWith({
    String? bookId,
    String? operationNamespace,
    String? operationId,
    int? ordinal,
    String? transactionId,
  }) => IdempotencyTransaction(
    bookId: bookId ?? this.bookId,
    operationNamespace: operationNamespace ?? this.operationNamespace,
    operationId: operationId ?? this.operationId,
    ordinal: ordinal ?? this.ordinal,
    transactionId: transactionId ?? this.transactionId,
  );
  IdempotencyTransaction copyWithCompanion(
    IdempotencyTransactionsCompanion data,
  ) {
    return IdempotencyTransaction(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      operationNamespace: data.operationNamespace.present
          ? data.operationNamespace.value
          : this.operationNamespace,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IdempotencyTransaction(')
          ..write('bookId: $bookId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('ordinal: $ordinal, ')
          ..write('transactionId: $transactionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    operationNamespace,
    operationId,
    ordinal,
    transactionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IdempotencyTransaction &&
          other.bookId == this.bookId &&
          other.operationNamespace == this.operationNamespace &&
          other.operationId == this.operationId &&
          other.ordinal == this.ordinal &&
          other.transactionId == this.transactionId);
}

class IdempotencyTransactionsCompanion
    extends UpdateCompanion<IdempotencyTransaction> {
  final Value<String> bookId;
  final Value<String> operationNamespace;
  final Value<String> operationId;
  final Value<int> ordinal;
  final Value<String> transactionId;
  final Value<int> rowid;
  const IdempotencyTransactionsCompanion({
    this.bookId = const Value.absent(),
    this.operationNamespace = const Value.absent(),
    this.operationId = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IdempotencyTransactionsCompanion.insert({
    required String bookId,
    required String operationNamespace,
    required String operationId,
    required int ordinal,
    required String transactionId,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       operationNamespace = Value(operationNamespace),
       operationId = Value(operationId),
       ordinal = Value(ordinal),
       transactionId = Value(transactionId);
  static Insertable<IdempotencyTransaction> custom({
    Expression<String>? bookId,
    Expression<String>? operationNamespace,
    Expression<String>? operationId,
    Expression<int>? ordinal,
    Expression<String>? transactionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (operationNamespace != null) 'operation_namespace': operationNamespace,
      if (operationId != null) 'operation_id': operationId,
      if (ordinal != null) 'ordinal': ordinal,
      if (transactionId != null) 'transaction_id': transactionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IdempotencyTransactionsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? operationNamespace,
    Value<String>? operationId,
    Value<int>? ordinal,
    Value<String>? transactionId,
    Value<int>? rowid,
  }) {
    return IdempotencyTransactionsCompanion(
      bookId: bookId ?? this.bookId,
      operationNamespace: operationNamespace ?? this.operationNamespace,
      operationId: operationId ?? this.operationId,
      ordinal: ordinal ?? this.ordinal,
      transactionId: transactionId ?? this.transactionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (operationNamespace.present) {
      map['operation_namespace'] = Variable<String>(operationNamespace.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IdempotencyTransactionsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('ordinal: $ordinal, ')
          ..write('transactionId: $transactionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackingStarts extends Table
    with TableInfo<TrackingStarts, TrackingStart> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackingStarts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _trackingStartedAtUtcMeta =
      const VerificationMeta('trackingStartedAtUtc');
  late final GeneratedColumn<String> trackingStartedAtUtc =
      GeneratedColumn<String>(
        'tracking_started_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') = local_date)',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(time_zone_id)) > 0)',
  );
  static const VerificationMeta _openingStateCodeMeta = const VerificationMeta(
    'openingStateCode',
  );
  late final GeneratedColumn<String> openingStateCode = GeneratedColumn<String>(
    'opening_state_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (opening_state_code IN (\'positive_confirmed\', \'zero_confirmed\', \'not_entered\'))',
  );
  static const VerificationMeta _provenanceTypeMeta = const VerificationMeta(
    'provenanceType',
  );
  late final GeneratedColumn<String> provenanceType = GeneratedColumn<String>(
    'provenance_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(provenance_type)) > 0)',
  );
  static const VerificationMeta _provenanceReferenceMeta =
      const VerificationMeta('provenanceReference');
  late final GeneratedColumn<String> provenanceReference =
      GeneratedColumn<String>(
        'provenance_reference',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _openingBalanceOperationNamespaceMeta =
      const VerificationMeta('openingBalanceOperationNamespace');
  late final GeneratedColumn<String> openingBalanceOperationNamespace =
      GeneratedColumn<String>(
        'opening_balance_operation_namespace',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _openingBalanceOperationIdMeta =
      const VerificationMeta('openingBalanceOperationId');
  late final GeneratedColumn<String> openingBalanceOperationId =
      GeneratedColumn<String>(
        'opening_balance_operation_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _openingBalanceResultOrdinalMeta =
      const VerificationMeta('openingBalanceResultOrdinal');
  late final GeneratedColumn<int> openingBalanceResultOrdinal =
      GeneratedColumn<int>(
        'opening_balance_result_ordinal',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    accountId,
    trackingStartedAtUtc,
    localDate,
    timeZoneId,
    openingStateCode,
    provenanceType,
    provenanceReference,
    openingBalanceOperationNamespace,
    openingBalanceOperationId,
    openingBalanceResultOrdinal,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracking_starts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackingStart> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('tracking_started_at_utc')) {
      context.handle(
        _trackingStartedAtUtcMeta,
        trackingStartedAtUtc.isAcceptableOrUnknown(
          data['tracking_started_at_utc']!,
          _trackingStartedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackingStartedAtUtcMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    if (data.containsKey('opening_state_code')) {
      context.handle(
        _openingStateCodeMeta,
        openingStateCode.isAcceptableOrUnknown(
          data['opening_state_code']!,
          _openingStateCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingStateCodeMeta);
    }
    if (data.containsKey('provenance_type')) {
      context.handle(
        _provenanceTypeMeta,
        provenanceType.isAcceptableOrUnknown(
          data['provenance_type']!,
          _provenanceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_provenanceTypeMeta);
    }
    if (data.containsKey('provenance_reference')) {
      context.handle(
        _provenanceReferenceMeta,
        provenanceReference.isAcceptableOrUnknown(
          data['provenance_reference']!,
          _provenanceReferenceMeta,
        ),
      );
    }
    if (data.containsKey('opening_balance_operation_namespace')) {
      context.handle(
        _openingBalanceOperationNamespaceMeta,
        openingBalanceOperationNamespace.isAcceptableOrUnknown(
          data['opening_balance_operation_namespace']!,
          _openingBalanceOperationNamespaceMeta,
        ),
      );
    }
    if (data.containsKey('opening_balance_operation_id')) {
      context.handle(
        _openingBalanceOperationIdMeta,
        openingBalanceOperationId.isAcceptableOrUnknown(
          data['opening_balance_operation_id']!,
          _openingBalanceOperationIdMeta,
        ),
      );
    }
    if (data.containsKey('opening_balance_result_ordinal')) {
      context.handle(
        _openingBalanceResultOrdinalMeta,
        openingBalanceResultOrdinal.isAcceptableOrUnknown(
          data['opening_balance_result_ordinal']!,
          _openingBalanceResultOrdinalMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, accountId};
  @override
  TrackingStart map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackingStart(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      trackingStartedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_started_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      openingStateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening_state_code'],
      )!,
      provenanceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance_type'],
      )!,
      provenanceReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance_reference'],
      ),
      openingBalanceOperationNamespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening_balance_operation_namespace'],
      ),
      openingBalanceOperationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening_balance_operation_id'],
      ),
      openingBalanceResultOrdinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_balance_result_ordinal'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  TrackingStarts createAlias(String alias) {
    return TrackingStarts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, account_id)',
    'FOREIGN KEY(book_id, account_id)REFERENCES accounts(book_id, account_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, opening_balance_operation_namespace, opening_balance_operation_id, opening_balance_result_ordinal)REFERENCES idempotency_transactions(book_id, operation_namespace, operation_id, ordinal)ON UPDATE RESTRICT ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    'CHECK((opening_state_code = \'positive_confirmed\' AND opening_balance_operation_namespace = \'opening_balance\' AND opening_balance_operation_id IS NOT NULL AND length(trim(opening_balance_operation_id)) > 0 AND opening_balance_result_ordinal = 1)OR(opening_state_code IN (\'zero_confirmed\', \'not_entered\') AND opening_balance_operation_namespace IS NULL AND opening_balance_operation_id IS NULL AND opening_balance_result_ordinal IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackingStart extends DataClass implements Insertable<TrackingStart> {
  final String bookId;
  final String accountId;
  final String trackingStartedAtUtc;
  final String localDate;
  final String timeZoneId;
  final String openingStateCode;
  final String provenanceType;
  final String? provenanceReference;
  final String? openingBalanceOperationNamespace;
  final String? openingBalanceOperationId;
  final int? openingBalanceResultOrdinal;
  final String createdAtUtc;
  const TrackingStart({
    required this.bookId,
    required this.accountId,
    required this.trackingStartedAtUtc,
    required this.localDate,
    required this.timeZoneId,
    required this.openingStateCode,
    required this.provenanceType,
    this.provenanceReference,
    this.openingBalanceOperationNamespace,
    this.openingBalanceOperationId,
    this.openingBalanceResultOrdinal,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['account_id'] = Variable<String>(accountId);
    map['tracking_started_at_utc'] = Variable<String>(trackingStartedAtUtc);
    map['local_date'] = Variable<String>(localDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['opening_state_code'] = Variable<String>(openingStateCode);
    map['provenance_type'] = Variable<String>(provenanceType);
    if (!nullToAbsent || provenanceReference != null) {
      map['provenance_reference'] = Variable<String>(provenanceReference);
    }
    if (!nullToAbsent || openingBalanceOperationNamespace != null) {
      map['opening_balance_operation_namespace'] = Variable<String>(
        openingBalanceOperationNamespace,
      );
    }
    if (!nullToAbsent || openingBalanceOperationId != null) {
      map['opening_balance_operation_id'] = Variable<String>(
        openingBalanceOperationId,
      );
    }
    if (!nullToAbsent || openingBalanceResultOrdinal != null) {
      map['opening_balance_result_ordinal'] = Variable<int>(
        openingBalanceResultOrdinal,
      );
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  TrackingStartsCompanion toCompanion(bool nullToAbsent) {
    return TrackingStartsCompanion(
      bookId: Value(bookId),
      accountId: Value(accountId),
      trackingStartedAtUtc: Value(trackingStartedAtUtc),
      localDate: Value(localDate),
      timeZoneId: Value(timeZoneId),
      openingStateCode: Value(openingStateCode),
      provenanceType: Value(provenanceType),
      provenanceReference: provenanceReference == null && nullToAbsent
          ? const Value.absent()
          : Value(provenanceReference),
      openingBalanceOperationNamespace:
          openingBalanceOperationNamespace == null && nullToAbsent
          ? const Value.absent()
          : Value(openingBalanceOperationNamespace),
      openingBalanceOperationId:
          openingBalanceOperationId == null && nullToAbsent
          ? const Value.absent()
          : Value(openingBalanceOperationId),
      openingBalanceResultOrdinal:
          openingBalanceResultOrdinal == null && nullToAbsent
          ? const Value.absent()
          : Value(openingBalanceResultOrdinal),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory TrackingStart.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackingStart(
      bookId: serializer.fromJson<String>(json['book_id']),
      accountId: serializer.fromJson<String>(json['account_id']),
      trackingStartedAtUtc: serializer.fromJson<String>(
        json['tracking_started_at_utc'],
      ),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
      openingStateCode: serializer.fromJson<String>(json['opening_state_code']),
      provenanceType: serializer.fromJson<String>(json['provenance_type']),
      provenanceReference: serializer.fromJson<String?>(
        json['provenance_reference'],
      ),
      openingBalanceOperationNamespace: serializer.fromJson<String?>(
        json['opening_balance_operation_namespace'],
      ),
      openingBalanceOperationId: serializer.fromJson<String?>(
        json['opening_balance_operation_id'],
      ),
      openingBalanceResultOrdinal: serializer.fromJson<int?>(
        json['opening_balance_result_ordinal'],
      ),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'account_id': serializer.toJson<String>(accountId),
      'tracking_started_at_utc': serializer.toJson<String>(
        trackingStartedAtUtc,
      ),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
      'opening_state_code': serializer.toJson<String>(openingStateCode),
      'provenance_type': serializer.toJson<String>(provenanceType),
      'provenance_reference': serializer.toJson<String?>(provenanceReference),
      'opening_balance_operation_namespace': serializer.toJson<String?>(
        openingBalanceOperationNamespace,
      ),
      'opening_balance_operation_id': serializer.toJson<String?>(
        openingBalanceOperationId,
      ),
      'opening_balance_result_ordinal': serializer.toJson<int?>(
        openingBalanceResultOrdinal,
      ),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  TrackingStart copyWith({
    String? bookId,
    String? accountId,
    String? trackingStartedAtUtc,
    String? localDate,
    String? timeZoneId,
    String? openingStateCode,
    String? provenanceType,
    Value<String?> provenanceReference = const Value.absent(),
    Value<String?> openingBalanceOperationNamespace = const Value.absent(),
    Value<String?> openingBalanceOperationId = const Value.absent(),
    Value<int?> openingBalanceResultOrdinal = const Value.absent(),
    String? createdAtUtc,
  }) => TrackingStart(
    bookId: bookId ?? this.bookId,
    accountId: accountId ?? this.accountId,
    trackingStartedAtUtc: trackingStartedAtUtc ?? this.trackingStartedAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    openingStateCode: openingStateCode ?? this.openingStateCode,
    provenanceType: provenanceType ?? this.provenanceType,
    provenanceReference: provenanceReference.present
        ? provenanceReference.value
        : this.provenanceReference,
    openingBalanceOperationNamespace: openingBalanceOperationNamespace.present
        ? openingBalanceOperationNamespace.value
        : this.openingBalanceOperationNamespace,
    openingBalanceOperationId: openingBalanceOperationId.present
        ? openingBalanceOperationId.value
        : this.openingBalanceOperationId,
    openingBalanceResultOrdinal: openingBalanceResultOrdinal.present
        ? openingBalanceResultOrdinal.value
        : this.openingBalanceResultOrdinal,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  TrackingStart copyWithCompanion(TrackingStartsCompanion data) {
    return TrackingStart(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      trackingStartedAtUtc: data.trackingStartedAtUtc.present
          ? data.trackingStartedAtUtc.value
          : this.trackingStartedAtUtc,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      openingStateCode: data.openingStateCode.present
          ? data.openingStateCode.value
          : this.openingStateCode,
      provenanceType: data.provenanceType.present
          ? data.provenanceType.value
          : this.provenanceType,
      provenanceReference: data.provenanceReference.present
          ? data.provenanceReference.value
          : this.provenanceReference,
      openingBalanceOperationNamespace:
          data.openingBalanceOperationNamespace.present
          ? data.openingBalanceOperationNamespace.value
          : this.openingBalanceOperationNamespace,
      openingBalanceOperationId: data.openingBalanceOperationId.present
          ? data.openingBalanceOperationId.value
          : this.openingBalanceOperationId,
      openingBalanceResultOrdinal: data.openingBalanceResultOrdinal.present
          ? data.openingBalanceResultOrdinal.value
          : this.openingBalanceResultOrdinal,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackingStart(')
          ..write('bookId: $bookId, ')
          ..write('accountId: $accountId, ')
          ..write('trackingStartedAtUtc: $trackingStartedAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('openingStateCode: $openingStateCode, ')
          ..write('provenanceType: $provenanceType, ')
          ..write('provenanceReference: $provenanceReference, ')
          ..write(
            'openingBalanceOperationNamespace: $openingBalanceOperationNamespace, ',
          )
          ..write('openingBalanceOperationId: $openingBalanceOperationId, ')
          ..write('openingBalanceResultOrdinal: $openingBalanceResultOrdinal, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    accountId,
    trackingStartedAtUtc,
    localDate,
    timeZoneId,
    openingStateCode,
    provenanceType,
    provenanceReference,
    openingBalanceOperationNamespace,
    openingBalanceOperationId,
    openingBalanceResultOrdinal,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackingStart &&
          other.bookId == this.bookId &&
          other.accountId == this.accountId &&
          other.trackingStartedAtUtc == this.trackingStartedAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId &&
          other.openingStateCode == this.openingStateCode &&
          other.provenanceType == this.provenanceType &&
          other.provenanceReference == this.provenanceReference &&
          other.openingBalanceOperationNamespace ==
              this.openingBalanceOperationNamespace &&
          other.openingBalanceOperationId == this.openingBalanceOperationId &&
          other.openingBalanceResultOrdinal ==
              this.openingBalanceResultOrdinal &&
          other.createdAtUtc == this.createdAtUtc);
}

class TrackingStartsCompanion extends UpdateCompanion<TrackingStart> {
  final Value<String> bookId;
  final Value<String> accountId;
  final Value<String> trackingStartedAtUtc;
  final Value<String> localDate;
  final Value<String> timeZoneId;
  final Value<String> openingStateCode;
  final Value<String> provenanceType;
  final Value<String?> provenanceReference;
  final Value<String?> openingBalanceOperationNamespace;
  final Value<String?> openingBalanceOperationId;
  final Value<int?> openingBalanceResultOrdinal;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const TrackingStartsCompanion({
    this.bookId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.trackingStartedAtUtc = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.openingStateCode = const Value.absent(),
    this.provenanceType = const Value.absent(),
    this.provenanceReference = const Value.absent(),
    this.openingBalanceOperationNamespace = const Value.absent(),
    this.openingBalanceOperationId = const Value.absent(),
    this.openingBalanceResultOrdinal = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackingStartsCompanion.insert({
    required String bookId,
    required String accountId,
    required String trackingStartedAtUtc,
    required String localDate,
    required String timeZoneId,
    required String openingStateCode,
    required String provenanceType,
    this.provenanceReference = const Value.absent(),
    this.openingBalanceOperationNamespace = const Value.absent(),
    this.openingBalanceOperationId = const Value.absent(),
    this.openingBalanceResultOrdinal = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       accountId = Value(accountId),
       trackingStartedAtUtc = Value(trackingStartedAtUtc),
       localDate = Value(localDate),
       timeZoneId = Value(timeZoneId),
       openingStateCode = Value(openingStateCode),
       provenanceType = Value(provenanceType),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<TrackingStart> custom({
    Expression<String>? bookId,
    Expression<String>? accountId,
    Expression<String>? trackingStartedAtUtc,
    Expression<String>? localDate,
    Expression<String>? timeZoneId,
    Expression<String>? openingStateCode,
    Expression<String>? provenanceType,
    Expression<String>? provenanceReference,
    Expression<String>? openingBalanceOperationNamespace,
    Expression<String>? openingBalanceOperationId,
    Expression<int>? openingBalanceResultOrdinal,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (accountId != null) 'account_id': accountId,
      if (trackingStartedAtUtc != null)
        'tracking_started_at_utc': trackingStartedAtUtc,
      if (localDate != null) 'local_date': localDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (openingStateCode != null) 'opening_state_code': openingStateCode,
      if (provenanceType != null) 'provenance_type': provenanceType,
      if (provenanceReference != null)
        'provenance_reference': provenanceReference,
      if (openingBalanceOperationNamespace != null)
        'opening_balance_operation_namespace': openingBalanceOperationNamespace,
      if (openingBalanceOperationId != null)
        'opening_balance_operation_id': openingBalanceOperationId,
      if (openingBalanceResultOrdinal != null)
        'opening_balance_result_ordinal': openingBalanceResultOrdinal,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackingStartsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? accountId,
    Value<String>? trackingStartedAtUtc,
    Value<String>? localDate,
    Value<String>? timeZoneId,
    Value<String>? openingStateCode,
    Value<String>? provenanceType,
    Value<String?>? provenanceReference,
    Value<String?>? openingBalanceOperationNamespace,
    Value<String?>? openingBalanceOperationId,
    Value<int?>? openingBalanceResultOrdinal,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return TrackingStartsCompanion(
      bookId: bookId ?? this.bookId,
      accountId: accountId ?? this.accountId,
      trackingStartedAtUtc: trackingStartedAtUtc ?? this.trackingStartedAtUtc,
      localDate: localDate ?? this.localDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      openingStateCode: openingStateCode ?? this.openingStateCode,
      provenanceType: provenanceType ?? this.provenanceType,
      provenanceReference: provenanceReference ?? this.provenanceReference,
      openingBalanceOperationNamespace:
          openingBalanceOperationNamespace ??
          this.openingBalanceOperationNamespace,
      openingBalanceOperationId:
          openingBalanceOperationId ?? this.openingBalanceOperationId,
      openingBalanceResultOrdinal:
          openingBalanceResultOrdinal ?? this.openingBalanceResultOrdinal,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (trackingStartedAtUtc.present) {
      map['tracking_started_at_utc'] = Variable<String>(
        trackingStartedAtUtc.value,
      );
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (openingStateCode.present) {
      map['opening_state_code'] = Variable<String>(openingStateCode.value);
    }
    if (provenanceType.present) {
      map['provenance_type'] = Variable<String>(provenanceType.value);
    }
    if (provenanceReference.present) {
      map['provenance_reference'] = Variable<String>(provenanceReference.value);
    }
    if (openingBalanceOperationNamespace.present) {
      map['opening_balance_operation_namespace'] = Variable<String>(
        openingBalanceOperationNamespace.value,
      );
    }
    if (openingBalanceOperationId.present) {
      map['opening_balance_operation_id'] = Variable<String>(
        openingBalanceOperationId.value,
      );
    }
    if (openingBalanceResultOrdinal.present) {
      map['opening_balance_result_ordinal'] = Variable<int>(
        openingBalanceResultOrdinal.value,
      );
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackingStartsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('accountId: $accountId, ')
          ..write('trackingStartedAtUtc: $trackingStartedAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('openingStateCode: $openingStateCode, ')
          ..write('provenanceType: $provenanceType, ')
          ..write('provenanceReference: $provenanceReference, ')
          ..write(
            'openingBalanceOperationNamespace: $openingBalanceOperationNamespace, ',
          )
          ..write('openingBalanceOperationId: $openingBalanceOperationId, ')
          ..write('openingBalanceResultOrdinal: $openingBalanceResultOrdinal, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Accounts extends Table with TableInfo<Accounts, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Accounts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _groupCodeMeta = const VerificationMeta(
    'groupCode',
  );
  late final GeneratedColumn<String> groupCode = GeneratedColumn<String>(
    'group_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeCodeMeta = const VerificationMeta(
    'typeCode',
  );
  late final GeneratedColumn<String> typeCode = GeneratedColumn<String>(
    'type_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _natureCodeMeta = const VerificationMeta(
    'natureCode',
  );
  late final GeneratedColumn<String> natureCode = GeneratedColumn<String>(
    'nature_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _accountOriginMeta = const VerificationMeta(
    'accountOrigin',
  );
  late final GeneratedColumn<String> accountOrigin = GeneratedColumn<String>(
    'account_origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'user\' CHECK (account_origin IN (\'user\', \'system\'))',
    defaultValue: const CustomExpression('\'user\''),
  );
  static const VerificationMeta _systemKeyMeta = const VerificationMeta(
    'systemKey',
  );
  late final GeneratedColumn<String> systemKey = GeneratedColumn<String>(
    'system_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _ledgerAccountIdMeta = const VerificationMeta(
    'ledgerAccountId',
  );
  late final GeneratedColumn<String> ledgerAccountId = GeneratedColumn<String>(
    'ledger_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lifecycleStateMeta = const VerificationMeta(
    'lifecycleState',
  );
  late final GeneratedColumn<String> lifecycleState = GeneratedColumn<String>(
    'lifecycle_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'active\' CHECK (lifecycle_state IN (\'active\', \'archived\'))',
    defaultValue: const CustomExpression('\'active\''),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    accountId,
    name,
    groupCode,
    typeCode,
    natureCode,
    currencyCode,
    accountOrigin,
    systemKey,
    ledgerAccountId,
    lifecycleState,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('group_code')) {
      context.handle(
        _groupCodeMeta,
        groupCode.isAcceptableOrUnknown(data['group_code']!, _groupCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_groupCodeMeta);
    }
    if (data.containsKey('type_code')) {
      context.handle(
        _typeCodeMeta,
        typeCode.isAcceptableOrUnknown(data['type_code']!, _typeCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeCodeMeta);
    }
    if (data.containsKey('nature_code')) {
      context.handle(
        _natureCodeMeta,
        natureCode.isAcceptableOrUnknown(data['nature_code']!, _natureCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_natureCodeMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('account_origin')) {
      context.handle(
        _accountOriginMeta,
        accountOrigin.isAcceptableOrUnknown(
          data['account_origin']!,
          _accountOriginMeta,
        ),
      );
    }
    if (data.containsKey('system_key')) {
      context.handle(
        _systemKeyMeta,
        systemKey.isAcceptableOrUnknown(data['system_key']!, _systemKeyMeta),
      );
    }
    if (data.containsKey('ledger_account_id')) {
      context.handle(
        _ledgerAccountIdMeta,
        ledgerAccountId.isAcceptableOrUnknown(
          data['ledger_account_id']!,
          _ledgerAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ledgerAccountIdMeta);
    }
    if (data.containsKey('lifecycle_state')) {
      context.handle(
        _lifecycleStateMeta,
        lifecycleState.isAcceptableOrUnknown(
          data['lifecycle_state']!,
          _lifecycleStateMeta,
        ),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, accountId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, accountId, currencyCode},
    {bookId, ledgerAccountId},
  ];
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      groupCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_code'],
      )!,
      typeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_code'],
      )!,
      natureCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nature_code'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      accountOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_origin'],
      )!,
      systemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_key'],
      ),
      ledgerAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_account_id'],
      )!,
      lifecycleState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lifecycle_state'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  Accounts createAlias(String alias) {
    return Accounts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, account_id)',
    'UNIQUE(book_id, account_id, currency_code)',
    'UNIQUE(book_id, ledger_account_id)',
    'FOREIGN KEY(book_id)REFERENCES books(book_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(type_code, group_code, nature_code)REFERENCES account_types(type_code, group_code, nature_code)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, ledger_account_id, nature_code)REFERENCES ledger_accounts(book_id, ledger_account_id, linked_account_nature)DEFERRABLE INITIALLY DEFERRED',
    'FOREIGN KEY(book_id, account_id)REFERENCES tracking_starts(book_id, account_id)DEFERRABLE INITIALLY DEFERRED',
    'CHECK((account_origin = \'system\' AND system_key IS NOT NULL)OR(account_origin = \'user\' AND system_key IS NULL))',
    'CHECK(system_key IS NULL OR system_key <> \'temp_debt_account\' OR(account_origin = \'system\' AND group_code = \'liabilities\' AND type_code = \'debt\' AND nature_code = \'liability\'))',
    'CHECK((lifecycle_state = \'archived\' AND archived_at_utc IS NOT NULL)OR lifecycle_state = \'active\')',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Account extends DataClass implements Insertable<Account> {
  final String bookId;
  final String accountId;
  final String name;
  final String groupCode;
  final String typeCode;
  final String natureCode;
  final String currencyCode;
  final String accountOrigin;
  final String? systemKey;
  final String ledgerAccountId;
  final String lifecycleState;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const Account({
    required this.bookId,
    required this.accountId,
    required this.name,
    required this.groupCode,
    required this.typeCode,
    required this.natureCode,
    required this.currencyCode,
    required this.accountOrigin,
    this.systemKey,
    required this.ledgerAccountId,
    required this.lifecycleState,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['account_id'] = Variable<String>(accountId);
    map['name'] = Variable<String>(name);
    map['group_code'] = Variable<String>(groupCode);
    map['type_code'] = Variable<String>(typeCode);
    map['nature_code'] = Variable<String>(natureCode);
    map['currency_code'] = Variable<String>(currencyCode);
    map['account_origin'] = Variable<String>(accountOrigin);
    if (!nullToAbsent || systemKey != null) {
      map['system_key'] = Variable<String>(systemKey);
    }
    map['ledger_account_id'] = Variable<String>(ledgerAccountId);
    map['lifecycle_state'] = Variable<String>(lifecycleState);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      bookId: Value(bookId),
      accountId: Value(accountId),
      name: Value(name),
      groupCode: Value(groupCode),
      typeCode: Value(typeCode),
      natureCode: Value(natureCode),
      currencyCode: Value(currencyCode),
      accountOrigin: Value(accountOrigin),
      systemKey: systemKey == null && nullToAbsent
          ? const Value.absent()
          : Value(systemKey),
      ledgerAccountId: Value(ledgerAccountId),
      lifecycleState: Value(lifecycleState),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      bookId: serializer.fromJson<String>(json['book_id']),
      accountId: serializer.fromJson<String>(json['account_id']),
      name: serializer.fromJson<String>(json['name']),
      groupCode: serializer.fromJson<String>(json['group_code']),
      typeCode: serializer.fromJson<String>(json['type_code']),
      natureCode: serializer.fromJson<String>(json['nature_code']),
      currencyCode: serializer.fromJson<String>(json['currency_code']),
      accountOrigin: serializer.fromJson<String>(json['account_origin']),
      systemKey: serializer.fromJson<String?>(json['system_key']),
      ledgerAccountId: serializer.fromJson<String>(json['ledger_account_id']),
      lifecycleState: serializer.fromJson<String>(json['lifecycle_state']),
      archivedAtUtc: serializer.fromJson<String?>(json['archived_at_utc']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'account_id': serializer.toJson<String>(accountId),
      'name': serializer.toJson<String>(name),
      'group_code': serializer.toJson<String>(groupCode),
      'type_code': serializer.toJson<String>(typeCode),
      'nature_code': serializer.toJson<String>(natureCode),
      'currency_code': serializer.toJson<String>(currencyCode),
      'account_origin': serializer.toJson<String>(accountOrigin),
      'system_key': serializer.toJson<String?>(systemKey),
      'ledger_account_id': serializer.toJson<String>(ledgerAccountId),
      'lifecycle_state': serializer.toJson<String>(lifecycleState),
      'archived_at_utc': serializer.toJson<String?>(archivedAtUtc),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  Account copyWith({
    String? bookId,
    String? accountId,
    String? name,
    String? groupCode,
    String? typeCode,
    String? natureCode,
    String? currencyCode,
    String? accountOrigin,
    Value<String?> systemKey = const Value.absent(),
    String? ledgerAccountId,
    String? lifecycleState,
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => Account(
    bookId: bookId ?? this.bookId,
    accountId: accountId ?? this.accountId,
    name: name ?? this.name,
    groupCode: groupCode ?? this.groupCode,
    typeCode: typeCode ?? this.typeCode,
    natureCode: natureCode ?? this.natureCode,
    currencyCode: currencyCode ?? this.currencyCode,
    accountOrigin: accountOrigin ?? this.accountOrigin,
    systemKey: systemKey.present ? systemKey.value : this.systemKey,
    ledgerAccountId: ledgerAccountId ?? this.ledgerAccountId,
    lifecycleState: lifecycleState ?? this.lifecycleState,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      name: data.name.present ? data.name.value : this.name,
      groupCode: data.groupCode.present ? data.groupCode.value : this.groupCode,
      typeCode: data.typeCode.present ? data.typeCode.value : this.typeCode,
      natureCode: data.natureCode.present
          ? data.natureCode.value
          : this.natureCode,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      accountOrigin: data.accountOrigin.present
          ? data.accountOrigin.value
          : this.accountOrigin,
      systemKey: data.systemKey.present ? data.systemKey.value : this.systemKey,
      ledgerAccountId: data.ledgerAccountId.present
          ? data.ledgerAccountId.value
          : this.ledgerAccountId,
      lifecycleState: data.lifecycleState.present
          ? data.lifecycleState.value
          : this.lifecycleState,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('bookId: $bookId, ')
          ..write('accountId: $accountId, ')
          ..write('name: $name, ')
          ..write('groupCode: $groupCode, ')
          ..write('typeCode: $typeCode, ')
          ..write('natureCode: $natureCode, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('accountOrigin: $accountOrigin, ')
          ..write('systemKey: $systemKey, ')
          ..write('ledgerAccountId: $ledgerAccountId, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    accountId,
    name,
    groupCode,
    typeCode,
    natureCode,
    currencyCode,
    accountOrigin,
    systemKey,
    ledgerAccountId,
    lifecycleState,
    archivedAtUtc,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.bookId == this.bookId &&
          other.accountId == this.accountId &&
          other.name == this.name &&
          other.groupCode == this.groupCode &&
          other.typeCode == this.typeCode &&
          other.natureCode == this.natureCode &&
          other.currencyCode == this.currencyCode &&
          other.accountOrigin == this.accountOrigin &&
          other.systemKey == this.systemKey &&
          other.ledgerAccountId == this.ledgerAccountId &&
          other.lifecycleState == this.lifecycleState &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> bookId;
  final Value<String> accountId;
  final Value<String> name;
  final Value<String> groupCode;
  final Value<String> typeCode;
  final Value<String> natureCode;
  final Value<String> currencyCode;
  final Value<String> accountOrigin;
  final Value<String?> systemKey;
  final Value<String> ledgerAccountId;
  final Value<String> lifecycleState;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const AccountsCompanion({
    this.bookId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.name = const Value.absent(),
    this.groupCode = const Value.absent(),
    this.typeCode = const Value.absent(),
    this.natureCode = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.accountOrigin = const Value.absent(),
    this.systemKey = const Value.absent(),
    this.ledgerAccountId = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String bookId,
    required String accountId,
    required String name,
    required String groupCode,
    required String typeCode,
    required String natureCode,
    required String currencyCode,
    this.accountOrigin = const Value.absent(),
    this.systemKey = const Value.absent(),
    required String ledgerAccountId,
    this.lifecycleState = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       accountId = Value(accountId),
       name = Value(name),
       groupCode = Value(groupCode),
       typeCode = Value(typeCode),
       natureCode = Value(natureCode),
       currencyCode = Value(currencyCode),
       ledgerAccountId = Value(ledgerAccountId),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Account> custom({
    Expression<String>? bookId,
    Expression<String>? accountId,
    Expression<String>? name,
    Expression<String>? groupCode,
    Expression<String>? typeCode,
    Expression<String>? natureCode,
    Expression<String>? currencyCode,
    Expression<String>? accountOrigin,
    Expression<String>? systemKey,
    Expression<String>? ledgerAccountId,
    Expression<String>? lifecycleState,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (accountId != null) 'account_id': accountId,
      if (name != null) 'name': name,
      if (groupCode != null) 'group_code': groupCode,
      if (typeCode != null) 'type_code': typeCode,
      if (natureCode != null) 'nature_code': natureCode,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (accountOrigin != null) 'account_origin': accountOrigin,
      if (systemKey != null) 'system_key': systemKey,
      if (ledgerAccountId != null) 'ledger_account_id': ledgerAccountId,
      if (lifecycleState != null) 'lifecycle_state': lifecycleState,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? accountId,
    Value<String>? name,
    Value<String>? groupCode,
    Value<String>? typeCode,
    Value<String>? natureCode,
    Value<String>? currencyCode,
    Value<String>? accountOrigin,
    Value<String?>? systemKey,
    Value<String>? ledgerAccountId,
    Value<String>? lifecycleState,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      bookId: bookId ?? this.bookId,
      accountId: accountId ?? this.accountId,
      name: name ?? this.name,
      groupCode: groupCode ?? this.groupCode,
      typeCode: typeCode ?? this.typeCode,
      natureCode: natureCode ?? this.natureCode,
      currencyCode: currencyCode ?? this.currencyCode,
      accountOrigin: accountOrigin ?? this.accountOrigin,
      systemKey: systemKey ?? this.systemKey,
      ledgerAccountId: ledgerAccountId ?? this.ledgerAccountId,
      lifecycleState: lifecycleState ?? this.lifecycleState,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (groupCode.present) {
      map['group_code'] = Variable<String>(groupCode.value);
    }
    if (typeCode.present) {
      map['type_code'] = Variable<String>(typeCode.value);
    }
    if (natureCode.present) {
      map['nature_code'] = Variable<String>(natureCode.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (accountOrigin.present) {
      map['account_origin'] = Variable<String>(accountOrigin.value);
    }
    if (systemKey.present) {
      map['system_key'] = Variable<String>(systemKey.value);
    }
    if (ledgerAccountId.present) {
      map['ledger_account_id'] = Variable<String>(ledgerAccountId.value);
    }
    if (lifecycleState.present) {
      map['lifecycle_state'] = Variable<String>(lifecycleState.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('accountId: $accountId, ')
          ..write('name: $name, ')
          ..write('groupCode: $groupCode, ')
          ..write('typeCode: $typeCode, ')
          ..write('natureCode: $natureCode, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('accountOrigin: $accountOrigin, ')
          ..write('systemKey: $systemKey, ')
          ..write('ledgerAccountId: $ledgerAccountId, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class FinancialCorrections extends Table
    with TableInfo<FinancialCorrections, FinancialCorrection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FinancialCorrections(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _correctionIdMeta = const VerificationMeta(
    'correctionId',
  );
  late final GeneratedColumn<String> correctionId = GeneratedColumn<String>(
    'correction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _originalTransactionIdMeta =
      const VerificationMeta('originalTransactionId');
  late final GeneratedColumn<String> originalTransactionId =
      GeneratedColumn<String>(
        'original_transaction_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _replacementTransactionIdMeta =
      const VerificationMeta('replacementTransactionId');
  late final GeneratedColumn<String> replacementTransactionId =
      GeneratedColumn<String>(
        'replacement_transaction_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _initiatedByPrincipalIdMeta =
      const VerificationMeta('initiatedByPrincipalId');
  late final GeneratedColumn<String> initiatedByPrincipalId =
      GeneratedColumn<String>(
        'initiated_by_principal_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  late final GeneratedColumn<String> occurredAtUtc = GeneratedColumn<String>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') = local_date)',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _operationNamespaceMeta =
      const VerificationMeta('operationNamespace');
  late final GeneratedColumn<String> operationNamespace =
      GeneratedColumn<String>(
        'operation_namespace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    correctionId,
    originalTransactionId,
    replacementTransactionId,
    reasonCode,
    initiatedByPrincipalId,
    occurredAtUtc,
    localDate,
    timeZoneId,
    operationNamespace,
    operationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_corrections';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialCorrection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('correction_id')) {
      context.handle(
        _correctionIdMeta,
        correctionId.isAcceptableOrUnknown(
          data['correction_id']!,
          _correctionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctionIdMeta);
    }
    if (data.containsKey('original_transaction_id')) {
      context.handle(
        _originalTransactionIdMeta,
        originalTransactionId.isAcceptableOrUnknown(
          data['original_transaction_id']!,
          _originalTransactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalTransactionIdMeta);
    }
    if (data.containsKey('replacement_transaction_id')) {
      context.handle(
        _replacementTransactionIdMeta,
        replacementTransactionId.isAcceptableOrUnknown(
          data['replacement_transaction_id']!,
          _replacementTransactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_replacementTransactionIdMeta);
    }
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonCodeMeta);
    }
    if (data.containsKey('initiated_by_principal_id')) {
      context.handle(
        _initiatedByPrincipalIdMeta,
        initiatedByPrincipalId.isAcceptableOrUnknown(
          data['initiated_by_principal_id']!,
          _initiatedByPrincipalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initiatedByPrincipalIdMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    if (data.containsKey('operation_namespace')) {
      context.handle(
        _operationNamespaceMeta,
        operationNamespace.isAcceptableOrUnknown(
          data['operation_namespace']!,
          _operationNamespaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationNamespaceMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, correctionId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, originalTransactionId},
    {bookId, replacementTransactionId},
    {bookId, operationNamespace, operationId},
  ];
  @override
  FinancialCorrection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialCorrection(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      correctionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_id'],
      )!,
      originalTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_transaction_id'],
      )!,
      replacementTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}replacement_transaction_id'],
      )!,
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      )!,
      initiatedByPrincipalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initiated_by_principal_id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      operationNamespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_namespace'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
    );
  }

  @override
  FinancialCorrections createAlias(String alias) {
    return FinancialCorrections(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, correction_id)',
    'UNIQUE(book_id, original_transaction_id)',
    'UNIQUE(book_id, replacement_transaction_id)',
    'UNIQUE(book_id, operation_namespace, operation_id)',
    'CHECK(original_transaction_id <> replacement_transaction_id)',
    'FOREIGN KEY(book_id, original_transaction_id)REFERENCES transactions(book_id, transaction_id)ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, replacement_transaction_id)REFERENCES transactions(book_id, transaction_id)ON DELETE RESTRICT',
    'FOREIGN KEY(initiated_by_principal_id)REFERENCES principals(principal_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, operation_namespace, operation_id)REFERENCES financial_idempotency_receipts(book_id, operation_namespace, operation_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class FinancialCorrection extends DataClass
    implements Insertable<FinancialCorrection> {
  final String bookId;
  final String correctionId;
  final String originalTransactionId;
  final String replacementTransactionId;
  final String reasonCode;
  final String initiatedByPrincipalId;
  final String occurredAtUtc;
  final String localDate;
  final String timeZoneId;
  final String operationNamespace;
  final String operationId;
  const FinancialCorrection({
    required this.bookId,
    required this.correctionId,
    required this.originalTransactionId,
    required this.replacementTransactionId,
    required this.reasonCode,
    required this.initiatedByPrincipalId,
    required this.occurredAtUtc,
    required this.localDate,
    required this.timeZoneId,
    required this.operationNamespace,
    required this.operationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['correction_id'] = Variable<String>(correctionId);
    map['original_transaction_id'] = Variable<String>(originalTransactionId);
    map['replacement_transaction_id'] = Variable<String>(
      replacementTransactionId,
    );
    map['reason_code'] = Variable<String>(reasonCode);
    map['initiated_by_principal_id'] = Variable<String>(initiatedByPrincipalId);
    map['occurred_at_utc'] = Variable<String>(occurredAtUtc);
    map['local_date'] = Variable<String>(localDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['operation_namespace'] = Variable<String>(operationNamespace);
    map['operation_id'] = Variable<String>(operationId);
    return map;
  }

  FinancialCorrectionsCompanion toCompanion(bool nullToAbsent) {
    return FinancialCorrectionsCompanion(
      bookId: Value(bookId),
      correctionId: Value(correctionId),
      originalTransactionId: Value(originalTransactionId),
      replacementTransactionId: Value(replacementTransactionId),
      reasonCode: Value(reasonCode),
      initiatedByPrincipalId: Value(initiatedByPrincipalId),
      occurredAtUtc: Value(occurredAtUtc),
      localDate: Value(localDate),
      timeZoneId: Value(timeZoneId),
      operationNamespace: Value(operationNamespace),
      operationId: Value(operationId),
    );
  }

  factory FinancialCorrection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialCorrection(
      bookId: serializer.fromJson<String>(json['book_id']),
      correctionId: serializer.fromJson<String>(json['correction_id']),
      originalTransactionId: serializer.fromJson<String>(
        json['original_transaction_id'],
      ),
      replacementTransactionId: serializer.fromJson<String>(
        json['replacement_transaction_id'],
      ),
      reasonCode: serializer.fromJson<String>(json['reason_code']),
      initiatedByPrincipalId: serializer.fromJson<String>(
        json['initiated_by_principal_id'],
      ),
      occurredAtUtc: serializer.fromJson<String>(json['occurred_at_utc']),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
      operationNamespace: serializer.fromJson<String>(
        json['operation_namespace'],
      ),
      operationId: serializer.fromJson<String>(json['operation_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'correction_id': serializer.toJson<String>(correctionId),
      'original_transaction_id': serializer.toJson<String>(
        originalTransactionId,
      ),
      'replacement_transaction_id': serializer.toJson<String>(
        replacementTransactionId,
      ),
      'reason_code': serializer.toJson<String>(reasonCode),
      'initiated_by_principal_id': serializer.toJson<String>(
        initiatedByPrincipalId,
      ),
      'occurred_at_utc': serializer.toJson<String>(occurredAtUtc),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
      'operation_namespace': serializer.toJson<String>(operationNamespace),
      'operation_id': serializer.toJson<String>(operationId),
    };
  }

  FinancialCorrection copyWith({
    String? bookId,
    String? correctionId,
    String? originalTransactionId,
    String? replacementTransactionId,
    String? reasonCode,
    String? initiatedByPrincipalId,
    String? occurredAtUtc,
    String? localDate,
    String? timeZoneId,
    String? operationNamespace,
    String? operationId,
  }) => FinancialCorrection(
    bookId: bookId ?? this.bookId,
    correctionId: correctionId ?? this.correctionId,
    originalTransactionId: originalTransactionId ?? this.originalTransactionId,
    replacementTransactionId:
        replacementTransactionId ?? this.replacementTransactionId,
    reasonCode: reasonCode ?? this.reasonCode,
    initiatedByPrincipalId:
        initiatedByPrincipalId ?? this.initiatedByPrincipalId,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    operationNamespace: operationNamespace ?? this.operationNamespace,
    operationId: operationId ?? this.operationId,
  );
  FinancialCorrection copyWithCompanion(FinancialCorrectionsCompanion data) {
    return FinancialCorrection(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      correctionId: data.correctionId.present
          ? data.correctionId.value
          : this.correctionId,
      originalTransactionId: data.originalTransactionId.present
          ? data.originalTransactionId.value
          : this.originalTransactionId,
      replacementTransactionId: data.replacementTransactionId.present
          ? data.replacementTransactionId.value
          : this.replacementTransactionId,
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
      initiatedByPrincipalId: data.initiatedByPrincipalId.present
          ? data.initiatedByPrincipalId.value
          : this.initiatedByPrincipalId,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      operationNamespace: data.operationNamespace.present
          ? data.operationNamespace.value
          : this.operationNamespace,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialCorrection(')
          ..write('bookId: $bookId, ')
          ..write('correctionId: $correctionId, ')
          ..write('originalTransactionId: $originalTransactionId, ')
          ..write('replacementTransactionId: $replacementTransactionId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    correctionId,
    originalTransactionId,
    replacementTransactionId,
    reasonCode,
    initiatedByPrincipalId,
    occurredAtUtc,
    localDate,
    timeZoneId,
    operationNamespace,
    operationId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialCorrection &&
          other.bookId == this.bookId &&
          other.correctionId == this.correctionId &&
          other.originalTransactionId == this.originalTransactionId &&
          other.replacementTransactionId == this.replacementTransactionId &&
          other.reasonCode == this.reasonCode &&
          other.initiatedByPrincipalId == this.initiatedByPrincipalId &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId &&
          other.operationNamespace == this.operationNamespace &&
          other.operationId == this.operationId);
}

class FinancialCorrectionsCompanion
    extends UpdateCompanion<FinancialCorrection> {
  final Value<String> bookId;
  final Value<String> correctionId;
  final Value<String> originalTransactionId;
  final Value<String> replacementTransactionId;
  final Value<String> reasonCode;
  final Value<String> initiatedByPrincipalId;
  final Value<String> occurredAtUtc;
  final Value<String> localDate;
  final Value<String> timeZoneId;
  final Value<String> operationNamespace;
  final Value<String> operationId;
  final Value<int> rowid;
  const FinancialCorrectionsCompanion({
    this.bookId = const Value.absent(),
    this.correctionId = const Value.absent(),
    this.originalTransactionId = const Value.absent(),
    this.replacementTransactionId = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.initiatedByPrincipalId = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.operationNamespace = const Value.absent(),
    this.operationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialCorrectionsCompanion.insert({
    required String bookId,
    required String correctionId,
    required String originalTransactionId,
    required String replacementTransactionId,
    required String reasonCode,
    required String initiatedByPrincipalId,
    required String occurredAtUtc,
    required String localDate,
    required String timeZoneId,
    required String operationNamespace,
    required String operationId,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       correctionId = Value(correctionId),
       originalTransactionId = Value(originalTransactionId),
       replacementTransactionId = Value(replacementTransactionId),
       reasonCode = Value(reasonCode),
       initiatedByPrincipalId = Value(initiatedByPrincipalId),
       occurredAtUtc = Value(occurredAtUtc),
       localDate = Value(localDate),
       timeZoneId = Value(timeZoneId),
       operationNamespace = Value(operationNamespace),
       operationId = Value(operationId);
  static Insertable<FinancialCorrection> custom({
    Expression<String>? bookId,
    Expression<String>? correctionId,
    Expression<String>? originalTransactionId,
    Expression<String>? replacementTransactionId,
    Expression<String>? reasonCode,
    Expression<String>? initiatedByPrincipalId,
    Expression<String>? occurredAtUtc,
    Expression<String>? localDate,
    Expression<String>? timeZoneId,
    Expression<String>? operationNamespace,
    Expression<String>? operationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (correctionId != null) 'correction_id': correctionId,
      if (originalTransactionId != null)
        'original_transaction_id': originalTransactionId,
      if (replacementTransactionId != null)
        'replacement_transaction_id': replacementTransactionId,
      if (reasonCode != null) 'reason_code': reasonCode,
      if (initiatedByPrincipalId != null)
        'initiated_by_principal_id': initiatedByPrincipalId,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (localDate != null) 'local_date': localDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (operationNamespace != null) 'operation_namespace': operationNamespace,
      if (operationId != null) 'operation_id': operationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialCorrectionsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? correctionId,
    Value<String>? originalTransactionId,
    Value<String>? replacementTransactionId,
    Value<String>? reasonCode,
    Value<String>? initiatedByPrincipalId,
    Value<String>? occurredAtUtc,
    Value<String>? localDate,
    Value<String>? timeZoneId,
    Value<String>? operationNamespace,
    Value<String>? operationId,
    Value<int>? rowid,
  }) {
    return FinancialCorrectionsCompanion(
      bookId: bookId ?? this.bookId,
      correctionId: correctionId ?? this.correctionId,
      originalTransactionId:
          originalTransactionId ?? this.originalTransactionId,
      replacementTransactionId:
          replacementTransactionId ?? this.replacementTransactionId,
      reasonCode: reasonCode ?? this.reasonCode,
      initiatedByPrincipalId:
          initiatedByPrincipalId ?? this.initiatedByPrincipalId,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      localDate: localDate ?? this.localDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      operationNamespace: operationNamespace ?? this.operationNamespace,
      operationId: operationId ?? this.operationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (correctionId.present) {
      map['correction_id'] = Variable<String>(correctionId.value);
    }
    if (originalTransactionId.present) {
      map['original_transaction_id'] = Variable<String>(
        originalTransactionId.value,
      );
    }
    if (replacementTransactionId.present) {
      map['replacement_transaction_id'] = Variable<String>(
        replacementTransactionId.value,
      );
    }
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (initiatedByPrincipalId.present) {
      map['initiated_by_principal_id'] = Variable<String>(
        initiatedByPrincipalId.value,
      );
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<String>(occurredAtUtc.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (operationNamespace.present) {
      map['operation_namespace'] = Variable<String>(operationNamespace.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialCorrectionsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('correctionId: $correctionId, ')
          ..write('originalTransactionId: $originalTransactionId, ')
          ..write('replacementTransactionId: $replacementTransactionId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class FinancialInvalidations extends Table
    with TableInfo<FinancialInvalidations, FinancialInvalidation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  FinancialInvalidations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _invalidationIdMeta = const VerificationMeta(
    'invalidationId',
  );
  late final GeneratedColumn<String> invalidationId = GeneratedColumn<String>(
    'invalidation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _originalTransactionIdMeta =
      const VerificationMeta('originalTransactionId');
  late final GeneratedColumn<String> originalTransactionId =
      GeneratedColumn<String>(
        'original_transaction_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _initiatedByPrincipalIdMeta =
      const VerificationMeta('initiatedByPrincipalId');
  late final GeneratedColumn<String> initiatedByPrincipalId =
      GeneratedColumn<String>(
        'initiated_by_principal_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  late final GeneratedColumn<String> occurredAtUtc = GeneratedColumn<String>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') = local_date)',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _operationNamespaceMeta =
      const VerificationMeta('operationNamespace');
  late final GeneratedColumn<String> operationNamespace =
      GeneratedColumn<String>(
        'operation_namespace',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    invalidationId,
    originalTransactionId,
    reasonCode,
    initiatedByPrincipalId,
    occurredAtUtc,
    localDate,
    timeZoneId,
    operationNamespace,
    operationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_invalidations';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialInvalidation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('invalidation_id')) {
      context.handle(
        _invalidationIdMeta,
        invalidationId.isAcceptableOrUnknown(
          data['invalidation_id']!,
          _invalidationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_invalidationIdMeta);
    }
    if (data.containsKey('original_transaction_id')) {
      context.handle(
        _originalTransactionIdMeta,
        originalTransactionId.isAcceptableOrUnknown(
          data['original_transaction_id']!,
          _originalTransactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalTransactionIdMeta);
    }
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonCodeMeta);
    }
    if (data.containsKey('initiated_by_principal_id')) {
      context.handle(
        _initiatedByPrincipalIdMeta,
        initiatedByPrincipalId.isAcceptableOrUnknown(
          data['initiated_by_principal_id']!,
          _initiatedByPrincipalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initiatedByPrincipalIdMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    if (data.containsKey('operation_namespace')) {
      context.handle(
        _operationNamespaceMeta,
        operationNamespace.isAcceptableOrUnknown(
          data['operation_namespace']!,
          _operationNamespaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationNamespaceMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, invalidationId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, originalTransactionId},
    {bookId, operationNamespace, operationId},
  ];
  @override
  FinancialInvalidation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialInvalidation(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      invalidationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invalidation_id'],
      )!,
      originalTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_transaction_id'],
      )!,
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      )!,
      initiatedByPrincipalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initiated_by_principal_id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      operationNamespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_namespace'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
    );
  }

  @override
  FinancialInvalidations createAlias(String alias) {
    return FinancialInvalidations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, invalidation_id)',
    'UNIQUE(book_id, original_transaction_id)',
    'UNIQUE(book_id, operation_namespace, operation_id)',
    'FOREIGN KEY(book_id, original_transaction_id)REFERENCES transactions(book_id, transaction_id)ON DELETE RESTRICT',
    'FOREIGN KEY(initiated_by_principal_id)REFERENCES principals(principal_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, operation_namespace, operation_id)REFERENCES financial_idempotency_receipts(book_id, operation_namespace, operation_id)ON UPDATE RESTRICT ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class FinancialInvalidation extends DataClass
    implements Insertable<FinancialInvalidation> {
  final String bookId;
  final String invalidationId;
  final String originalTransactionId;
  final String reasonCode;
  final String initiatedByPrincipalId;
  final String occurredAtUtc;
  final String localDate;
  final String timeZoneId;
  final String operationNamespace;
  final String operationId;
  const FinancialInvalidation({
    required this.bookId,
    required this.invalidationId,
    required this.originalTransactionId,
    required this.reasonCode,
    required this.initiatedByPrincipalId,
    required this.occurredAtUtc,
    required this.localDate,
    required this.timeZoneId,
    required this.operationNamespace,
    required this.operationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['invalidation_id'] = Variable<String>(invalidationId);
    map['original_transaction_id'] = Variable<String>(originalTransactionId);
    map['reason_code'] = Variable<String>(reasonCode);
    map['initiated_by_principal_id'] = Variable<String>(initiatedByPrincipalId);
    map['occurred_at_utc'] = Variable<String>(occurredAtUtc);
    map['local_date'] = Variable<String>(localDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['operation_namespace'] = Variable<String>(operationNamespace);
    map['operation_id'] = Variable<String>(operationId);
    return map;
  }

  FinancialInvalidationsCompanion toCompanion(bool nullToAbsent) {
    return FinancialInvalidationsCompanion(
      bookId: Value(bookId),
      invalidationId: Value(invalidationId),
      originalTransactionId: Value(originalTransactionId),
      reasonCode: Value(reasonCode),
      initiatedByPrincipalId: Value(initiatedByPrincipalId),
      occurredAtUtc: Value(occurredAtUtc),
      localDate: Value(localDate),
      timeZoneId: Value(timeZoneId),
      operationNamespace: Value(operationNamespace),
      operationId: Value(operationId),
    );
  }

  factory FinancialInvalidation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialInvalidation(
      bookId: serializer.fromJson<String>(json['book_id']),
      invalidationId: serializer.fromJson<String>(json['invalidation_id']),
      originalTransactionId: serializer.fromJson<String>(
        json['original_transaction_id'],
      ),
      reasonCode: serializer.fromJson<String>(json['reason_code']),
      initiatedByPrincipalId: serializer.fromJson<String>(
        json['initiated_by_principal_id'],
      ),
      occurredAtUtc: serializer.fromJson<String>(json['occurred_at_utc']),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
      operationNamespace: serializer.fromJson<String>(
        json['operation_namespace'],
      ),
      operationId: serializer.fromJson<String>(json['operation_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'invalidation_id': serializer.toJson<String>(invalidationId),
      'original_transaction_id': serializer.toJson<String>(
        originalTransactionId,
      ),
      'reason_code': serializer.toJson<String>(reasonCode),
      'initiated_by_principal_id': serializer.toJson<String>(
        initiatedByPrincipalId,
      ),
      'occurred_at_utc': serializer.toJson<String>(occurredAtUtc),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
      'operation_namespace': serializer.toJson<String>(operationNamespace),
      'operation_id': serializer.toJson<String>(operationId),
    };
  }

  FinancialInvalidation copyWith({
    String? bookId,
    String? invalidationId,
    String? originalTransactionId,
    String? reasonCode,
    String? initiatedByPrincipalId,
    String? occurredAtUtc,
    String? localDate,
    String? timeZoneId,
    String? operationNamespace,
    String? operationId,
  }) => FinancialInvalidation(
    bookId: bookId ?? this.bookId,
    invalidationId: invalidationId ?? this.invalidationId,
    originalTransactionId: originalTransactionId ?? this.originalTransactionId,
    reasonCode: reasonCode ?? this.reasonCode,
    initiatedByPrincipalId:
        initiatedByPrincipalId ?? this.initiatedByPrincipalId,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    operationNamespace: operationNamespace ?? this.operationNamespace,
    operationId: operationId ?? this.operationId,
  );
  FinancialInvalidation copyWithCompanion(
    FinancialInvalidationsCompanion data,
  ) {
    return FinancialInvalidation(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      invalidationId: data.invalidationId.present
          ? data.invalidationId.value
          : this.invalidationId,
      originalTransactionId: data.originalTransactionId.present
          ? data.originalTransactionId.value
          : this.originalTransactionId,
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
      initiatedByPrincipalId: data.initiatedByPrincipalId.present
          ? data.initiatedByPrincipalId.value
          : this.initiatedByPrincipalId,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      operationNamespace: data.operationNamespace.present
          ? data.operationNamespace.value
          : this.operationNamespace,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialInvalidation(')
          ..write('bookId: $bookId, ')
          ..write('invalidationId: $invalidationId, ')
          ..write('originalTransactionId: $originalTransactionId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    invalidationId,
    originalTransactionId,
    reasonCode,
    initiatedByPrincipalId,
    occurredAtUtc,
    localDate,
    timeZoneId,
    operationNamespace,
    operationId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialInvalidation &&
          other.bookId == this.bookId &&
          other.invalidationId == this.invalidationId &&
          other.originalTransactionId == this.originalTransactionId &&
          other.reasonCode == this.reasonCode &&
          other.initiatedByPrincipalId == this.initiatedByPrincipalId &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId &&
          other.operationNamespace == this.operationNamespace &&
          other.operationId == this.operationId);
}

class FinancialInvalidationsCompanion
    extends UpdateCompanion<FinancialInvalidation> {
  final Value<String> bookId;
  final Value<String> invalidationId;
  final Value<String> originalTransactionId;
  final Value<String> reasonCode;
  final Value<String> initiatedByPrincipalId;
  final Value<String> occurredAtUtc;
  final Value<String> localDate;
  final Value<String> timeZoneId;
  final Value<String> operationNamespace;
  final Value<String> operationId;
  final Value<int> rowid;
  const FinancialInvalidationsCompanion({
    this.bookId = const Value.absent(),
    this.invalidationId = const Value.absent(),
    this.originalTransactionId = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.initiatedByPrincipalId = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.operationNamespace = const Value.absent(),
    this.operationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialInvalidationsCompanion.insert({
    required String bookId,
    required String invalidationId,
    required String originalTransactionId,
    required String reasonCode,
    required String initiatedByPrincipalId,
    required String occurredAtUtc,
    required String localDate,
    required String timeZoneId,
    required String operationNamespace,
    required String operationId,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       invalidationId = Value(invalidationId),
       originalTransactionId = Value(originalTransactionId),
       reasonCode = Value(reasonCode),
       initiatedByPrincipalId = Value(initiatedByPrincipalId),
       occurredAtUtc = Value(occurredAtUtc),
       localDate = Value(localDate),
       timeZoneId = Value(timeZoneId),
       operationNamespace = Value(operationNamespace),
       operationId = Value(operationId);
  static Insertable<FinancialInvalidation> custom({
    Expression<String>? bookId,
    Expression<String>? invalidationId,
    Expression<String>? originalTransactionId,
    Expression<String>? reasonCode,
    Expression<String>? initiatedByPrincipalId,
    Expression<String>? occurredAtUtc,
    Expression<String>? localDate,
    Expression<String>? timeZoneId,
    Expression<String>? operationNamespace,
    Expression<String>? operationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (invalidationId != null) 'invalidation_id': invalidationId,
      if (originalTransactionId != null)
        'original_transaction_id': originalTransactionId,
      if (reasonCode != null) 'reason_code': reasonCode,
      if (initiatedByPrincipalId != null)
        'initiated_by_principal_id': initiatedByPrincipalId,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (localDate != null) 'local_date': localDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (operationNamespace != null) 'operation_namespace': operationNamespace,
      if (operationId != null) 'operation_id': operationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialInvalidationsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? invalidationId,
    Value<String>? originalTransactionId,
    Value<String>? reasonCode,
    Value<String>? initiatedByPrincipalId,
    Value<String>? occurredAtUtc,
    Value<String>? localDate,
    Value<String>? timeZoneId,
    Value<String>? operationNamespace,
    Value<String>? operationId,
    Value<int>? rowid,
  }) {
    return FinancialInvalidationsCompanion(
      bookId: bookId ?? this.bookId,
      invalidationId: invalidationId ?? this.invalidationId,
      originalTransactionId:
          originalTransactionId ?? this.originalTransactionId,
      reasonCode: reasonCode ?? this.reasonCode,
      initiatedByPrincipalId:
          initiatedByPrincipalId ?? this.initiatedByPrincipalId,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      localDate: localDate ?? this.localDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      operationNamespace: operationNamespace ?? this.operationNamespace,
      operationId: operationId ?? this.operationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (invalidationId.present) {
      map['invalidation_id'] = Variable<String>(invalidationId.value);
    }
    if (originalTransactionId.present) {
      map['original_transaction_id'] = Variable<String>(
        originalTransactionId.value,
      );
    }
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (initiatedByPrincipalId.present) {
      map['initiated_by_principal_id'] = Variable<String>(
        initiatedByPrincipalId.value,
      );
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<String>(occurredAtUtc.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (operationNamespace.present) {
      map['operation_namespace'] = Variable<String>(operationNamespace.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialInvalidationsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('invalidationId: $invalidationId, ')
          ..write('originalTransactionId: $originalTransactionId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('initiatedByPrincipalId: $initiatedByPrincipalId, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('operationNamespace: $operationNamespace, ')
          ..write('operationId: $operationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Journals extends Table with TableInfo<Journals, Journal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Journals(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _journalIdMeta = const VerificationMeta(
    'journalId',
  );
  late final GeneratedColumn<String> journalId = GeneratedColumn<String>(
    'journal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _correctionIdMeta = const VerificationMeta(
    'correctionId',
  );
  late final GeneratedColumn<String> correctionId = GeneratedColumn<String>(
    'correction_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _invalidationIdMeta = const VerificationMeta(
    'invalidationId',
  );
  late final GeneratedColumn<String> invalidationId = GeneratedColumn<String>(
    'invalidation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _journalRoleMeta = const VerificationMeta(
    'journalRole',
  );
  late final GeneratedColumn<String> journalRole = GeneratedColumn<String>(
    'journal_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (journal_role IN (\'primary\', \'reversal\', \'replacement\'))',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'draft\' CHECK (status IN (\'draft\', \'posted\'))',
    defaultValue: const CustomExpression('\'draft\''),
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  late final GeneratedColumn<String> occurredAtUtc = GeneratedColumn<String>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') = local_date)',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    journalId,
    transactionId,
    correctionId,
    invalidationId,
    journalRole,
    status,
    occurredAtUtc,
    localDate,
    timeZoneId,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Journal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('journal_id')) {
      context.handle(
        _journalIdMeta,
        journalId.isAcceptableOrUnknown(data['journal_id']!, _journalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journalIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('correction_id')) {
      context.handle(
        _correctionIdMeta,
        correctionId.isAcceptableOrUnknown(
          data['correction_id']!,
          _correctionIdMeta,
        ),
      );
    }
    if (data.containsKey('invalidation_id')) {
      context.handle(
        _invalidationIdMeta,
        invalidationId.isAcceptableOrUnknown(
          data['invalidation_id']!,
          _invalidationIdMeta,
        ),
      );
    }
    if (data.containsKey('journal_role')) {
      context.handle(
        _journalRoleMeta,
        journalRole.isAcceptableOrUnknown(
          data['journal_role']!,
          _journalRoleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_journalRoleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, journalId};
  @override
  Journal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Journal(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      journalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journal_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      correctionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_id'],
      ),
      invalidationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invalidation_id'],
      ),
      journalRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journal_role'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  Journals createAlias(String alias) {
    return Journals(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, journal_id)',
    'FOREIGN KEY(book_id, transaction_id)REFERENCES transactions(book_id, transaction_id)ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, correction_id)REFERENCES financial_corrections(book_id, correction_id)ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, invalidation_id)REFERENCES financial_invalidations(book_id, invalidation_id)ON DELETE RESTRICT',
    'CHECK((journal_role = \'primary\' AND correction_id IS NULL AND invalidation_id IS NULL)OR(journal_role = \'reversal\' AND((correction_id IS NOT NULL)<>(invalidation_id IS NOT NULL)))OR(journal_role = \'replacement\' AND correction_id IS NOT NULL AND invalidation_id IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Journal extends DataClass implements Insertable<Journal> {
  final String bookId;
  final String journalId;
  final String transactionId;
  final String? correctionId;
  final String? invalidationId;
  final String journalRole;
  final String status;
  final String occurredAtUtc;
  final String localDate;
  final String timeZoneId;
  final String createdAtUtc;
  const Journal({
    required this.bookId,
    required this.journalId,
    required this.transactionId,
    this.correctionId,
    this.invalidationId,
    required this.journalRole,
    required this.status,
    required this.occurredAtUtc,
    required this.localDate,
    required this.timeZoneId,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['journal_id'] = Variable<String>(journalId);
    map['transaction_id'] = Variable<String>(transactionId);
    if (!nullToAbsent || correctionId != null) {
      map['correction_id'] = Variable<String>(correctionId);
    }
    if (!nullToAbsent || invalidationId != null) {
      map['invalidation_id'] = Variable<String>(invalidationId);
    }
    map['journal_role'] = Variable<String>(journalRole);
    map['status'] = Variable<String>(status);
    map['occurred_at_utc'] = Variable<String>(occurredAtUtc);
    map['local_date'] = Variable<String>(localDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  JournalsCompanion toCompanion(bool nullToAbsent) {
    return JournalsCompanion(
      bookId: Value(bookId),
      journalId: Value(journalId),
      transactionId: Value(transactionId),
      correctionId: correctionId == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionId),
      invalidationId: invalidationId == null && nullToAbsent
          ? const Value.absent()
          : Value(invalidationId),
      journalRole: Value(journalRole),
      status: Value(status),
      occurredAtUtc: Value(occurredAtUtc),
      localDate: Value(localDate),
      timeZoneId: Value(timeZoneId),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Journal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Journal(
      bookId: serializer.fromJson<String>(json['book_id']),
      journalId: serializer.fromJson<String>(json['journal_id']),
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      correctionId: serializer.fromJson<String?>(json['correction_id']),
      invalidationId: serializer.fromJson<String?>(json['invalidation_id']),
      journalRole: serializer.fromJson<String>(json['journal_role']),
      status: serializer.fromJson<String>(json['status']),
      occurredAtUtc: serializer.fromJson<String>(json['occurred_at_utc']),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
      createdAtUtc: serializer.fromJson<String>(json['created_at_utc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'journal_id': serializer.toJson<String>(journalId),
      'transaction_id': serializer.toJson<String>(transactionId),
      'correction_id': serializer.toJson<String?>(correctionId),
      'invalidation_id': serializer.toJson<String?>(invalidationId),
      'journal_role': serializer.toJson<String>(journalRole),
      'status': serializer.toJson<String>(status),
      'occurred_at_utc': serializer.toJson<String>(occurredAtUtc),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
      'created_at_utc': serializer.toJson<String>(createdAtUtc),
    };
  }

  Journal copyWith({
    String? bookId,
    String? journalId,
    String? transactionId,
    Value<String?> correctionId = const Value.absent(),
    Value<String?> invalidationId = const Value.absent(),
    String? journalRole,
    String? status,
    String? occurredAtUtc,
    String? localDate,
    String? timeZoneId,
    String? createdAtUtc,
  }) => Journal(
    bookId: bookId ?? this.bookId,
    journalId: journalId ?? this.journalId,
    transactionId: transactionId ?? this.transactionId,
    correctionId: correctionId.present ? correctionId.value : this.correctionId,
    invalidationId: invalidationId.present
        ? invalidationId.value
        : this.invalidationId,
    journalRole: journalRole ?? this.journalRole,
    status: status ?? this.status,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Journal copyWithCompanion(JournalsCompanion data) {
    return Journal(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      journalId: data.journalId.present ? data.journalId.value : this.journalId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      correctionId: data.correctionId.present
          ? data.correctionId.value
          : this.correctionId,
      invalidationId: data.invalidationId.present
          ? data.invalidationId.value
          : this.invalidationId,
      journalRole: data.journalRole.present
          ? data.journalRole.value
          : this.journalRole,
      status: data.status.present ? data.status.value : this.status,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Journal(')
          ..write('bookId: $bookId, ')
          ..write('journalId: $journalId, ')
          ..write('transactionId: $transactionId, ')
          ..write('correctionId: $correctionId, ')
          ..write('invalidationId: $invalidationId, ')
          ..write('journalRole: $journalRole, ')
          ..write('status: $status, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    journalId,
    transactionId,
    correctionId,
    invalidationId,
    journalRole,
    status,
    occurredAtUtc,
    localDate,
    timeZoneId,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Journal &&
          other.bookId == this.bookId &&
          other.journalId == this.journalId &&
          other.transactionId == this.transactionId &&
          other.correctionId == this.correctionId &&
          other.invalidationId == this.invalidationId &&
          other.journalRole == this.journalRole &&
          other.status == this.status &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId &&
          other.createdAtUtc == this.createdAtUtc);
}

class JournalsCompanion extends UpdateCompanion<Journal> {
  final Value<String> bookId;
  final Value<String> journalId;
  final Value<String> transactionId;
  final Value<String?> correctionId;
  final Value<String?> invalidationId;
  final Value<String> journalRole;
  final Value<String> status;
  final Value<String> occurredAtUtc;
  final Value<String> localDate;
  final Value<String> timeZoneId;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const JournalsCompanion({
    this.bookId = const Value.absent(),
    this.journalId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.correctionId = const Value.absent(),
    this.invalidationId = const Value.absent(),
    this.journalRole = const Value.absent(),
    this.status = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalsCompanion.insert({
    required String bookId,
    required String journalId,
    required String transactionId,
    this.correctionId = const Value.absent(),
    this.invalidationId = const Value.absent(),
    required String journalRole,
    this.status = const Value.absent(),
    required String occurredAtUtc,
    required String localDate,
    required String timeZoneId,
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       journalId = Value(journalId),
       transactionId = Value(transactionId),
       journalRole = Value(journalRole),
       occurredAtUtc = Value(occurredAtUtc),
       localDate = Value(localDate),
       timeZoneId = Value(timeZoneId),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Journal> custom({
    Expression<String>? bookId,
    Expression<String>? journalId,
    Expression<String>? transactionId,
    Expression<String>? correctionId,
    Expression<String>? invalidationId,
    Expression<String>? journalRole,
    Expression<String>? status,
    Expression<String>? occurredAtUtc,
    Expression<String>? localDate,
    Expression<String>? timeZoneId,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (journalId != null) 'journal_id': journalId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (correctionId != null) 'correction_id': correctionId,
      if (invalidationId != null) 'invalidation_id': invalidationId,
      if (journalRole != null) 'journal_role': journalRole,
      if (status != null) 'status': status,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (localDate != null) 'local_date': localDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? journalId,
    Value<String>? transactionId,
    Value<String?>? correctionId,
    Value<String?>? invalidationId,
    Value<String>? journalRole,
    Value<String>? status,
    Value<String>? occurredAtUtc,
    Value<String>? localDate,
    Value<String>? timeZoneId,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return JournalsCompanion(
      bookId: bookId ?? this.bookId,
      journalId: journalId ?? this.journalId,
      transactionId: transactionId ?? this.transactionId,
      correctionId: correctionId ?? this.correctionId,
      invalidationId: invalidationId ?? this.invalidationId,
      journalRole: journalRole ?? this.journalRole,
      status: status ?? this.status,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      localDate: localDate ?? this.localDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (journalId.present) {
      map['journal_id'] = Variable<String>(journalId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (correctionId.present) {
      map['correction_id'] = Variable<String>(correctionId.value);
    }
    if (invalidationId.present) {
      map['invalidation_id'] = Variable<String>(invalidationId.value);
    }
    if (journalRole.present) {
      map['journal_role'] = Variable<String>(journalRole.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<String>(occurredAtUtc.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('journalId: $journalId, ')
          ..write('transactionId: $transactionId, ')
          ..write('correctionId: $correctionId, ')
          ..write('invalidationId: $invalidationId, ')
          ..write('journalRole: $journalRole, ')
          ..write('status: $status, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class LedgerEntries extends Table with TableInfo<LedgerEntries, LedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  LedgerEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _journalIdMeta = const VerificationMeta(
    'journalId',
  );
  late final GeneratedColumn<String> journalId = GeneratedColumn<String>(
    'journal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineNumberMeta = const VerificationMeta(
    'lineNumber',
  );
  late final GeneratedColumn<int> lineNumber = GeneratedColumn<int>(
    'line_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(line_number) = \'integer\' AND line_number BETWEEN 0 AND 999)',
  );
  static const VerificationMeta _ledgerAccountIdMeta = const VerificationMeta(
    'ledgerAccountId',
  );
  late final GeneratedColumn<String> ledgerAccountId = GeneratedColumn<String>(
    'ledger_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _entrySideMeta = const VerificationMeta(
    'entrySide',
  );
  late final GeneratedColumn<String> entrySide = GeneratedColumn<String>(
    'entry_side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (entry_side IN (\'debit\', \'credit\'))',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(amount_minor) = \'integer\' AND amount_minor BETWEEN -9000000000000000 AND 9000000000000000 AND amount_minor > 0)',
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  late final GeneratedColumn<String> occurredAtUtc = GeneratedColumn<String>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') = local_date)',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    journalId,
    entryId,
    lineNumber,
    ledgerAccountId,
    entrySide,
    amountMinor,
    currencyCode,
    occurredAtUtc,
    localDate,
    timeZoneId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('journal_id')) {
      context.handle(
        _journalIdMeta,
        journalId.isAcceptableOrUnknown(data['journal_id']!, _journalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journalIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('line_number')) {
      context.handle(
        _lineNumberMeta,
        lineNumber.isAcceptableOrUnknown(data['line_number']!, _lineNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNumberMeta);
    }
    if (data.containsKey('ledger_account_id')) {
      context.handle(
        _ledgerAccountIdMeta,
        ledgerAccountId.isAcceptableOrUnknown(
          data['ledger_account_id']!,
          _ledgerAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ledgerAccountIdMeta);
    }
    if (data.containsKey('entry_side')) {
      context.handle(
        _entrySideMeta,
        entrySide.isAcceptableOrUnknown(data['entry_side']!, _entrySideMeta),
      );
    } else if (isInserting) {
      context.missing(_entrySideMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, entryId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, journalId, lineNumber},
  ];
  @override
  LedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEntry(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      journalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journal_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      lineNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_number'],
      )!,
      ledgerAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_account_id'],
      )!,
      entrySide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_side'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
    );
  }

  @override
  LedgerEntries createAlias(String alias) {
    return LedgerEntries(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, entry_id)',
    'UNIQUE(book_id, journal_id, line_number)',
    'FOREIGN KEY(book_id, journal_id)REFERENCES journals(book_id, journal_id)ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, ledger_account_id)REFERENCES ledger_accounts(book_id, ledger_account_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class LedgerEntry extends DataClass implements Insertable<LedgerEntry> {
  final String bookId;
  final String journalId;
  final String entryId;
  final int lineNumber;
  final String ledgerAccountId;
  final String entrySide;
  final int amountMinor;
  final String currencyCode;
  final String occurredAtUtc;
  final String localDate;
  final String timeZoneId;
  const LedgerEntry({
    required this.bookId,
    required this.journalId,
    required this.entryId,
    required this.lineNumber,
    required this.ledgerAccountId,
    required this.entrySide,
    required this.amountMinor,
    required this.currencyCode,
    required this.occurredAtUtc,
    required this.localDate,
    required this.timeZoneId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['journal_id'] = Variable<String>(journalId);
    map['entry_id'] = Variable<String>(entryId);
    map['line_number'] = Variable<int>(lineNumber);
    map['ledger_account_id'] = Variable<String>(ledgerAccountId);
    map['entry_side'] = Variable<String>(entrySide);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency_code'] = Variable<String>(currencyCode);
    map['occurred_at_utc'] = Variable<String>(occurredAtUtc);
    map['local_date'] = Variable<String>(localDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    return map;
  }

  LedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LedgerEntriesCompanion(
      bookId: Value(bookId),
      journalId: Value(journalId),
      entryId: Value(entryId),
      lineNumber: Value(lineNumber),
      ledgerAccountId: Value(ledgerAccountId),
      entrySide: Value(entrySide),
      amountMinor: Value(amountMinor),
      currencyCode: Value(currencyCode),
      occurredAtUtc: Value(occurredAtUtc),
      localDate: Value(localDate),
      timeZoneId: Value(timeZoneId),
    );
  }

  factory LedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEntry(
      bookId: serializer.fromJson<String>(json['book_id']),
      journalId: serializer.fromJson<String>(json['journal_id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      lineNumber: serializer.fromJson<int>(json['line_number']),
      ledgerAccountId: serializer.fromJson<String>(json['ledger_account_id']),
      entrySide: serializer.fromJson<String>(json['entry_side']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
      currencyCode: serializer.fromJson<String>(json['currency_code']),
      occurredAtUtc: serializer.fromJson<String>(json['occurred_at_utc']),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'journal_id': serializer.toJson<String>(journalId),
      'entry_id': serializer.toJson<String>(entryId),
      'line_number': serializer.toJson<int>(lineNumber),
      'ledger_account_id': serializer.toJson<String>(ledgerAccountId),
      'entry_side': serializer.toJson<String>(entrySide),
      'amount_minor': serializer.toJson<int>(amountMinor),
      'currency_code': serializer.toJson<String>(currencyCode),
      'occurred_at_utc': serializer.toJson<String>(occurredAtUtc),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
    };
  }

  LedgerEntry copyWith({
    String? bookId,
    String? journalId,
    String? entryId,
    int? lineNumber,
    String? ledgerAccountId,
    String? entrySide,
    int? amountMinor,
    String? currencyCode,
    String? occurredAtUtc,
    String? localDate,
    String? timeZoneId,
  }) => LedgerEntry(
    bookId: bookId ?? this.bookId,
    journalId: journalId ?? this.journalId,
    entryId: entryId ?? this.entryId,
    lineNumber: lineNumber ?? this.lineNumber,
    ledgerAccountId: ledgerAccountId ?? this.ledgerAccountId,
    entrySide: entrySide ?? this.entrySide,
    amountMinor: amountMinor ?? this.amountMinor,
    currencyCode: currencyCode ?? this.currencyCode,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
  );
  LedgerEntry copyWithCompanion(LedgerEntriesCompanion data) {
    return LedgerEntry(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      journalId: data.journalId.present ? data.journalId.value : this.journalId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      lineNumber: data.lineNumber.present
          ? data.lineNumber.value
          : this.lineNumber,
      ledgerAccountId: data.ledgerAccountId.present
          ? data.ledgerAccountId.value
          : this.ledgerAccountId,
      entrySide: data.entrySide.present ? data.entrySide.value : this.entrySide,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntry(')
          ..write('bookId: $bookId, ')
          ..write('journalId: $journalId, ')
          ..write('entryId: $entryId, ')
          ..write('lineNumber: $lineNumber, ')
          ..write('ledgerAccountId: $ledgerAccountId, ')
          ..write('entrySide: $entrySide, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    journalId,
    entryId,
    lineNumber,
    ledgerAccountId,
    entrySide,
    amountMinor,
    currencyCode,
    occurredAtUtc,
    localDate,
    timeZoneId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEntry &&
          other.bookId == this.bookId &&
          other.journalId == this.journalId &&
          other.entryId == this.entryId &&
          other.lineNumber == this.lineNumber &&
          other.ledgerAccountId == this.ledgerAccountId &&
          other.entrySide == this.entrySide &&
          other.amountMinor == this.amountMinor &&
          other.currencyCode == this.currencyCode &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId);
}

class LedgerEntriesCompanion extends UpdateCompanion<LedgerEntry> {
  final Value<String> bookId;
  final Value<String> journalId;
  final Value<String> entryId;
  final Value<int> lineNumber;
  final Value<String> ledgerAccountId;
  final Value<String> entrySide;
  final Value<int> amountMinor;
  final Value<String> currencyCode;
  final Value<String> occurredAtUtc;
  final Value<String> localDate;
  final Value<String> timeZoneId;
  final Value<int> rowid;
  const LedgerEntriesCompanion({
    this.bookId = const Value.absent(),
    this.journalId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.lineNumber = const Value.absent(),
    this.ledgerAccountId = const Value.absent(),
    this.entrySide = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEntriesCompanion.insert({
    required String bookId,
    required String journalId,
    required String entryId,
    required int lineNumber,
    required String ledgerAccountId,
    required String entrySide,
    required int amountMinor,
    required String currencyCode,
    required String occurredAtUtc,
    required String localDate,
    required String timeZoneId,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       journalId = Value(journalId),
       entryId = Value(entryId),
       lineNumber = Value(lineNumber),
       ledgerAccountId = Value(ledgerAccountId),
       entrySide = Value(entrySide),
       amountMinor = Value(amountMinor),
       currencyCode = Value(currencyCode),
       occurredAtUtc = Value(occurredAtUtc),
       localDate = Value(localDate),
       timeZoneId = Value(timeZoneId);
  static Insertable<LedgerEntry> custom({
    Expression<String>? bookId,
    Expression<String>? journalId,
    Expression<String>? entryId,
    Expression<int>? lineNumber,
    Expression<String>? ledgerAccountId,
    Expression<String>? entrySide,
    Expression<int>? amountMinor,
    Expression<String>? currencyCode,
    Expression<String>? occurredAtUtc,
    Expression<String>? localDate,
    Expression<String>? timeZoneId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (journalId != null) 'journal_id': journalId,
      if (entryId != null) 'entry_id': entryId,
      if (lineNumber != null) 'line_number': lineNumber,
      if (ledgerAccountId != null) 'ledger_account_id': ledgerAccountId,
      if (entrySide != null) 'entry_side': entrySide,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (localDate != null) 'local_date': localDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEntriesCompanion copyWith({
    Value<String>? bookId,
    Value<String>? journalId,
    Value<String>? entryId,
    Value<int>? lineNumber,
    Value<String>? ledgerAccountId,
    Value<String>? entrySide,
    Value<int>? amountMinor,
    Value<String>? currencyCode,
    Value<String>? occurredAtUtc,
    Value<String>? localDate,
    Value<String>? timeZoneId,
    Value<int>? rowid,
  }) {
    return LedgerEntriesCompanion(
      bookId: bookId ?? this.bookId,
      journalId: journalId ?? this.journalId,
      entryId: entryId ?? this.entryId,
      lineNumber: lineNumber ?? this.lineNumber,
      ledgerAccountId: ledgerAccountId ?? this.ledgerAccountId,
      entrySide: entrySide ?? this.entrySide,
      amountMinor: amountMinor ?? this.amountMinor,
      currencyCode: currencyCode ?? this.currencyCode,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      localDate: localDate ?? this.localDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (journalId.present) {
      map['journal_id'] = Variable<String>(journalId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (lineNumber.present) {
      map['line_number'] = Variable<int>(lineNumber.value);
    }
    if (ledgerAccountId.present) {
      map['ledger_account_id'] = Variable<String>(ledgerAccountId.value);
    }
    if (entrySide.present) {
      map['entry_side'] = Variable<String>(entrySide.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<String>(occurredAtUtc.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntriesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('journalId: $journalId, ')
          ..write('entryId: $entryId, ')
          ..write('lineNumber: $lineNumber, ')
          ..write('ledgerAccountId: $ledgerAccountId, ')
          ..write('entrySide: $entrySide, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OpeningBalanceDetails extends Table
    with TableInfo<OpeningBalanceDetails, OpeningBalanceDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OpeningBalanceDetails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(amount_minor) = \'integer\' AND amount_minor BETWEEN -9000000000000000 AND 9000000000000000 AND amount_minor > 0)',
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _effectiveAtUtcMeta = const VerificationMeta(
    'effectiveAtUtc',
  );
  late final GeneratedColumn<String> effectiveAtUtc = GeneratedColumn<String>(
    'effective_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(local_date) = 10 AND local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') = local_date)',
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(time_zone_id)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    transactionId,
    accountId,
    amountMinor,
    currencyCode,
    effectiveAtUtc,
    localDate,
    timeZoneId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'opening_balance_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<OpeningBalanceDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('effective_at_utc')) {
      context.handle(
        _effectiveAtUtcMeta,
        effectiveAtUtc.isAcceptableOrUnknown(
          data['effective_at_utc']!,
          _effectiveAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveAtUtcMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, transactionId};
  @override
  OpeningBalanceDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OpeningBalanceDetail(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      effectiveAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
    );
  }

  @override
  OpeningBalanceDetails createAlias(String alias) {
    return OpeningBalanceDetails(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, transaction_id)',
    'FOREIGN KEY(book_id, transaction_id)REFERENCES transactions(book_id, transaction_id)ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, account_id)REFERENCES accounts(book_id, account_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class OpeningBalanceDetail extends DataClass
    implements Insertable<OpeningBalanceDetail> {
  final String bookId;
  final String transactionId;
  final String accountId;
  final int amountMinor;
  final String currencyCode;
  final String effectiveAtUtc;
  final String localDate;
  final String timeZoneId;
  const OpeningBalanceDetail({
    required this.bookId,
    required this.transactionId,
    required this.accountId,
    required this.amountMinor,
    required this.currencyCode,
    required this.effectiveAtUtc,
    required this.localDate,
    required this.timeZoneId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['transaction_id'] = Variable<String>(transactionId);
    map['account_id'] = Variable<String>(accountId);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency_code'] = Variable<String>(currencyCode);
    map['effective_at_utc'] = Variable<String>(effectiveAtUtc);
    map['local_date'] = Variable<String>(localDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    return map;
  }

  OpeningBalanceDetailsCompanion toCompanion(bool nullToAbsent) {
    return OpeningBalanceDetailsCompanion(
      bookId: Value(bookId),
      transactionId: Value(transactionId),
      accountId: Value(accountId),
      amountMinor: Value(amountMinor),
      currencyCode: Value(currencyCode),
      effectiveAtUtc: Value(effectiveAtUtc),
      localDate: Value(localDate),
      timeZoneId: Value(timeZoneId),
    );
  }

  factory OpeningBalanceDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OpeningBalanceDetail(
      bookId: serializer.fromJson<String>(json['book_id']),
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      accountId: serializer.fromJson<String>(json['account_id']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
      currencyCode: serializer.fromJson<String>(json['currency_code']),
      effectiveAtUtc: serializer.fromJson<String>(json['effective_at_utc']),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'transaction_id': serializer.toJson<String>(transactionId),
      'account_id': serializer.toJson<String>(accountId),
      'amount_minor': serializer.toJson<int>(amountMinor),
      'currency_code': serializer.toJson<String>(currencyCode),
      'effective_at_utc': serializer.toJson<String>(effectiveAtUtc),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
    };
  }

  OpeningBalanceDetail copyWith({
    String? bookId,
    String? transactionId,
    String? accountId,
    int? amountMinor,
    String? currencyCode,
    String? effectiveAtUtc,
    String? localDate,
    String? timeZoneId,
  }) => OpeningBalanceDetail(
    bookId: bookId ?? this.bookId,
    transactionId: transactionId ?? this.transactionId,
    accountId: accountId ?? this.accountId,
    amountMinor: amountMinor ?? this.amountMinor,
    currencyCode: currencyCode ?? this.currencyCode,
    effectiveAtUtc: effectiveAtUtc ?? this.effectiveAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
  );
  OpeningBalanceDetail copyWithCompanion(OpeningBalanceDetailsCompanion data) {
    return OpeningBalanceDetail(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      effectiveAtUtc: data.effectiveAtUtc.present
          ? data.effectiveAtUtc.value
          : this.effectiveAtUtc,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OpeningBalanceDetail(')
          ..write('bookId: $bookId, ')
          ..write('transactionId: $transactionId, ')
          ..write('accountId: $accountId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('effectiveAtUtc: $effectiveAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    transactionId,
    accountId,
    amountMinor,
    currencyCode,
    effectiveAtUtc,
    localDate,
    timeZoneId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OpeningBalanceDetail &&
          other.bookId == this.bookId &&
          other.transactionId == this.transactionId &&
          other.accountId == this.accountId &&
          other.amountMinor == this.amountMinor &&
          other.currencyCode == this.currencyCode &&
          other.effectiveAtUtc == this.effectiveAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId);
}

class OpeningBalanceDetailsCompanion
    extends UpdateCompanion<OpeningBalanceDetail> {
  final Value<String> bookId;
  final Value<String> transactionId;
  final Value<String> accountId;
  final Value<int> amountMinor;
  final Value<String> currencyCode;
  final Value<String> effectiveAtUtc;
  final Value<String> localDate;
  final Value<String> timeZoneId;
  final Value<int> rowid;
  const OpeningBalanceDetailsCompanion({
    this.bookId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.effectiveAtUtc = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OpeningBalanceDetailsCompanion.insert({
    required String bookId,
    required String transactionId,
    required String accountId,
    required int amountMinor,
    required String currencyCode,
    required String effectiveAtUtc,
    required String localDate,
    required String timeZoneId,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       transactionId = Value(transactionId),
       accountId = Value(accountId),
       amountMinor = Value(amountMinor),
       currencyCode = Value(currencyCode),
       effectiveAtUtc = Value(effectiveAtUtc),
       localDate = Value(localDate),
       timeZoneId = Value(timeZoneId);
  static Insertable<OpeningBalanceDetail> custom({
    Expression<String>? bookId,
    Expression<String>? transactionId,
    Expression<String>? accountId,
    Expression<int>? amountMinor,
    Expression<String>? currencyCode,
    Expression<String>? effectiveAtUtc,
    Expression<String>? localDate,
    Expression<String>? timeZoneId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (accountId != null) 'account_id': accountId,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (effectiveAtUtc != null) 'effective_at_utc': effectiveAtUtc,
      if (localDate != null) 'local_date': localDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OpeningBalanceDetailsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? transactionId,
    Value<String>? accountId,
    Value<int>? amountMinor,
    Value<String>? currencyCode,
    Value<String>? effectiveAtUtc,
    Value<String>? localDate,
    Value<String>? timeZoneId,
    Value<int>? rowid,
  }) {
    return OpeningBalanceDetailsCompanion(
      bookId: bookId ?? this.bookId,
      transactionId: transactionId ?? this.transactionId,
      accountId: accountId ?? this.accountId,
      amountMinor: amountMinor ?? this.amountMinor,
      currencyCode: currencyCode ?? this.currencyCode,
      effectiveAtUtc: effectiveAtUtc ?? this.effectiveAtUtc,
      localDate: localDate ?? this.localDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (effectiveAtUtc.present) {
      map['effective_at_utc'] = Variable<String>(effectiveAtUtc.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OpeningBalanceDetailsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('transactionId: $transactionId, ')
          ..write('accountId: $accountId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('effectiveAtUtc: $effectiveAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ReconciliationDetails extends Table
    with TableInfo<ReconciliationDetails, ReconciliationDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ReconciliationDetails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _targetAccountIdMeta = const VerificationMeta(
    'targetAccountId',
  );
  late final GeneratedColumn<String> targetAccountId = GeneratedColumn<String>(
    'target_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _observedMinorMeta = const VerificationMeta(
    'observedMinor',
  );
  late final GeneratedColumn<int> observedMinor = GeneratedColumn<int>(
    'observed_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(observed_minor) = \'integer\' AND observed_minor BETWEEN -9000000000000000 AND 9000000000000000)',
  );
  static const VerificationMeta _referenceMinorMeta = const VerificationMeta(
    'referenceMinor',
  );
  late final GeneratedColumn<int> referenceMinor = GeneratedColumn<int>(
    'reference_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(reference_minor) = \'integer\' AND reference_minor BETWEEN -9000000000000000 AND 9000000000000000)',
  );
  static const VerificationMeta _differenceMinorMeta = const VerificationMeta(
    'differenceMinor',
  );
  late final GeneratedColumn<int> differenceMinor = GeneratedColumn<int>(
    'difference_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (typeof(difference_minor) = \'integer\' AND difference_minor BETWEEN -9000000000000000 AND 9000000000000000)',
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE RESTRICT ON DELETE RESTRICT',
  );
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(reason_code)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    transactionId,
    targetAccountId,
    observedMinor,
    referenceMinor,
    differenceMinor,
    currencyCode,
    reasonCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reconciliation_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReconciliationDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('target_account_id')) {
      context.handle(
        _targetAccountIdMeta,
        targetAccountId.isAcceptableOrUnknown(
          data['target_account_id']!,
          _targetAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAccountIdMeta);
    }
    if (data.containsKey('observed_minor')) {
      context.handle(
        _observedMinorMeta,
        observedMinor.isAcceptableOrUnknown(
          data['observed_minor']!,
          _observedMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_observedMinorMeta);
    }
    if (data.containsKey('reference_minor')) {
      context.handle(
        _referenceMinorMeta,
        referenceMinor.isAcceptableOrUnknown(
          data['reference_minor']!,
          _referenceMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceMinorMeta);
    }
    if (data.containsKey('difference_minor')) {
      context.handle(
        _differenceMinorMeta,
        differenceMinor.isAcceptableOrUnknown(
          data['difference_minor']!,
          _differenceMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_differenceMinorMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonCodeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, transactionId};
  @override
  ReconciliationDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReconciliationDetail(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      targetAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_account_id'],
      )!,
      observedMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}observed_minor'],
      )!,
      referenceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_minor'],
      )!,
      differenceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difference_minor'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      )!,
    );
  }

  @override
  ReconciliationDetails createAlias(String alias) {
    return ReconciliationDetails(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, transaction_id)',
    'FOREIGN KEY(book_id, transaction_id)REFERENCES transactions(book_id, transaction_id)ON DELETE RESTRICT',
    'FOREIGN KEY(book_id, target_account_id)REFERENCES accounts(book_id, account_id)ON DELETE RESTRICT',
    'CHECK(observed_minor - reference_minor = difference_minor)',
    'CHECK(difference_minor <> 0)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ReconciliationDetail extends DataClass
    implements Insertable<ReconciliationDetail> {
  final String bookId;
  final String transactionId;
  final String targetAccountId;
  final int observedMinor;
  final int referenceMinor;
  final int differenceMinor;
  final String currencyCode;
  final String reasonCode;
  const ReconciliationDetail({
    required this.bookId,
    required this.transactionId,
    required this.targetAccountId,
    required this.observedMinor,
    required this.referenceMinor,
    required this.differenceMinor,
    required this.currencyCode,
    required this.reasonCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['transaction_id'] = Variable<String>(transactionId);
    map['target_account_id'] = Variable<String>(targetAccountId);
    map['observed_minor'] = Variable<int>(observedMinor);
    map['reference_minor'] = Variable<int>(referenceMinor);
    map['difference_minor'] = Variable<int>(differenceMinor);
    map['currency_code'] = Variable<String>(currencyCode);
    map['reason_code'] = Variable<String>(reasonCode);
    return map;
  }

  ReconciliationDetailsCompanion toCompanion(bool nullToAbsent) {
    return ReconciliationDetailsCompanion(
      bookId: Value(bookId),
      transactionId: Value(transactionId),
      targetAccountId: Value(targetAccountId),
      observedMinor: Value(observedMinor),
      referenceMinor: Value(referenceMinor),
      differenceMinor: Value(differenceMinor),
      currencyCode: Value(currencyCode),
      reasonCode: Value(reasonCode),
    );
  }

  factory ReconciliationDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReconciliationDetail(
      bookId: serializer.fromJson<String>(json['book_id']),
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      targetAccountId: serializer.fromJson<String>(json['target_account_id']),
      observedMinor: serializer.fromJson<int>(json['observed_minor']),
      referenceMinor: serializer.fromJson<int>(json['reference_minor']),
      differenceMinor: serializer.fromJson<int>(json['difference_minor']),
      currencyCode: serializer.fromJson<String>(json['currency_code']),
      reasonCode: serializer.fromJson<String>(json['reason_code']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'transaction_id': serializer.toJson<String>(transactionId),
      'target_account_id': serializer.toJson<String>(targetAccountId),
      'observed_minor': serializer.toJson<int>(observedMinor),
      'reference_minor': serializer.toJson<int>(referenceMinor),
      'difference_minor': serializer.toJson<int>(differenceMinor),
      'currency_code': serializer.toJson<String>(currencyCode),
      'reason_code': serializer.toJson<String>(reasonCode),
    };
  }

  ReconciliationDetail copyWith({
    String? bookId,
    String? transactionId,
    String? targetAccountId,
    int? observedMinor,
    int? referenceMinor,
    int? differenceMinor,
    String? currencyCode,
    String? reasonCode,
  }) => ReconciliationDetail(
    bookId: bookId ?? this.bookId,
    transactionId: transactionId ?? this.transactionId,
    targetAccountId: targetAccountId ?? this.targetAccountId,
    observedMinor: observedMinor ?? this.observedMinor,
    referenceMinor: referenceMinor ?? this.referenceMinor,
    differenceMinor: differenceMinor ?? this.differenceMinor,
    currencyCode: currencyCode ?? this.currencyCode,
    reasonCode: reasonCode ?? this.reasonCode,
  );
  ReconciliationDetail copyWithCompanion(ReconciliationDetailsCompanion data) {
    return ReconciliationDetail(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      targetAccountId: data.targetAccountId.present
          ? data.targetAccountId.value
          : this.targetAccountId,
      observedMinor: data.observedMinor.present
          ? data.observedMinor.value
          : this.observedMinor,
      referenceMinor: data.referenceMinor.present
          ? data.referenceMinor.value
          : this.referenceMinor,
      differenceMinor: data.differenceMinor.present
          ? data.differenceMinor.value
          : this.differenceMinor,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationDetail(')
          ..write('bookId: $bookId, ')
          ..write('transactionId: $transactionId, ')
          ..write('targetAccountId: $targetAccountId, ')
          ..write('observedMinor: $observedMinor, ')
          ..write('referenceMinor: $referenceMinor, ')
          ..write('differenceMinor: $differenceMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('reasonCode: $reasonCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    transactionId,
    targetAccountId,
    observedMinor,
    referenceMinor,
    differenceMinor,
    currencyCode,
    reasonCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReconciliationDetail &&
          other.bookId == this.bookId &&
          other.transactionId == this.transactionId &&
          other.targetAccountId == this.targetAccountId &&
          other.observedMinor == this.observedMinor &&
          other.referenceMinor == this.referenceMinor &&
          other.differenceMinor == this.differenceMinor &&
          other.currencyCode == this.currencyCode &&
          other.reasonCode == this.reasonCode);
}

class ReconciliationDetailsCompanion
    extends UpdateCompanion<ReconciliationDetail> {
  final Value<String> bookId;
  final Value<String> transactionId;
  final Value<String> targetAccountId;
  final Value<int> observedMinor;
  final Value<int> referenceMinor;
  final Value<int> differenceMinor;
  final Value<String> currencyCode;
  final Value<String> reasonCode;
  final Value<int> rowid;
  const ReconciliationDetailsCompanion({
    this.bookId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.targetAccountId = const Value.absent(),
    this.observedMinor = const Value.absent(),
    this.referenceMinor = const Value.absent(),
    this.differenceMinor = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReconciliationDetailsCompanion.insert({
    required String bookId,
    required String transactionId,
    required String targetAccountId,
    required int observedMinor,
    required int referenceMinor,
    required int differenceMinor,
    required String currencyCode,
    required String reasonCode,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       transactionId = Value(transactionId),
       targetAccountId = Value(targetAccountId),
       observedMinor = Value(observedMinor),
       referenceMinor = Value(referenceMinor),
       differenceMinor = Value(differenceMinor),
       currencyCode = Value(currencyCode),
       reasonCode = Value(reasonCode);
  static Insertable<ReconciliationDetail> custom({
    Expression<String>? bookId,
    Expression<String>? transactionId,
    Expression<String>? targetAccountId,
    Expression<int>? observedMinor,
    Expression<int>? referenceMinor,
    Expression<int>? differenceMinor,
    Expression<String>? currencyCode,
    Expression<String>? reasonCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (targetAccountId != null) 'target_account_id': targetAccountId,
      if (observedMinor != null) 'observed_minor': observedMinor,
      if (referenceMinor != null) 'reference_minor': referenceMinor,
      if (differenceMinor != null) 'difference_minor': differenceMinor,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (reasonCode != null) 'reason_code': reasonCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReconciliationDetailsCompanion copyWith({
    Value<String>? bookId,
    Value<String>? transactionId,
    Value<String>? targetAccountId,
    Value<int>? observedMinor,
    Value<int>? referenceMinor,
    Value<int>? differenceMinor,
    Value<String>? currencyCode,
    Value<String>? reasonCode,
    Value<int>? rowid,
  }) {
    return ReconciliationDetailsCompanion(
      bookId: bookId ?? this.bookId,
      transactionId: transactionId ?? this.transactionId,
      targetAccountId: targetAccountId ?? this.targetAccountId,
      observedMinor: observedMinor ?? this.observedMinor,
      referenceMinor: referenceMinor ?? this.referenceMinor,
      differenceMinor: differenceMinor ?? this.differenceMinor,
      currencyCode: currencyCode ?? this.currencyCode,
      reasonCode: reasonCode ?? this.reasonCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (targetAccountId.present) {
      map['target_account_id'] = Variable<String>(targetAccountId.value);
    }
    if (observedMinor.present) {
      map['observed_minor'] = Variable<int>(observedMinor.value);
    }
    if (referenceMinor.present) {
      map['reference_minor'] = Variable<int>(referenceMinor.value);
    }
    if (differenceMinor.present) {
      map['difference_minor'] = Variable<int>(differenceMinor.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationDetailsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('transactionId: $transactionId, ')
          ..write('targetAccountId: $targetAccountId, ')
          ..write('observedMinor: $observedMinor, ')
          ..write('referenceMinor: $referenceMinor, ')
          ..write('differenceMinor: $differenceMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ScheduleOccurrenceKeys extends Table
    with TableInfo<ScheduleOccurrenceKeys, ScheduleOccurrenceKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ScheduleOccurrenceKeys(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _scheduleRuleIdMeta = const VerificationMeta(
    'scheduleRuleId',
  );
  late final GeneratedColumn<String> scheduleRuleId = GeneratedColumn<String>(
    'schedule_rule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _canonicalSlotKeyMeta = const VerificationMeta(
    'canonicalSlotKey',
  );
  late final GeneratedColumn<String> canonicalSlotKey = GeneratedColumn<String>(
    'canonical_slot_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _slotTimeZoneIdMeta = const VerificationMeta(
    'slotTimeZoneId',
  );
  late final GeneratedColumn<String> slotTimeZoneId = GeneratedColumn<String>(
    'slot_time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    scheduleRuleId,
    canonicalSlotKey,
    slotTimeZoneId,
    occurrenceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_occurrence_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleOccurrenceKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('schedule_rule_id')) {
      context.handle(
        _scheduleRuleIdMeta,
        scheduleRuleId.isAcceptableOrUnknown(
          data['schedule_rule_id']!,
          _scheduleRuleIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleRuleIdMeta);
    }
    if (data.containsKey('canonical_slot_key')) {
      context.handle(
        _canonicalSlotKeyMeta,
        canonicalSlotKey.isAcceptableOrUnknown(
          data['canonical_slot_key']!,
          _canonicalSlotKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalSlotKeyMeta);
    }
    if (data.containsKey('slot_time_zone_id')) {
      context.handle(
        _slotTimeZoneIdMeta,
        slotTimeZoneId.isAcceptableOrUnknown(
          data['slot_time_zone_id']!,
          _slotTimeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_slotTimeZoneIdMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, occurrenceId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bookId, scheduleRuleId, canonicalSlotKey},
  ];
  @override
  ScheduleOccurrenceKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleOccurrenceKey(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      scheduleRuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_rule_id'],
      )!,
      canonicalSlotKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_slot_key'],
      )!,
      slotTimeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_time_zone_id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
    );
  }

  @override
  ScheduleOccurrenceKeys createAlias(String alias) {
    return ScheduleOccurrenceKeys(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, occurrence_id)',
    'UNIQUE(book_id, schedule_rule_id, canonical_slot_key)',
    'FOREIGN KEY(book_id)REFERENCES books(book_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ScheduleOccurrenceKey extends DataClass
    implements Insertable<ScheduleOccurrenceKey> {
  final String bookId;
  final String scheduleRuleId;
  final String canonicalSlotKey;
  final String slotTimeZoneId;
  final String occurrenceId;
  const ScheduleOccurrenceKey({
    required this.bookId,
    required this.scheduleRuleId,
    required this.canonicalSlotKey,
    required this.slotTimeZoneId,
    required this.occurrenceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['schedule_rule_id'] = Variable<String>(scheduleRuleId);
    map['canonical_slot_key'] = Variable<String>(canonicalSlotKey);
    map['slot_time_zone_id'] = Variable<String>(slotTimeZoneId);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    return map;
  }

  ScheduleOccurrenceKeysCompanion toCompanion(bool nullToAbsent) {
    return ScheduleOccurrenceKeysCompanion(
      bookId: Value(bookId),
      scheduleRuleId: Value(scheduleRuleId),
      canonicalSlotKey: Value(canonicalSlotKey),
      slotTimeZoneId: Value(slotTimeZoneId),
      occurrenceId: Value(occurrenceId),
    );
  }

  factory ScheduleOccurrenceKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleOccurrenceKey(
      bookId: serializer.fromJson<String>(json['book_id']),
      scheduleRuleId: serializer.fromJson<String>(json['schedule_rule_id']),
      canonicalSlotKey: serializer.fromJson<String>(json['canonical_slot_key']),
      slotTimeZoneId: serializer.fromJson<String>(json['slot_time_zone_id']),
      occurrenceId: serializer.fromJson<String>(json['occurrence_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'schedule_rule_id': serializer.toJson<String>(scheduleRuleId),
      'canonical_slot_key': serializer.toJson<String>(canonicalSlotKey),
      'slot_time_zone_id': serializer.toJson<String>(slotTimeZoneId),
      'occurrence_id': serializer.toJson<String>(occurrenceId),
    };
  }

  ScheduleOccurrenceKey copyWith({
    String? bookId,
    String? scheduleRuleId,
    String? canonicalSlotKey,
    String? slotTimeZoneId,
    String? occurrenceId,
  }) => ScheduleOccurrenceKey(
    bookId: bookId ?? this.bookId,
    scheduleRuleId: scheduleRuleId ?? this.scheduleRuleId,
    canonicalSlotKey: canonicalSlotKey ?? this.canonicalSlotKey,
    slotTimeZoneId: slotTimeZoneId ?? this.slotTimeZoneId,
    occurrenceId: occurrenceId ?? this.occurrenceId,
  );
  ScheduleOccurrenceKey copyWithCompanion(
    ScheduleOccurrenceKeysCompanion data,
  ) {
    return ScheduleOccurrenceKey(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      scheduleRuleId: data.scheduleRuleId.present
          ? data.scheduleRuleId.value
          : this.scheduleRuleId,
      canonicalSlotKey: data.canonicalSlotKey.present
          ? data.canonicalSlotKey.value
          : this.canonicalSlotKey,
      slotTimeZoneId: data.slotTimeZoneId.present
          ? data.slotTimeZoneId.value
          : this.slotTimeZoneId,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleOccurrenceKey(')
          ..write('bookId: $bookId, ')
          ..write('scheduleRuleId: $scheduleRuleId, ')
          ..write('canonicalSlotKey: $canonicalSlotKey, ')
          ..write('slotTimeZoneId: $slotTimeZoneId, ')
          ..write('occurrenceId: $occurrenceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    scheduleRuleId,
    canonicalSlotKey,
    slotTimeZoneId,
    occurrenceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleOccurrenceKey &&
          other.bookId == this.bookId &&
          other.scheduleRuleId == this.scheduleRuleId &&
          other.canonicalSlotKey == this.canonicalSlotKey &&
          other.slotTimeZoneId == this.slotTimeZoneId &&
          other.occurrenceId == this.occurrenceId);
}

class ScheduleOccurrenceKeysCompanion
    extends UpdateCompanion<ScheduleOccurrenceKey> {
  final Value<String> bookId;
  final Value<String> scheduleRuleId;
  final Value<String> canonicalSlotKey;
  final Value<String> slotTimeZoneId;
  final Value<String> occurrenceId;
  final Value<int> rowid;
  const ScheduleOccurrenceKeysCompanion({
    this.bookId = const Value.absent(),
    this.scheduleRuleId = const Value.absent(),
    this.canonicalSlotKey = const Value.absent(),
    this.slotTimeZoneId = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleOccurrenceKeysCompanion.insert({
    required String bookId,
    required String scheduleRuleId,
    required String canonicalSlotKey,
    required String slotTimeZoneId,
    required String occurrenceId,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       scheduleRuleId = Value(scheduleRuleId),
       canonicalSlotKey = Value(canonicalSlotKey),
       slotTimeZoneId = Value(slotTimeZoneId),
       occurrenceId = Value(occurrenceId);
  static Insertable<ScheduleOccurrenceKey> custom({
    Expression<String>? bookId,
    Expression<String>? scheduleRuleId,
    Expression<String>? canonicalSlotKey,
    Expression<String>? slotTimeZoneId,
    Expression<String>? occurrenceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (scheduleRuleId != null) 'schedule_rule_id': scheduleRuleId,
      if (canonicalSlotKey != null) 'canonical_slot_key': canonicalSlotKey,
      if (slotTimeZoneId != null) 'slot_time_zone_id': slotTimeZoneId,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleOccurrenceKeysCompanion copyWith({
    Value<String>? bookId,
    Value<String>? scheduleRuleId,
    Value<String>? canonicalSlotKey,
    Value<String>? slotTimeZoneId,
    Value<String>? occurrenceId,
    Value<int>? rowid,
  }) {
    return ScheduleOccurrenceKeysCompanion(
      bookId: bookId ?? this.bookId,
      scheduleRuleId: scheduleRuleId ?? this.scheduleRuleId,
      canonicalSlotKey: canonicalSlotKey ?? this.canonicalSlotKey,
      slotTimeZoneId: slotTimeZoneId ?? this.slotTimeZoneId,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (scheduleRuleId.present) {
      map['schedule_rule_id'] = Variable<String>(scheduleRuleId.value);
    }
    if (canonicalSlotKey.present) {
      map['canonical_slot_key'] = Variable<String>(canonicalSlotKey.value);
    }
    if (slotTimeZoneId.present) {
      map['slot_time_zone_id'] = Variable<String>(slotTimeZoneId.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleOccurrenceKeysCompanion(')
          ..write('bookId: $bookId, ')
          ..write('scheduleRuleId: $scheduleRuleId, ')
          ..write('canonicalSlotKey: $canonicalSlotKey, ')
          ..write('slotTimeZoneId: $slotTimeZoneId, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PostedLedgerEntry extends DataClass {
  final String bookId;
  final String journalId;
  final String entryId;
  final int lineNumber;
  final String ledgerAccountId;
  final String entrySide;
  final int amountMinor;
  final String currencyCode;
  final String occurredAtUtc;
  final String localDate;
  final String timeZoneId;
  const PostedLedgerEntry({
    required this.bookId,
    required this.journalId,
    required this.entryId,
    required this.lineNumber,
    required this.ledgerAccountId,
    required this.entrySide,
    required this.amountMinor,
    required this.currencyCode,
    required this.occurredAtUtc,
    required this.localDate,
    required this.timeZoneId,
  });
  factory PostedLedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PostedLedgerEntry(
      bookId: serializer.fromJson<String>(json['book_id']),
      journalId: serializer.fromJson<String>(json['journal_id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      lineNumber: serializer.fromJson<int>(json['line_number']),
      ledgerAccountId: serializer.fromJson<String>(json['ledger_account_id']),
      entrySide: serializer.fromJson<String>(json['entry_side']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
      currencyCode: serializer.fromJson<String>(json['currency_code']),
      occurredAtUtc: serializer.fromJson<String>(json['occurred_at_utc']),
      localDate: serializer.fromJson<String>(json['local_date']),
      timeZoneId: serializer.fromJson<String>(json['time_zone_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'journal_id': serializer.toJson<String>(journalId),
      'entry_id': serializer.toJson<String>(entryId),
      'line_number': serializer.toJson<int>(lineNumber),
      'ledger_account_id': serializer.toJson<String>(ledgerAccountId),
      'entry_side': serializer.toJson<String>(entrySide),
      'amount_minor': serializer.toJson<int>(amountMinor),
      'currency_code': serializer.toJson<String>(currencyCode),
      'occurred_at_utc': serializer.toJson<String>(occurredAtUtc),
      'local_date': serializer.toJson<String>(localDate),
      'time_zone_id': serializer.toJson<String>(timeZoneId),
    };
  }

  PostedLedgerEntry copyWith({
    String? bookId,
    String? journalId,
    String? entryId,
    int? lineNumber,
    String? ledgerAccountId,
    String? entrySide,
    int? amountMinor,
    String? currencyCode,
    String? occurredAtUtc,
    String? localDate,
    String? timeZoneId,
  }) => PostedLedgerEntry(
    bookId: bookId ?? this.bookId,
    journalId: journalId ?? this.journalId,
    entryId: entryId ?? this.entryId,
    lineNumber: lineNumber ?? this.lineNumber,
    ledgerAccountId: ledgerAccountId ?? this.ledgerAccountId,
    entrySide: entrySide ?? this.entrySide,
    amountMinor: amountMinor ?? this.amountMinor,
    currencyCode: currencyCode ?? this.currencyCode,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    localDate: localDate ?? this.localDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
  );
  @override
  String toString() {
    return (StringBuffer('PostedLedgerEntry(')
          ..write('bookId: $bookId, ')
          ..write('journalId: $journalId, ')
          ..write('entryId: $entryId, ')
          ..write('lineNumber: $lineNumber, ')
          ..write('ledgerAccountId: $ledgerAccountId, ')
          ..write('entrySide: $entrySide, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('localDate: $localDate, ')
          ..write('timeZoneId: $timeZoneId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    journalId,
    entryId,
    lineNumber,
    ledgerAccountId,
    entrySide,
    amountMinor,
    currencyCode,
    occurredAtUtc,
    localDate,
    timeZoneId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PostedLedgerEntry &&
          other.bookId == this.bookId &&
          other.journalId == this.journalId &&
          other.entryId == this.entryId &&
          other.lineNumber == this.lineNumber &&
          other.ledgerAccountId == this.ledgerAccountId &&
          other.entrySide == this.entrySide &&
          other.amountMinor == this.amountMinor &&
          other.currencyCode == this.currencyCode &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.localDate == this.localDate &&
          other.timeZoneId == this.timeZoneId);
}

class PostedLedgerEntries
    extends ViewInfo<PostedLedgerEntries, PostedLedgerEntry>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$WafferlyDatabase attachedDatabase;
  PostedLedgerEntries(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    journalId,
    entryId,
    lineNumber,
    ledgerAccountId,
    entrySide,
    amountMinor,
    currencyCode,
    occurredAtUtc,
    localDate,
    timeZoneId,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'posted_ledger_entries';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite:
        'CREATE VIEW posted_ledger_entries AS SELECT e.* FROM ledger_entries AS e JOIN journals AS j ON j.book_id = e.book_id AND j.journal_id = e.journal_id AND j.status = \'posted\' JOIN transactions AS t ON t.book_id = j.book_id AND t.transaction_id = j.transaction_id AND t.posting_state = \'posted\'',
  };
  @override
  PostedLedgerEntries get asDslTable => this;
  @override
  PostedLedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PostedLedgerEntry(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      journalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journal_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      lineNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_number'],
      )!,
      ledgerAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_account_id'],
      )!,
      entrySide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_side'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
    );
  }

  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> journalId = GeneratedColumn<String>(
    'journal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> lineNumber = GeneratedColumn<int>(
    'line_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> ledgerAccountId = GeneratedColumn<String>(
    'ledger_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> entrySide = GeneratedColumn<String>(
    'entry_side',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> occurredAtUtc = GeneratedColumn<String>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  @override
  PostedLedgerEntries createAlias(String alias) {
    return PostedLedgerEntries(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {
    'ledger_entries',
    'journals',
    'transactions',
  };
}

abstract class _$WafferlyDatabase extends GeneratedDatabase {
  _$WafferlyDatabase(QueryExecutor e) : super(e);
  $WafferlyDatabaseManager get managers => $WafferlyDatabaseManager(this);
  late final Currencies currencies = Currencies(this);
  late final Trigger currenciesIdentityScaleImmutable = Trigger(
    'CREATE TRIGGER currencies_identity_scale_immutable BEFORE UPDATE OF code, minor_unit_scale ON currencies WHEN NEW.code IS NOT OLD.code OR NEW.minor_unit_scale IS NOT OLD.minor_unit_scale BEGIN SELECT RAISE (ABORT, \'Currency code and minor-unit scale are immutable\');END',
    'currencies_identity_scale_immutable',
  );
  late final Principals principals = Principals(this);
  late final Books books = Books(this);
  late final Index ixBooksOwnerPrincipal = Index(
    'ix_books_owner_principal',
    'CREATE INDEX ix_books_owner_principal ON books (owner_principal_id)',
  );
  late final Trigger principalIdImmutable = Trigger(
    'CREATE TRIGGER principal_id_immutable BEFORE UPDATE OF principal_id ON principals WHEN NEW.principal_id IS NOT OLD.principal_id BEGIN SELECT RAISE (ABORT, \'Principal identity is immutable\');END',
    'principal_id_immutable',
  );
  late final Trigger bookIdImmutable = Trigger(
    'CREATE TRIGGER book_id_immutable BEFORE UPDATE OF book_id ON books WHEN NEW.book_id IS NOT OLD.book_id BEGIN SELECT RAISE (ABORT, \'Book identity is immutable\');END',
    'book_id_immutable',
  );
  late final Members members = Members(this);
  late final Categories categories = Categories(this);
  late final Index uqCategoriesSystemKeyPerBook = Index(
    'uq_categories_system_key_per_book',
    'CREATE UNIQUE INDEX uq_categories_system_key_per_book ON categories (book_id, system_key) WHERE system_key IS NOT NULL',
  );
  late final Subcategories subcategories = Subcategories(this);
  late final Trigger categorySystemIdentityProtection = Trigger(
    'CREATE TRIGGER category_system_identity_protection BEFORE UPDATE OF book_id, category_id, category_origin, system_key, lifecycle_state, archived_at_utc ON categories WHEN OLD.category_origin = \'system\' AND(NEW.book_id IS NOT OLD.book_id OR NEW.category_id IS NOT OLD.category_id OR NEW.category_origin IS NOT OLD.category_origin OR NEW.system_key IS NOT OLD.system_key OR NEW.lifecycle_state IS NOT OLD.lifecycle_state OR NEW.archived_at_utc IS NOT OLD.archived_at_utc)BEGIN SELECT RAISE (ABORT, \'System Uncategorized category identity and active state are protected\');END',
    'category_system_identity_protection',
  );
  late final Trigger categorySystemNoDelete = Trigger(
    'CREATE TRIGGER category_system_no_delete BEFORE DELETE ON categories WHEN OLD.category_origin = \'system\' BEGIN SELECT RAISE (ABORT, \'System Uncategorized category cannot be deleted\');END',
    'category_system_no_delete',
  );
  late final ChartAccounts chartAccounts = ChartAccounts(this);
  late final Trigger chartAccountNoUpdate = Trigger(
    'CREATE TRIGGER chart_account_no_update BEFORE UPDATE ON chart_accounts BEGIN SELECT RAISE (ABORT, \'shared Chart Account definitions are immutable\');END',
    'chart_account_no_update',
  );
  late final Trigger chartAccountNoDelete = Trigger(
    'CREATE TRIGGER chart_account_no_delete BEFORE DELETE ON chart_accounts BEGIN SELECT RAISE (ABORT, \'shared Chart Account definitions are immutable\');END',
    'chart_account_no_delete',
  );
  late final AccountTypes accountTypes = AccountTypes(this);
  late final Trigger accountTypesNoUpdate = Trigger(
    'CREATE TRIGGER account_types_no_update BEFORE UPDATE ON account_types BEGIN SELECT RAISE (ABORT, \'account_types are immutable\');END',
    'account_types_no_update',
  );
  late final Trigger accountTypesNoDelete = Trigger(
    'CREATE TRIGGER account_types_no_delete BEFORE DELETE ON account_types BEGIN SELECT RAISE (ABORT, \'account_types are immutable\');END',
    'account_types_no_delete',
  );
  late final LedgerAccounts ledgerAccounts = LedgerAccounts(this);
  late final OperationNamespaces operationNamespaces = OperationNamespaces(
    this,
  );
  late final FinancialIdempotencyReceipts financialIdempotencyReceipts =
      FinancialIdempotencyReceipts(this);
  late final Transactions transactions = Transactions(this);
  late final IdempotencyTransactions idempotencyTransactions =
      IdempotencyTransactions(this);
  late final TrackingStarts trackingStarts = TrackingStarts(this);
  late final Accounts accounts = Accounts(this);
  late final Index uqAccountsSystemKeyPerBook = Index(
    'uq_accounts_system_key_per_book',
    'CREATE UNIQUE INDEX uq_accounts_system_key_per_book ON accounts (book_id, system_key) WHERE system_key IS NOT NULL',
  );
  late final Index ixAccountsBookGroupState = Index(
    'ix_accounts_book_group_state',
    'CREATE INDEX ix_accounts_book_group_state ON accounts (book_id, group_code, lifecycle_state)',
  );
  late final Index ixLedgerAccountsBookChartCurrency = Index(
    'ix_ledger_accounts_book_chart_currency',
    'CREATE INDEX ix_ledger_accounts_book_chart_currency ON ledger_accounts (book_id, chart_account_id, currency_code)',
  );
  late final Trigger ledgerAccountMappingNatureInsert = Trigger(
    'CREATE TRIGGER ledger_account_mapping_nature_insert BEFORE INSERT ON ledger_accounts WHEN NEW.linked_account_id IS NOT NULL BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM chart_accounts AS c WHERE c.chart_account_id = NEW.chart_account_id AND c.account_class = NEW.linked_account_nature AND c.is_system = 0) THEN RAISE (ABORT, \'user Ledger Account must use matching shared asset/liability Chart Account\') END;END',
    'ledger_account_mapping_nature_insert',
  );
  late final Trigger accountLedgerCurrencyInsert = Trigger(
    'CREATE TRIGGER account_ledger_currency_insert BEFORE INSERT ON accounts BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM ledger_accounts AS la WHERE la.book_id = NEW.book_id AND la.ledger_account_id = NEW.ledger_account_id AND la.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'Account and Ledger Account currencies must match\') END;END',
    'account_ledger_currency_insert',
  );
  late final Trigger accountLedgerCurrencyUpdate = Trigger(
    'CREATE TRIGGER account_ledger_currency_update BEFORE UPDATE OF currency_code, ledger_account_id ON accounts BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM ledger_accounts AS la WHERE la.book_id = NEW.book_id AND la.ledger_account_id = NEW.ledger_account_id AND la.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'Account and Ledger Account currencies must match\') END;END',
    'account_ledger_currency_update',
  );
  late final FinancialCorrections financialCorrections = FinancialCorrections(
    this,
  );
  late final FinancialInvalidations financialInvalidations =
      FinancialInvalidations(this);
  late final Journals journals = Journals(this);
  late final LedgerEntries ledgerEntries = LedgerEntries(this);
  late final Trigger accountClassificationImmutableAfterPost = Trigger(
    'CREATE TRIGGER account_classification_immutable_after_post BEFORE UPDATE OF group_code, type_code, nature_code, currency_code, ledger_account_id ON accounts WHEN EXISTS (SELECT 1 FROM ledger_entries AS e JOIN journals AS j ON j.book_id = e.book_id AND j.journal_id = e.journal_id WHERE e.book_id = OLD.book_id AND e.ledger_account_id = OLD.ledger_account_id AND j.status = \'posted\') BEGIN SELECT RAISE (ABORT, \'posted Account classification is immutable\');END',
    'account_classification_immutable_after_post',
  );
  late final Trigger accountSystemIdentityImmutable = Trigger(
    'CREATE TRIGGER account_system_identity_immutable BEFORE UPDATE OF account_origin, system_key ON accounts WHEN NEW.account_origin IS NOT OLD.account_origin OR NEW.system_key IS NOT OLD.system_key BEGIN SELECT RAISE (ABORT, \'Account system identity is immutable\');END',
    'account_system_identity_immutable',
  );
  late final Trigger systemAccountClassificationImmutable = Trigger(
    'CREATE TRIGGER system_account_classification_immutable BEFORE UPDATE OF group_code, type_code, nature_code, currency_code, ledger_account_id ON accounts WHEN OLD.account_origin = \'system\' AND(NEW.group_code IS NOT OLD.group_code OR NEW.type_code IS NOT OLD.type_code OR NEW.nature_code IS NOT OLD.nature_code OR NEW.currency_code IS NOT OLD.currency_code OR NEW.ledger_account_id IS NOT OLD.ledger_account_id)BEGIN SELECT RAISE (ABORT, \'System Account classification and ledger mapping are immutable\');END',
    'system_account_classification_immutable',
  );
  late final Trigger ledgerAccountMappingUpdateGuard = Trigger(
    'CREATE TRIGGER ledger_account_mapping_update_guard BEFORE UPDATE OF chart_account_id, currency_code, linked_account_id, linked_account_nature ON ledger_accounts BEGIN SELECT CASE WHEN NEW.linked_account_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM chart_accounts AS c WHERE c.chart_account_id = NEW.chart_account_id AND c.account_class = NEW.linked_account_nature AND c.is_system = 0) THEN RAISE (ABORT, \'user Ledger Account must use matching shared asset/liability Chart Account\') END;SELECT CASE WHEN EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = OLD.book_id AND a.ledger_account_id = OLD.ledger_account_id AND(a.currency_code <> NEW.currency_code OR a.account_id IS NOT NEW.linked_account_id OR a.nature_code IS NOT NEW.linked_account_nature)) THEN RAISE (ABORT, \'Ledger Account mapping cannot diverge from its Account\') END;SELECT CASE WHEN EXISTS (SELECT 1 FROM ledger_entries AS e JOIN journals AS j ON j.book_id = e.book_id AND j.journal_id = e.journal_id WHERE e.book_id = OLD.book_id AND e.ledger_account_id = OLD.ledger_account_id AND j.status = \'posted\') THEN RAISE (ABORT, \'Ledger Account mapping is immutable after posted history\') END;END',
    'ledger_account_mapping_update_guard',
  );
  late final Index ixTransactionsBookDate = Index(
    'ix_transactions_book_date',
    'CREATE INDEX ix_transactions_book_date ON transactions (book_id, local_date, occurred_at_utc)',
  );
  late final Index ixTransactionsBookAccountDate = Index(
    'ix_transactions_book_account_date',
    'CREATE INDEX ix_transactions_book_account_date ON transactions (book_id, from_account_id, local_date, occurred_at_utc)',
  );
  late final Index ixTransactionsBookCategoryDate = Index(
    'ix_transactions_book_category_date',
    'CREATE INDEX ix_transactions_book_category_date ON transactions (book_id, category_id, local_date)',
  );
  late final Index ixTransactionsInitiatorDate = Index(
    'ix_transactions_initiator_date',
    'CREATE INDEX ix_transactions_initiator_date ON transactions (book_id, initiated_by_principal_id, local_date)',
  );
  late final Index ixTransactionsOccurrence = Index(
    'ix_transactions_occurrence',
    'CREATE INDEX ix_transactions_occurrence ON transactions (book_id, schedule_rule_id, occurrence_id) WHERE occurrence_id IS NOT NULL',
  );
  late final Trigger transactionAccountCurrencyInsert = Trigger(
    'CREATE TRIGGER transaction_account_currency_insert BEFORE INSERT ON transactions BEGIN SELECT CASE WHEN NEW.from_account_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.from_account_id AND a.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'source Account currency mismatch\') END;SELECT CASE WHEN NEW.to_account_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.to_account_id AND a.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'destination Account currency mismatch\') END;SELECT CASE WHEN NEW.transaction_type = \'expense\' AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.from_account_id AND a.group_code IN (\'liquidity\', \'savings\') AND a.nature_code = \'asset\') THEN RAISE (ABORT, \'ordinary Expense source must be liquidity or real savings asset\') END;SELECT CASE WHEN NEW.transaction_type = \'income\' AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.to_account_id AND a.nature_code = \'asset\') THEN RAISE (ABORT, \'Income destination must be an asset\') END;SELECT CASE WHEN NEW.transaction_type = \'credit_card_charge\' AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.to_account_id AND a.nature_code = \'liability\' AND a.type_code = \'creditCard\') THEN RAISE (ABORT, \'Card Charge destination must be a credit-card liability\') END;END',
    'transaction_account_currency_insert',
  );
  late final Trigger transactionReceiptInitiatorGuard = Trigger(
    'CREATE TRIGGER transaction_receipt_initiator_guard BEFORE INSERT ON transactions BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM financial_idempotency_receipts AS r WHERE r.book_id = NEW.book_id AND r.operation_namespace = NEW.operation_namespace AND r.operation_id = NEW.operation_id AND r.initiated_by_principal_id = NEW.initiated_by_principal_id) THEN RAISE (ABORT, \'Transaction must match its operation Receipt and Principal initiator\') END;END',
    'transaction_receipt_initiator_guard',
  );
  late final Trigger transactionOperationIdentityImmutable = Trigger(
    'CREATE TRIGGER transaction_operation_identity_immutable BEFORE UPDATE OF book_id, transaction_id, operation_namespace, operation_id, initiated_by_principal_id ON transactions WHEN NEW.book_id IS NOT OLD.book_id OR NEW.transaction_id IS NOT OLD.transaction_id OR NEW.operation_namespace IS NOT OLD.operation_namespace OR NEW.operation_id IS NOT OLD.operation_id OR NEW.initiated_by_principal_id IS NOT OLD.initiated_by_principal_id BEGIN SELECT RAISE (ABORT, \'Transaction and logical operation identities are immutable\');END',
    'transaction_operation_identity_immutable',
  );
  late final Trigger transactionInsertMustBeDraft = Trigger(
    'CREATE TRIGGER transaction_insert_must_be_draft BEFORE INSERT ON transactions WHEN NEW.posting_state <> \'draft\' BEGIN SELECT RAISE (ABORT, \'Transaction must be inserted as draft and posted through the validated transition\');END',
    'transaction_insert_must_be_draft',
  );
  late final Trigger transactionAccountCurrencyAndSemanticsUpdate = Trigger(
    'CREATE TRIGGER transaction_account_currency_and_semantics_update BEFORE UPDATE OF transaction_type, from_account_id, to_account_id, currency_code, amount_minor ON transactions WHEN OLD.posting_state = \'draft\' BEGIN SELECT CASE WHEN NEW.from_account_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.from_account_id AND a.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'source Account currency mismatch\') END;SELECT CASE WHEN NEW.to_account_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.to_account_id AND a.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'destination Account currency mismatch\') END;SELECT CASE WHEN NEW.transaction_type = \'expense\' AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.from_account_id AND a.group_code IN (\'liquidity\', \'savings\') AND a.nature_code = \'asset\') THEN RAISE (ABORT, \'ordinary Expense source must be liquidity or real savings asset\') END;SELECT CASE WHEN NEW.transaction_type = \'income\' AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.to_account_id AND a.nature_code = \'asset\') THEN RAISE (ABORT, \'Income destination must be an asset\') END;SELECT CASE WHEN NEW.transaction_type = \'credit_card_charge\' AND NOT EXISTS (SELECT 1 FROM accounts AS a WHERE a.book_id = NEW.book_id AND a.account_id = NEW.to_account_id AND a.nature_code = \'liability\' AND a.type_code = \'creditCard\') THEN RAISE (ABORT, \'Card Charge destination must be a credit-card liability\') END;END',
    'transaction_account_currency_and_semantics_update',
  );
  late final Trigger transactionFrozenAfterJournalPost = Trigger(
    'CREATE TRIGGER transaction_frozen_after_journal_post BEFORE UPDATE OF book_id, transaction_id, operation_namespace, operation_id, transaction_type, source_code, from_account_id, to_account_id, amount_minor, currency_code, category_id, subcategory_id, payment_method, note, is_exceptional, actor_member_id, initiated_by_principal_id, commitment_id, schedule_rule_id, occurrence_id, origin_reference, occurred_at_utc, local_date, time_zone_id, created_at_utc ON transactions WHEN EXISTS (SELECT 1 FROM journals AS j WHERE j.book_id = OLD.book_id AND j.transaction_id = OLD.transaction_id AND j.status = \'posted\') BEGIN SELECT RAISE (ABORT, \'Transaction event data is immutable after its Journal is posted\');END',
    'transaction_frozen_after_journal_post',
  );
  late final Trigger transactionImmutableWhenPosted = Trigger(
    'CREATE TRIGGER transaction_immutable_when_posted BEFORE UPDATE ON transactions WHEN OLD.posting_state = \'posted\' BEGIN SELECT RAISE (ABORT, \'posted Transaction is immutable\');END',
    'transaction_immutable_when_posted',
  );
  late final Trigger transactionNoDeleteWhenPosted = Trigger(
    'CREATE TRIGGER transaction_no_delete_when_posted BEFORE DELETE ON transactions WHEN OLD.posting_state = \'posted\' BEGIN SELECT RAISE (ABORT, \'posted Transaction cannot be hard-deleted\');END',
    'transaction_no_delete_when_posted',
  );
  late final OpeningBalanceDetails openingBalanceDetails =
      OpeningBalanceDetails(this);
  late final ReconciliationDetails reconciliationDetails =
      ReconciliationDetails(this);
  late final Trigger openingBalanceCurrencyGuard = Trigger(
    'CREATE TRIGGER opening_balance_currency_guard BEFORE INSERT ON opening_balance_details BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM transactions AS t JOIN accounts AS a ON a.book_id = t.book_id AND a.account_id = NEW.account_id WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.transaction_type = \'initial_balance\' AND t.currency_code = NEW.currency_code AND a.currency_code = NEW.currency_code AND t.amount_minor = NEW.amount_minor AND t.local_date = NEW.local_date AND t.time_zone_id = NEW.time_zone_id) THEN RAISE (ABORT, \'Opening Balance detail does not match transaction/account snapshot\') END;END',
    'opening_balance_currency_guard',
  );
  late final Trigger reconciliationCurrencyGuard = Trigger(
    'CREATE TRIGGER reconciliation_currency_guard BEFORE INSERT ON reconciliation_details BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM transactions AS t JOIN accounts AS a ON a.book_id = t.book_id AND a.account_id = NEW.target_account_id WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.transaction_type = \'balance_reconciliation\' AND t.currency_code = NEW.currency_code AND a.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'Reconciliation detail does not match transaction/account currency\') END;END',
    'reconciliation_currency_guard',
  );
  late final Trigger openingDetailsImmutableAfterPost = Trigger(
    'CREATE TRIGGER opening_details_immutable_after_post BEFORE UPDATE ON opening_balance_details WHEN EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = OLD.book_id AND t.transaction_id = OLD.transaction_id AND t.posting_state = \'posted\') BEGIN SELECT RAISE (ABORT, \'posted Opening Balance details are immutable\');END',
    'opening_details_immutable_after_post',
  );
  late final Trigger openingDetailsNoDeleteAfterPost = Trigger(
    'CREATE TRIGGER opening_details_no_delete_after_post BEFORE DELETE ON opening_balance_details WHEN EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = OLD.book_id AND t.transaction_id = OLD.transaction_id AND t.posting_state = \'posted\') BEGIN SELECT RAISE (ABORT, \'posted Opening Balance details cannot be deleted\');END',
    'opening_details_no_delete_after_post',
  );
  late final Trigger reconciliationDetailsImmutableAfterPost = Trigger(
    'CREATE TRIGGER reconciliation_details_immutable_after_post BEFORE UPDATE ON reconciliation_details WHEN EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = OLD.book_id AND t.transaction_id = OLD.transaction_id AND t.posting_state = \'posted\') BEGIN SELECT RAISE (ABORT, \'posted Reconciliation details are immutable\');END',
    'reconciliation_details_immutable_after_post',
  );
  late final Trigger reconciliationDetailsNoDeleteAfterPost = Trigger(
    'CREATE TRIGGER reconciliation_details_no_delete_after_post BEFORE DELETE ON reconciliation_details WHEN EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = OLD.book_id AND t.transaction_id = OLD.transaction_id AND t.posting_state = \'posted\') BEGIN SELECT RAISE (ABORT, \'posted Reconciliation details cannot be deleted\');END',
    'reconciliation_details_no_delete_after_post',
  );
  late final Trigger correctionTerminalSourceGuard = Trigger(
    'CREATE TRIGGER correction_terminal_source_guard BEFORE INSERT ON financial_corrections BEGIN SELECT CASE WHEN EXISTS (SELECT 1 FROM financial_invalidations AS i WHERE i.book_id = NEW.book_id AND i.original_transaction_id = NEW.original_transaction_id) THEN RAISE (ABORT, \'original Transaction already invalidated\') END;END',
    'correction_terminal_source_guard',
  );
  late final Trigger invalidationTerminalSourceGuard = Trigger(
    'CREATE TRIGGER invalidation_terminal_source_guard BEFORE INSERT ON financial_invalidations BEGIN SELECT CASE WHEN EXISTS (SELECT 1 FROM financial_corrections AS c WHERE c.book_id = NEW.book_id AND c.original_transaction_id = NEW.original_transaction_id) THEN RAISE (ABORT, \'original Transaction already corrected\') END;END',
    'invalidation_terminal_source_guard',
  );
  late final Trigger financialCorrectionsNoUpdate = Trigger(
    'CREATE TRIGGER financial_corrections_no_update BEFORE UPDATE ON financial_corrections BEGIN SELECT RAISE (ABORT, \'Financial Corrections are append-only\');END',
    'financial_corrections_no_update',
  );
  late final Trigger financialCorrectionsNoDelete = Trigger(
    'CREATE TRIGGER financial_corrections_no_delete BEFORE DELETE ON financial_corrections BEGIN SELECT RAISE (ABORT, \'Financial Corrections are append-only\');END',
    'financial_corrections_no_delete',
  );
  late final Trigger financialInvalidationsNoUpdate = Trigger(
    'CREATE TRIGGER financial_invalidations_no_update BEFORE UPDATE ON financial_invalidations BEGIN SELECT RAISE (ABORT, \'Financial Invalidations are append-only\');END',
    'financial_invalidations_no_update',
  );
  late final Trigger financialInvalidationsNoDelete = Trigger(
    'CREATE TRIGGER financial_invalidations_no_delete BEFORE DELETE ON financial_invalidations BEGIN SELECT RAISE (ABORT, \'Financial Invalidations are append-only\');END',
    'financial_invalidations_no_delete',
  );
  late final Trigger financialCorrectionReceiptInitiatorGuard = Trigger(
    'CREATE TRIGGER financial_correction_receipt_initiator_guard BEFORE INSERT ON financial_corrections BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM financial_idempotency_receipts AS r WHERE r.book_id = NEW.book_id AND r.operation_namespace = NEW.operation_namespace AND r.operation_id = NEW.operation_id AND r.initiated_by_principal_id = NEW.initiated_by_principal_id) THEN RAISE (ABORT, \'Correction must match its operation Receipt and Principal initiator\') END;END',
    'financial_correction_receipt_initiator_guard',
  );
  late final Trigger financialInvalidationReceiptInitiatorGuard = Trigger(
    'CREATE TRIGGER financial_invalidation_receipt_initiator_guard BEFORE INSERT ON financial_invalidations BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM financial_idempotency_receipts AS r WHERE r.book_id = NEW.book_id AND r.operation_namespace = NEW.operation_namespace AND r.operation_id = NEW.operation_id AND r.initiated_by_principal_id = NEW.initiated_by_principal_id) THEN RAISE (ABORT, \'Invalidation must match its operation Receipt and Principal initiator\') END;END',
    'financial_invalidation_receipt_initiator_guard',
  );
  late final Trigger journalInsertMustBeDraft = Trigger(
    'CREATE TRIGGER journal_insert_must_be_draft BEFORE INSERT ON journals WHEN NEW.status <> \'draft\' BEGIN SELECT RAISE (ABORT, \'Journal must be inserted as draft and posted through the validated transition\');END',
    'journal_insert_must_be_draft',
  );
  late final Index uqJournalPrimaryPerTransaction = Index(
    'uq_journal_primary_per_transaction',
    'CREATE UNIQUE INDEX uq_journal_primary_per_transaction ON journals (book_id, transaction_id) WHERE journal_role = \'primary\'',
  );
  late final Index uqJournalCorrectionRole = Index(
    'uq_journal_correction_role',
    'CREATE UNIQUE INDEX uq_journal_correction_role ON journals (book_id, correction_id, journal_role) WHERE correction_id IS NOT NULL',
  );
  late final Index uqJournalInvalidationRole = Index(
    'uq_journal_invalidation_role',
    'CREATE UNIQUE INDEX uq_journal_invalidation_role ON journals (book_id, invalidation_id, journal_role) WHERE invalidation_id IS NOT NULL',
  );
  late final Index uqExpenseLedgerAccountPerBookCurrency = Index(
    'uq_expense_ledger_account_per_book_currency',
    'CREATE UNIQUE INDEX uq_expense_ledger_account_per_book_currency ON ledger_accounts (book_id, currency_code) WHERE chart_account_id = \'expense\'',
  );
  late final Index ixLedgerEntriesBookAccountDate = Index(
    'ix_ledger_entries_book_account_date',
    'CREATE INDEX ix_ledger_entries_book_account_date ON ledger_entries (book_id, ledger_account_id, currency_code, local_date, occurred_at_utc)',
  );
  late final Index ixLedgerEntriesJournal = Index(
    'ix_ledger_entries_journal',
    'CREATE INDEX ix_ledger_entries_journal ON ledger_entries (book_id, journal_id, line_number)',
  );
  late final Trigger ledgerEntryDraftOnlyInsert = Trigger(
    'CREATE TRIGGER ledger_entry_draft_only_insert BEFORE INSERT ON ledger_entries BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals AS j WHERE j.book_id = NEW.book_id AND j.journal_id = NEW.journal_id AND j.status = \'draft\') THEN RAISE (ABORT, \'Ledger Entries may only be added to a draft Journal\') END;SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM ledger_accounts AS la WHERE la.book_id = NEW.book_id AND la.ledger_account_id = NEW.ledger_account_id AND la.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'Ledger Account book/currency mismatch\') END;SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals AS j JOIN transactions AS t ON t.book_id = j.book_id AND t.transaction_id = j.transaction_id WHERE j.book_id = NEW.book_id AND j.journal_id = NEW.journal_id AND t.occurred_at_utc = NEW.occurred_at_utc AND t.local_date = NEW.local_date AND t.time_zone_id = NEW.time_zone_id AND j.occurred_at_utc = NEW.occurred_at_utc AND j.local_date = NEW.local_date AND j.time_zone_id = NEW.time_zone_id) THEN RAISE (ABORT, \'Transaction, Journal and Ledger date snapshot mismatch\') END;END',
    'ledger_entry_draft_only_insert',
  );
  late final Trigger ledgerEntryImmutableAfterPostInsert = Trigger(
    'CREATE TRIGGER ledger_entry_immutable_after_post_insert BEFORE UPDATE ON ledger_entries BEGIN SELECT CASE WHEN EXISTS (SELECT 1 FROM journals AS j WHERE j.book_id = OLD.book_id AND j.journal_id = OLD.journal_id AND j.status = \'posted\') THEN RAISE (ABORT, \'posted Ledger Entry is immutable\') END;END',
    'ledger_entry_immutable_after_post_insert',
  );
  late final Trigger ledgerEntryImmutableAfterPostDelete = Trigger(
    'CREATE TRIGGER ledger_entry_immutable_after_post_delete BEFORE DELETE ON ledger_entries BEGIN SELECT CASE WHEN EXISTS (SELECT 1 FROM journals AS j WHERE j.book_id = OLD.book_id AND j.journal_id = OLD.journal_id AND j.status = \'posted\') THEN RAISE (ABORT, \'posted Ledger Entry cannot be deleted\') END;END',
    'ledger_entry_immutable_after_post_delete',
  );
  late final Trigger ledgerEntryDraftOnlyUpdateValidation = Trigger(
    'CREATE TRIGGER ledger_entry_draft_only_update_validation BEFORE UPDATE ON ledger_entries BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals AS j WHERE j.book_id = NEW.book_id AND j.journal_id = NEW.journal_id AND j.status = \'draft\') THEN RAISE (ABORT, \'Ledger Entries may only be updated inside a draft Journal\') END;SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM ledger_accounts AS la WHERE la.book_id = NEW.book_id AND la.ledger_account_id = NEW.ledger_account_id AND la.currency_code = NEW.currency_code) THEN RAISE (ABORT, \'Ledger Account book/currency mismatch\') END;SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals AS j JOIN transactions AS t ON t.book_id = j.book_id AND t.transaction_id = j.transaction_id WHERE j.book_id = NEW.book_id AND j.journal_id = NEW.journal_id AND t.occurred_at_utc = NEW.occurred_at_utc AND t.local_date = NEW.local_date AND t.time_zone_id = NEW.time_zone_id AND j.occurred_at_utc = NEW.occurred_at_utc AND j.local_date = NEW.local_date AND j.time_zone_id = NEW.time_zone_id) THEN RAISE (ABORT, \'Transaction, Journal and Ledger date snapshot mismatch\') END;END',
    'ledger_entry_draft_only_update_validation',
  );
  late final Trigger journalPostingValidation = Trigger(
    'CREATE TRIGGER journal_posting_validation BEFORE UPDATE OF status ON journals WHEN OLD.status = \'draft\' AND NEW.status = \'posted\' BEGIN SELECT CASE WHEN (SELECT count(*) FROM ledger_entries AS e WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id) < 2 THEN RAISE (ABORT, \'Journal requires at least two Ledger Entries\') END;SELECT CASE WHEN EXISTS (SELECT currency_code FROM ledger_entries AS e WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id GROUP BY currency_code HAVING sum(CASE WHEN entry_side = \'debit\' THEN amount_minor ELSE 0 END) <> sum(CASE WHEN entry_side = \'credit\' THEN amount_minor ELSE 0 END)) THEN RAISE (ABORT, \'Journal must balance by currency\') END;SELECT CASE WHEN NEW.journal_role = \'primary\' AND NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.posting_state = \'draft\' AND t.occurred_at_utc = NEW.occurred_at_utc AND t.local_date = NEW.local_date AND t.time_zone_id = NEW.time_zone_id) THEN RAISE (ABORT, \'Primary Journal requires matching draft Transaction\') END;SELECT CASE WHEN NEW.journal_role = \'reversal\' AND NOT EXISTS (SELECT 1 FROM financial_invalidations AS i JOIN transactions AS t ON t.book_id = i.book_id AND t.transaction_id = i.original_transaction_id WHERE i.book_id = NEW.book_id AND i.invalidation_id = NEW.invalidation_id AND t.transaction_id = NEW.transaction_id AND t.posting_state = \'posted\') AND NOT EXISTS (SELECT 1 FROM financial_corrections AS c JOIN transactions AS t ON t.book_id = c.book_id AND t.transaction_id = c.original_transaction_id WHERE c.book_id = NEW.book_id AND c.correction_id = NEW.correction_id AND t.transaction_id = NEW.transaction_id AND t.posting_state = \'posted\') THEN RAISE (ABORT, \'Reversal Journal must reference posted original Transaction\') END;SELECT CASE WHEN NEW.journal_role = \'replacement\' AND NOT EXISTS (SELECT 1 FROM financial_corrections AS c JOIN transactions AS t ON t.book_id = c.book_id AND t.transaction_id = c.replacement_transaction_id WHERE c.book_id = NEW.book_id AND c.correction_id = NEW.correction_id AND t.transaction_id = NEW.transaction_id AND t.posting_state = \'draft\') THEN RAISE (ABORT, \'Replacement Journal must reference replacement Transaction\') END;SELECT CASE WHEN NEW.journal_role = \'primary\' AND EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.transaction_type = \'expense\') AND(NOT EXISTS (SELECT 1 FROM ledger_entries AS e JOIN ledger_accounts AS la ON la.book_id = e.book_id AND la.ledger_account_id = e.ledger_account_id JOIN chart_accounts AS c ON c.chart_account_id = la.chart_account_id JOIN transactions AS t ON t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id AND e.entry_side = \'debit\' AND c.chart_account_id = \'expense\' AND e.amount_minor = t.amount_minor AND e.currency_code = t.currency_code) OR NOT EXISTS (SELECT 1 FROM ledger_entries AS e JOIN ledger_accounts AS la ON la.book_id = e.book_id AND la.ledger_account_id = e.ledger_account_id JOIN accounts AS a ON a.book_id = la.book_id AND a.account_id = la.linked_account_id JOIN transactions AS t ON t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id AND e.entry_side = \'credit\' AND a.account_id = t.from_account_id AND e.amount_minor = t.amount_minor AND e.currency_code = t.currency_code))THEN RAISE (ABORT, \'Expense Journal must debit Expense and credit its source Account\') END;SELECT CASE WHEN NEW.journal_role = \'primary\' AND EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.transaction_type = \'initial_balance\') AND NOT EXISTS (SELECT 1 FROM opening_balance_details AS d JOIN accounts AS a ON a.book_id = d.book_id AND a.account_id = d.account_id JOIN ledger_accounts AS user_la ON user_la.book_id = a.book_id AND user_la.ledger_account_id = a.ledger_account_id JOIN ledger_accounts AS equity_la ON equity_la.book_id = d.book_id AND equity_la.currency_code = d.currency_code JOIN chart_accounts AS equity_ca ON equity_ca.chart_account_id = equity_la.chart_account_id AND equity_ca.chart_account_id = \'opening_balance_equity\' WHERE d.book_id = NEW.book_id AND d.transaction_id = NEW.transaction_id AND EXISTS (SELECT 1 FROM ledger_entries AS e WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id AND e.ledger_account_id = user_la.ledger_account_id AND e.amount_minor = d.amount_minor AND e.currency_code = d.currency_code AND e.entry_side = CASE WHEN a.nature_code = \'asset\' THEN \'debit\' ELSE \'credit\' END) AND EXISTS (SELECT 1 FROM ledger_entries AS e WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id AND e.ledger_account_id = equity_la.ledger_account_id AND e.amount_minor = d.amount_minor AND e.currency_code = d.currency_code AND e.entry_side = CASE WHEN a.nature_code = \'asset\' THEN \'credit\' ELSE \'debit\' END)) THEN RAISE (ABORT, \'Opening Balance Journal direction/details mismatch\') END;SELECT CASE WHEN NEW.journal_role = \'primary\' AND EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.transaction_type = \'balance_reconciliation\') AND NOT EXISTS (SELECT 1 FROM reconciliation_details AS d JOIN accounts AS a ON a.book_id = d.book_id AND a.account_id = d.target_account_id JOIN ledger_accounts AS user_la ON user_la.book_id = a.book_id AND user_la.ledger_account_id = a.ledger_account_id JOIN chart_accounts AS user_ca ON user_ca.chart_account_id = user_la.chart_account_id JOIN ledger_accounts AS equity_la ON equity_la.book_id = d.book_id AND equity_la.currency_code = d.currency_code JOIN chart_accounts AS equity_ca ON equity_ca.chart_account_id = equity_la.chart_account_id AND equity_ca.chart_account_id = \'balance_reconciliation_equity\' WHERE d.book_id = NEW.book_id AND d.transaction_id = NEW.transaction_id AND EXISTS (SELECT 1 FROM ledger_entries AS e WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id AND e.ledger_account_id = user_la.ledger_account_id AND e.amount_minor = abs(d.difference_minor) AND e.currency_code = d.currency_code AND e.entry_side = CASE WHEN d.difference_minor > 0 THEN user_ca.normal_side WHEN user_ca.normal_side = \'debit\' THEN \'credit\' ELSE \'debit\' END) AND EXISTS (SELECT 1 FROM ledger_entries AS e WHERE e.book_id = NEW.book_id AND e.journal_id = NEW.journal_id AND e.ledger_account_id = equity_la.ledger_account_id AND e.amount_minor = abs(d.difference_minor) AND e.currency_code = d.currency_code AND e.entry_side = CASE WHEN d.difference_minor > 0 THEN CASE WHEN user_ca.normal_side = \'debit\' THEN \'credit\' ELSE \'debit\' END ELSE user_ca.normal_side END)) THEN RAISE (ABORT, \'Reconciliation Journal direction/details mismatch\') END;END',
    'journal_posting_validation',
  );
  late final Trigger transactionPostRequiresJournal = Trigger(
    'CREATE TRIGGER transaction_post_requires_journal BEFORE UPDATE OF posting_state ON transactions WHEN OLD.posting_state = \'draft\' AND NEW.posting_state = \'posted\' BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM journals AS j WHERE j.book_id = NEW.book_id AND j.transaction_id = NEW.transaction_id AND j.status = \'posted\' AND(j.journal_role = \'primary\' OR j.journal_role = \'replacement\')) THEN RAISE (ABORT, \'Transaction cannot post without a posted primary/replacement Journal\') END;END',
    'transaction_post_requires_journal',
  );
  late final Trigger postedJournalImmutable = Trigger(
    'CREATE TRIGGER posted_journal_immutable BEFORE UPDATE ON journals WHEN OLD.status = \'posted\' BEGIN SELECT RAISE (ABORT, \'posted Journal is immutable\');END',
    'posted_journal_immutable',
  );
  late final Trigger postedJournalNoDelete = Trigger(
    'CREATE TRIGGER posted_journal_no_delete BEFORE DELETE ON journals WHEN OLD.status = \'posted\' BEGIN SELECT RAISE (ABORT, \'posted Journal cannot be deleted\');END',
    'posted_journal_no_delete',
  );
  late final Trigger operationNamespacesNoUpdate = Trigger(
    'CREATE TRIGGER operation_namespaces_no_update BEFORE UPDATE ON operation_namespaces BEGIN SELECT RAISE (ABORT, \'operation_namespaces are immutable\');END',
    'operation_namespaces_no_update',
  );
  late final Trigger operationNamespacesNoDelete = Trigger(
    'CREATE TRIGGER operation_namespaces_no_delete BEFORE DELETE ON operation_namespaces BEGIN SELECT RAISE (ABORT, \'operation_namespaces are immutable\');END',
    'operation_namespaces_no_delete',
  );
  late final Trigger idempotencyTransactionResultGuard = Trigger(
    'CREATE TRIGGER idempotency_transaction_result_guard BEFORE INSERT ON idempotency_transactions BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.operation_namespace = NEW.operation_namespace AND t.operation_id = NEW.operation_id AND t.posting_state = \'posted\') THEN RAISE (ABORT, \'Replay result may only reference a matching posted Transaction\') END;SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM transactions AS t JOIN financial_idempotency_receipts AS r ON r.book_id = NEW.book_id AND r.operation_namespace = NEW.operation_namespace AND r.operation_id = NEW.operation_id WHERE t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id AND t.initiated_by_principal_id = r.initiated_by_principal_id) THEN RAISE (ABORT, \'Receipt initiator must match the created Transaction initiator\') END;SELECT CASE WHEN NEW.ordinal <> COALESCE((SELECT max(ordinal) + 1 FROM idempotency_transactions WHERE book_id = NEW.book_id AND operation_namespace = NEW.operation_namespace AND operation_id = NEW.operation_id), 1) THEN RAISE (ABORT, \'Replay result ordinals must be contiguous and start at 1\') END;END',
    'idempotency_transaction_result_guard',
  );
  late final Index ixTrackingStartsBookDate = Index(
    'ix_tracking_starts_book_date',
    'CREATE INDEX ix_tracking_starts_book_date ON tracking_starts (book_id, local_date, tracking_started_at_utc)',
  );
  late final Index uqOpeningBalanceSingleResult = Index(
    'uq_opening_balance_single_result',
    'CREATE UNIQUE INDEX uq_opening_balance_single_result ON idempotency_transactions (book_id, operation_id) WHERE operation_namespace = \'opening_balance\'',
  );
  late final Trigger trackingStartPositiveResultGuardInsert = Trigger(
    'CREATE TRIGGER tracking_start_positive_result_guard_insert BEFORE INSERT ON tracking_starts WHEN NEW.opening_state_code = \'positive_confirmed\' AND EXISTS (SELECT 1 FROM idempotency_transactions AS r WHERE r.book_id = NEW.book_id AND r.operation_namespace = NEW.opening_balance_operation_namespace AND r.operation_id = NEW.opening_balance_operation_id AND r.ordinal = NEW.opening_balance_result_ordinal) BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM idempotency_transactions AS r JOIN transactions AS t ON t.book_id = r.book_id AND t.transaction_id = r.transaction_id JOIN opening_balance_details AS d ON d.book_id = t.book_id AND d.transaction_id = t.transaction_id WHERE r.book_id = NEW.book_id AND r.operation_namespace = NEW.opening_balance_operation_namespace AND r.operation_id = NEW.opening_balance_operation_id AND r.ordinal = NEW.opening_balance_result_ordinal AND t.operation_namespace = \'opening_balance\' AND t.operation_id = NEW.opening_balance_operation_id AND t.transaction_type = \'initial_balance\' AND t.posting_state = \'posted\' AND d.account_id = NEW.account_id) THEN RAISE (ABORT, \'positive Tracking Start must reference its Account posted Opening Balance D-13 result\') END;END',
    'tracking_start_positive_result_guard_insert',
  );
  late final Trigger trackingStartPositiveResultGuardUpdate = Trigger(
    'CREATE TRIGGER tracking_start_positive_result_guard_update BEFORE UPDATE OF opening_state_code, opening_balance_operation_namespace, opening_balance_operation_id, opening_balance_result_ordinal, book_id, account_id ON tracking_starts WHEN NEW.opening_state_code = \'positive_confirmed\' BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM idempotency_transactions AS r JOIN transactions AS t ON t.book_id = r.book_id AND t.transaction_id = r.transaction_id JOIN opening_balance_details AS d ON d.book_id = t.book_id AND d.transaction_id = t.transaction_id WHERE r.book_id = NEW.book_id AND r.operation_namespace = NEW.opening_balance_operation_namespace AND r.operation_id = NEW.opening_balance_operation_id AND r.ordinal = NEW.opening_balance_result_ordinal AND t.operation_namespace = \'opening_balance\' AND t.operation_id = NEW.opening_balance_operation_id AND t.transaction_type = \'initial_balance\' AND t.posting_state = \'posted\' AND d.account_id = NEW.account_id) THEN RAISE (ABORT, \'positive Tracking Start must reference its Account posted Opening Balance D-13 result\') END;END',
    'tracking_start_positive_result_guard_update',
  );
  late final Trigger trackingStartAccountIdentityImmutable = Trigger(
    'CREATE TRIGGER tracking_start_account_identity_immutable BEFORE UPDATE OF book_id, account_id ON tracking_starts WHEN NEW.book_id IS NOT OLD.book_id OR NEW.account_id IS NOT OLD.account_id BEGIN SELECT RAISE (ABORT, \'Tracking Start Account identity is immutable\');END',
    'tracking_start_account_identity_immutable',
  );
  late final Trigger trackingStartPositiveNoDowngradeAfterPost = Trigger(
    'CREATE TRIGGER tracking_start_positive_no_downgrade_after_post BEFORE UPDATE OF opening_state_code ON tracking_starts WHEN OLD.opening_state_code = \'positive_confirmed\' AND NEW.opening_state_code IS NOT \'positive_confirmed\' AND EXISTS (SELECT 1 FROM idempotency_transactions AS r JOIN transactions AS t ON t.book_id = r.book_id AND t.transaction_id = r.transaction_id WHERE r.book_id = OLD.book_id AND r.operation_namespace = OLD.opening_balance_operation_namespace AND r.operation_id = OLD.opening_balance_operation_id AND r.ordinal = OLD.opening_balance_result_ordinal AND t.posting_state = \'posted\') BEGIN SELECT RAISE (ABORT, \'posted positive Tracking Start cannot leave positive_confirmed; use a correction operation\');END',
    'tracking_start_positive_no_downgrade_after_post',
  );
  late final Trigger idempotencyOpeningBalanceTrackingStartGuard = Trigger(
    'CREATE TRIGGER idempotency_opening_balance_tracking_start_guard BEFORE INSERT ON idempotency_transactions WHEN NEW.operation_namespace = \'opening_balance\' BEGIN SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM tracking_starts AS ts JOIN transactions AS t ON t.book_id = NEW.book_id AND t.transaction_id = NEW.transaction_id JOIN opening_balance_details AS d ON d.book_id = t.book_id AND d.transaction_id = t.transaction_id WHERE ts.book_id = NEW.book_id AND ts.opening_state_code = \'positive_confirmed\' AND ts.opening_balance_operation_namespace = NEW.operation_namespace AND ts.opening_balance_operation_id = NEW.operation_id AND ts.opening_balance_result_ordinal = NEW.ordinal AND t.operation_namespace = NEW.operation_namespace AND t.operation_id = NEW.operation_id AND t.transaction_type = \'initial_balance\' AND t.posting_state = \'posted\' AND d.account_id = ts.account_id) THEN RAISE (ABORT, \'Opening Balance D-13 result must match its positive Tracking Start and Account\') END;END',
    'idempotency_opening_balance_tracking_start_guard',
  );
  late final ScheduleOccurrenceKeys scheduleOccurrenceKeys =
      ScheduleOccurrenceKeys(this);
  late final Trigger idempotencyReceiptNoUpdate = Trigger(
    'CREATE TRIGGER idempotency_receipt_no_update BEFORE UPDATE ON financial_idempotency_receipts BEGIN SELECT RAISE (ABORT, \'Idempotency receipts are immutable\');END',
    'idempotency_receipt_no_update',
  );
  late final Trigger idempotencyReceiptNoDelete = Trigger(
    'CREATE TRIGGER idempotency_receipt_no_delete BEFORE DELETE ON financial_idempotency_receipts BEGIN SELECT RAISE (ABORT, \'Idempotency receipts are durable\');END',
    'idempotency_receipt_no_delete',
  );
  late final Trigger idempotencyTransactionNoUpdate = Trigger(
    'CREATE TRIGGER idempotency_transaction_no_update BEFORE UPDATE ON idempotency_transactions BEGIN SELECT RAISE (ABORT, \'Idempotency results are immutable\');END',
    'idempotency_transaction_no_update',
  );
  late final Trigger idempotencyTransactionNoDelete = Trigger(
    'CREATE TRIGGER idempotency_transaction_no_delete BEFORE DELETE ON idempotency_transactions BEGIN SELECT RAISE (ABORT, \'Idempotency results are durable\');END',
    'idempotency_transaction_no_delete',
  );
  late final PostedLedgerEntries postedLedgerEntries = PostedLedgerEntries(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    currencies,
    currenciesIdentityScaleImmutable,
    principals,
    books,
    ixBooksOwnerPrincipal,
    principalIdImmutable,
    bookIdImmutable,
    members,
    categories,
    uqCategoriesSystemKeyPerBook,
    subcategories,
    categorySystemIdentityProtection,
    categorySystemNoDelete,
    chartAccounts,
    chartAccountNoUpdate,
    chartAccountNoDelete,
    accountTypes,
    accountTypesNoUpdate,
    accountTypesNoDelete,
    ledgerAccounts,
    operationNamespaces,
    financialIdempotencyReceipts,
    transactions,
    idempotencyTransactions,
    trackingStarts,
    accounts,
    uqAccountsSystemKeyPerBook,
    ixAccountsBookGroupState,
    ixLedgerAccountsBookChartCurrency,
    ledgerAccountMappingNatureInsert,
    accountLedgerCurrencyInsert,
    accountLedgerCurrencyUpdate,
    financialCorrections,
    financialInvalidations,
    journals,
    ledgerEntries,
    accountClassificationImmutableAfterPost,
    accountSystemIdentityImmutable,
    systemAccountClassificationImmutable,
    ledgerAccountMappingUpdateGuard,
    ixTransactionsBookDate,
    ixTransactionsBookAccountDate,
    ixTransactionsBookCategoryDate,
    ixTransactionsInitiatorDate,
    ixTransactionsOccurrence,
    transactionAccountCurrencyInsert,
    transactionReceiptInitiatorGuard,
    transactionOperationIdentityImmutable,
    transactionInsertMustBeDraft,
    transactionAccountCurrencyAndSemanticsUpdate,
    transactionFrozenAfterJournalPost,
    transactionImmutableWhenPosted,
    transactionNoDeleteWhenPosted,
    openingBalanceDetails,
    reconciliationDetails,
    openingBalanceCurrencyGuard,
    reconciliationCurrencyGuard,
    openingDetailsImmutableAfterPost,
    openingDetailsNoDeleteAfterPost,
    reconciliationDetailsImmutableAfterPost,
    reconciliationDetailsNoDeleteAfterPost,
    correctionTerminalSourceGuard,
    invalidationTerminalSourceGuard,
    financialCorrectionsNoUpdate,
    financialCorrectionsNoDelete,
    financialInvalidationsNoUpdate,
    financialInvalidationsNoDelete,
    financialCorrectionReceiptInitiatorGuard,
    financialInvalidationReceiptInitiatorGuard,
    journalInsertMustBeDraft,
    uqJournalPrimaryPerTransaction,
    uqJournalCorrectionRole,
    uqJournalInvalidationRole,
    uqExpenseLedgerAccountPerBookCurrency,
    ixLedgerEntriesBookAccountDate,
    ixLedgerEntriesJournal,
    ledgerEntryDraftOnlyInsert,
    ledgerEntryImmutableAfterPostInsert,
    ledgerEntryImmutableAfterPostDelete,
    ledgerEntryDraftOnlyUpdateValidation,
    journalPostingValidation,
    transactionPostRequiresJournal,
    postedJournalImmutable,
    postedJournalNoDelete,
    operationNamespacesNoUpdate,
    operationNamespacesNoDelete,
    idempotencyTransactionResultGuard,
    ixTrackingStartsBookDate,
    uqOpeningBalanceSingleResult,
    trackingStartPositiveResultGuardInsert,
    trackingStartPositiveResultGuardUpdate,
    trackingStartAccountIdentityImmutable,
    trackingStartPositiveNoDowngradeAfterPost,
    idempotencyOpeningBalanceTrackingStartGuard,
    scheduleOccurrenceKeys,
    idempotencyReceiptNoUpdate,
    idempotencyReceiptNoDelete,
    idempotencyTransactionNoUpdate,
    idempotencyTransactionNoDelete,
    postedLedgerEntries,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'principals',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chart_accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chart_accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'account_types',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'account_types',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ledger_accounts',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ledger_accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opening_balance_details',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reconciliation_details',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opening_balance_details',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'opening_balance_details',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reconciliation_details',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reconciliation_details',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_corrections',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_invalidations',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_corrections',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_corrections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_invalidations',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_invalidations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_corrections',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_invalidations',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journals',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ledger_entries',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ledger_entries',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ledger_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ledger_entries',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journals',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journals',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'operation_namespaces',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'operation_namespaces',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'idempotency_transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracking_starts',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracking_starts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracking_starts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracking_starts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'idempotency_transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_idempotency_receipts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'financial_idempotency_receipts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'idempotency_transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'idempotency_transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
  ]);
}

typedef $CurrenciesCreateCompanionBuilder =
    CurrenciesCompanion Function({
      required String code,
      required int minorUnitScale,
      Value<int> inputEnabled,
      Value<int> rowid,
    });
typedef $CurrenciesUpdateCompanionBuilder =
    CurrenciesCompanion Function({
      Value<String> code,
      Value<int> minorUnitScale,
      Value<int> inputEnabled,
      Value<int> rowid,
    });

final class $CurrenciesReferences
    extends BaseReferences<_$WafferlyDatabase, Currencies, Currency> {
  $CurrenciesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Books, List<Book>> _booksRefsTable(
    _$WafferlyDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.books,
    aliasName: $_aliasNameGenerator(
      db.currencies.code,
      db.books.baseCurrencyCode,
    ),
  );

  $BooksProcessedTableManager get booksRefs {
    final manager = $BooksTableManager($_db, $_db.books).filter(
      (f) => f.baseCurrencyCode.code.sqlEquals($_itemColumn<String>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_booksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<LedgerAccounts, List<LedgerAccount>>
  _ledgerAccountsRefsTable(_$WafferlyDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.ledgerAccounts,
        aliasName: $_aliasNameGenerator(
          db.currencies.code,
          db.ledgerAccounts.currencyCode,
        ),
      );

  $LedgerAccountsProcessedTableManager get ledgerAccountsRefs {
    final manager = $LedgerAccountsTableManager($_db, $_db.ledgerAccounts)
        .filter(
          (f) => f.currencyCode.code.sqlEquals($_itemColumn<String>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(_ledgerAccountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Transactions, List<Transaction>>
  _transactionsRefsTable(_$WafferlyDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactions,
        aliasName: $_aliasNameGenerator(
          db.currencies.code,
          db.transactions.currencyCode,
        ),
      );

  $TransactionsProcessedTableManager get transactionsRefs {
    final manager = $TransactionsTableManager($_db, $_db.transactions).filter(
      (f) => f.currencyCode.code.sqlEquals($_itemColumn<String>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Accounts, List<Account>> _accountsRefsTable(
    _$WafferlyDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.accounts,
    aliasName: $_aliasNameGenerator(
      db.currencies.code,
      db.accounts.currencyCode,
    ),
  );

  $AccountsProcessedTableManager get accountsRefs {
    final manager = $AccountsTableManager($_db, $_db.accounts).filter(
      (f) => f.currencyCode.code.sqlEquals($_itemColumn<String>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_accountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<LedgerEntries, List<LedgerEntry>>
  _ledgerEntriesRefsTable(_$WafferlyDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.ledgerEntries,
        aliasName: $_aliasNameGenerator(
          db.currencies.code,
          db.ledgerEntries.currencyCode,
        ),
      );

  $LedgerEntriesProcessedTableManager get ledgerEntriesRefs {
    final manager = $LedgerEntriesTableManager($_db, $_db.ledgerEntries).filter(
      (f) => f.currencyCode.code.sqlEquals($_itemColumn<String>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_ledgerEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<OpeningBalanceDetails, List<OpeningBalanceDetail>>
  _openingBalanceDetailsRefsTable(_$WafferlyDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.openingBalanceDetails,
        aliasName: $_aliasNameGenerator(
          db.currencies.code,
          db.openingBalanceDetails.currencyCode,
        ),
      );

  $OpeningBalanceDetailsProcessedTableManager get openingBalanceDetailsRefs {
    final manager =
        $OpeningBalanceDetailsTableManager(
          $_db,
          $_db.openingBalanceDetails,
        ).filter(
          (f) => f.currencyCode.code.sqlEquals($_itemColumn<String>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _openingBalanceDetailsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<ReconciliationDetails, List<ReconciliationDetail>>
  _reconciliationDetailsRefsTable(_$WafferlyDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reconciliationDetails,
        aliasName: $_aliasNameGenerator(
          db.currencies.code,
          db.reconciliationDetails.currencyCode,
        ),
      );

  $ReconciliationDetailsProcessedTableManager get reconciliationDetailsRefs {
    final manager =
        $ReconciliationDetailsTableManager(
          $_db,
          $_db.reconciliationDetails,
        ).filter(
          (f) => f.currencyCode.code.sqlEquals($_itemColumn<String>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _reconciliationDetailsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CurrenciesFilterComposer
    extends Composer<_$WafferlyDatabase, Currencies> {
  $CurrenciesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minorUnitScale => $composableBuilder(
    column: $table.minorUnitScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inputEnabled => $composableBuilder(
    column: $table.inputEnabled,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> booksRefs(
    Expression<bool> Function($BooksFilterComposer f) f,
  ) {
    final $BooksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.baseCurrencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BooksFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ledgerAccountsRefs(
    Expression<bool> Function($LedgerAccountsFilterComposer f) f,
  ) {
    final $LedgerAccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.ledgerAccounts,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LedgerAccountsFilterComposer(
            $db: $db,
            $table: $db.ledgerAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> transactionsRefs(
    Expression<bool> Function($TransactionsFilterComposer f) f,
  ) {
    final $TransactionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> accountsRefs(
    Expression<bool> Function($AccountsFilterComposer f) f,
  ) {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ledgerEntriesRefs(
    Expression<bool> Function($LedgerEntriesFilterComposer f) f,
  ) {
    final $LedgerEntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LedgerEntriesFilterComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> openingBalanceDetailsRefs(
    Expression<bool> Function($OpeningBalanceDetailsFilterComposer f) f,
  ) {
    final $OpeningBalanceDetailsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.openingBalanceDetails,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OpeningBalanceDetailsFilterComposer(
            $db: $db,
            $table: $db.openingBalanceDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reconciliationDetailsRefs(
    Expression<bool> Function($ReconciliationDetailsFilterComposer f) f,
  ) {
    final $ReconciliationDetailsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.reconciliationDetails,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ReconciliationDetailsFilterComposer(
            $db: $db,
            $table: $db.reconciliationDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CurrenciesOrderingComposer
    extends Composer<_$WafferlyDatabase, Currencies> {
  $CurrenciesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minorUnitScale => $composableBuilder(
    column: $table.minorUnitScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inputEnabled => $composableBuilder(
    column: $table.inputEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CurrenciesAnnotationComposer
    extends Composer<_$WafferlyDatabase, Currencies> {
  $CurrenciesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get minorUnitScale => $composableBuilder(
    column: $table.minorUnitScale,
    builder: (column) => column,
  );

  GeneratedColumn<int> get inputEnabled => $composableBuilder(
    column: $table.inputEnabled,
    builder: (column) => column,
  );

  Expression<T> booksRefs<T extends Object>(
    Expression<T> Function($BooksAnnotationComposer a) f,
  ) {
    final $BooksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.baseCurrencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BooksAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ledgerAccountsRefs<T extends Object>(
    Expression<T> Function($LedgerAccountsAnnotationComposer a) f,
  ) {
    final $LedgerAccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.ledgerAccounts,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LedgerAccountsAnnotationComposer(
            $db: $db,
            $table: $db.ledgerAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($TransactionsAnnotationComposer a) f,
  ) {
    final $TransactionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> accountsRefs<T extends Object>(
    Expression<T> Function($AccountsAnnotationComposer a) f,
  ) {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ledgerEntriesRefs<T extends Object>(
    Expression<T> Function($LedgerEntriesAnnotationComposer a) f,
  ) {
    final $LedgerEntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LedgerEntriesAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> openingBalanceDetailsRefs<T extends Object>(
    Expression<T> Function($OpeningBalanceDetailsAnnotationComposer a) f,
  ) {
    final $OpeningBalanceDetailsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.openingBalanceDetails,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OpeningBalanceDetailsAnnotationComposer(
            $db: $db,
            $table: $db.openingBalanceDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reconciliationDetailsRefs<T extends Object>(
    Expression<T> Function($ReconciliationDetailsAnnotationComposer a) f,
  ) {
    final $ReconciliationDetailsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.reconciliationDetails,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ReconciliationDetailsAnnotationComposer(
            $db: $db,
            $table: $db.reconciliationDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CurrenciesTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Currencies,
          Currency,
          $CurrenciesFilterComposer,
          $CurrenciesOrderingComposer,
          $CurrenciesAnnotationComposer,
          $CurrenciesCreateCompanionBuilder,
          $CurrenciesUpdateCompanionBuilder,
          (Currency, $CurrenciesReferences),
          Currency,
          PrefetchHooks Function({
            bool booksRefs,
            bool ledgerAccountsRefs,
            bool transactionsRefs,
            bool accountsRefs,
            bool ledgerEntriesRefs,
            bool openingBalanceDetailsRefs,
            bool reconciliationDetailsRefs,
          })
        > {
  $CurrenciesTableManager(_$WafferlyDatabase db, Currencies table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CurrenciesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CurrenciesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CurrenciesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<int> minorUnitScale = const Value.absent(),
                Value<int> inputEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CurrenciesCompanion(
                code: code,
                minorUnitScale: minorUnitScale,
                inputEnabled: inputEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required int minorUnitScale,
                Value<int> inputEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CurrenciesCompanion.insert(
                code: code,
                minorUnitScale: minorUnitScale,
                inputEnabled: inputEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $CurrenciesReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                booksRefs = false,
                ledgerAccountsRefs = false,
                transactionsRefs = false,
                accountsRefs = false,
                ledgerEntriesRefs = false,
                openingBalanceDetailsRefs = false,
                reconciliationDetailsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (booksRefs) db.books,
                    if (ledgerAccountsRefs) db.ledgerAccounts,
                    if (transactionsRefs) db.transactions,
                    if (accountsRefs) db.accounts,
                    if (ledgerEntriesRefs) db.ledgerEntries,
                    if (openingBalanceDetailsRefs) db.openingBalanceDetails,
                    if (reconciliationDetailsRefs) db.reconciliationDetails,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (booksRefs)
                        await $_getPrefetchedData<Currency, Currencies, Book>(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._booksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CurrenciesReferences(db, table, p0).booksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.baseCurrencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (ledgerAccountsRefs)
                        await $_getPrefetchedData<
                          Currency,
                          Currencies,
                          LedgerAccount
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._ledgerAccountsRefsTable(db),
                          managerFromTypedResult: (p0) => $CurrenciesReferences(
                            db,
                            table,
                            p0,
                          ).ledgerAccountsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (transactionsRefs)
                        await $_getPrefetchedData<
                          Currency,
                          Currencies,
                          Transaction
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) => $CurrenciesReferences(
                            db,
                            table,
                            p0,
                          ).transactionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (accountsRefs)
                        await $_getPrefetchedData<
                          Currency,
                          Currencies,
                          Account
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._accountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CurrenciesReferences(db, table, p0).accountsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (ledgerEntriesRefs)
                        await $_getPrefetchedData<
                          Currency,
                          Currencies,
                          LedgerEntry
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._ledgerEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $CurrenciesReferences(
                            db,
                            table,
                            p0,
                          ).ledgerEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (openingBalanceDetailsRefs)
                        await $_getPrefetchedData<
                          Currency,
                          Currencies,
                          OpeningBalanceDetail
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._openingBalanceDetailsRefsTable(db),
                          managerFromTypedResult: (p0) => $CurrenciesReferences(
                            db,
                            table,
                            p0,
                          ).openingBalanceDetailsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (reconciliationDetailsRefs)
                        await $_getPrefetchedData<
                          Currency,
                          Currencies,
                          ReconciliationDetail
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._reconciliationDetailsRefsTable(db),
                          managerFromTypedResult: (p0) => $CurrenciesReferences(
                            db,
                            table,
                            p0,
                          ).reconciliationDetailsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CurrenciesProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Currencies,
      Currency,
      $CurrenciesFilterComposer,
      $CurrenciesOrderingComposer,
      $CurrenciesAnnotationComposer,
      $CurrenciesCreateCompanionBuilder,
      $CurrenciesUpdateCompanionBuilder,
      (Currency, $CurrenciesReferences),
      Currency,
      PrefetchHooks Function({
        bool booksRefs,
        bool ledgerAccountsRefs,
        bool transactionsRefs,
        bool accountsRefs,
        bool ledgerEntriesRefs,
        bool openingBalanceDetailsRefs,
        bool reconciliationDetailsRefs,
      })
    >;
typedef $PrincipalsCreateCompanionBuilder =
    PrincipalsCompanion Function({
      required String principalId,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $PrincipalsUpdateCompanionBuilder =
    PrincipalsCompanion Function({
      Value<String> principalId,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

class $PrincipalsFilterComposer
    extends Composer<_$WafferlyDatabase, Principals> {
  $PrincipalsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get principalId => $composableBuilder(
    column: $table.principalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $PrincipalsOrderingComposer
    extends Composer<_$WafferlyDatabase, Principals> {
  $PrincipalsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get principalId => $composableBuilder(
    column: $table.principalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PrincipalsAnnotationComposer
    extends Composer<_$WafferlyDatabase, Principals> {
  $PrincipalsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get principalId => $composableBuilder(
    column: $table.principalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $PrincipalsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Principals,
          Principal,
          $PrincipalsFilterComposer,
          $PrincipalsOrderingComposer,
          $PrincipalsAnnotationComposer,
          $PrincipalsCreateCompanionBuilder,
          $PrincipalsUpdateCompanionBuilder,
          (
            Principal,
            BaseReferences<_$WafferlyDatabase, Principals, Principal>,
          ),
          Principal,
          PrefetchHooks Function()
        > {
  $PrincipalsTableManager(_$WafferlyDatabase db, Principals table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PrincipalsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PrincipalsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PrincipalsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> principalId = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrincipalsCompanion(
                principalId: principalId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String principalId,
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => PrincipalsCompanion.insert(
                principalId: principalId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PrincipalsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Principals,
      Principal,
      $PrincipalsFilterComposer,
      $PrincipalsOrderingComposer,
      $PrincipalsAnnotationComposer,
      $PrincipalsCreateCompanionBuilder,
      $PrincipalsUpdateCompanionBuilder,
      (Principal, BaseReferences<_$WafferlyDatabase, Principals, Principal>),
      Principal,
      PrefetchHooks Function()
    >;
typedef $BooksCreateCompanionBuilder =
    BooksCompanion Function({
      required String bookId,
      required String ownerPrincipalId,
      required String name,
      required String baseCurrencyCode,
      Value<String> timeZoneId,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $BooksUpdateCompanionBuilder =
    BooksCompanion Function({
      Value<String> bookId,
      Value<String> ownerPrincipalId,
      Value<String> name,
      Value<String> baseCurrencyCode,
      Value<String> timeZoneId,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $BooksReferences
    extends BaseReferences<_$WafferlyDatabase, Books, Book> {
  $BooksReferences(super.$_db, super.$_table, super.$_typedResult);

  static Currencies _baseCurrencyCodeTable(_$WafferlyDatabase db) =>
      db.currencies.createAlias(
        $_aliasNameGenerator(db.books.baseCurrencyCode, db.currencies.code),
      );

  $CurrenciesProcessedTableManager get baseCurrencyCode {
    final $_column = $_itemColumn<String>('base_currency_code')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_baseCurrencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $BooksFilterComposer extends Composer<_$WafferlyDatabase, Books> {
  $BooksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerPrincipalId => $composableBuilder(
    column: $table.ownerPrincipalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get baseCurrencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseCurrencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BooksOrderingComposer extends Composer<_$WafferlyDatabase, Books> {
  $BooksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerPrincipalId => $composableBuilder(
    column: $table.ownerPrincipalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get baseCurrencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseCurrencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BooksAnnotationComposer extends Composer<_$WafferlyDatabase, Books> {
  $BooksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get ownerPrincipalId => $composableBuilder(
    column: $table.ownerPrincipalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  $CurrenciesAnnotationComposer get baseCurrencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.baseCurrencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BooksTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Books,
          Book,
          $BooksFilterComposer,
          $BooksOrderingComposer,
          $BooksAnnotationComposer,
          $BooksCreateCompanionBuilder,
          $BooksUpdateCompanionBuilder,
          (Book, $BooksReferences),
          Book,
          PrefetchHooks Function({bool baseCurrencyCode})
        > {
  $BooksTableManager(_$WafferlyDatabase db, Books table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BooksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BooksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BooksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> ownerPrincipalId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> baseCurrencyCode = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion(
                bookId: bookId,
                ownerPrincipalId: ownerPrincipalId,
                name: name,
                baseCurrencyCode: baseCurrencyCode,
                timeZoneId: timeZoneId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String ownerPrincipalId,
                required String name,
                required String baseCurrencyCode,
                Value<String> timeZoneId = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion.insert(
                bookId: bookId,
                ownerPrincipalId: ownerPrincipalId,
                name: name,
                baseCurrencyCode: baseCurrencyCode,
                timeZoneId: timeZoneId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), $BooksReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({baseCurrencyCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (baseCurrencyCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.baseCurrencyCode,
                                referencedTable: $BooksReferences
                                    ._baseCurrencyCodeTable(db),
                                referencedColumn: $BooksReferences
                                    ._baseCurrencyCodeTable(db)
                                    .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $BooksProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Books,
      Book,
      $BooksFilterComposer,
      $BooksOrderingComposer,
      $BooksAnnotationComposer,
      $BooksCreateCompanionBuilder,
      $BooksUpdateCompanionBuilder,
      (Book, $BooksReferences),
      Book,
      PrefetchHooks Function({bool baseCurrencyCode})
    >;
typedef $MembersCreateCompanionBuilder =
    MembersCompanion Function({
      required String bookId,
      required String memberId,
      required String displayName,
      Value<String> lifecycleState,
      Value<int> rowid,
    });
typedef $MembersUpdateCompanionBuilder =
    MembersCompanion Function({
      Value<String> bookId,
      Value<String> memberId,
      Value<String> displayName,
      Value<String> lifecycleState,
      Value<int> rowid,
    });

class $MembersFilterComposer extends Composer<_$WafferlyDatabase, Members> {
  $MembersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnFilters(column),
  );
}

class $MembersOrderingComposer extends Composer<_$WafferlyDatabase, Members> {
  $MembersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MembersAnnotationComposer extends Composer<_$WafferlyDatabase, Members> {
  $MembersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => column,
  );
}

class $MembersTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Members,
          Member,
          $MembersFilterComposer,
          $MembersOrderingComposer,
          $MembersAnnotationComposer,
          $MembersCreateCompanionBuilder,
          $MembersUpdateCompanionBuilder,
          (Member, BaseReferences<_$WafferlyDatabase, Members, Member>),
          Member,
          PrefetchHooks Function()
        > {
  $MembersTableManager(_$WafferlyDatabase db, Members table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MembersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MembersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MembersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> lifecycleState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion(
                bookId: bookId,
                memberId: memberId,
                displayName: displayName,
                lifecycleState: lifecycleState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String memberId,
                required String displayName,
                Value<String> lifecycleState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion.insert(
                bookId: bookId,
                memberId: memberId,
                displayName: displayName,
                lifecycleState: lifecycleState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $MembersProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Members,
      Member,
      $MembersFilterComposer,
      $MembersOrderingComposer,
      $MembersAnnotationComposer,
      $MembersCreateCompanionBuilder,
      $MembersUpdateCompanionBuilder,
      (Member, BaseReferences<_$WafferlyDatabase, Members, Member>),
      Member,
      PrefetchHooks Function()
    >;
typedef $CategoriesCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String bookId,
      required String categoryId,
      required String name,
      Value<String> categoryOrigin,
      Value<String?> systemKey,
      Value<String> lifecycleState,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $CategoriesUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> bookId,
      Value<String> categoryId,
      Value<String> name,
      Value<String> categoryOrigin,
      Value<String?> systemKey,
      Value<String> lifecycleState,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

class $CategoriesFilterComposer
    extends Composer<_$WafferlyDatabase, Categories> {
  $CategoriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryOrigin => $composableBuilder(
    column: $table.categoryOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemKey => $composableBuilder(
    column: $table.systemKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $CategoriesOrderingComposer
    extends Composer<_$WafferlyDatabase, Categories> {
  $CategoriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryOrigin => $composableBuilder(
    column: $table.categoryOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemKey => $composableBuilder(
    column: $table.systemKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CategoriesAnnotationComposer
    extends Composer<_$WafferlyDatabase, Categories> {
  $CategoriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryOrigin => $composableBuilder(
    column: $table.categoryOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get systemKey =>
      $composableBuilder(column: $table.systemKey, builder: (column) => column);

  GeneratedColumn<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $CategoriesTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Categories,
          Category,
          $CategoriesFilterComposer,
          $CategoriesOrderingComposer,
          $CategoriesAnnotationComposer,
          $CategoriesCreateCompanionBuilder,
          $CategoriesUpdateCompanionBuilder,
          (Category, BaseReferences<_$WafferlyDatabase, Categories, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $CategoriesTableManager(_$WafferlyDatabase db, Categories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryOrigin = const Value.absent(),
                Value<String?> systemKey = const Value.absent(),
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                bookId: bookId,
                categoryId: categoryId,
                name: name,
                categoryOrigin: categoryOrigin,
                systemKey: systemKey,
                lifecycleState: lifecycleState,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String categoryId,
                required String name,
                Value<String> categoryOrigin = const Value.absent(),
                Value<String?> systemKey = const Value.absent(),
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                bookId: bookId,
                categoryId: categoryId,
                name: name,
                categoryOrigin: categoryOrigin,
                systemKey: systemKey,
                lifecycleState: lifecycleState,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CategoriesProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Categories,
      Category,
      $CategoriesFilterComposer,
      $CategoriesOrderingComposer,
      $CategoriesAnnotationComposer,
      $CategoriesCreateCompanionBuilder,
      $CategoriesUpdateCompanionBuilder,
      (Category, BaseReferences<_$WafferlyDatabase, Categories, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $SubcategoriesCreateCompanionBuilder =
    SubcategoriesCompanion Function({
      required String bookId,
      required String categoryId,
      required String subcategoryId,
      required String name,
      Value<String> lifecycleState,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $SubcategoriesUpdateCompanionBuilder =
    SubcategoriesCompanion Function({
      Value<String> bookId,
      Value<String> categoryId,
      Value<String> subcategoryId,
      Value<String> name,
      Value<String> lifecycleState,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

class $SubcategoriesFilterComposer
    extends Composer<_$WafferlyDatabase, Subcategories> {
  $SubcategoriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $SubcategoriesOrderingComposer
    extends Composer<_$WafferlyDatabase, Subcategories> {
  $SubcategoriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SubcategoriesAnnotationComposer
    extends Composer<_$WafferlyDatabase, Subcategories> {
  $SubcategoriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $SubcategoriesTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Subcategories,
          Subcategory,
          $SubcategoriesFilterComposer,
          $SubcategoriesOrderingComposer,
          $SubcategoriesAnnotationComposer,
          $SubcategoriesCreateCompanionBuilder,
          $SubcategoriesUpdateCompanionBuilder,
          (
            Subcategory,
            BaseReferences<_$WafferlyDatabase, Subcategories, Subcategory>,
          ),
          Subcategory,
          PrefetchHooks Function()
        > {
  $SubcategoriesTableManager(_$WafferlyDatabase db, Subcategories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SubcategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SubcategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SubcategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> subcategoryId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubcategoriesCompanion(
                bookId: bookId,
                categoryId: categoryId,
                subcategoryId: subcategoryId,
                name: name,
                lifecycleState: lifecycleState,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String categoryId,
                required String subcategoryId,
                required String name,
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => SubcategoriesCompanion.insert(
                bookId: bookId,
                categoryId: categoryId,
                subcategoryId: subcategoryId,
                name: name,
                lifecycleState: lifecycleState,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SubcategoriesProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Subcategories,
      Subcategory,
      $SubcategoriesFilterComposer,
      $SubcategoriesOrderingComposer,
      $SubcategoriesAnnotationComposer,
      $SubcategoriesCreateCompanionBuilder,
      $SubcategoriesUpdateCompanionBuilder,
      (
        Subcategory,
        BaseReferences<_$WafferlyDatabase, Subcategories, Subcategory>,
      ),
      Subcategory,
      PrefetchHooks Function()
    >;
typedef $ChartAccountsCreateCompanionBuilder =
    ChartAccountsCompanion Function({
      required String chartAccountId,
      required String accountClass,
      required String normalSide,
      required int isSystem,
      Value<int> rowid,
    });
typedef $ChartAccountsUpdateCompanionBuilder =
    ChartAccountsCompanion Function({
      Value<String> chartAccountId,
      Value<String> accountClass,
      Value<String> normalSide,
      Value<int> isSystem,
      Value<int> rowid,
    });

final class $ChartAccountsReferences
    extends BaseReferences<_$WafferlyDatabase, ChartAccounts, ChartAccount> {
  $ChartAccountsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<LedgerAccounts, List<LedgerAccount>>
  _ledgerAccountsRefsTable(_$WafferlyDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.ledgerAccounts,
        aliasName: $_aliasNameGenerator(
          db.chartAccounts.chartAccountId,
          db.ledgerAccounts.chartAccountId,
        ),
      );

  $LedgerAccountsProcessedTableManager get ledgerAccountsRefs {
    final manager = $LedgerAccountsTableManager($_db, $_db.ledgerAccounts)
        .filter(
          (f) => f.chartAccountId.chartAccountId.sqlEquals(
            $_itemColumn<String>('chart_account_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_ledgerAccountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ChartAccountsFilterComposer
    extends Composer<_$WafferlyDatabase, ChartAccounts> {
  $ChartAccountsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chartAccountId => $composableBuilder(
    column: $table.chartAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountClass => $composableBuilder(
    column: $table.accountClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalSide => $composableBuilder(
    column: $table.normalSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ledgerAccountsRefs(
    Expression<bool> Function($LedgerAccountsFilterComposer f) f,
  ) {
    final $LedgerAccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chartAccountId,
      referencedTable: $db.ledgerAccounts,
      getReferencedColumn: (t) => t.chartAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LedgerAccountsFilterComposer(
            $db: $db,
            $table: $db.ledgerAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ChartAccountsOrderingComposer
    extends Composer<_$WafferlyDatabase, ChartAccounts> {
  $ChartAccountsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chartAccountId => $composableBuilder(
    column: $table.chartAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountClass => $composableBuilder(
    column: $table.accountClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalSide => $composableBuilder(
    column: $table.normalSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ChartAccountsAnnotationComposer
    extends Composer<_$WafferlyDatabase, ChartAccounts> {
  $ChartAccountsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chartAccountId => $composableBuilder(
    column: $table.chartAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountClass => $composableBuilder(
    column: $table.accountClass,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalSide => $composableBuilder(
    column: $table.normalSide,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  Expression<T> ledgerAccountsRefs<T extends Object>(
    Expression<T> Function($LedgerAccountsAnnotationComposer a) f,
  ) {
    final $LedgerAccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chartAccountId,
      referencedTable: $db.ledgerAccounts,
      getReferencedColumn: (t) => t.chartAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LedgerAccountsAnnotationComposer(
            $db: $db,
            $table: $db.ledgerAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ChartAccountsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          ChartAccounts,
          ChartAccount,
          $ChartAccountsFilterComposer,
          $ChartAccountsOrderingComposer,
          $ChartAccountsAnnotationComposer,
          $ChartAccountsCreateCompanionBuilder,
          $ChartAccountsUpdateCompanionBuilder,
          (ChartAccount, $ChartAccountsReferences),
          ChartAccount,
          PrefetchHooks Function({bool ledgerAccountsRefs})
        > {
  $ChartAccountsTableManager(_$WafferlyDatabase db, ChartAccounts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ChartAccountsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ChartAccountsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ChartAccountsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chartAccountId = const Value.absent(),
                Value<String> accountClass = const Value.absent(),
                Value<String> normalSide = const Value.absent(),
                Value<int> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChartAccountsCompanion(
                chartAccountId: chartAccountId,
                accountClass: accountClass,
                normalSide: normalSide,
                isSystem: isSystem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chartAccountId,
                required String accountClass,
                required String normalSide,
                required int isSystem,
                Value<int> rowid = const Value.absent(),
              }) => ChartAccountsCompanion.insert(
                chartAccountId: chartAccountId,
                accountClass: accountClass,
                normalSide: normalSide,
                isSystem: isSystem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $ChartAccountsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ledgerAccountsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (ledgerAccountsRefs) db.ledgerAccounts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ledgerAccountsRefs)
                    await $_getPrefetchedData<
                      ChartAccount,
                      ChartAccounts,
                      LedgerAccount
                    >(
                      currentTable: table,
                      referencedTable: $ChartAccountsReferences
                          ._ledgerAccountsRefsTable(db),
                      managerFromTypedResult: (p0) => $ChartAccountsReferences(
                        db,
                        table,
                        p0,
                      ).ledgerAccountsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.chartAccountId == item.chartAccountId,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $ChartAccountsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      ChartAccounts,
      ChartAccount,
      $ChartAccountsFilterComposer,
      $ChartAccountsOrderingComposer,
      $ChartAccountsAnnotationComposer,
      $ChartAccountsCreateCompanionBuilder,
      $ChartAccountsUpdateCompanionBuilder,
      (ChartAccount, $ChartAccountsReferences),
      ChartAccount,
      PrefetchHooks Function({bool ledgerAccountsRefs})
    >;
typedef $AccountTypesCreateCompanionBuilder =
    AccountTypesCompanion Function({
      required String typeCode,
      required String groupCode,
      required String natureCode,
      Value<int> rowid,
    });
typedef $AccountTypesUpdateCompanionBuilder =
    AccountTypesCompanion Function({
      Value<String> typeCode,
      Value<String> groupCode,
      Value<String> natureCode,
      Value<int> rowid,
    });

class $AccountTypesFilterComposer
    extends Composer<_$WafferlyDatabase, AccountTypes> {
  $AccountTypesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupCode => $composableBuilder(
    column: $table.groupCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get natureCode => $composableBuilder(
    column: $table.natureCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $AccountTypesOrderingComposer
    extends Composer<_$WafferlyDatabase, AccountTypes> {
  $AccountTypesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupCode => $composableBuilder(
    column: $table.groupCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get natureCode => $composableBuilder(
    column: $table.natureCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AccountTypesAnnotationComposer
    extends Composer<_$WafferlyDatabase, AccountTypes> {
  $AccountTypesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get typeCode =>
      $composableBuilder(column: $table.typeCode, builder: (column) => column);

  GeneratedColumn<String> get groupCode =>
      $composableBuilder(column: $table.groupCode, builder: (column) => column);

  GeneratedColumn<String> get natureCode => $composableBuilder(
    column: $table.natureCode,
    builder: (column) => column,
  );
}

class $AccountTypesTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          AccountTypes,
          AccountTypeRow,
          $AccountTypesFilterComposer,
          $AccountTypesOrderingComposer,
          $AccountTypesAnnotationComposer,
          $AccountTypesCreateCompanionBuilder,
          $AccountTypesUpdateCompanionBuilder,
          (
            AccountTypeRow,
            BaseReferences<_$WafferlyDatabase, AccountTypes, AccountTypeRow>,
          ),
          AccountTypeRow,
          PrefetchHooks Function()
        > {
  $AccountTypesTableManager(_$WafferlyDatabase db, AccountTypes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AccountTypesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AccountTypesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AccountTypesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> typeCode = const Value.absent(),
                Value<String> groupCode = const Value.absent(),
                Value<String> natureCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountTypesCompanion(
                typeCode: typeCode,
                groupCode: groupCode,
                natureCode: natureCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String typeCode,
                required String groupCode,
                required String natureCode,
                Value<int> rowid = const Value.absent(),
              }) => AccountTypesCompanion.insert(
                typeCode: typeCode,
                groupCode: groupCode,
                natureCode: natureCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AccountTypesProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      AccountTypes,
      AccountTypeRow,
      $AccountTypesFilterComposer,
      $AccountTypesOrderingComposer,
      $AccountTypesAnnotationComposer,
      $AccountTypesCreateCompanionBuilder,
      $AccountTypesUpdateCompanionBuilder,
      (
        AccountTypeRow,
        BaseReferences<_$WafferlyDatabase, AccountTypes, AccountTypeRow>,
      ),
      AccountTypeRow,
      PrefetchHooks Function()
    >;
typedef $LedgerAccountsCreateCompanionBuilder =
    LedgerAccountsCompanion Function({
      required String bookId,
      required String ledgerAccountId,
      required String chartAccountId,
      required String currencyCode,
      Value<String?> linkedAccountId,
      Value<String?> linkedAccountNature,
      Value<int> rowid,
    });
typedef $LedgerAccountsUpdateCompanionBuilder =
    LedgerAccountsCompanion Function({
      Value<String> bookId,
      Value<String> ledgerAccountId,
      Value<String> chartAccountId,
      Value<String> currencyCode,
      Value<String?> linkedAccountId,
      Value<String?> linkedAccountNature,
      Value<int> rowid,
    });

final class $LedgerAccountsReferences
    extends BaseReferences<_$WafferlyDatabase, LedgerAccounts, LedgerAccount> {
  $LedgerAccountsReferences(super.$_db, super.$_table, super.$_typedResult);

  static ChartAccounts _chartAccountIdTable(_$WafferlyDatabase db) =>
      db.chartAccounts.createAlias(
        $_aliasNameGenerator(
          db.ledgerAccounts.chartAccountId,
          db.chartAccounts.chartAccountId,
        ),
      );

  $ChartAccountsProcessedTableManager get chartAccountId {
    final $_column = $_itemColumn<String>('chart_account_id')!;

    final manager = $ChartAccountsTableManager(
      $_db,
      $_db.chartAccounts,
    ).filter((f) => f.chartAccountId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chartAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Currencies _currencyCodeTable(_$WafferlyDatabase db) =>
      db.currencies.createAlias(
        $_aliasNameGenerator(
          db.ledgerAccounts.currencyCode,
          db.currencies.code,
        ),
      );

  $CurrenciesProcessedTableManager get currencyCode {
    final $_column = $_itemColumn<String>('currency_code')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $LedgerAccountsFilterComposer
    extends Composer<_$WafferlyDatabase, LedgerAccounts> {
  $LedgerAccountsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedAccountId => $composableBuilder(
    column: $table.linkedAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedAccountNature => $composableBuilder(
    column: $table.linkedAccountNature,
    builder: (column) => ColumnFilters(column),
  );

  $ChartAccountsFilterComposer get chartAccountId {
    final $ChartAccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chartAccountId,
      referencedTable: $db.chartAccounts,
      getReferencedColumn: (t) => t.chartAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ChartAccountsFilterComposer(
            $db: $db,
            $table: $db.chartAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CurrenciesFilterComposer get currencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LedgerAccountsOrderingComposer
    extends Composer<_$WafferlyDatabase, LedgerAccounts> {
  $LedgerAccountsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedAccountId => $composableBuilder(
    column: $table.linkedAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedAccountNature => $composableBuilder(
    column: $table.linkedAccountNature,
    builder: (column) => ColumnOrderings(column),
  );

  $ChartAccountsOrderingComposer get chartAccountId {
    final $ChartAccountsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chartAccountId,
      referencedTable: $db.chartAccounts,
      getReferencedColumn: (t) => t.chartAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ChartAccountsOrderingComposer(
            $db: $db,
            $table: $db.chartAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CurrenciesOrderingComposer get currencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LedgerAccountsAnnotationComposer
    extends Composer<_$WafferlyDatabase, LedgerAccounts> {
  $LedgerAccountsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedAccountId => $composableBuilder(
    column: $table.linkedAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedAccountNature => $composableBuilder(
    column: $table.linkedAccountNature,
    builder: (column) => column,
  );

  $ChartAccountsAnnotationComposer get chartAccountId {
    final $ChartAccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chartAccountId,
      referencedTable: $db.chartAccounts,
      getReferencedColumn: (t) => t.chartAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ChartAccountsAnnotationComposer(
            $db: $db,
            $table: $db.chartAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CurrenciesAnnotationComposer get currencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LedgerAccountsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          LedgerAccounts,
          LedgerAccount,
          $LedgerAccountsFilterComposer,
          $LedgerAccountsOrderingComposer,
          $LedgerAccountsAnnotationComposer,
          $LedgerAccountsCreateCompanionBuilder,
          $LedgerAccountsUpdateCompanionBuilder,
          (LedgerAccount, $LedgerAccountsReferences),
          LedgerAccount,
          PrefetchHooks Function({bool chartAccountId, bool currencyCode})
        > {
  $LedgerAccountsTableManager(_$WafferlyDatabase db, LedgerAccounts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $LedgerAccountsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $LedgerAccountsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $LedgerAccountsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> ledgerAccountId = const Value.absent(),
                Value<String> chartAccountId = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String?> linkedAccountId = const Value.absent(),
                Value<String?> linkedAccountNature = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerAccountsCompanion(
                bookId: bookId,
                ledgerAccountId: ledgerAccountId,
                chartAccountId: chartAccountId,
                currencyCode: currencyCode,
                linkedAccountId: linkedAccountId,
                linkedAccountNature: linkedAccountNature,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String ledgerAccountId,
                required String chartAccountId,
                required String currencyCode,
                Value<String?> linkedAccountId = const Value.absent(),
                Value<String?> linkedAccountNature = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerAccountsCompanion.insert(
                bookId: bookId,
                ledgerAccountId: ledgerAccountId,
                chartAccountId: chartAccountId,
                currencyCode: currencyCode,
                linkedAccountId: linkedAccountId,
                linkedAccountNature: linkedAccountNature,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $LedgerAccountsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({chartAccountId = false, currencyCode = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (chartAccountId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.chartAccountId,
                                    referencedTable: $LedgerAccountsReferences
                                        ._chartAccountIdTable(db),
                                    referencedColumn: $LedgerAccountsReferences
                                        ._chartAccountIdTable(db)
                                        .chartAccountId,
                                  )
                                  as T;
                        }
                        if (currencyCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.currencyCode,
                                    referencedTable: $LedgerAccountsReferences
                                        ._currencyCodeTable(db),
                                    referencedColumn: $LedgerAccountsReferences
                                        ._currencyCodeTable(db)
                                        .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $LedgerAccountsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      LedgerAccounts,
      LedgerAccount,
      $LedgerAccountsFilterComposer,
      $LedgerAccountsOrderingComposer,
      $LedgerAccountsAnnotationComposer,
      $LedgerAccountsCreateCompanionBuilder,
      $LedgerAccountsUpdateCompanionBuilder,
      (LedgerAccount, $LedgerAccountsReferences),
      LedgerAccount,
      PrefetchHooks Function({bool chartAccountId, bool currencyCode})
    >;
typedef $OperationNamespacesCreateCompanionBuilder =
    OperationNamespacesCompanion Function({
      required String operationNamespace,
      Value<int> rowid,
    });
typedef $OperationNamespacesUpdateCompanionBuilder =
    OperationNamespacesCompanion Function({
      Value<String> operationNamespace,
      Value<int> rowid,
    });

class $OperationNamespacesFilterComposer
    extends Composer<_$WafferlyDatabase, OperationNamespaces> {
  $OperationNamespacesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnFilters(column),
  );
}

class $OperationNamespacesOrderingComposer
    extends Composer<_$WafferlyDatabase, OperationNamespaces> {
  $OperationNamespacesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnOrderings(column),
  );
}

class $OperationNamespacesAnnotationComposer
    extends Composer<_$WafferlyDatabase, OperationNamespaces> {
  $OperationNamespacesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => column,
  );
}

class $OperationNamespacesTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          OperationNamespaces,
          OperationNamespaceRow,
          $OperationNamespacesFilterComposer,
          $OperationNamespacesOrderingComposer,
          $OperationNamespacesAnnotationComposer,
          $OperationNamespacesCreateCompanionBuilder,
          $OperationNamespacesUpdateCompanionBuilder,
          (
            OperationNamespaceRow,
            BaseReferences<
              _$WafferlyDatabase,
              OperationNamespaces,
              OperationNamespaceRow
            >,
          ),
          OperationNamespaceRow,
          PrefetchHooks Function()
        > {
  $OperationNamespacesTableManager(
    _$WafferlyDatabase db,
    OperationNamespaces table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OperationNamespacesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OperationNamespacesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OperationNamespacesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> operationNamespace = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationNamespacesCompanion(
                operationNamespace: operationNamespace,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationNamespace,
                Value<int> rowid = const Value.absent(),
              }) => OperationNamespacesCompanion.insert(
                operationNamespace: operationNamespace,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $OperationNamespacesProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      OperationNamespaces,
      OperationNamespaceRow,
      $OperationNamespacesFilterComposer,
      $OperationNamespacesOrderingComposer,
      $OperationNamespacesAnnotationComposer,
      $OperationNamespacesCreateCompanionBuilder,
      $OperationNamespacesUpdateCompanionBuilder,
      (
        OperationNamespaceRow,
        BaseReferences<
          _$WafferlyDatabase,
          OperationNamespaces,
          OperationNamespaceRow
        >,
      ),
      OperationNamespaceRow,
      PrefetchHooks Function()
    >;
typedef $FinancialIdempotencyReceiptsCreateCompanionBuilder =
    FinancialIdempotencyReceiptsCompanion Function({
      required String bookId,
      required String operationNamespace,
      required String operationId,
      required int fingerprintVersion,
      required String requestFingerprint,
      required String initiatedByPrincipalId,
      required int resultVersion,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $FinancialIdempotencyReceiptsUpdateCompanionBuilder =
    FinancialIdempotencyReceiptsCompanion Function({
      Value<String> bookId,
      Value<String> operationNamespace,
      Value<String> operationId,
      Value<int> fingerprintVersion,
      Value<String> requestFingerprint,
      Value<String> initiatedByPrincipalId,
      Value<int> resultVersion,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

class $FinancialIdempotencyReceiptsFilterComposer
    extends Composer<_$WafferlyDatabase, FinancialIdempotencyReceipts> {
  $FinancialIdempotencyReceiptsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fingerprintVersion => $composableBuilder(
    column: $table.fingerprintVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestFingerprint => $composableBuilder(
    column: $table.requestFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resultVersion => $composableBuilder(
    column: $table.resultVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $FinancialIdempotencyReceiptsOrderingComposer
    extends Composer<_$WafferlyDatabase, FinancialIdempotencyReceipts> {
  $FinancialIdempotencyReceiptsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fingerprintVersion => $composableBuilder(
    column: $table.fingerprintVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestFingerprint => $composableBuilder(
    column: $table.requestFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resultVersion => $composableBuilder(
    column: $table.resultVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $FinancialIdempotencyReceiptsAnnotationComposer
    extends Composer<_$WafferlyDatabase, FinancialIdempotencyReceipts> {
  $FinancialIdempotencyReceiptsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fingerprintVersion => $composableBuilder(
    column: $table.fingerprintVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get requestFingerprint => $composableBuilder(
    column: $table.requestFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resultVersion => $composableBuilder(
    column: $table.resultVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $FinancialIdempotencyReceiptsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          FinancialIdempotencyReceipts,
          FinancialIdempotencyReceipt,
          $FinancialIdempotencyReceiptsFilterComposer,
          $FinancialIdempotencyReceiptsOrderingComposer,
          $FinancialIdempotencyReceiptsAnnotationComposer,
          $FinancialIdempotencyReceiptsCreateCompanionBuilder,
          $FinancialIdempotencyReceiptsUpdateCompanionBuilder,
          (
            FinancialIdempotencyReceipt,
            BaseReferences<
              _$WafferlyDatabase,
              FinancialIdempotencyReceipts,
              FinancialIdempotencyReceipt
            >,
          ),
          FinancialIdempotencyReceipt,
          PrefetchHooks Function()
        > {
  $FinancialIdempotencyReceiptsTableManager(
    _$WafferlyDatabase db,
    FinancialIdempotencyReceipts table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FinancialIdempotencyReceiptsFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $FinancialIdempotencyReceiptsOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $FinancialIdempotencyReceiptsAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> operationNamespace = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<int> fingerprintVersion = const Value.absent(),
                Value<String> requestFingerprint = const Value.absent(),
                Value<String> initiatedByPrincipalId = const Value.absent(),
                Value<int> resultVersion = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialIdempotencyReceiptsCompanion(
                bookId: bookId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                fingerprintVersion: fingerprintVersion,
                requestFingerprint: requestFingerprint,
                initiatedByPrincipalId: initiatedByPrincipalId,
                resultVersion: resultVersion,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String operationNamespace,
                required String operationId,
                required int fingerprintVersion,
                required String requestFingerprint,
                required String initiatedByPrincipalId,
                required int resultVersion,
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => FinancialIdempotencyReceiptsCompanion.insert(
                bookId: bookId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                fingerprintVersion: fingerprintVersion,
                requestFingerprint: requestFingerprint,
                initiatedByPrincipalId: initiatedByPrincipalId,
                resultVersion: resultVersion,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $FinancialIdempotencyReceiptsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      FinancialIdempotencyReceipts,
      FinancialIdempotencyReceipt,
      $FinancialIdempotencyReceiptsFilterComposer,
      $FinancialIdempotencyReceiptsOrderingComposer,
      $FinancialIdempotencyReceiptsAnnotationComposer,
      $FinancialIdempotencyReceiptsCreateCompanionBuilder,
      $FinancialIdempotencyReceiptsUpdateCompanionBuilder,
      (
        FinancialIdempotencyReceipt,
        BaseReferences<
          _$WafferlyDatabase,
          FinancialIdempotencyReceipts,
          FinancialIdempotencyReceipt
        >,
      ),
      FinancialIdempotencyReceipt,
      PrefetchHooks Function()
    >;
typedef $TransactionsCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String bookId,
      required String transactionId,
      required String operationNamespace,
      required String operationId,
      required String transactionType,
      required String sourceCode,
      Value<String?> fromAccountId,
      Value<String?> toAccountId,
      required int amountMinor,
      required String currencyCode,
      Value<String?> categoryId,
      Value<String?> subcategoryId,
      Value<String?> paymentMethod,
      Value<String?> note,
      Value<int> isExceptional,
      Value<String?> actorMemberId,
      required String initiatedByPrincipalId,
      Value<String?> commitmentId,
      Value<String?> scheduleRuleId,
      Value<String?> occurrenceId,
      Value<String?> originReference,
      required String occurredAtUtc,
      required String localDate,
      required String timeZoneId,
      required String createdAtUtc,
      Value<String> postingState,
      Value<int> rowid,
    });
typedef $TransactionsUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> bookId,
      Value<String> transactionId,
      Value<String> operationNamespace,
      Value<String> operationId,
      Value<String> transactionType,
      Value<String> sourceCode,
      Value<String?> fromAccountId,
      Value<String?> toAccountId,
      Value<int> amountMinor,
      Value<String> currencyCode,
      Value<String?> categoryId,
      Value<String?> subcategoryId,
      Value<String?> paymentMethod,
      Value<String?> note,
      Value<int> isExceptional,
      Value<String?> actorMemberId,
      Value<String> initiatedByPrincipalId,
      Value<String?> commitmentId,
      Value<String?> scheduleRuleId,
      Value<String?> occurrenceId,
      Value<String?> originReference,
      Value<String> occurredAtUtc,
      Value<String> localDate,
      Value<String> timeZoneId,
      Value<String> createdAtUtc,
      Value<String> postingState,
      Value<int> rowid,
    });

final class $TransactionsReferences
    extends BaseReferences<_$WafferlyDatabase, Transactions, Transaction> {
  $TransactionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Currencies _currencyCodeTable(_$WafferlyDatabase db) =>
      db.currencies.createAlias(
        $_aliasNameGenerator(db.transactions.currencyCode, db.currencies.code),
      );

  $CurrenciesProcessedTableManager get currencyCode {
    final $_column = $_itemColumn<String>('currency_code')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $TransactionsFilterComposer
    extends Composer<_$WafferlyDatabase, Transactions> {
  $TransactionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceCode => $composableBuilder(
    column: $table.sourceCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromAccountId => $composableBuilder(
    column: $table.fromAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isExceptional => $composableBuilder(
    column: $table.isExceptional,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorMemberId => $composableBuilder(
    column: $table.actorMemberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleRuleId => $composableBuilder(
    column: $table.scheduleRuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originReference => $composableBuilder(
    column: $table.originReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postingState => $composableBuilder(
    column: $table.postingState,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionsOrderingComposer
    extends Composer<_$WafferlyDatabase, Transactions> {
  $TransactionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceCode => $composableBuilder(
    column: $table.sourceCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromAccountId => $composableBuilder(
    column: $table.fromAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isExceptional => $composableBuilder(
    column: $table.isExceptional,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorMemberId => $composableBuilder(
    column: $table.actorMemberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleRuleId => $composableBuilder(
    column: $table.scheduleRuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originReference => $composableBuilder(
    column: $table.originReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postingState => $composableBuilder(
    column: $table.postingState,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionsAnnotationComposer
    extends Composer<_$WafferlyDatabase, Transactions> {
  $TransactionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceCode => $composableBuilder(
    column: $table.sourceCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromAccountId => $composableBuilder(
    column: $table.fromAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subcategoryId => $composableBuilder(
    column: $table.subcategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get isExceptional => $composableBuilder(
    column: $table.isExceptional,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorMemberId => $composableBuilder(
    column: $table.actorMemberId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scheduleRuleId => $composableBuilder(
    column: $table.scheduleRuleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originReference => $composableBuilder(
    column: $table.originReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get postingState => $composableBuilder(
    column: $table.postingState,
    builder: (column) => column,
  );

  $CurrenciesAnnotationComposer get currencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Transactions,
          Transaction,
          $TransactionsFilterComposer,
          $TransactionsOrderingComposer,
          $TransactionsAnnotationComposer,
          $TransactionsCreateCompanionBuilder,
          $TransactionsUpdateCompanionBuilder,
          (Transaction, $TransactionsReferences),
          Transaction,
          PrefetchHooks Function({bool currencyCode})
        > {
  $TransactionsTableManager(_$WafferlyDatabase db, Transactions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> operationNamespace = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> transactionType = const Value.absent(),
                Value<String> sourceCode = const Value.absent(),
                Value<String?> fromAccountId = const Value.absent(),
                Value<String?> toAccountId = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> subcategoryId = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> isExceptional = const Value.absent(),
                Value<String?> actorMemberId = const Value.absent(),
                Value<String> initiatedByPrincipalId = const Value.absent(),
                Value<String?> commitmentId = const Value.absent(),
                Value<String?> scheduleRuleId = const Value.absent(),
                Value<String?> occurrenceId = const Value.absent(),
                Value<String?> originReference = const Value.absent(),
                Value<String> occurredAtUtc = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<String> postingState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                bookId: bookId,
                transactionId: transactionId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                transactionType: transactionType,
                sourceCode: sourceCode,
                fromAccountId: fromAccountId,
                toAccountId: toAccountId,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                categoryId: categoryId,
                subcategoryId: subcategoryId,
                paymentMethod: paymentMethod,
                note: note,
                isExceptional: isExceptional,
                actorMemberId: actorMemberId,
                initiatedByPrincipalId: initiatedByPrincipalId,
                commitmentId: commitmentId,
                scheduleRuleId: scheduleRuleId,
                occurrenceId: occurrenceId,
                originReference: originReference,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                createdAtUtc: createdAtUtc,
                postingState: postingState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String transactionId,
                required String operationNamespace,
                required String operationId,
                required String transactionType,
                required String sourceCode,
                Value<String?> fromAccountId = const Value.absent(),
                Value<String?> toAccountId = const Value.absent(),
                required int amountMinor,
                required String currencyCode,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> subcategoryId = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> isExceptional = const Value.absent(),
                Value<String?> actorMemberId = const Value.absent(),
                required String initiatedByPrincipalId,
                Value<String?> commitmentId = const Value.absent(),
                Value<String?> scheduleRuleId = const Value.absent(),
                Value<String?> occurrenceId = const Value.absent(),
                Value<String?> originReference = const Value.absent(),
                required String occurredAtUtc,
                required String localDate,
                required String timeZoneId,
                required String createdAtUtc,
                Value<String> postingState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                bookId: bookId,
                transactionId: transactionId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                transactionType: transactionType,
                sourceCode: sourceCode,
                fromAccountId: fromAccountId,
                toAccountId: toAccountId,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                categoryId: categoryId,
                subcategoryId: subcategoryId,
                paymentMethod: paymentMethod,
                note: note,
                isExceptional: isExceptional,
                actorMemberId: actorMemberId,
                initiatedByPrincipalId: initiatedByPrincipalId,
                commitmentId: commitmentId,
                scheduleRuleId: scheduleRuleId,
                occurrenceId: occurrenceId,
                originReference: originReference,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                createdAtUtc: createdAtUtc,
                postingState: postingState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $TransactionsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({currencyCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currencyCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.currencyCode,
                                referencedTable: $TransactionsReferences
                                    ._currencyCodeTable(db),
                                referencedColumn: $TransactionsReferences
                                    ._currencyCodeTable(db)
                                    .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $TransactionsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Transactions,
      Transaction,
      $TransactionsFilterComposer,
      $TransactionsOrderingComposer,
      $TransactionsAnnotationComposer,
      $TransactionsCreateCompanionBuilder,
      $TransactionsUpdateCompanionBuilder,
      (Transaction, $TransactionsReferences),
      Transaction,
      PrefetchHooks Function({bool currencyCode})
    >;
typedef $IdempotencyTransactionsCreateCompanionBuilder =
    IdempotencyTransactionsCompanion Function({
      required String bookId,
      required String operationNamespace,
      required String operationId,
      required int ordinal,
      required String transactionId,
      Value<int> rowid,
    });
typedef $IdempotencyTransactionsUpdateCompanionBuilder =
    IdempotencyTransactionsCompanion Function({
      Value<String> bookId,
      Value<String> operationNamespace,
      Value<String> operationId,
      Value<int> ordinal,
      Value<String> transactionId,
      Value<int> rowid,
    });

class $IdempotencyTransactionsFilterComposer
    extends Composer<_$WafferlyDatabase, IdempotencyTransactions> {
  $IdempotencyTransactionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $IdempotencyTransactionsOrderingComposer
    extends Composer<_$WafferlyDatabase, IdempotencyTransactions> {
  $IdempotencyTransactionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $IdempotencyTransactionsAnnotationComposer
    extends Composer<_$WafferlyDatabase, IdempotencyTransactions> {
  $IdempotencyTransactionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );
}

class $IdempotencyTransactionsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          IdempotencyTransactions,
          IdempotencyTransaction,
          $IdempotencyTransactionsFilterComposer,
          $IdempotencyTransactionsOrderingComposer,
          $IdempotencyTransactionsAnnotationComposer,
          $IdempotencyTransactionsCreateCompanionBuilder,
          $IdempotencyTransactionsUpdateCompanionBuilder,
          (
            IdempotencyTransaction,
            BaseReferences<
              _$WafferlyDatabase,
              IdempotencyTransactions,
              IdempotencyTransaction
            >,
          ),
          IdempotencyTransaction,
          PrefetchHooks Function()
        > {
  $IdempotencyTransactionsTableManager(
    _$WafferlyDatabase db,
    IdempotencyTransactions table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $IdempotencyTransactionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $IdempotencyTransactionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $IdempotencyTransactionsAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> operationNamespace = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IdempotencyTransactionsCompanion(
                bookId: bookId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                ordinal: ordinal,
                transactionId: transactionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String operationNamespace,
                required String operationId,
                required int ordinal,
                required String transactionId,
                Value<int> rowid = const Value.absent(),
              }) => IdempotencyTransactionsCompanion.insert(
                bookId: bookId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                ordinal: ordinal,
                transactionId: transactionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $IdempotencyTransactionsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      IdempotencyTransactions,
      IdempotencyTransaction,
      $IdempotencyTransactionsFilterComposer,
      $IdempotencyTransactionsOrderingComposer,
      $IdempotencyTransactionsAnnotationComposer,
      $IdempotencyTransactionsCreateCompanionBuilder,
      $IdempotencyTransactionsUpdateCompanionBuilder,
      (
        IdempotencyTransaction,
        BaseReferences<
          _$WafferlyDatabase,
          IdempotencyTransactions,
          IdempotencyTransaction
        >,
      ),
      IdempotencyTransaction,
      PrefetchHooks Function()
    >;
typedef $TrackingStartsCreateCompanionBuilder =
    TrackingStartsCompanion Function({
      required String bookId,
      required String accountId,
      required String trackingStartedAtUtc,
      required String localDate,
      required String timeZoneId,
      required String openingStateCode,
      required String provenanceType,
      Value<String?> provenanceReference,
      Value<String?> openingBalanceOperationNamespace,
      Value<String?> openingBalanceOperationId,
      Value<int?> openingBalanceResultOrdinal,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $TrackingStartsUpdateCompanionBuilder =
    TrackingStartsCompanion Function({
      Value<String> bookId,
      Value<String> accountId,
      Value<String> trackingStartedAtUtc,
      Value<String> localDate,
      Value<String> timeZoneId,
      Value<String> openingStateCode,
      Value<String> provenanceType,
      Value<String?> provenanceReference,
      Value<String?> openingBalanceOperationNamespace,
      Value<String?> openingBalanceOperationId,
      Value<int?> openingBalanceResultOrdinal,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

class $TrackingStartsFilterComposer
    extends Composer<_$WafferlyDatabase, TrackingStarts> {
  $TrackingStartsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingStartedAtUtc => $composableBuilder(
    column: $table.trackingStartedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openingStateCode => $composableBuilder(
    column: $table.openingStateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenanceType => $composableBuilder(
    column: $table.provenanceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenanceReference => $composableBuilder(
    column: $table.provenanceReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openingBalanceOperationNamespace =>
      $composableBuilder(
        column: $table.openingBalanceOperationNamespace,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<String> get openingBalanceOperationId => $composableBuilder(
    column: $table.openingBalanceOperationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingBalanceResultOrdinal => $composableBuilder(
    column: $table.openingBalanceResultOrdinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackingStartsOrderingComposer
    extends Composer<_$WafferlyDatabase, TrackingStarts> {
  $TrackingStartsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingStartedAtUtc => $composableBuilder(
    column: $table.trackingStartedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openingStateCode => $composableBuilder(
    column: $table.openingStateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenanceType => $composableBuilder(
    column: $table.provenanceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenanceReference => $composableBuilder(
    column: $table.provenanceReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openingBalanceOperationNamespace =>
      $composableBuilder(
        column: $table.openingBalanceOperationNamespace,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<String> get openingBalanceOperationId => $composableBuilder(
    column: $table.openingBalanceOperationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingBalanceResultOrdinal => $composableBuilder(
    column: $table.openingBalanceResultOrdinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackingStartsAnnotationComposer
    extends Composer<_$WafferlyDatabase, TrackingStarts> {
  $TrackingStartsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get trackingStartedAtUtc => $composableBuilder(
    column: $table.trackingStartedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get openingStateCode => $composableBuilder(
    column: $table.openingStateCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenanceType => $composableBuilder(
    column: $table.provenanceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenanceReference => $composableBuilder(
    column: $table.provenanceReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get openingBalanceOperationNamespace =>
      $composableBuilder(
        column: $table.openingBalanceOperationNamespace,
        builder: (column) => column,
      );

  GeneratedColumn<String> get openingBalanceOperationId => $composableBuilder(
    column: $table.openingBalanceOperationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openingBalanceResultOrdinal => $composableBuilder(
    column: $table.openingBalanceResultOrdinal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $TrackingStartsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          TrackingStarts,
          TrackingStart,
          $TrackingStartsFilterComposer,
          $TrackingStartsOrderingComposer,
          $TrackingStartsAnnotationComposer,
          $TrackingStartsCreateCompanionBuilder,
          $TrackingStartsUpdateCompanionBuilder,
          (
            TrackingStart,
            BaseReferences<_$WafferlyDatabase, TrackingStarts, TrackingStart>,
          ),
          TrackingStart,
          PrefetchHooks Function()
        > {
  $TrackingStartsTableManager(_$WafferlyDatabase db, TrackingStarts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackingStartsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackingStartsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackingStartsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> trackingStartedAtUtc = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> openingStateCode = const Value.absent(),
                Value<String> provenanceType = const Value.absent(),
                Value<String?> provenanceReference = const Value.absent(),
                Value<String?> openingBalanceOperationNamespace =
                    const Value.absent(),
                Value<String?> openingBalanceOperationId = const Value.absent(),
                Value<int?> openingBalanceResultOrdinal = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackingStartsCompanion(
                bookId: bookId,
                accountId: accountId,
                trackingStartedAtUtc: trackingStartedAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                openingStateCode: openingStateCode,
                provenanceType: provenanceType,
                provenanceReference: provenanceReference,
                openingBalanceOperationNamespace:
                    openingBalanceOperationNamespace,
                openingBalanceOperationId: openingBalanceOperationId,
                openingBalanceResultOrdinal: openingBalanceResultOrdinal,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String accountId,
                required String trackingStartedAtUtc,
                required String localDate,
                required String timeZoneId,
                required String openingStateCode,
                required String provenanceType,
                Value<String?> provenanceReference = const Value.absent(),
                Value<String?> openingBalanceOperationNamespace =
                    const Value.absent(),
                Value<String?> openingBalanceOperationId = const Value.absent(),
                Value<int?> openingBalanceResultOrdinal = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => TrackingStartsCompanion.insert(
                bookId: bookId,
                accountId: accountId,
                trackingStartedAtUtc: trackingStartedAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                openingStateCode: openingStateCode,
                provenanceType: provenanceType,
                provenanceReference: provenanceReference,
                openingBalanceOperationNamespace:
                    openingBalanceOperationNamespace,
                openingBalanceOperationId: openingBalanceOperationId,
                openingBalanceResultOrdinal: openingBalanceResultOrdinal,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TrackingStartsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      TrackingStarts,
      TrackingStart,
      $TrackingStartsFilterComposer,
      $TrackingStartsOrderingComposer,
      $TrackingStartsAnnotationComposer,
      $TrackingStartsCreateCompanionBuilder,
      $TrackingStartsUpdateCompanionBuilder,
      (
        TrackingStart,
        BaseReferences<_$WafferlyDatabase, TrackingStarts, TrackingStart>,
      ),
      TrackingStart,
      PrefetchHooks Function()
    >;
typedef $AccountsCreateCompanionBuilder =
    AccountsCompanion Function({
      required String bookId,
      required String accountId,
      required String name,
      required String groupCode,
      required String typeCode,
      required String natureCode,
      required String currencyCode,
      Value<String> accountOrigin,
      Value<String?> systemKey,
      required String ledgerAccountId,
      Value<String> lifecycleState,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $AccountsUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> bookId,
      Value<String> accountId,
      Value<String> name,
      Value<String> groupCode,
      Value<String> typeCode,
      Value<String> natureCode,
      Value<String> currencyCode,
      Value<String> accountOrigin,
      Value<String?> systemKey,
      Value<String> ledgerAccountId,
      Value<String> lifecycleState,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $AccountsReferences
    extends BaseReferences<_$WafferlyDatabase, Accounts, Account> {
  $AccountsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Currencies _currencyCodeTable(_$WafferlyDatabase db) =>
      db.currencies.createAlias(
        $_aliasNameGenerator(db.accounts.currencyCode, db.currencies.code),
      );

  $CurrenciesProcessedTableManager get currencyCode {
    final $_column = $_itemColumn<String>('currency_code')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AccountsFilterComposer extends Composer<_$WafferlyDatabase, Accounts> {
  $AccountsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupCode => $composableBuilder(
    column: $table.groupCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get natureCode => $composableBuilder(
    column: $table.natureCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountOrigin => $composableBuilder(
    column: $table.accountOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemKey => $composableBuilder(
    column: $table.systemKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AccountsOrderingComposer extends Composer<_$WafferlyDatabase, Accounts> {
  $AccountsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupCode => $composableBuilder(
    column: $table.groupCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get natureCode => $composableBuilder(
    column: $table.natureCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountOrigin => $composableBuilder(
    column: $table.accountOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemKey => $composableBuilder(
    column: $table.systemKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AccountsAnnotationComposer
    extends Composer<_$WafferlyDatabase, Accounts> {
  $AccountsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get groupCode =>
      $composableBuilder(column: $table.groupCode, builder: (column) => column);

  GeneratedColumn<String> get typeCode =>
      $composableBuilder(column: $table.typeCode, builder: (column) => column);

  GeneratedColumn<String> get natureCode => $composableBuilder(
    column: $table.natureCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountOrigin => $composableBuilder(
    column: $table.accountOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get systemKey =>
      $composableBuilder(column: $table.systemKey, builder: (column) => column);

  GeneratedColumn<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  $CurrenciesAnnotationComposer get currencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AccountsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Accounts,
          Account,
          $AccountsFilterComposer,
          $AccountsOrderingComposer,
          $AccountsAnnotationComposer,
          $AccountsCreateCompanionBuilder,
          $AccountsUpdateCompanionBuilder,
          (Account, $AccountsReferences),
          Account,
          PrefetchHooks Function({bool currencyCode})
        > {
  $AccountsTableManager(_$WafferlyDatabase db, Accounts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AccountsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AccountsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AccountsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> groupCode = const Value.absent(),
                Value<String> typeCode = const Value.absent(),
                Value<String> natureCode = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String> accountOrigin = const Value.absent(),
                Value<String?> systemKey = const Value.absent(),
                Value<String> ledgerAccountId = const Value.absent(),
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                bookId: bookId,
                accountId: accountId,
                name: name,
                groupCode: groupCode,
                typeCode: typeCode,
                natureCode: natureCode,
                currencyCode: currencyCode,
                accountOrigin: accountOrigin,
                systemKey: systemKey,
                ledgerAccountId: ledgerAccountId,
                lifecycleState: lifecycleState,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String accountId,
                required String name,
                required String groupCode,
                required String typeCode,
                required String natureCode,
                required String currencyCode,
                Value<String> accountOrigin = const Value.absent(),
                Value<String?> systemKey = const Value.absent(),
                required String ledgerAccountId,
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                bookId: bookId,
                accountId: accountId,
                name: name,
                groupCode: groupCode,
                typeCode: typeCode,
                natureCode: natureCode,
                currencyCode: currencyCode,
                accountOrigin: accountOrigin,
                systemKey: systemKey,
                ledgerAccountId: ledgerAccountId,
                lifecycleState: lifecycleState,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable(table), $AccountsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({currencyCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currencyCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.currencyCode,
                                referencedTable: $AccountsReferences
                                    ._currencyCodeTable(db),
                                referencedColumn: $AccountsReferences
                                    ._currencyCodeTable(db)
                                    .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $AccountsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Accounts,
      Account,
      $AccountsFilterComposer,
      $AccountsOrderingComposer,
      $AccountsAnnotationComposer,
      $AccountsCreateCompanionBuilder,
      $AccountsUpdateCompanionBuilder,
      (Account, $AccountsReferences),
      Account,
      PrefetchHooks Function({bool currencyCode})
    >;
typedef $FinancialCorrectionsCreateCompanionBuilder =
    FinancialCorrectionsCompanion Function({
      required String bookId,
      required String correctionId,
      required String originalTransactionId,
      required String replacementTransactionId,
      required String reasonCode,
      required String initiatedByPrincipalId,
      required String occurredAtUtc,
      required String localDate,
      required String timeZoneId,
      required String operationNamespace,
      required String operationId,
      Value<int> rowid,
    });
typedef $FinancialCorrectionsUpdateCompanionBuilder =
    FinancialCorrectionsCompanion Function({
      Value<String> bookId,
      Value<String> correctionId,
      Value<String> originalTransactionId,
      Value<String> replacementTransactionId,
      Value<String> reasonCode,
      Value<String> initiatedByPrincipalId,
      Value<String> occurredAtUtc,
      Value<String> localDate,
      Value<String> timeZoneId,
      Value<String> operationNamespace,
      Value<String> operationId,
      Value<int> rowid,
    });

class $FinancialCorrectionsFilterComposer
    extends Composer<_$WafferlyDatabase, FinancialCorrections> {
  $FinancialCorrectionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctionId => $composableBuilder(
    column: $table.correctionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalTransactionId => $composableBuilder(
    column: $table.originalTransactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replacementTransactionId => $composableBuilder(
    column: $table.replacementTransactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );
}

class $FinancialCorrectionsOrderingComposer
    extends Composer<_$WafferlyDatabase, FinancialCorrections> {
  $FinancialCorrectionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctionId => $composableBuilder(
    column: $table.correctionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalTransactionId => $composableBuilder(
    column: $table.originalTransactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replacementTransactionId => $composableBuilder(
    column: $table.replacementTransactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $FinancialCorrectionsAnnotationComposer
    extends Composer<_$WafferlyDatabase, FinancialCorrections> {
  $FinancialCorrectionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get correctionId => $composableBuilder(
    column: $table.correctionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalTransactionId => $composableBuilder(
    column: $table.originalTransactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get replacementTransactionId => $composableBuilder(
    column: $table.replacementTransactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );
}

class $FinancialCorrectionsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          FinancialCorrections,
          FinancialCorrection,
          $FinancialCorrectionsFilterComposer,
          $FinancialCorrectionsOrderingComposer,
          $FinancialCorrectionsAnnotationComposer,
          $FinancialCorrectionsCreateCompanionBuilder,
          $FinancialCorrectionsUpdateCompanionBuilder,
          (
            FinancialCorrection,
            BaseReferences<
              _$WafferlyDatabase,
              FinancialCorrections,
              FinancialCorrection
            >,
          ),
          FinancialCorrection,
          PrefetchHooks Function()
        > {
  $FinancialCorrectionsTableManager(
    _$WafferlyDatabase db,
    FinancialCorrections table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FinancialCorrectionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FinancialCorrectionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FinancialCorrectionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> correctionId = const Value.absent(),
                Value<String> originalTransactionId = const Value.absent(),
                Value<String> replacementTransactionId = const Value.absent(),
                Value<String> reasonCode = const Value.absent(),
                Value<String> initiatedByPrincipalId = const Value.absent(),
                Value<String> occurredAtUtc = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> operationNamespace = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialCorrectionsCompanion(
                bookId: bookId,
                correctionId: correctionId,
                originalTransactionId: originalTransactionId,
                replacementTransactionId: replacementTransactionId,
                reasonCode: reasonCode,
                initiatedByPrincipalId: initiatedByPrincipalId,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String correctionId,
                required String originalTransactionId,
                required String replacementTransactionId,
                required String reasonCode,
                required String initiatedByPrincipalId,
                required String occurredAtUtc,
                required String localDate,
                required String timeZoneId,
                required String operationNamespace,
                required String operationId,
                Value<int> rowid = const Value.absent(),
              }) => FinancialCorrectionsCompanion.insert(
                bookId: bookId,
                correctionId: correctionId,
                originalTransactionId: originalTransactionId,
                replacementTransactionId: replacementTransactionId,
                reasonCode: reasonCode,
                initiatedByPrincipalId: initiatedByPrincipalId,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $FinancialCorrectionsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      FinancialCorrections,
      FinancialCorrection,
      $FinancialCorrectionsFilterComposer,
      $FinancialCorrectionsOrderingComposer,
      $FinancialCorrectionsAnnotationComposer,
      $FinancialCorrectionsCreateCompanionBuilder,
      $FinancialCorrectionsUpdateCompanionBuilder,
      (
        FinancialCorrection,
        BaseReferences<
          _$WafferlyDatabase,
          FinancialCorrections,
          FinancialCorrection
        >,
      ),
      FinancialCorrection,
      PrefetchHooks Function()
    >;
typedef $FinancialInvalidationsCreateCompanionBuilder =
    FinancialInvalidationsCompanion Function({
      required String bookId,
      required String invalidationId,
      required String originalTransactionId,
      required String reasonCode,
      required String initiatedByPrincipalId,
      required String occurredAtUtc,
      required String localDate,
      required String timeZoneId,
      required String operationNamespace,
      required String operationId,
      Value<int> rowid,
    });
typedef $FinancialInvalidationsUpdateCompanionBuilder =
    FinancialInvalidationsCompanion Function({
      Value<String> bookId,
      Value<String> invalidationId,
      Value<String> originalTransactionId,
      Value<String> reasonCode,
      Value<String> initiatedByPrincipalId,
      Value<String> occurredAtUtc,
      Value<String> localDate,
      Value<String> timeZoneId,
      Value<String> operationNamespace,
      Value<String> operationId,
      Value<int> rowid,
    });

class $FinancialInvalidationsFilterComposer
    extends Composer<_$WafferlyDatabase, FinancialInvalidations> {
  $FinancialInvalidationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invalidationId => $composableBuilder(
    column: $table.invalidationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalTransactionId => $composableBuilder(
    column: $table.originalTransactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );
}

class $FinancialInvalidationsOrderingComposer
    extends Composer<_$WafferlyDatabase, FinancialInvalidations> {
  $FinancialInvalidationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invalidationId => $composableBuilder(
    column: $table.invalidationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalTransactionId => $composableBuilder(
    column: $table.originalTransactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $FinancialInvalidationsAnnotationComposer
    extends Composer<_$WafferlyDatabase, FinancialInvalidations> {
  $FinancialInvalidationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get invalidationId => $composableBuilder(
    column: $table.invalidationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalTransactionId => $composableBuilder(
    column: $table.originalTransactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get initiatedByPrincipalId => $composableBuilder(
    column: $table.initiatedByPrincipalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationNamespace => $composableBuilder(
    column: $table.operationNamespace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );
}

class $FinancialInvalidationsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          FinancialInvalidations,
          FinancialInvalidation,
          $FinancialInvalidationsFilterComposer,
          $FinancialInvalidationsOrderingComposer,
          $FinancialInvalidationsAnnotationComposer,
          $FinancialInvalidationsCreateCompanionBuilder,
          $FinancialInvalidationsUpdateCompanionBuilder,
          (
            FinancialInvalidation,
            BaseReferences<
              _$WafferlyDatabase,
              FinancialInvalidations,
              FinancialInvalidation
            >,
          ),
          FinancialInvalidation,
          PrefetchHooks Function()
        > {
  $FinancialInvalidationsTableManager(
    _$WafferlyDatabase db,
    FinancialInvalidations table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FinancialInvalidationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FinancialInvalidationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FinancialInvalidationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> invalidationId = const Value.absent(),
                Value<String> originalTransactionId = const Value.absent(),
                Value<String> reasonCode = const Value.absent(),
                Value<String> initiatedByPrincipalId = const Value.absent(),
                Value<String> occurredAtUtc = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> operationNamespace = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialInvalidationsCompanion(
                bookId: bookId,
                invalidationId: invalidationId,
                originalTransactionId: originalTransactionId,
                reasonCode: reasonCode,
                initiatedByPrincipalId: initiatedByPrincipalId,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String invalidationId,
                required String originalTransactionId,
                required String reasonCode,
                required String initiatedByPrincipalId,
                required String occurredAtUtc,
                required String localDate,
                required String timeZoneId,
                required String operationNamespace,
                required String operationId,
                Value<int> rowid = const Value.absent(),
              }) => FinancialInvalidationsCompanion.insert(
                bookId: bookId,
                invalidationId: invalidationId,
                originalTransactionId: originalTransactionId,
                reasonCode: reasonCode,
                initiatedByPrincipalId: initiatedByPrincipalId,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                operationNamespace: operationNamespace,
                operationId: operationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $FinancialInvalidationsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      FinancialInvalidations,
      FinancialInvalidation,
      $FinancialInvalidationsFilterComposer,
      $FinancialInvalidationsOrderingComposer,
      $FinancialInvalidationsAnnotationComposer,
      $FinancialInvalidationsCreateCompanionBuilder,
      $FinancialInvalidationsUpdateCompanionBuilder,
      (
        FinancialInvalidation,
        BaseReferences<
          _$WafferlyDatabase,
          FinancialInvalidations,
          FinancialInvalidation
        >,
      ),
      FinancialInvalidation,
      PrefetchHooks Function()
    >;
typedef $JournalsCreateCompanionBuilder =
    JournalsCompanion Function({
      required String bookId,
      required String journalId,
      required String transactionId,
      Value<String?> correctionId,
      Value<String?> invalidationId,
      required String journalRole,
      Value<String> status,
      required String occurredAtUtc,
      required String localDate,
      required String timeZoneId,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $JournalsUpdateCompanionBuilder =
    JournalsCompanion Function({
      Value<String> bookId,
      Value<String> journalId,
      Value<String> transactionId,
      Value<String?> correctionId,
      Value<String?> invalidationId,
      Value<String> journalRole,
      Value<String> status,
      Value<String> occurredAtUtc,
      Value<String> localDate,
      Value<String> timeZoneId,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

class $JournalsFilterComposer extends Composer<_$WafferlyDatabase, Journals> {
  $JournalsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctionId => $composableBuilder(
    column: $table.correctionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invalidationId => $composableBuilder(
    column: $table.invalidationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get journalRole => $composableBuilder(
    column: $table.journalRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $JournalsOrderingComposer extends Composer<_$WafferlyDatabase, Journals> {
  $JournalsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctionId => $composableBuilder(
    column: $table.correctionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invalidationId => $composableBuilder(
    column: $table.invalidationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get journalRole => $composableBuilder(
    column: $table.journalRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $JournalsAnnotationComposer
    extends Composer<_$WafferlyDatabase, Journals> {
  $JournalsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get journalId =>
      $composableBuilder(column: $table.journalId, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctionId => $composableBuilder(
    column: $table.correctionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invalidationId => $composableBuilder(
    column: $table.invalidationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get journalRole => $composableBuilder(
    column: $table.journalRole,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $JournalsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          Journals,
          Journal,
          $JournalsFilterComposer,
          $JournalsOrderingComposer,
          $JournalsAnnotationComposer,
          $JournalsCreateCompanionBuilder,
          $JournalsUpdateCompanionBuilder,
          (Journal, BaseReferences<_$WafferlyDatabase, Journals, Journal>),
          Journal,
          PrefetchHooks Function()
        > {
  $JournalsTableManager(_$WafferlyDatabase db, Journals table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $JournalsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $JournalsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $JournalsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> journalId = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String?> correctionId = const Value.absent(),
                Value<String?> invalidationId = const Value.absent(),
                Value<String> journalRole = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> occurredAtUtc = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalsCompanion(
                bookId: bookId,
                journalId: journalId,
                transactionId: transactionId,
                correctionId: correctionId,
                invalidationId: invalidationId,
                journalRole: journalRole,
                status: status,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String journalId,
                required String transactionId,
                Value<String?> correctionId = const Value.absent(),
                Value<String?> invalidationId = const Value.absent(),
                required String journalRole,
                Value<String> status = const Value.absent(),
                required String occurredAtUtc,
                required String localDate,
                required String timeZoneId,
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => JournalsCompanion.insert(
                bookId: bookId,
                journalId: journalId,
                transactionId: transactionId,
                correctionId: correctionId,
                invalidationId: invalidationId,
                journalRole: journalRole,
                status: status,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $JournalsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      Journals,
      Journal,
      $JournalsFilterComposer,
      $JournalsOrderingComposer,
      $JournalsAnnotationComposer,
      $JournalsCreateCompanionBuilder,
      $JournalsUpdateCompanionBuilder,
      (Journal, BaseReferences<_$WafferlyDatabase, Journals, Journal>),
      Journal,
      PrefetchHooks Function()
    >;
typedef $LedgerEntriesCreateCompanionBuilder =
    LedgerEntriesCompanion Function({
      required String bookId,
      required String journalId,
      required String entryId,
      required int lineNumber,
      required String ledgerAccountId,
      required String entrySide,
      required int amountMinor,
      required String currencyCode,
      required String occurredAtUtc,
      required String localDate,
      required String timeZoneId,
      Value<int> rowid,
    });
typedef $LedgerEntriesUpdateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<String> bookId,
      Value<String> journalId,
      Value<String> entryId,
      Value<int> lineNumber,
      Value<String> ledgerAccountId,
      Value<String> entrySide,
      Value<int> amountMinor,
      Value<String> currencyCode,
      Value<String> occurredAtUtc,
      Value<String> localDate,
      Value<String> timeZoneId,
      Value<int> rowid,
    });

final class $LedgerEntriesReferences
    extends BaseReferences<_$WafferlyDatabase, LedgerEntries, LedgerEntry> {
  $LedgerEntriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Currencies _currencyCodeTable(_$WafferlyDatabase db) =>
      db.currencies.createAlias(
        $_aliasNameGenerator(db.ledgerEntries.currencyCode, db.currencies.code),
      );

  $CurrenciesProcessedTableManager get currencyCode {
    final $_column = $_itemColumn<String>('currency_code')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $LedgerEntriesFilterComposer
    extends Composer<_$WafferlyDatabase, LedgerEntries> {
  $LedgerEntriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineNumber => $composableBuilder(
    column: $table.lineNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entrySide => $composableBuilder(
    column: $table.entrySide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LedgerEntriesOrderingComposer
    extends Composer<_$WafferlyDatabase, LedgerEntries> {
  $LedgerEntriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get journalId => $composableBuilder(
    column: $table.journalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineNumber => $composableBuilder(
    column: $table.lineNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entrySide => $composableBuilder(
    column: $table.entrySide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LedgerEntriesAnnotationComposer
    extends Composer<_$WafferlyDatabase, LedgerEntries> {
  $LedgerEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get journalId =>
      $composableBuilder(column: $table.journalId, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<int> get lineNumber => $composableBuilder(
    column: $table.lineNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ledgerAccountId => $composableBuilder(
    column: $table.ledgerAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entrySide =>
      $composableBuilder(column: $table.entrySide, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  $CurrenciesAnnotationComposer get currencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LedgerEntriesTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          LedgerEntries,
          LedgerEntry,
          $LedgerEntriesFilterComposer,
          $LedgerEntriesOrderingComposer,
          $LedgerEntriesAnnotationComposer,
          $LedgerEntriesCreateCompanionBuilder,
          $LedgerEntriesUpdateCompanionBuilder,
          (LedgerEntry, $LedgerEntriesReferences),
          LedgerEntry,
          PrefetchHooks Function({bool currencyCode})
        > {
  $LedgerEntriesTableManager(_$WafferlyDatabase db, LedgerEntries table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $LedgerEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $LedgerEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $LedgerEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> journalId = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<int> lineNumber = const Value.absent(),
                Value<String> ledgerAccountId = const Value.absent(),
                Value<String> entrySide = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String> occurredAtUtc = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion(
                bookId: bookId,
                journalId: journalId,
                entryId: entryId,
                lineNumber: lineNumber,
                ledgerAccountId: ledgerAccountId,
                entrySide: entrySide,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String journalId,
                required String entryId,
                required int lineNumber,
                required String ledgerAccountId,
                required String entrySide,
                required int amountMinor,
                required String currencyCode,
                required String occurredAtUtc,
                required String localDate,
                required String timeZoneId,
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion.insert(
                bookId: bookId,
                journalId: journalId,
                entryId: entryId,
                lineNumber: lineNumber,
                ledgerAccountId: ledgerAccountId,
                entrySide: entrySide,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                occurredAtUtc: occurredAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $LedgerEntriesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({currencyCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currencyCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.currencyCode,
                                referencedTable: $LedgerEntriesReferences
                                    ._currencyCodeTable(db),
                                referencedColumn: $LedgerEntriesReferences
                                    ._currencyCodeTable(db)
                                    .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $LedgerEntriesProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      LedgerEntries,
      LedgerEntry,
      $LedgerEntriesFilterComposer,
      $LedgerEntriesOrderingComposer,
      $LedgerEntriesAnnotationComposer,
      $LedgerEntriesCreateCompanionBuilder,
      $LedgerEntriesUpdateCompanionBuilder,
      (LedgerEntry, $LedgerEntriesReferences),
      LedgerEntry,
      PrefetchHooks Function({bool currencyCode})
    >;
typedef $OpeningBalanceDetailsCreateCompanionBuilder =
    OpeningBalanceDetailsCompanion Function({
      required String bookId,
      required String transactionId,
      required String accountId,
      required int amountMinor,
      required String currencyCode,
      required String effectiveAtUtc,
      required String localDate,
      required String timeZoneId,
      Value<int> rowid,
    });
typedef $OpeningBalanceDetailsUpdateCompanionBuilder =
    OpeningBalanceDetailsCompanion Function({
      Value<String> bookId,
      Value<String> transactionId,
      Value<String> accountId,
      Value<int> amountMinor,
      Value<String> currencyCode,
      Value<String> effectiveAtUtc,
      Value<String> localDate,
      Value<String> timeZoneId,
      Value<int> rowid,
    });

final class $OpeningBalanceDetailsReferences
    extends
        BaseReferences<
          _$WafferlyDatabase,
          OpeningBalanceDetails,
          OpeningBalanceDetail
        > {
  $OpeningBalanceDetailsReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static Currencies _currencyCodeTable(_$WafferlyDatabase db) =>
      db.currencies.createAlias(
        $_aliasNameGenerator(
          db.openingBalanceDetails.currencyCode,
          db.currencies.code,
        ),
      );

  $CurrenciesProcessedTableManager get currencyCode {
    final $_column = $_itemColumn<String>('currency_code')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $OpeningBalanceDetailsFilterComposer
    extends Composer<_$WafferlyDatabase, OpeningBalanceDetails> {
  $OpeningBalanceDetailsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveAtUtc => $composableBuilder(
    column: $table.effectiveAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OpeningBalanceDetailsOrderingComposer
    extends Composer<_$WafferlyDatabase, OpeningBalanceDetails> {
  $OpeningBalanceDetailsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveAtUtc => $composableBuilder(
    column: $table.effectiveAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OpeningBalanceDetailsAnnotationComposer
    extends Composer<_$WafferlyDatabase, OpeningBalanceDetails> {
  $OpeningBalanceDetailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveAtUtc => $composableBuilder(
    column: $table.effectiveAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  $CurrenciesAnnotationComposer get currencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OpeningBalanceDetailsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          OpeningBalanceDetails,
          OpeningBalanceDetail,
          $OpeningBalanceDetailsFilterComposer,
          $OpeningBalanceDetailsOrderingComposer,
          $OpeningBalanceDetailsAnnotationComposer,
          $OpeningBalanceDetailsCreateCompanionBuilder,
          $OpeningBalanceDetailsUpdateCompanionBuilder,
          (OpeningBalanceDetail, $OpeningBalanceDetailsReferences),
          OpeningBalanceDetail,
          PrefetchHooks Function({bool currencyCode})
        > {
  $OpeningBalanceDetailsTableManager(
    _$WafferlyDatabase db,
    OpeningBalanceDetails table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OpeningBalanceDetailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OpeningBalanceDetailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OpeningBalanceDetailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String> effectiveAtUtc = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpeningBalanceDetailsCompanion(
                bookId: bookId,
                transactionId: transactionId,
                accountId: accountId,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                effectiveAtUtc: effectiveAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String transactionId,
                required String accountId,
                required int amountMinor,
                required String currencyCode,
                required String effectiveAtUtc,
                required String localDate,
                required String timeZoneId,
                Value<int> rowid = const Value.absent(),
              }) => OpeningBalanceDetailsCompanion.insert(
                bookId: bookId,
                transactionId: transactionId,
                accountId: accountId,
                amountMinor: amountMinor,
                currencyCode: currencyCode,
                effectiveAtUtc: effectiveAtUtc,
                localDate: localDate,
                timeZoneId: timeZoneId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $OpeningBalanceDetailsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({currencyCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currencyCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.currencyCode,
                                referencedTable:
                                    $OpeningBalanceDetailsReferences
                                        ._currencyCodeTable(db),
                                referencedColumn:
                                    $OpeningBalanceDetailsReferences
                                        ._currencyCodeTable(db)
                                        .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $OpeningBalanceDetailsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      OpeningBalanceDetails,
      OpeningBalanceDetail,
      $OpeningBalanceDetailsFilterComposer,
      $OpeningBalanceDetailsOrderingComposer,
      $OpeningBalanceDetailsAnnotationComposer,
      $OpeningBalanceDetailsCreateCompanionBuilder,
      $OpeningBalanceDetailsUpdateCompanionBuilder,
      (OpeningBalanceDetail, $OpeningBalanceDetailsReferences),
      OpeningBalanceDetail,
      PrefetchHooks Function({bool currencyCode})
    >;
typedef $ReconciliationDetailsCreateCompanionBuilder =
    ReconciliationDetailsCompanion Function({
      required String bookId,
      required String transactionId,
      required String targetAccountId,
      required int observedMinor,
      required int referenceMinor,
      required int differenceMinor,
      required String currencyCode,
      required String reasonCode,
      Value<int> rowid,
    });
typedef $ReconciliationDetailsUpdateCompanionBuilder =
    ReconciliationDetailsCompanion Function({
      Value<String> bookId,
      Value<String> transactionId,
      Value<String> targetAccountId,
      Value<int> observedMinor,
      Value<int> referenceMinor,
      Value<int> differenceMinor,
      Value<String> currencyCode,
      Value<String> reasonCode,
      Value<int> rowid,
    });

final class $ReconciliationDetailsReferences
    extends
        BaseReferences<
          _$WafferlyDatabase,
          ReconciliationDetails,
          ReconciliationDetail
        > {
  $ReconciliationDetailsReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static Currencies _currencyCodeTable(_$WafferlyDatabase db) =>
      db.currencies.createAlias(
        $_aliasNameGenerator(
          db.reconciliationDetails.currencyCode,
          db.currencies.code,
        ),
      );

  $CurrenciesProcessedTableManager get currencyCode {
    final $_column = $_itemColumn<String>('currency_code')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ReconciliationDetailsFilterComposer
    extends Composer<_$WafferlyDatabase, ReconciliationDetails> {
  $ReconciliationDetailsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetAccountId => $composableBuilder(
    column: $table.targetAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get observedMinor => $composableBuilder(
    column: $table.observedMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referenceMinor => $composableBuilder(
    column: $table.referenceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get differenceMinor => $composableBuilder(
    column: $table.differenceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ReconciliationDetailsOrderingComposer
    extends Composer<_$WafferlyDatabase, ReconciliationDetails> {
  $ReconciliationDetailsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetAccountId => $composableBuilder(
    column: $table.targetAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get observedMinor => $composableBuilder(
    column: $table.observedMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referenceMinor => $composableBuilder(
    column: $table.referenceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get differenceMinor => $composableBuilder(
    column: $table.differenceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ReconciliationDetailsAnnotationComposer
    extends Composer<_$WafferlyDatabase, ReconciliationDetails> {
  $ReconciliationDetailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetAccountId => $composableBuilder(
    column: $table.targetAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get observedMinor => $composableBuilder(
    column: $table.observedMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get referenceMinor => $composableBuilder(
    column: $table.referenceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get differenceMinor => $composableBuilder(
    column: $table.differenceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  $CurrenciesAnnotationComposer get currencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ReconciliationDetailsTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          ReconciliationDetails,
          ReconciliationDetail,
          $ReconciliationDetailsFilterComposer,
          $ReconciliationDetailsOrderingComposer,
          $ReconciliationDetailsAnnotationComposer,
          $ReconciliationDetailsCreateCompanionBuilder,
          $ReconciliationDetailsUpdateCompanionBuilder,
          (ReconciliationDetail, $ReconciliationDetailsReferences),
          ReconciliationDetail,
          PrefetchHooks Function({bool currencyCode})
        > {
  $ReconciliationDetailsTableManager(
    _$WafferlyDatabase db,
    ReconciliationDetails table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReconciliationDetailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReconciliationDetailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReconciliationDetailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> targetAccountId = const Value.absent(),
                Value<int> observedMinor = const Value.absent(),
                Value<int> referenceMinor = const Value.absent(),
                Value<int> differenceMinor = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String> reasonCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationDetailsCompanion(
                bookId: bookId,
                transactionId: transactionId,
                targetAccountId: targetAccountId,
                observedMinor: observedMinor,
                referenceMinor: referenceMinor,
                differenceMinor: differenceMinor,
                currencyCode: currencyCode,
                reasonCode: reasonCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String transactionId,
                required String targetAccountId,
                required int observedMinor,
                required int referenceMinor,
                required int differenceMinor,
                required String currencyCode,
                required String reasonCode,
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationDetailsCompanion.insert(
                bookId: bookId,
                transactionId: transactionId,
                targetAccountId: targetAccountId,
                observedMinor: observedMinor,
                referenceMinor: referenceMinor,
                differenceMinor: differenceMinor,
                currencyCode: currencyCode,
                reasonCode: reasonCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $ReconciliationDetailsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({currencyCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currencyCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.currencyCode,
                                referencedTable:
                                    $ReconciliationDetailsReferences
                                        ._currencyCodeTable(db),
                                referencedColumn:
                                    $ReconciliationDetailsReferences
                                        ._currencyCodeTable(db)
                                        .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ReconciliationDetailsProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      ReconciliationDetails,
      ReconciliationDetail,
      $ReconciliationDetailsFilterComposer,
      $ReconciliationDetailsOrderingComposer,
      $ReconciliationDetailsAnnotationComposer,
      $ReconciliationDetailsCreateCompanionBuilder,
      $ReconciliationDetailsUpdateCompanionBuilder,
      (ReconciliationDetail, $ReconciliationDetailsReferences),
      ReconciliationDetail,
      PrefetchHooks Function({bool currencyCode})
    >;
typedef $ScheduleOccurrenceKeysCreateCompanionBuilder =
    ScheduleOccurrenceKeysCompanion Function({
      required String bookId,
      required String scheduleRuleId,
      required String canonicalSlotKey,
      required String slotTimeZoneId,
      required String occurrenceId,
      Value<int> rowid,
    });
typedef $ScheduleOccurrenceKeysUpdateCompanionBuilder =
    ScheduleOccurrenceKeysCompanion Function({
      Value<String> bookId,
      Value<String> scheduleRuleId,
      Value<String> canonicalSlotKey,
      Value<String> slotTimeZoneId,
      Value<String> occurrenceId,
      Value<int> rowid,
    });

class $ScheduleOccurrenceKeysFilterComposer
    extends Composer<_$WafferlyDatabase, ScheduleOccurrenceKeys> {
  $ScheduleOccurrenceKeysFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleRuleId => $composableBuilder(
    column: $table.scheduleRuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalSlotKey => $composableBuilder(
    column: $table.canonicalSlotKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotTimeZoneId => $composableBuilder(
    column: $table.slotTimeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $ScheduleOccurrenceKeysOrderingComposer
    extends Composer<_$WafferlyDatabase, ScheduleOccurrenceKeys> {
  $ScheduleOccurrenceKeysOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleRuleId => $composableBuilder(
    column: $table.scheduleRuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalSlotKey => $composableBuilder(
    column: $table.canonicalSlotKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotTimeZoneId => $composableBuilder(
    column: $table.slotTimeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ScheduleOccurrenceKeysAnnotationComposer
    extends Composer<_$WafferlyDatabase, ScheduleOccurrenceKeys> {
  $ScheduleOccurrenceKeysAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get scheduleRuleId => $composableBuilder(
    column: $table.scheduleRuleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get canonicalSlotKey => $composableBuilder(
    column: $table.canonicalSlotKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slotTimeZoneId => $composableBuilder(
    column: $table.slotTimeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => column,
  );
}

class $ScheduleOccurrenceKeysTableManager
    extends
        RootTableManager<
          _$WafferlyDatabase,
          ScheduleOccurrenceKeys,
          ScheduleOccurrenceKey,
          $ScheduleOccurrenceKeysFilterComposer,
          $ScheduleOccurrenceKeysOrderingComposer,
          $ScheduleOccurrenceKeysAnnotationComposer,
          $ScheduleOccurrenceKeysCreateCompanionBuilder,
          $ScheduleOccurrenceKeysUpdateCompanionBuilder,
          (
            ScheduleOccurrenceKey,
            BaseReferences<
              _$WafferlyDatabase,
              ScheduleOccurrenceKeys,
              ScheduleOccurrenceKey
            >,
          ),
          ScheduleOccurrenceKey,
          PrefetchHooks Function()
        > {
  $ScheduleOccurrenceKeysTableManager(
    _$WafferlyDatabase db,
    ScheduleOccurrenceKeys table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ScheduleOccurrenceKeysFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ScheduleOccurrenceKeysOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ScheduleOccurrenceKeysAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<String> scheduleRuleId = const Value.absent(),
                Value<String> canonicalSlotKey = const Value.absent(),
                Value<String> slotTimeZoneId = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleOccurrenceKeysCompanion(
                bookId: bookId,
                scheduleRuleId: scheduleRuleId,
                canonicalSlotKey: canonicalSlotKey,
                slotTimeZoneId: slotTimeZoneId,
                occurrenceId: occurrenceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required String scheduleRuleId,
                required String canonicalSlotKey,
                required String slotTimeZoneId,
                required String occurrenceId,
                Value<int> rowid = const Value.absent(),
              }) => ScheduleOccurrenceKeysCompanion.insert(
                bookId: bookId,
                scheduleRuleId: scheduleRuleId,
                canonicalSlotKey: canonicalSlotKey,
                slotTimeZoneId: slotTimeZoneId,
                occurrenceId: occurrenceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ScheduleOccurrenceKeysProcessedTableManager =
    ProcessedTableManager<
      _$WafferlyDatabase,
      ScheduleOccurrenceKeys,
      ScheduleOccurrenceKey,
      $ScheduleOccurrenceKeysFilterComposer,
      $ScheduleOccurrenceKeysOrderingComposer,
      $ScheduleOccurrenceKeysAnnotationComposer,
      $ScheduleOccurrenceKeysCreateCompanionBuilder,
      $ScheduleOccurrenceKeysUpdateCompanionBuilder,
      (
        ScheduleOccurrenceKey,
        BaseReferences<
          _$WafferlyDatabase,
          ScheduleOccurrenceKeys,
          ScheduleOccurrenceKey
        >,
      ),
      ScheduleOccurrenceKey,
      PrefetchHooks Function()
    >;

class $WafferlyDatabaseManager {
  final _$WafferlyDatabase _db;
  $WafferlyDatabaseManager(this._db);
  $CurrenciesTableManager get currencies =>
      $CurrenciesTableManager(_db, _db.currencies);
  $PrincipalsTableManager get principals =>
      $PrincipalsTableManager(_db, _db.principals);
  $BooksTableManager get books => $BooksTableManager(_db, _db.books);
  $MembersTableManager get members => $MembersTableManager(_db, _db.members);
  $CategoriesTableManager get categories =>
      $CategoriesTableManager(_db, _db.categories);
  $SubcategoriesTableManager get subcategories =>
      $SubcategoriesTableManager(_db, _db.subcategories);
  $ChartAccountsTableManager get chartAccounts =>
      $ChartAccountsTableManager(_db, _db.chartAccounts);
  $AccountTypesTableManager get accountTypes =>
      $AccountTypesTableManager(_db, _db.accountTypes);
  $LedgerAccountsTableManager get ledgerAccounts =>
      $LedgerAccountsTableManager(_db, _db.ledgerAccounts);
  $OperationNamespacesTableManager get operationNamespaces =>
      $OperationNamespacesTableManager(_db, _db.operationNamespaces);
  $FinancialIdempotencyReceiptsTableManager get financialIdempotencyReceipts =>
      $FinancialIdempotencyReceiptsTableManager(
        _db,
        _db.financialIdempotencyReceipts,
      );
  $TransactionsTableManager get transactions =>
      $TransactionsTableManager(_db, _db.transactions);
  $IdempotencyTransactionsTableManager get idempotencyTransactions =>
      $IdempotencyTransactionsTableManager(_db, _db.idempotencyTransactions);
  $TrackingStartsTableManager get trackingStarts =>
      $TrackingStartsTableManager(_db, _db.trackingStarts);
  $AccountsTableManager get accounts =>
      $AccountsTableManager(_db, _db.accounts);
  $FinancialCorrectionsTableManager get financialCorrections =>
      $FinancialCorrectionsTableManager(_db, _db.financialCorrections);
  $FinancialInvalidationsTableManager get financialInvalidations =>
      $FinancialInvalidationsTableManager(_db, _db.financialInvalidations);
  $JournalsTableManager get journals =>
      $JournalsTableManager(_db, _db.journals);
  $LedgerEntriesTableManager get ledgerEntries =>
      $LedgerEntriesTableManager(_db, _db.ledgerEntries);
  $OpeningBalanceDetailsTableManager get openingBalanceDetails =>
      $OpeningBalanceDetailsTableManager(_db, _db.openingBalanceDetails);
  $ReconciliationDetailsTableManager get reconciliationDetails =>
      $ReconciliationDetailsTableManager(_db, _db.reconciliationDetails);
  $ScheduleOccurrenceKeysTableManager get scheduleOccurrenceKeys =>
      $ScheduleOccurrenceKeysTableManager(_db, _db.scheduleOccurrenceKeys);
}
