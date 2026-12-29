// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salarywise_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ETB'),
  );
  static const VerificationMeta _salaryAmountMeta = const VerificationMeta(
    'salaryAmount',
  );
  @override
  late final GeneratedColumn<int> salaryAmount = GeneratedColumn<int>(
    'salary_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salaryFrequencyMeta = const VerificationMeta(
    'salaryFrequency',
  );
  @override
  late final GeneratedColumn<String> salaryFrequency = GeneratedColumn<String>(
    'salary_frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('monthly'),
  );
  static const VerificationMeta _salaryPaymentDateMeta = const VerificationMeta(
    'salaryPaymentDate',
  );
  @override
  late final GeneratedColumn<int> salaryPaymentDate = GeneratedColumn<int>(
    'salary_payment_date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    currency,
    salaryAmount,
    salaryFrequency,
    salaryPaymentDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('salary_amount')) {
      context.handle(
        _salaryAmountMeta,
        salaryAmount.isAcceptableOrUnknown(
          data['salary_amount']!,
          _salaryAmountMeta,
        ),
      );
    }
    if (data.containsKey('salary_frequency')) {
      context.handle(
        _salaryFrequencyMeta,
        salaryFrequency.isAcceptableOrUnknown(
          data['salary_frequency']!,
          _salaryFrequencyMeta,
        ),
      );
    }
    if (data.containsKey('salary_payment_date')) {
      context.handle(
        _salaryPaymentDateMeta,
        salaryPaymentDate.isAcceptableOrUnknown(
          data['salary_payment_date']!,
          _salaryPaymentDateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      salaryAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salary_amount'],
      ),
      salaryFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}salary_frequency'],
      )!,
      salaryPaymentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salary_payment_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String name;
  final String currency;
  final int? salaryAmount;
  final String salaryFrequency;
  final int salaryPaymentDate;
  final DateTime createdAt;
  const User({
    required this.id,
    required this.name,
    required this.currency,
    this.salaryAmount,
    required this.salaryFrequency,
    required this.salaryPaymentDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || salaryAmount != null) {
      map['salary_amount'] = Variable<int>(salaryAmount);
    }
    map['salary_frequency'] = Variable<String>(salaryFrequency);
    map['salary_payment_date'] = Variable<int>(salaryPaymentDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      currency: Value(currency),
      salaryAmount: salaryAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(salaryAmount),
      salaryFrequency: Value(salaryFrequency),
      salaryPaymentDate: Value(salaryPaymentDate),
      createdAt: Value(createdAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      currency: serializer.fromJson<String>(json['currency']),
      salaryAmount: serializer.fromJson<int?>(json['salaryAmount']),
      salaryFrequency: serializer.fromJson<String>(json['salaryFrequency']),
      salaryPaymentDate: serializer.fromJson<int>(json['salaryPaymentDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'currency': serializer.toJson<String>(currency),
      'salaryAmount': serializer.toJson<int?>(salaryAmount),
      'salaryFrequency': serializer.toJson<String>(salaryFrequency),
      'salaryPaymentDate': serializer.toJson<int>(salaryPaymentDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  User copyWith({
    int? id,
    String? name,
    String? currency,
    Value<int?> salaryAmount = const Value.absent(),
    String? salaryFrequency,
    int? salaryPaymentDate,
    DateTime? createdAt,
  }) => User(
    id: id ?? this.id,
    name: name ?? this.name,
    currency: currency ?? this.currency,
    salaryAmount: salaryAmount.present ? salaryAmount.value : this.salaryAmount,
    salaryFrequency: salaryFrequency ?? this.salaryFrequency,
    salaryPaymentDate: salaryPaymentDate ?? this.salaryPaymentDate,
    createdAt: createdAt ?? this.createdAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      currency: data.currency.present ? data.currency.value : this.currency,
      salaryAmount: data.salaryAmount.present
          ? data.salaryAmount.value
          : this.salaryAmount,
      salaryFrequency: data.salaryFrequency.present
          ? data.salaryFrequency.value
          : this.salaryFrequency,
      salaryPaymentDate: data.salaryPaymentDate.present
          ? data.salaryPaymentDate.value
          : this.salaryPaymentDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('salaryAmount: $salaryAmount, ')
          ..write('salaryFrequency: $salaryFrequency, ')
          ..write('salaryPaymentDate: $salaryPaymentDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    currency,
    salaryAmount,
    salaryFrequency,
    salaryPaymentDate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.name == this.name &&
          other.currency == this.currency &&
          other.salaryAmount == this.salaryAmount &&
          other.salaryFrequency == this.salaryFrequency &&
          other.salaryPaymentDate == this.salaryPaymentDate &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> currency;
  final Value<int?> salaryAmount;
  final Value<String> salaryFrequency;
  final Value<int> salaryPaymentDate;
  final Value<DateTime> createdAt;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.currency = const Value.absent(),
    this.salaryAmount = const Value.absent(),
    this.salaryFrequency = const Value.absent(),
    this.salaryPaymentDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.currency = const Value.absent(),
    this.salaryAmount = const Value.absent(),
    this.salaryFrequency = const Value.absent(),
    this.salaryPaymentDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? currency,
    Expression<int>? salaryAmount,
    Expression<String>? salaryFrequency,
    Expression<int>? salaryPaymentDate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (currency != null) 'currency': currency,
      if (salaryAmount != null) 'salary_amount': salaryAmount,
      if (salaryFrequency != null) 'salary_frequency': salaryFrequency,
      if (salaryPaymentDate != null) 'salary_payment_date': salaryPaymentDate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? currency,
    Value<int?>? salaryAmount,
    Value<String>? salaryFrequency,
    Value<int>? salaryPaymentDate,
    Value<DateTime>? createdAt,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      salaryAmount: salaryAmount ?? this.salaryAmount,
      salaryFrequency: salaryFrequency ?? this.salaryFrequency,
      salaryPaymentDate: salaryPaymentDate ?? this.salaryPaymentDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (salaryAmount.present) {
      map['salary_amount'] = Variable<int>(salaryAmount.value);
    }
    if (salaryFrequency.present) {
      map['salary_frequency'] = Variable<String>(salaryFrequency.value);
    }
    if (salaryPaymentDate.present) {
      map['salary_payment_date'] = Variable<int>(salaryPaymentDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('salaryAmount: $salaryAmount, ')
          ..write('salaryFrequency: $salaryFrequency, ')
          ..write('salaryPaymentDate: $salaryPaymentDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $IncomeTable extends Income with TableInfo<$IncomeTable, IncomeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incomeTypeMeta = const VerificationMeta(
    'incomeType',
  );
  @override
  late final GeneratedColumn<String> incomeType = GeneratedColumn<String>(
    'income_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('received'),
  );
  static const VerificationMeta _dedupKeyMeta = const VerificationMeta(
    'dedupKey',
  );
  @override
  late final GeneratedColumn<String> dedupKey = GeneratedColumn<String>(
    'dedup_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    amount,
    category,
    date,
    description,
    incomeType,
    status,
    dedupKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'income';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncomeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('income_type')) {
      context.handle(
        _incomeTypeMeta,
        incomeType.isAcceptableOrUnknown(data['income_type']!, _incomeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_incomeTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('dedup_key')) {
      context.handle(
        _dedupKeyMeta,
        dedupKey.isAcceptableOrUnknown(data['dedup_key']!, _dedupKeyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IncomeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncomeData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      incomeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}income_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dedupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_key'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $IncomeTable createAlias(String alias) {
    return $IncomeTable(attachedDatabase, alias);
  }
}

class IncomeData extends DataClass implements Insertable<IncomeData> {
  final int id;
  final String title;
  final int amount;
  final String category;
  final DateTime date;
  final String? description;
  final String incomeType;
  final String status;
  final String? dedupKey;
  final DateTime createdAt;
  const IncomeData({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.description,
    required this.incomeType,
    required this.status,
    this.dedupKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<int>(amount);
    map['category'] = Variable<String>(category);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['income_type'] = Variable<String>(incomeType);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || dedupKey != null) {
      map['dedup_key'] = Variable<String>(dedupKey);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  IncomeCompanion toCompanion(bool nullToAbsent) {
    return IncomeCompanion(
      id: Value(id),
      title: Value(title),
      amount: Value(amount),
      category: Value(category),
      date: Value(date),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      incomeType: Value(incomeType),
      status: Value(status),
      dedupKey: dedupKey == null && nullToAbsent
          ? const Value.absent()
          : Value(dedupKey),
      createdAt: Value(createdAt),
    );
  }

  factory IncomeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncomeData(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<int>(json['amount']),
      category: serializer.fromJson<String>(json['category']),
      date: serializer.fromJson<DateTime>(json['date']),
      description: serializer.fromJson<String?>(json['description']),
      incomeType: serializer.fromJson<String>(json['incomeType']),
      status: serializer.fromJson<String>(json['status']),
      dedupKey: serializer.fromJson<String?>(json['dedupKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<int>(amount),
      'category': serializer.toJson<String>(category),
      'date': serializer.toJson<DateTime>(date),
      'description': serializer.toJson<String?>(description),
      'incomeType': serializer.toJson<String>(incomeType),
      'status': serializer.toJson<String>(status),
      'dedupKey': serializer.toJson<String?>(dedupKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  IncomeData copyWith({
    int? id,
    String? title,
    int? amount,
    String? category,
    DateTime? date,
    Value<String?> description = const Value.absent(),
    String? incomeType,
    String? status,
    Value<String?> dedupKey = const Value.absent(),
    DateTime? createdAt,
  }) => IncomeData(
    id: id ?? this.id,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    date: date ?? this.date,
    description: description.present ? description.value : this.description,
    incomeType: incomeType ?? this.incomeType,
    status: status ?? this.status,
    dedupKey: dedupKey.present ? dedupKey.value : this.dedupKey,
    createdAt: createdAt ?? this.createdAt,
  );
  IncomeData copyWithCompanion(IncomeCompanion data) {
    return IncomeData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      category: data.category.present ? data.category.value : this.category,
      date: data.date.present ? data.date.value : this.date,
      description: data.description.present
          ? data.description.value
          : this.description,
      incomeType: data.incomeType.present
          ? data.incomeType.value
          : this.incomeType,
      status: data.status.present ? data.status.value : this.status,
      dedupKey: data.dedupKey.present ? data.dedupKey.value : this.dedupKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncomeData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('incomeType: $incomeType, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    amount,
    category,
    date,
    description,
    incomeType,
    status,
    dedupKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncomeData &&
          other.id == this.id &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.category == this.category &&
          other.date == this.date &&
          other.description == this.description &&
          other.incomeType == this.incomeType &&
          other.status == this.status &&
          other.dedupKey == this.dedupKey &&
          other.createdAt == this.createdAt);
}

class IncomeCompanion extends UpdateCompanion<IncomeData> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> amount;
  final Value<String> category;
  final Value<DateTime> date;
  final Value<String?> description;
  final Value<String> incomeType;
  final Value<String> status;
  final Value<String?> dedupKey;
  final Value<DateTime> createdAt;
  const IncomeCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.category = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.incomeType = const Value.absent(),
    this.status = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  IncomeCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int amount,
    required String category,
    required DateTime date,
    this.description = const Value.absent(),
    required String incomeType,
    this.status = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       amount = Value(amount),
       category = Value(category),
       date = Value(date),
       incomeType = Value(incomeType);
  static Insertable<IncomeData> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? amount,
    Expression<String>? category,
    Expression<DateTime>? date,
    Expression<String>? description,
    Expression<String>? incomeType,
    Expression<String>? status,
    Expression<String>? dedupKey,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (category != null) 'category': category,
      if (date != null) 'date': date,
      if (description != null) 'description': description,
      if (incomeType != null) 'income_type': incomeType,
      if (status != null) 'status': status,
      if (dedupKey != null) 'dedup_key': dedupKey,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  IncomeCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? amount,
    Value<String>? category,
    Value<DateTime>? date,
    Value<String?>? description,
    Value<String>? incomeType,
    Value<String>? status,
    Value<String?>? dedupKey,
    Value<DateTime>? createdAt,
  }) {
    return IncomeCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      incomeType: incomeType ?? this.incomeType,
      status: status ?? this.status,
      dedupKey: dedupKey ?? this.dedupKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (incomeType.present) {
      map['income_type'] = Variable<String>(incomeType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dedupKey.present) {
      map['dedup_key'] = Variable<String>(dedupKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomeCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('incomeType: $incomeType, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryTypeMeta = const VerificationMeta(
    'categoryType',
  );
  @override
  late final GeneratedColumn<String> categoryType = GeneratedColumn<String>(
    'category_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('expense'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#3B82F6'),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('receipt'),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryType,
    color,
    icon,
    isDefault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_type')) {
      context.handle(
        _categoryTypeMeta,
        categoryType.isAcceptableOrUnknown(
          data['category_type']!,
          _categoryTypeMeta,
        ),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_type'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategory extends DataClass implements Insertable<ExpenseCategory> {
  final int id;
  final String name;
  final String categoryType;
  final String color;
  final String icon;
  final bool isDefault;
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.categoryType,
    required this.color,
    required this.icon,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['category_type'] = Variable<String>(categoryType);
    map['color'] = Variable<String>(color);
    map['icon'] = Variable<String>(icon);
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      categoryType: Value(categoryType),
      color: Value(color),
      icon: Value(icon),
      isDefault: Value(isDefault),
    );
  }

  factory ExpenseCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryType: serializer.fromJson<String>(json['categoryType']),
      color: serializer.fromJson<String>(json['color']),
      icon: serializer.fromJson<String>(json['icon']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'categoryType': serializer.toJson<String>(categoryType),
      'color': serializer.toJson<String>(color),
      'icon': serializer.toJson<String>(icon),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  ExpenseCategory copyWith({
    int? id,
    String? name,
    String? categoryType,
    String? color,
    String? icon,
    bool? isDefault,
  }) => ExpenseCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryType: categoryType ?? this.categoryType,
    color: color ?? this.color,
    icon: icon ?? this.icon,
    isDefault: isDefault ?? this.isDefault,
  );
  ExpenseCategory copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryType: data.categoryType.present
          ? data.categoryType.value
          : this.categoryType,
      color: data.color.present ? data.color.value : this.color,
      icon: data.icon.present ? data.icon.value : this.icon,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryType: $categoryType, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, categoryType, color, icon, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryType == this.categoryType &&
          other.color == this.color &&
          other.icon == this.icon &&
          other.isDefault == this.isDefault);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategory> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> categoryType;
  final Value<String> color;
  final Value<String> icon;
  final Value<bool> isDefault;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryType = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.categoryType = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.isDefault = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ExpenseCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? categoryType,
    Expression<String>? color,
    Expression<String>? icon,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryType != null) 'category_type': categoryType,
      if (color != null) 'color': color,
      if (icon != null) 'icon': icon,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  ExpenseCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? categoryType,
    Value<String>? color,
    Value<String>? icon,
    Value<bool>? isDefault,
  }) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryType: categoryType ?? this.categoryType,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryType.present) {
      map['category_type'] = Variable<String>(categoryType.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryType: $categoryType, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRecurringMeta = const VerificationMeta(
    'isRecurring',
  );
  @override
  late final GeneratedColumn<bool> isRecurring = GeneratedColumn<bool>(
    'is_recurring',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_recurring" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dedupKeyMeta = const VerificationMeta(
    'dedupKey',
  );
  @override
  late final GeneratedColumn<String> dedupKey = GeneratedColumn<String>(
    'dedup_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    amount,
    categoryId,
    date,
    paymentMethod,
    description,
    isRecurring,
    dedupKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Expense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentMethodMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_recurring')) {
      context.handle(
        _isRecurringMeta,
        isRecurring.isAcceptableOrUnknown(
          data['is_recurring']!,
          _isRecurringMeta,
        ),
      );
    }
    if (data.containsKey('dedup_key')) {
      context.handle(
        _dedupKeyMeta,
        dedupKey.isAcceptableOrUnknown(data['dedup_key']!, _dedupKeyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isRecurring: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_recurring'],
      )!,
      dedupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_key'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class Expense extends DataClass implements Insertable<Expense> {
  final int id;
  final String title;
  final int amount;
  final int categoryId;
  final DateTime date;
  final String paymentMethod;
  final String? description;
  final bool isRecurring;
  final String? dedupKey;
  final DateTime createdAt;
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.paymentMethod,
    this.description,
    required this.isRecurring,
    this.dedupKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<int>(categoryId);
    map['date'] = Variable<DateTime>(date);
    map['payment_method'] = Variable<String>(paymentMethod);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_recurring'] = Variable<bool>(isRecurring);
    if (!nullToAbsent || dedupKey != null) {
      map['dedup_key'] = Variable<String>(dedupKey);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      title: Value(title),
      amount: Value(amount),
      categoryId: Value(categoryId),
      date: Value(date),
      paymentMethod: Value(paymentMethod),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isRecurring: Value(isRecurring),
      dedupKey: dedupKey == null && nullToAbsent
          ? const Value.absent()
          : Value(dedupKey),
      createdAt: Value(createdAt),
    );
  }

  factory Expense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      date: serializer.fromJson<DateTime>(json['date']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      description: serializer.fromJson<String?>(json['description']),
      isRecurring: serializer.fromJson<bool>(json['isRecurring']),
      dedupKey: serializer.fromJson<String?>(json['dedupKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<int>(categoryId),
      'date': serializer.toJson<DateTime>(date),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'description': serializer.toJson<String?>(description),
      'isRecurring': serializer.toJson<bool>(isRecurring),
      'dedupKey': serializer.toJson<String?>(dedupKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Expense copyWith({
    int? id,
    String? title,
    int? amount,
    int? categoryId,
    DateTime? date,
    String? paymentMethod,
    Value<String?> description = const Value.absent(),
    bool? isRecurring,
    Value<String?> dedupKey = const Value.absent(),
    DateTime? createdAt,
  }) => Expense(
    id: id ?? this.id,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    date: date ?? this.date,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    description: description.present ? description.value : this.description,
    isRecurring: isRecurring ?? this.isRecurring,
    dedupKey: dedupKey.present ? dedupKey.value : this.dedupKey,
    createdAt: createdAt ?? this.createdAt,
  );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      date: data.date.present ? data.date.value : this.date,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      description: data.description.present
          ? data.description.value
          : this.description,
      isRecurring: data.isRecurring.present
          ? data.isRecurring.value
          : this.isRecurring,
      dedupKey: data.dedupKey.present ? data.dedupKey.value : this.dedupKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('description: $description, ')
          ..write('isRecurring: $isRecurring, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    amount,
    categoryId,
    date,
    paymentMethod,
    description,
    isRecurring,
    dedupKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.date == this.date &&
          other.paymentMethod == this.paymentMethod &&
          other.description == this.description &&
          other.isRecurring == this.isRecurring &&
          other.dedupKey == this.dedupKey &&
          other.createdAt == this.createdAt);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> amount;
  final Value<int> categoryId;
  final Value<DateTime> date;
  final Value<String> paymentMethod;
  final Value<String?> description;
  final Value<bool> isRecurring;
  final Value<String?> dedupKey;
  final Value<DateTime> createdAt;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.description = const Value.absent(),
    this.isRecurring = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String paymentMethod,
    this.description = const Value.absent(),
    this.isRecurring = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       amount = Value(amount),
       categoryId = Value(categoryId),
       date = Value(date),
       paymentMethod = Value(paymentMethod);
  static Insertable<Expense> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? amount,
    Expression<int>? categoryId,
    Expression<DateTime>? date,
    Expression<String>? paymentMethod,
    Expression<String>? description,
    Expression<bool>? isRecurring,
    Expression<String>? dedupKey,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (date != null) 'date': date,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (description != null) 'description': description,
      if (isRecurring != null) 'is_recurring': isRecurring,
      if (dedupKey != null) 'dedup_key': dedupKey,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExpensesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? amount,
    Value<int>? categoryId,
    Value<DateTime>? date,
    Value<String>? paymentMethod,
    Value<String?>? description,
    Value<bool>? isRecurring,
    Value<String?>? dedupKey,
    Value<DateTime>? createdAt,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      isRecurring: isRecurring ?? this.isRecurring,
      dedupKey: dedupKey ?? this.dedupKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isRecurring.present) {
      map['is_recurring'] = Variable<bool>(isRecurring.value);
    }
    if (dedupKey.present) {
      map['dedup_key'] = Variable<String>(dedupKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('description: $description, ')
          ..write('isRecurring: $isRecurring, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SavingsGoalsTable extends SavingsGoals
    with TableInfo<$SavingsGoalsTable, SavingsGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
    'target_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentAmountMeta = const VerificationMeta(
    'currentAmount',
  );
  @override
  late final GeneratedColumn<int> currentAmount = GeneratedColumn<int>(
    'current_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    targetAmount,
    currentAmount,
    targetDate,
    status,
    isCompleted,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('current_amount')) {
      context.handle(
        _currentAmountMeta,
        currentAmount.isAcceptableOrUnknown(
          data['current_amount']!,
          _currentAmountMeta,
        ),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount'],
      )!,
      currentAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_amount'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavingsGoalsTable createAlias(String alias) {
    return $SavingsGoalsTable(attachedDatabase, alias);
  }
}

class SavingsGoal extends DataClass implements Insertable<SavingsGoal> {
  final int id;
  final String title;
  final int targetAmount;
  final int currentAmount;
  final DateTime? targetDate;
  final String status;
  final bool isCompleted;
  final DateTime createdAt;
  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    this.targetDate,
    required this.status,
    required this.isCompleted,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['target_amount'] = Variable<int>(targetAmount);
    map['current_amount'] = Variable<int>(currentAmount);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<DateTime>(targetDate);
    }
    map['status'] = Variable<String>(status);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavingsGoalsCompanion toCompanion(bool nullToAbsent) {
    return SavingsGoalsCompanion(
      id: Value(id),
      title: Value(title),
      targetAmount: Value(targetAmount),
      currentAmount: Value(currentAmount),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      status: Value(status),
      isCompleted: Value(isCompleted),
      createdAt: Value(createdAt),
    );
  }

  factory SavingsGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsGoal(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      currentAmount: serializer.fromJson<int>(json['currentAmount']),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
      status: serializer.fromJson<String>(json['status']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'currentAmount': serializer.toJson<int>(currentAmount),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
      'status': serializer.toJson<String>(status),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavingsGoal copyWith({
    int? id,
    String? title,
    int? targetAmount,
    int? currentAmount,
    Value<DateTime?> targetDate = const Value.absent(),
    String? status,
    bool? isCompleted,
    DateTime? createdAt,
  }) => SavingsGoal(
    id: id ?? this.id,
    title: title ?? this.title,
    targetAmount: targetAmount ?? this.targetAmount,
    currentAmount: currentAmount ?? this.currentAmount,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    status: status ?? this.status,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt ?? this.createdAt,
  );
  SavingsGoal copyWithCompanion(SavingsGoalsCompanion data) {
    return SavingsGoal(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      currentAmount: data.currentAmount.present
          ? data.currentAmount.value
          : this.currentAmount,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      status: data.status.present ? data.status.value : this.status,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoal(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentAmount: $currentAmount, ')
          ..write('targetDate: $targetDate, ')
          ..write('status: $status, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    targetAmount,
    currentAmount,
    targetDate,
    status,
    isCompleted,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsGoal &&
          other.id == this.id &&
          other.title == this.title &&
          other.targetAmount == this.targetAmount &&
          other.currentAmount == this.currentAmount &&
          other.targetDate == this.targetDate &&
          other.status == this.status &&
          other.isCompleted == this.isCompleted &&
          other.createdAt == this.createdAt);
}

class SavingsGoalsCompanion extends UpdateCompanion<SavingsGoal> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> targetAmount;
  final Value<int> currentAmount;
  final Value<DateTime?> targetDate;
  final Value<String> status;
  final Value<bool> isCompleted;
  final Value<DateTime> createdAt;
  const SavingsGoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.currentAmount = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.status = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SavingsGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int targetAmount,
    this.currentAmount = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.status = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       targetAmount = Value(targetAmount);
  static Insertable<SavingsGoal> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? targetAmount,
    Expression<int>? currentAmount,
    Expression<DateTime>? targetDate,
    Expression<String>? status,
    Expression<bool>? isCompleted,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (currentAmount != null) 'current_amount': currentAmount,
      if (targetDate != null) 'target_date': targetDate,
      if (status != null) 'status': status,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SavingsGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? targetAmount,
    Value<int>? currentAmount,
    Value<DateTime?>? targetDate,
    Value<String>? status,
    Value<bool>? isCompleted,
    Value<DateTime>? createdAt,
  }) {
    return SavingsGoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      status: status ?? this.status,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (currentAmount.present) {
      map['current_amount'] = Variable<int>(currentAmount.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentAmount: $currentAmount, ')
          ..write('targetDate: $targetDate, ')
          ..write('status: $status, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SavingsTable extends Savings with TableInfo<$SavingsTable, Saving> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savingsTypeMeta = const VerificationMeta(
    'savingsType',
  );
  @override
  late final GeneratedColumn<String> savingsType = GeneratedColumn<String>(
    'savings_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES savings_goals (id)',
    ),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    date,
    savingsType,
    goalId,
    description,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Saving> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('savings_type')) {
      context.handle(
        _savingsTypeMeta,
        savingsType.isAcceptableOrUnknown(
          data['savings_type']!,
          _savingsTypeMeta,
        ),
      );
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Saving map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Saving(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      savingsType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}savings_type'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavingsTable createAlias(String alias) {
    return $SavingsTable(attachedDatabase, alias);
  }
}

class Saving extends DataClass implements Insertable<Saving> {
  final int id;
  final int amount;
  final DateTime date;
  final String savingsType;
  final int? goalId;
  final String? description;
  final DateTime createdAt;
  const Saving({
    required this.id,
    required this.amount,
    required this.date,
    required this.savingsType,
    this.goalId,
    this.description,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    map['savings_type'] = Variable<String>(savingsType);
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<int>(goalId);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavingsCompanion toCompanion(bool nullToAbsent) {
    return SavingsCompanion(
      id: Value(id),
      amount: Value(amount),
      date: Value(date),
      savingsType: Value(savingsType),
      goalId: goalId == null && nullToAbsent
          ? const Value.absent()
          : Value(goalId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      createdAt: Value(createdAt),
    );
  }

  factory Saving.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Saving(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      savingsType: serializer.fromJson<String>(json['savingsType']),
      goalId: serializer.fromJson<int?>(json['goalId']),
      description: serializer.fromJson<String?>(json['description']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'savingsType': serializer.toJson<String>(savingsType),
      'goalId': serializer.toJson<int?>(goalId),
      'description': serializer.toJson<String?>(description),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Saving copyWith({
    int? id,
    int? amount,
    DateTime? date,
    String? savingsType,
    Value<int?> goalId = const Value.absent(),
    Value<String?> description = const Value.absent(),
    DateTime? createdAt,
  }) => Saving(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    savingsType: savingsType ?? this.savingsType,
    goalId: goalId.present ? goalId.value : this.goalId,
    description: description.present ? description.value : this.description,
    createdAt: createdAt ?? this.createdAt,
  );
  Saving copyWithCompanion(SavingsCompanion data) {
    return Saving(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      savingsType: data.savingsType.present
          ? data.savingsType.value
          : this.savingsType,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Saving(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('savingsType: $savingsType, ')
          ..write('goalId: $goalId, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    date,
    savingsType,
    goalId,
    description,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Saving &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.savingsType == this.savingsType &&
          other.goalId == this.goalId &&
          other.description == this.description &&
          other.createdAt == this.createdAt);
}

class SavingsCompanion extends UpdateCompanion<Saving> {
  final Value<int> id;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<String> savingsType;
  final Value<int?> goalId;
  final Value<String?> description;
  final Value<DateTime> createdAt;
  const SavingsCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.savingsType = const Value.absent(),
    this.goalId = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SavingsCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required DateTime date,
    this.savingsType = const Value.absent(),
    this.goalId = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : amount = Value(amount),
       date = Value(date);
  static Insertable<Saving> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<String>? savingsType,
    Expression<int>? goalId,
    Expression<String>? description,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (savingsType != null) 'savings_type': savingsType,
      if (goalId != null) 'goal_id': goalId,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SavingsCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<String>? savingsType,
    Value<int?>? goalId,
    Value<String?>? description,
    Value<DateTime>? createdAt,
  }) {
    return SavingsCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      savingsType: savingsType ?? this.savingsType,
      goalId: goalId ?? this.goalId,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (savingsType.present) {
      map['savings_type'] = Variable<String>(savingsType.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('savingsType: $savingsType, ')
          ..write('goalId: $goalId, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (id)',
    ),
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _allocatedAmountMeta = const VerificationMeta(
    'allocatedAmount',
  );
  @override
  late final GeneratedColumn<int> allocatedAmount = GeneratedColumn<int>(
    'allocated_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<DateTime> periodStart = GeneratedColumn<DateTime>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<DateTime> periodEnd = GeneratedColumn<DateTime>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    categoryName,
    allocatedAmount,
    periodStart,
    periodEnd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Budget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('allocated_amount')) {
      context.handle(
        _allocatedAmountMeta,
        allocatedAmount.isAcceptableOrUnknown(
          data['allocated_amount']!,
          _allocatedAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allocatedAmountMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      allocatedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}allocated_amount'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_end'],
      )!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class Budget extends DataClass implements Insertable<Budget> {
  final int id;
  final int? categoryId;

  /// Denormalized category name for display and sync payloads.
  final String categoryName;
  final int allocatedAmount;
  final DateTime periodStart;
  final DateTime periodEnd;
  const Budget({
    required this.id,
    this.categoryId,
    required this.categoryName,
    required this.allocatedAmount,
    required this.periodStart,
    required this.periodEnd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['category_name'] = Variable<String>(categoryName);
    map['allocated_amount'] = Variable<int>(allocatedAmount);
    map['period_start'] = Variable<DateTime>(periodStart);
    map['period_end'] = Variable<DateTime>(periodEnd);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categoryName: Value(categoryName),
      allocatedAmount: Value(allocatedAmount),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
    );
  }

  factory Budget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      allocatedAmount: serializer.fromJson<int>(json['allocatedAmount']),
      periodStart: serializer.fromJson<DateTime>(json['periodStart']),
      periodEnd: serializer.fromJson<DateTime>(json['periodEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int?>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'allocatedAmount': serializer.toJson<int>(allocatedAmount),
      'periodStart': serializer.toJson<DateTime>(periodStart),
      'periodEnd': serializer.toJson<DateTime>(periodEnd),
    };
  }

  Budget copyWith({
    int? id,
    Value<int?> categoryId = const Value.absent(),
    String? categoryName,
    int? allocatedAmount,
    DateTime? periodStart,
    DateTime? periodEnd,
  }) => Budget(
    id: id ?? this.id,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    allocatedAmount: allocatedAmount ?? this.allocatedAmount,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
  );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      allocatedAmount: data.allocatedAmount.present
          ? data.allocatedAmount.value
          : this.allocatedAmount,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('allocatedAmount: $allocatedAmount, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    categoryName,
    allocatedAmount,
    periodStart,
    periodEnd,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.allocatedAmount == this.allocatedAmount &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<int> id;
  final Value<int?> categoryId;
  final Value<String> categoryName;
  final Value<int> allocatedAmount;
  final Value<DateTime> periodStart;
  final Value<DateTime> periodEnd;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.allocatedAmount = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
  });
  BudgetsCompanion.insert({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    required int allocatedAmount,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) : allocatedAmount = Value(allocatedAmount),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd);
  static Insertable<Budget> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<String>? categoryName,
    Expression<int>? allocatedAmount,
    Expression<DateTime>? periodStart,
    Expression<DateTime>? periodEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (allocatedAmount != null) 'allocated_amount': allocatedAmount,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
    });
  }

  BudgetsCompanion copyWith({
    Value<int>? id,
    Value<int?>? categoryId,
    Value<String>? categoryName,
    Value<int>? allocatedAmount,
    Value<DateTime>? periodStart,
    Value<DateTime>? periodEnd,
  }) {
    return BudgetsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (allocatedAmount.present) {
      map['allocated_amount'] = Variable<int>(allocatedAmount.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<DateTime>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<DateTime>(periodEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('allocatedAmount: $allocatedAmount, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd')
          ..write(')'))
        .toString();
  }
}

class $FinancialAnalysisTable extends FinancialAnalysis
    with TableInfo<$FinancialAnalysisTable, FinancialAnalysi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialAnalysisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _analysisDateMeta = const VerificationMeta(
    'analysisDate',
  );
  @override
  late final GeneratedColumn<DateTime> analysisDate = GeneratedColumn<DateTime>(
    'analysis_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<DateTime> periodStart = GeneratedColumn<DateTime>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<DateTime> periodEnd = GeneratedColumn<DateTime>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalIncomeMeta = const VerificationMeta(
    'totalIncome',
  );
  @override
  late final GeneratedColumn<int> totalIncome = GeneratedColumn<int>(
    'total_income',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalExpensesMeta = const VerificationMeta(
    'totalExpenses',
  );
  @override
  late final GeneratedColumn<int> totalExpenses = GeneratedColumn<int>(
    'total_expenses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _availableBalanceMeta = const VerificationMeta(
    'availableBalance',
  );
  @override
  late final GeneratedColumn<int> availableBalance = GeneratedColumn<int>(
    'available_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _averageDailySpendingMeta =
      const VerificationMeta('averageDailySpending');
  @override
  late final GeneratedColumn<int> averageDailySpending = GeneratedColumn<int>(
    'average_daily_spending',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _predictedExpensesMeta = const VerificationMeta(
    'predictedExpenses',
  );
  @override
  late final GeneratedColumn<int> predictedExpenses = GeneratedColumn<int>(
    'predicted_expenses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _predictedEndBalanceMeta =
      const VerificationMeta('predictedEndBalance');
  @override
  late final GeneratedColumn<int> predictedEndBalance = GeneratedColumn<int>(
    'predicted_end_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _predictedDepletionDateMeta =
      const VerificationMeta('predictedDepletionDate');
  @override
  late final GeneratedColumn<DateTime> predictedDepletionDate =
      GeneratedColumn<DateTime>(
        'predicted_depletion_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _savingsRecommendationMeta =
      const VerificationMeta('savingsRecommendation');
  @override
  late final GeneratedColumn<String> savingsRecommendation =
      GeneratedColumn<String>(
        'savings_recommendation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _financialRiskLevelMeta =
      const VerificationMeta('financialRiskLevel');
  @override
  late final GeneratedColumn<String> financialRiskLevel =
      GeneratedColumn<String>(
        'financial_risk_level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _analysisSummaryMeta = const VerificationMeta(
    'analysisSummary',
  );
  @override
  late final GeneratedColumn<String> analysisSummary = GeneratedColumn<String>(
    'analysis_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAnalyzedTransactionAtMeta =
      const VerificationMeta('lastAnalyzedTransactionAt');
  @override
  late final GeneratedColumn<DateTime> lastAnalyzedTransactionAt =
      GeneratedColumn<DateTime>(
        'last_analyzed_transaction_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _analysisVersionMeta = const VerificationMeta(
    'analysisVersion',
  );
  @override
  late final GeneratedColumn<int> analysisVersion = GeneratedColumn<int>(
    'analysis_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nextScheduledAnalysisAtMeta =
      const VerificationMeta('nextScheduledAnalysisAt');
  @override
  late final GeneratedColumn<DateTime> nextScheduledAnalysisAt =
      GeneratedColumn<DateTime>(
        'next_scheduled_analysis_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    analysisDate,
    periodStart,
    periodEnd,
    totalIncome,
    totalExpenses,
    availableBalance,
    averageDailySpending,
    predictedExpenses,
    predictedEndBalance,
    predictedDepletionDate,
    savingsRecommendation,
    financialRiskLevel,
    analysisSummary,
    lastAnalyzedTransactionAt,
    analysisVersion,
    nextScheduledAnalysisAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_analysis';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialAnalysi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('analysis_date')) {
      context.handle(
        _analysisDateMeta,
        analysisDate.isAcceptableOrUnknown(
          data['analysis_date']!,
          _analysisDateMeta,
        ),
      );
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('total_income')) {
      context.handle(
        _totalIncomeMeta,
        totalIncome.isAcceptableOrUnknown(
          data['total_income']!,
          _totalIncomeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalIncomeMeta);
    }
    if (data.containsKey('total_expenses')) {
      context.handle(
        _totalExpensesMeta,
        totalExpenses.isAcceptableOrUnknown(
          data['total_expenses']!,
          _totalExpensesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalExpensesMeta);
    }
    if (data.containsKey('available_balance')) {
      context.handle(
        _availableBalanceMeta,
        availableBalance.isAcceptableOrUnknown(
          data['available_balance']!,
          _availableBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_availableBalanceMeta);
    }
    if (data.containsKey('average_daily_spending')) {
      context.handle(
        _averageDailySpendingMeta,
        averageDailySpending.isAcceptableOrUnknown(
          data['average_daily_spending']!,
          _averageDailySpendingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_averageDailySpendingMeta);
    }
    if (data.containsKey('predicted_expenses')) {
      context.handle(
        _predictedExpensesMeta,
        predictedExpenses.isAcceptableOrUnknown(
          data['predicted_expenses']!,
          _predictedExpensesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_predictedExpensesMeta);
    }
    if (data.containsKey('predicted_end_balance')) {
      context.handle(
        _predictedEndBalanceMeta,
        predictedEndBalance.isAcceptableOrUnknown(
          data['predicted_end_balance']!,
          _predictedEndBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_predictedEndBalanceMeta);
    }
    if (data.containsKey('predicted_depletion_date')) {
      context.handle(
        _predictedDepletionDateMeta,
        predictedDepletionDate.isAcceptableOrUnknown(
          data['predicted_depletion_date']!,
          _predictedDepletionDateMeta,
        ),
      );
    }
    if (data.containsKey('savings_recommendation')) {
      context.handle(
        _savingsRecommendationMeta,
        savingsRecommendation.isAcceptableOrUnknown(
          data['savings_recommendation']!,
          _savingsRecommendationMeta,
        ),
      );
    }
    if (data.containsKey('financial_risk_level')) {
      context.handle(
        _financialRiskLevelMeta,
        financialRiskLevel.isAcceptableOrUnknown(
          data['financial_risk_level']!,
          _financialRiskLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_financialRiskLevelMeta);
    }
    if (data.containsKey('analysis_summary')) {
      context.handle(
        _analysisSummaryMeta,
        analysisSummary.isAcceptableOrUnknown(
          data['analysis_summary']!,
          _analysisSummaryMeta,
        ),
      );
    }
    if (data.containsKey('last_analyzed_transaction_at')) {
      context.handle(
        _lastAnalyzedTransactionAtMeta,
        lastAnalyzedTransactionAt.isAcceptableOrUnknown(
          data['last_analyzed_transaction_at']!,
          _lastAnalyzedTransactionAtMeta,
        ),
      );
    }
    if (data.containsKey('analysis_version')) {
      context.handle(
        _analysisVersionMeta,
        analysisVersion.isAcceptableOrUnknown(
          data['analysis_version']!,
          _analysisVersionMeta,
        ),
      );
    }
    if (data.containsKey('next_scheduled_analysis_at')) {
      context.handle(
        _nextScheduledAnalysisAtMeta,
        nextScheduledAnalysisAt.isAcceptableOrUnknown(
          data['next_scheduled_analysis_at']!,
          _nextScheduledAnalysisAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FinancialAnalysi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialAnalysi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      analysisDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}analysis_date'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_end'],
      )!,
      totalIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_income'],
      )!,
      totalExpenses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_expenses'],
      )!,
      availableBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available_balance'],
      )!,
      averageDailySpending: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_daily_spending'],
      )!,
      predictedExpenses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}predicted_expenses'],
      )!,
      predictedEndBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}predicted_end_balance'],
      )!,
      predictedDepletionDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}predicted_depletion_date'],
      ),
      savingsRecommendation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}savings_recommendation'],
      ),
      financialRiskLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}financial_risk_level'],
      )!,
      analysisSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}analysis_summary'],
      ),
      lastAnalyzedTransactionAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_analyzed_transaction_at'],
      ),
      analysisVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}analysis_version'],
      )!,
      nextScheduledAnalysisAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_scheduled_analysis_at'],
      ),
    );
  }

  @override
  $FinancialAnalysisTable createAlias(String alias) {
    return $FinancialAnalysisTable(attachedDatabase, alias);
  }
}

class FinancialAnalysi extends DataClass
    implements Insertable<FinancialAnalysi> {
  final int id;
  final DateTime analysisDate;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int totalIncome;
  final int totalExpenses;
  final int availableBalance;
  final int averageDailySpending;
  final int predictedExpenses;
  final int predictedEndBalance;
  final DateTime? predictedDepletionDate;
  final String? savingsRecommendation;
  final String financialRiskLevel;
  final String? analysisSummary;
  final DateTime? lastAnalyzedTransactionAt;
  final int analysisVersion;
  final DateTime? nextScheduledAnalysisAt;
  const FinancialAnalysi({
    required this.id,
    required this.analysisDate,
    required this.periodStart,
    required this.periodEnd,
    required this.totalIncome,
    required this.totalExpenses,
    required this.availableBalance,
    required this.averageDailySpending,
    required this.predictedExpenses,
    required this.predictedEndBalance,
    this.predictedDepletionDate,
    this.savingsRecommendation,
    required this.financialRiskLevel,
    this.analysisSummary,
    this.lastAnalyzedTransactionAt,
    required this.analysisVersion,
    this.nextScheduledAnalysisAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['analysis_date'] = Variable<DateTime>(analysisDate);
    map['period_start'] = Variable<DateTime>(periodStart);
    map['period_end'] = Variable<DateTime>(periodEnd);
    map['total_income'] = Variable<int>(totalIncome);
    map['total_expenses'] = Variable<int>(totalExpenses);
    map['available_balance'] = Variable<int>(availableBalance);
    map['average_daily_spending'] = Variable<int>(averageDailySpending);
    map['predicted_expenses'] = Variable<int>(predictedExpenses);
    map['predicted_end_balance'] = Variable<int>(predictedEndBalance);
    if (!nullToAbsent || predictedDepletionDate != null) {
      map['predicted_depletion_date'] = Variable<DateTime>(
        predictedDepletionDate,
      );
    }
    if (!nullToAbsent || savingsRecommendation != null) {
      map['savings_recommendation'] = Variable<String>(savingsRecommendation);
    }
    map['financial_risk_level'] = Variable<String>(financialRiskLevel);
    if (!nullToAbsent || analysisSummary != null) {
      map['analysis_summary'] = Variable<String>(analysisSummary);
    }
    if (!nullToAbsent || lastAnalyzedTransactionAt != null) {
      map['last_analyzed_transaction_at'] = Variable<DateTime>(
        lastAnalyzedTransactionAt,
      );
    }
    map['analysis_version'] = Variable<int>(analysisVersion);
    if (!nullToAbsent || nextScheduledAnalysisAt != null) {
      map['next_scheduled_analysis_at'] = Variable<DateTime>(
        nextScheduledAnalysisAt,
      );
    }
    return map;
  }

  FinancialAnalysisCompanion toCompanion(bool nullToAbsent) {
    return FinancialAnalysisCompanion(
      id: Value(id),
      analysisDate: Value(analysisDate),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      totalIncome: Value(totalIncome),
      totalExpenses: Value(totalExpenses),
      availableBalance: Value(availableBalance),
      averageDailySpending: Value(averageDailySpending),
      predictedExpenses: Value(predictedExpenses),
      predictedEndBalance: Value(predictedEndBalance),
      predictedDepletionDate: predictedDepletionDate == null && nullToAbsent
          ? const Value.absent()
          : Value(predictedDepletionDate),
      savingsRecommendation: savingsRecommendation == null && nullToAbsent
          ? const Value.absent()
          : Value(savingsRecommendation),
      financialRiskLevel: Value(financialRiskLevel),
      analysisSummary: analysisSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(analysisSummary),
      lastAnalyzedTransactionAt:
          lastAnalyzedTransactionAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAnalyzedTransactionAt),
      analysisVersion: Value(analysisVersion),
      nextScheduledAnalysisAt: nextScheduledAnalysisAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextScheduledAnalysisAt),
    );
  }

  factory FinancialAnalysi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialAnalysi(
      id: serializer.fromJson<int>(json['id']),
      analysisDate: serializer.fromJson<DateTime>(json['analysisDate']),
      periodStart: serializer.fromJson<DateTime>(json['periodStart']),
      periodEnd: serializer.fromJson<DateTime>(json['periodEnd']),
      totalIncome: serializer.fromJson<int>(json['totalIncome']),
      totalExpenses: serializer.fromJson<int>(json['totalExpenses']),
      availableBalance: serializer.fromJson<int>(json['availableBalance']),
      averageDailySpending: serializer.fromJson<int>(
        json['averageDailySpending'],
      ),
      predictedExpenses: serializer.fromJson<int>(json['predictedExpenses']),
      predictedEndBalance: serializer.fromJson<int>(
        json['predictedEndBalance'],
      ),
      predictedDepletionDate: serializer.fromJson<DateTime?>(
        json['predictedDepletionDate'],
      ),
      savingsRecommendation: serializer.fromJson<String?>(
        json['savingsRecommendation'],
      ),
      financialRiskLevel: serializer.fromJson<String>(
        json['financialRiskLevel'],
      ),
      analysisSummary: serializer.fromJson<String?>(json['analysisSummary']),
      lastAnalyzedTransactionAt: serializer.fromJson<DateTime?>(
        json['lastAnalyzedTransactionAt'],
      ),
      analysisVersion: serializer.fromJson<int>(json['analysisVersion']),
      nextScheduledAnalysisAt: serializer.fromJson<DateTime?>(
        json['nextScheduledAnalysisAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'analysisDate': serializer.toJson<DateTime>(analysisDate),
      'periodStart': serializer.toJson<DateTime>(periodStart),
      'periodEnd': serializer.toJson<DateTime>(periodEnd),
      'totalIncome': serializer.toJson<int>(totalIncome),
      'totalExpenses': serializer.toJson<int>(totalExpenses),
      'availableBalance': serializer.toJson<int>(availableBalance),
      'averageDailySpending': serializer.toJson<int>(averageDailySpending),
      'predictedExpenses': serializer.toJson<int>(predictedExpenses),
      'predictedEndBalance': serializer.toJson<int>(predictedEndBalance),
      'predictedDepletionDate': serializer.toJson<DateTime?>(
        predictedDepletionDate,
      ),
      'savingsRecommendation': serializer.toJson<String?>(
        savingsRecommendation,
      ),
      'financialRiskLevel': serializer.toJson<String>(financialRiskLevel),
      'analysisSummary': serializer.toJson<String?>(analysisSummary),
      'lastAnalyzedTransactionAt': serializer.toJson<DateTime?>(
        lastAnalyzedTransactionAt,
      ),
      'analysisVersion': serializer.toJson<int>(analysisVersion),
      'nextScheduledAnalysisAt': serializer.toJson<DateTime?>(
        nextScheduledAnalysisAt,
      ),
    };
  }

  FinancialAnalysi copyWith({
    int? id,
    DateTime? analysisDate,
    DateTime? periodStart,
    DateTime? periodEnd,
    int? totalIncome,
    int? totalExpenses,
    int? availableBalance,
    int? averageDailySpending,
    int? predictedExpenses,
    int? predictedEndBalance,
    Value<DateTime?> predictedDepletionDate = const Value.absent(),
    Value<String?> savingsRecommendation = const Value.absent(),
    String? financialRiskLevel,
    Value<String?> analysisSummary = const Value.absent(),
    Value<DateTime?> lastAnalyzedTransactionAt = const Value.absent(),
    int? analysisVersion,
    Value<DateTime?> nextScheduledAnalysisAt = const Value.absent(),
  }) => FinancialAnalysi(
    id: id ?? this.id,
    analysisDate: analysisDate ?? this.analysisDate,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    totalIncome: totalIncome ?? this.totalIncome,
    totalExpenses: totalExpenses ?? this.totalExpenses,
    availableBalance: availableBalance ?? this.availableBalance,
    averageDailySpending: averageDailySpending ?? this.averageDailySpending,
    predictedExpenses: predictedExpenses ?? this.predictedExpenses,
    predictedEndBalance: predictedEndBalance ?? this.predictedEndBalance,
    predictedDepletionDate: predictedDepletionDate.present
        ? predictedDepletionDate.value
        : this.predictedDepletionDate,
    savingsRecommendation: savingsRecommendation.present
        ? savingsRecommendation.value
        : this.savingsRecommendation,
    financialRiskLevel: financialRiskLevel ?? this.financialRiskLevel,
    analysisSummary: analysisSummary.present
        ? analysisSummary.value
        : this.analysisSummary,
    lastAnalyzedTransactionAt: lastAnalyzedTransactionAt.present
        ? lastAnalyzedTransactionAt.value
        : this.lastAnalyzedTransactionAt,
    analysisVersion: analysisVersion ?? this.analysisVersion,
    nextScheduledAnalysisAt: nextScheduledAnalysisAt.present
        ? nextScheduledAnalysisAt.value
        : this.nextScheduledAnalysisAt,
  );
  FinancialAnalysi copyWithCompanion(FinancialAnalysisCompanion data) {
    return FinancialAnalysi(
      id: data.id.present ? data.id.value : this.id,
      analysisDate: data.analysisDate.present
          ? data.analysisDate.value
          : this.analysisDate,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      totalIncome: data.totalIncome.present
          ? data.totalIncome.value
          : this.totalIncome,
      totalExpenses: data.totalExpenses.present
          ? data.totalExpenses.value
          : this.totalExpenses,
      availableBalance: data.availableBalance.present
          ? data.availableBalance.value
          : this.availableBalance,
      averageDailySpending: data.averageDailySpending.present
          ? data.averageDailySpending.value
          : this.averageDailySpending,
      predictedExpenses: data.predictedExpenses.present
          ? data.predictedExpenses.value
          : this.predictedExpenses,
      predictedEndBalance: data.predictedEndBalance.present
          ? data.predictedEndBalance.value
          : this.predictedEndBalance,
      predictedDepletionDate: data.predictedDepletionDate.present
          ? data.predictedDepletionDate.value
          : this.predictedDepletionDate,
      savingsRecommendation: data.savingsRecommendation.present
          ? data.savingsRecommendation.value
          : this.savingsRecommendation,
      financialRiskLevel: data.financialRiskLevel.present
          ? data.financialRiskLevel.value
          : this.financialRiskLevel,
      analysisSummary: data.analysisSummary.present
          ? data.analysisSummary.value
          : this.analysisSummary,
      lastAnalyzedTransactionAt: data.lastAnalyzedTransactionAt.present
          ? data.lastAnalyzedTransactionAt.value
          : this.lastAnalyzedTransactionAt,
      analysisVersion: data.analysisVersion.present
          ? data.analysisVersion.value
          : this.analysisVersion,
      nextScheduledAnalysisAt: data.nextScheduledAnalysisAt.present
          ? data.nextScheduledAnalysisAt.value
          : this.nextScheduledAnalysisAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialAnalysi(')
          ..write('id: $id, ')
          ..write('analysisDate: $analysisDate, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpenses: $totalExpenses, ')
          ..write('availableBalance: $availableBalance, ')
          ..write('averageDailySpending: $averageDailySpending, ')
          ..write('predictedExpenses: $predictedExpenses, ')
          ..write('predictedEndBalance: $predictedEndBalance, ')
          ..write('predictedDepletionDate: $predictedDepletionDate, ')
          ..write('savingsRecommendation: $savingsRecommendation, ')
          ..write('financialRiskLevel: $financialRiskLevel, ')
          ..write('analysisSummary: $analysisSummary, ')
          ..write('lastAnalyzedTransactionAt: $lastAnalyzedTransactionAt, ')
          ..write('analysisVersion: $analysisVersion, ')
          ..write('nextScheduledAnalysisAt: $nextScheduledAnalysisAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    analysisDate,
    periodStart,
    periodEnd,
    totalIncome,
    totalExpenses,
    availableBalance,
    averageDailySpending,
    predictedExpenses,
    predictedEndBalance,
    predictedDepletionDate,
    savingsRecommendation,
    financialRiskLevel,
    analysisSummary,
    lastAnalyzedTransactionAt,
    analysisVersion,
    nextScheduledAnalysisAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialAnalysi &&
          other.id == this.id &&
          other.analysisDate == this.analysisDate &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.totalIncome == this.totalIncome &&
          other.totalExpenses == this.totalExpenses &&
          other.availableBalance == this.availableBalance &&
          other.averageDailySpending == this.averageDailySpending &&
          other.predictedExpenses == this.predictedExpenses &&
          other.predictedEndBalance == this.predictedEndBalance &&
          other.predictedDepletionDate == this.predictedDepletionDate &&
          other.savingsRecommendation == this.savingsRecommendation &&
          other.financialRiskLevel == this.financialRiskLevel &&
          other.analysisSummary == this.analysisSummary &&
          other.lastAnalyzedTransactionAt == this.lastAnalyzedTransactionAt &&
          other.analysisVersion == this.analysisVersion &&
          other.nextScheduledAnalysisAt == this.nextScheduledAnalysisAt);
}

class FinancialAnalysisCompanion extends UpdateCompanion<FinancialAnalysi> {
  final Value<int> id;
  final Value<DateTime> analysisDate;
  final Value<DateTime> periodStart;
  final Value<DateTime> periodEnd;
  final Value<int> totalIncome;
  final Value<int> totalExpenses;
  final Value<int> availableBalance;
  final Value<int> averageDailySpending;
  final Value<int> predictedExpenses;
  final Value<int> predictedEndBalance;
  final Value<DateTime?> predictedDepletionDate;
  final Value<String?> savingsRecommendation;
  final Value<String> financialRiskLevel;
  final Value<String?> analysisSummary;
  final Value<DateTime?> lastAnalyzedTransactionAt;
  final Value<int> analysisVersion;
  final Value<DateTime?> nextScheduledAnalysisAt;
  const FinancialAnalysisCompanion({
    this.id = const Value.absent(),
    this.analysisDate = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.totalIncome = const Value.absent(),
    this.totalExpenses = const Value.absent(),
    this.availableBalance = const Value.absent(),
    this.averageDailySpending = const Value.absent(),
    this.predictedExpenses = const Value.absent(),
    this.predictedEndBalance = const Value.absent(),
    this.predictedDepletionDate = const Value.absent(),
    this.savingsRecommendation = const Value.absent(),
    this.financialRiskLevel = const Value.absent(),
    this.analysisSummary = const Value.absent(),
    this.lastAnalyzedTransactionAt = const Value.absent(),
    this.analysisVersion = const Value.absent(),
    this.nextScheduledAnalysisAt = const Value.absent(),
  });
  FinancialAnalysisCompanion.insert({
    this.id = const Value.absent(),
    this.analysisDate = const Value.absent(),
    required DateTime periodStart,
    required DateTime periodEnd,
    required int totalIncome,
    required int totalExpenses,
    required int availableBalance,
    required int averageDailySpending,
    required int predictedExpenses,
    required int predictedEndBalance,
    this.predictedDepletionDate = const Value.absent(),
    this.savingsRecommendation = const Value.absent(),
    required String financialRiskLevel,
    this.analysisSummary = const Value.absent(),
    this.lastAnalyzedTransactionAt = const Value.absent(),
    this.analysisVersion = const Value.absent(),
    this.nextScheduledAnalysisAt = const Value.absent(),
  }) : periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       totalIncome = Value(totalIncome),
       totalExpenses = Value(totalExpenses),
       availableBalance = Value(availableBalance),
       averageDailySpending = Value(averageDailySpending),
       predictedExpenses = Value(predictedExpenses),
       predictedEndBalance = Value(predictedEndBalance),
       financialRiskLevel = Value(financialRiskLevel);
  static Insertable<FinancialAnalysi> custom({
    Expression<int>? id,
    Expression<DateTime>? analysisDate,
    Expression<DateTime>? periodStart,
    Expression<DateTime>? periodEnd,
    Expression<int>? totalIncome,
    Expression<int>? totalExpenses,
    Expression<int>? availableBalance,
    Expression<int>? averageDailySpending,
    Expression<int>? predictedExpenses,
    Expression<int>? predictedEndBalance,
    Expression<DateTime>? predictedDepletionDate,
    Expression<String>? savingsRecommendation,
    Expression<String>? financialRiskLevel,
    Expression<String>? analysisSummary,
    Expression<DateTime>? lastAnalyzedTransactionAt,
    Expression<int>? analysisVersion,
    Expression<DateTime>? nextScheduledAnalysisAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (analysisDate != null) 'analysis_date': analysisDate,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (totalIncome != null) 'total_income': totalIncome,
      if (totalExpenses != null) 'total_expenses': totalExpenses,
      if (availableBalance != null) 'available_balance': availableBalance,
      if (averageDailySpending != null)
        'average_daily_spending': averageDailySpending,
      if (predictedExpenses != null) 'predicted_expenses': predictedExpenses,
      if (predictedEndBalance != null)
        'predicted_end_balance': predictedEndBalance,
      if (predictedDepletionDate != null)
        'predicted_depletion_date': predictedDepletionDate,
      if (savingsRecommendation != null)
        'savings_recommendation': savingsRecommendation,
      if (financialRiskLevel != null)
        'financial_risk_level': financialRiskLevel,
      if (analysisSummary != null) 'analysis_summary': analysisSummary,
      if (lastAnalyzedTransactionAt != null)
        'last_analyzed_transaction_at': lastAnalyzedTransactionAt,
      if (analysisVersion != null) 'analysis_version': analysisVersion,
      if (nextScheduledAnalysisAt != null)
        'next_scheduled_analysis_at': nextScheduledAnalysisAt,
    });
  }

  FinancialAnalysisCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? analysisDate,
    Value<DateTime>? periodStart,
    Value<DateTime>? periodEnd,
    Value<int>? totalIncome,
    Value<int>? totalExpenses,
    Value<int>? availableBalance,
    Value<int>? averageDailySpending,
    Value<int>? predictedExpenses,
    Value<int>? predictedEndBalance,
    Value<DateTime?>? predictedDepletionDate,
    Value<String?>? savingsRecommendation,
    Value<String>? financialRiskLevel,
    Value<String?>? analysisSummary,
    Value<DateTime?>? lastAnalyzedTransactionAt,
    Value<int>? analysisVersion,
    Value<DateTime?>? nextScheduledAnalysisAt,
  }) {
    return FinancialAnalysisCompanion(
      id: id ?? this.id,
      analysisDate: analysisDate ?? this.analysisDate,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      availableBalance: availableBalance ?? this.availableBalance,
      averageDailySpending: averageDailySpending ?? this.averageDailySpending,
      predictedExpenses: predictedExpenses ?? this.predictedExpenses,
      predictedEndBalance: predictedEndBalance ?? this.predictedEndBalance,
      predictedDepletionDate:
          predictedDepletionDate ?? this.predictedDepletionDate,
      savingsRecommendation:
          savingsRecommendation ?? this.savingsRecommendation,
      financialRiskLevel: financialRiskLevel ?? this.financialRiskLevel,
      analysisSummary: analysisSummary ?? this.analysisSummary,
      lastAnalyzedTransactionAt:
          lastAnalyzedTransactionAt ?? this.lastAnalyzedTransactionAt,
      analysisVersion: analysisVersion ?? this.analysisVersion,
      nextScheduledAnalysisAt:
          nextScheduledAnalysisAt ?? this.nextScheduledAnalysisAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (analysisDate.present) {
      map['analysis_date'] = Variable<DateTime>(analysisDate.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<DateTime>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<DateTime>(periodEnd.value);
    }
    if (totalIncome.present) {
      map['total_income'] = Variable<int>(totalIncome.value);
    }
    if (totalExpenses.present) {
      map['total_expenses'] = Variable<int>(totalExpenses.value);
    }
    if (availableBalance.present) {
      map['available_balance'] = Variable<int>(availableBalance.value);
    }
    if (averageDailySpending.present) {
      map['average_daily_spending'] = Variable<int>(averageDailySpending.value);
    }
    if (predictedExpenses.present) {
      map['predicted_expenses'] = Variable<int>(predictedExpenses.value);
    }
    if (predictedEndBalance.present) {
      map['predicted_end_balance'] = Variable<int>(predictedEndBalance.value);
    }
    if (predictedDepletionDate.present) {
      map['predicted_depletion_date'] = Variable<DateTime>(
        predictedDepletionDate.value,
      );
    }
    if (savingsRecommendation.present) {
      map['savings_recommendation'] = Variable<String>(
        savingsRecommendation.value,
      );
    }
    if (financialRiskLevel.present) {
      map['financial_risk_level'] = Variable<String>(financialRiskLevel.value);
    }
    if (analysisSummary.present) {
      map['analysis_summary'] = Variable<String>(analysisSummary.value);
    }
    if (lastAnalyzedTransactionAt.present) {
      map['last_analyzed_transaction_at'] = Variable<DateTime>(
        lastAnalyzedTransactionAt.value,
      );
    }
    if (analysisVersion.present) {
      map['analysis_version'] = Variable<int>(analysisVersion.value);
    }
    if (nextScheduledAnalysisAt.present) {
      map['next_scheduled_analysis_at'] = Variable<DateTime>(
        nextScheduledAnalysisAt.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialAnalysisCompanion(')
          ..write('id: $id, ')
          ..write('analysisDate: $analysisDate, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpenses: $totalExpenses, ')
          ..write('availableBalance: $availableBalance, ')
          ..write('averageDailySpending: $averageDailySpending, ')
          ..write('predictedExpenses: $predictedExpenses, ')
          ..write('predictedEndBalance: $predictedEndBalance, ')
          ..write('predictedDepletionDate: $predictedDepletionDate, ')
          ..write('savingsRecommendation: $savingsRecommendation, ')
          ..write('financialRiskLevel: $financialRiskLevel, ')
          ..write('analysisSummary: $analysisSummary, ')
          ..write('lastAnalyzedTransactionAt: $lastAnalyzedTransactionAt, ')
          ..write('analysisVersion: $analysisVersion, ')
          ..write('nextScheduledAnalysisAt: $nextScheduledAnalysisAt')
          ..write(')'))
        .toString();
  }
}

class $AppNotificationsTable extends AppNotifications
    with TableInfo<$AppNotificationsTable, AppNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationTypeMeta = const VerificationMeta(
    'notificationType',
  );
  @override
  late final GeneratedColumn<String> notificationType = GeneratedColumn<String>(
    'notification_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    message,
    notificationType,
    createdAt,
    isRead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppNotification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('notification_type')) {
      context.handle(
        _notificationTypeMeta,
        notificationType.isAcceptableOrUnknown(
          data['notification_type']!,
          _notificationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationTypeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppNotification(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      notificationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_type'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
    );
  }

  @override
  $AppNotificationsTable createAlias(String alias) {
    return $AppNotificationsTable(attachedDatabase, alias);
  }
}

class AppNotification extends DataClass implements Insertable<AppNotification> {
  final int id;
  final String title;
  final String message;
  final String notificationType;
  final DateTime createdAt;
  final bool isRead;
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.createdAt,
    required this.isRead,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['notification_type'] = Variable<String>(notificationType);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_read'] = Variable<bool>(isRead);
    return map;
  }

  AppNotificationsCompanion toCompanion(bool nullToAbsent) {
    return AppNotificationsCompanion(
      id: Value(id),
      title: Value(title),
      message: Value(message),
      notificationType: Value(notificationType),
      createdAt: Value(createdAt),
      isRead: Value(isRead),
    );
  }

  factory AppNotification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppNotification(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      notificationType: serializer.fromJson<String>(json['notificationType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isRead: serializer.fromJson<bool>(json['isRead']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'notificationType': serializer.toJson<String>(notificationType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isRead': serializer.toJson<bool>(isRead),
    };
  }

  AppNotification copyWith({
    int? id,
    String? title,
    String? message,
    String? notificationType,
    DateTime? createdAt,
    bool? isRead,
  }) => AppNotification(
    id: id ?? this.id,
    title: title ?? this.title,
    message: message ?? this.message,
    notificationType: notificationType ?? this.notificationType,
    createdAt: createdAt ?? this.createdAt,
    isRead: isRead ?? this.isRead,
  );
  AppNotification copyWithCompanion(AppNotificationsCompanion data) {
    return AppNotification(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      notificationType: data.notificationType.present
          ? data.notificationType.value
          : this.notificationType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppNotification(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('notificationType: $notificationType, ')
          ..write('createdAt: $createdAt, ')
          ..write('isRead: $isRead')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, message, notificationType, createdAt, isRead);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppNotification &&
          other.id == this.id &&
          other.title == this.title &&
          other.message == this.message &&
          other.notificationType == this.notificationType &&
          other.createdAt == this.createdAt &&
          other.isRead == this.isRead);
}

class AppNotificationsCompanion extends UpdateCompanion<AppNotification> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> message;
  final Value<String> notificationType;
  final Value<DateTime> createdAt;
  final Value<bool> isRead;
  const AppNotificationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.notificationType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isRead = const Value.absent(),
  });
  AppNotificationsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String message,
    required String notificationType,
    this.createdAt = const Value.absent(),
    this.isRead = const Value.absent(),
  }) : title = Value(title),
       message = Value(message),
       notificationType = Value(notificationType);
  static Insertable<AppNotification> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? message,
    Expression<String>? notificationType,
    Expression<DateTime>? createdAt,
    Expression<bool>? isRead,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (notificationType != null) 'notification_type': notificationType,
      if (createdAt != null) 'created_at': createdAt,
      if (isRead != null) 'is_read': isRead,
    });
  }

  AppNotificationsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? message,
    Value<String>? notificationType,
    Value<DateTime>? createdAt,
    Value<bool>? isRead,
  }) {
    return AppNotificationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      notificationType: notificationType ?? this.notificationType,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (notificationType.present) {
      map['notification_type'] = Variable<String>(notificationType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('notificationType: $notificationType, ')
          ..write('createdAt: $createdAt, ')
          ..write('isRead: $isRead')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ETB'),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _notificationEnabledMeta =
      const VerificationMeta('notificationEnabled');
  @override
  late final GeneratedColumn<bool> notificationEnabled = GeneratedColumn<bool>(
    'notification_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notification_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _warningThresholdMeta = const VerificationMeta(
    'warningThreshold',
  );
  @override
  late final GeneratedColumn<int> warningThreshold = GeneratedColumn<int>(
    'warning_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(70),
  );
  static const VerificationMeta _criticalThresholdMeta = const VerificationMeta(
    'criticalThreshold',
  );
  @override
  late final GeneratedColumn<int> criticalThreshold = GeneratedColumn<int>(
    'critical_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(95),
  );
  static const VerificationMeta _biometricEnabledMeta = const VerificationMeta(
    'biometricEnabled',
  );
  @override
  late final GeneratedColumn<bool> biometricEnabled = GeneratedColumn<bool>(
    'biometric_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("biometric_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cloudAIEnabledMeta = const VerificationMeta(
    'cloudAIEnabled',
  );
  @override
  late final GeneratedColumn<bool> cloudAIEnabled = GeneratedColumn<bool>(
    'cloud_a_i_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cloud_a_i_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _monthlySavingsTargetMeta =
      const VerificationMeta('monthlySavingsTarget');
  @override
  late final GeneratedColumn<int> monthlySavingsTarget = GeneratedColumn<int>(
    'monthly_savings_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quietHoursStartMeta = const VerificationMeta(
    'quietHoursStart',
  );
  @override
  late final GeneratedColumn<int> quietHoursStart = GeneratedColumn<int>(
    'quiet_hours_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quietHoursEndMeta = const VerificationMeta(
    'quietHoursEnd',
  );
  @override
  late final GeneratedColumn<int> quietHoursEnd = GeneratedColumn<int>(
    'quiet_hours_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disabledNotificationCategoriesMeta =
      const VerificationMeta('disabledNotificationCategories');
  @override
  late final GeneratedColumn<String> disabledNotificationCategories =
      GeneratedColumn<String>(
        'disabled_notification_categories',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _smsSyncCheckpointMsMeta =
      const VerificationMeta('smsSyncCheckpointMs');
  @override
  late final GeneratedColumn<int> smsSyncCheckpointMs = GeneratedColumn<int>(
    'sms_sync_checkpoint_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSmsSyncAtMeta = const VerificationMeta(
    'lastSmsSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSmsSyncAt =
      GeneratedColumn<DateTime>(
        'last_sms_sync_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSmsImportedCountMeta =
      const VerificationMeta('lastSmsImportedCount');
  @override
  late final GeneratedColumn<int> lastSmsImportedCount = GeneratedColumn<int>(
    'last_sms_imported_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSmsSkippedCountMeta =
      const VerificationMeta('lastSmsSkippedCount');
  @override
  late final GeneratedColumn<int> lastSmsSkippedCount = GeneratedColumn<int>(
    'last_sms_skipped_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSmsReviewCountMeta =
      const VerificationMeta('lastSmsReviewCount');
  @override
  late final GeneratedColumn<int> lastSmsReviewCount = GeneratedColumn<int>(
    'last_sms_review_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _showAmountsInNotificationsMeta =
      const VerificationMeta('showAmountsInNotifications');
  @override
  late final GeneratedColumn<bool> showAmountsInNotifications =
      GeneratedColumn<bool>(
        'show_amounts_in_notifications',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("show_amounts_in_notifications" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _smsLookbackDaysMeta = const VerificationMeta(
    'smsLookbackDays',
  );
  @override
  late final GeneratedColumn<int> smsLookbackDays = GeneratedColumn<int>(
    'sms_lookback_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _smsPermissionPromptDismissedMeta =
      const VerificationMeta('smsPermissionPromptDismissed');
  @override
  late final GeneratedColumn<bool> smsPermissionPromptDismissed =
      GeneratedColumn<bool>(
        'sms_permission_prompt_dismissed',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sms_permission_prompt_dismissed" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _autoConfirmOutgoingExpensesMeta =
      const VerificationMeta('autoConfirmOutgoingExpenses');
  @override
  late final GeneratedColumn<bool> autoConfirmOutgoingExpenses =
      GeneratedColumn<bool>(
        'auto_confirm_outgoing_expenses',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_confirm_outgoing_expenses" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _autoConfirmIncomingTransactionsMeta =
      const VerificationMeta('autoConfirmIncomingTransactions');
  @override
  late final GeneratedColumn<bool> autoConfirmIncomingTransactions =
      GeneratedColumn<bool>(
        'auto_confirm_incoming_transactions',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_confirm_incoming_transactions" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _autoClassifyInternalTransfersMeta =
      const VerificationMeta('autoClassifyInternalTransfers');
  @override
  late final GeneratedColumn<bool> autoClassifyInternalTransfers =
      GeneratedColumn<bool>(
        'auto_classify_internal_transfers',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_classify_internal_transfers" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _sendUncertainToAttentionMeta =
      const VerificationMeta('sendUncertainToAttention');
  @override
  late final GeneratedColumn<bool> sendUncertainToAttention =
      GeneratedColumn<bool>(
        'send_uncertain_to_attention',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("send_uncertain_to_attention" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _notifyOnAutoConfirmMeta =
      const VerificationMeta('notifyOnAutoConfirm');
  @override
  late final GeneratedColumn<bool> notifyOnAutoConfirm = GeneratedColumn<bool>(
    'notify_on_auto_confirm',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_on_auto_confirm" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notifyOnAttentionMeta = const VerificationMeta(
    'notifyOnAttention',
  );
  @override
  late final GeneratedColumn<bool> notifyOnAttention = GeneratedColumn<bool>(
    'notify_on_attention',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_on_attention" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currency,
    themeMode,
    notificationEnabled,
    warningThreshold,
    criticalThreshold,
    biometricEnabled,
    cloudAIEnabled,
    monthlySavingsTarget,
    quietHoursStart,
    quietHoursEnd,
    disabledNotificationCategories,
    smsSyncCheckpointMs,
    lastSmsSyncAt,
    lastSmsImportedCount,
    lastSmsSkippedCount,
    lastSmsReviewCount,
    showAmountsInNotifications,
    smsLookbackDays,
    smsPermissionPromptDismissed,
    autoConfirmOutgoingExpenses,
    autoConfirmIncomingTransactions,
    autoClassifyInternalTransfers,
    sendUncertainToAttention,
    notifyOnAutoConfirm,
    notifyOnAttention,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('notification_enabled')) {
      context.handle(
        _notificationEnabledMeta,
        notificationEnabled.isAcceptableOrUnknown(
          data['notification_enabled']!,
          _notificationEnabledMeta,
        ),
      );
    }
    if (data.containsKey('warning_threshold')) {
      context.handle(
        _warningThresholdMeta,
        warningThreshold.isAcceptableOrUnknown(
          data['warning_threshold']!,
          _warningThresholdMeta,
        ),
      );
    }
    if (data.containsKey('critical_threshold')) {
      context.handle(
        _criticalThresholdMeta,
        criticalThreshold.isAcceptableOrUnknown(
          data['critical_threshold']!,
          _criticalThresholdMeta,
        ),
      );
    }
    if (data.containsKey('biometric_enabled')) {
      context.handle(
        _biometricEnabledMeta,
        biometricEnabled.isAcceptableOrUnknown(
          data['biometric_enabled']!,
          _biometricEnabledMeta,
        ),
      );
    }
    if (data.containsKey('cloud_a_i_enabled')) {
      context.handle(
        _cloudAIEnabledMeta,
        cloudAIEnabled.isAcceptableOrUnknown(
          data['cloud_a_i_enabled']!,
          _cloudAIEnabledMeta,
        ),
      );
    }
    if (data.containsKey('monthly_savings_target')) {
      context.handle(
        _monthlySavingsTargetMeta,
        monthlySavingsTarget.isAcceptableOrUnknown(
          data['monthly_savings_target']!,
          _monthlySavingsTargetMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_start')) {
      context.handle(
        _quietHoursStartMeta,
        quietHoursStart.isAcceptableOrUnknown(
          data['quiet_hours_start']!,
          _quietHoursStartMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_end')) {
      context.handle(
        _quietHoursEndMeta,
        quietHoursEnd.isAcceptableOrUnknown(
          data['quiet_hours_end']!,
          _quietHoursEndMeta,
        ),
      );
    }
    if (data.containsKey('disabled_notification_categories')) {
      context.handle(
        _disabledNotificationCategoriesMeta,
        disabledNotificationCategories.isAcceptableOrUnknown(
          data['disabled_notification_categories']!,
          _disabledNotificationCategoriesMeta,
        ),
      );
    }
    if (data.containsKey('sms_sync_checkpoint_ms')) {
      context.handle(
        _smsSyncCheckpointMsMeta,
        smsSyncCheckpointMs.isAcceptableOrUnknown(
          data['sms_sync_checkpoint_ms']!,
          _smsSyncCheckpointMsMeta,
        ),
      );
    }
    if (data.containsKey('last_sms_sync_at')) {
      context.handle(
        _lastSmsSyncAtMeta,
        lastSmsSyncAt.isAcceptableOrUnknown(
          data['last_sms_sync_at']!,
          _lastSmsSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('last_sms_imported_count')) {
      context.handle(
        _lastSmsImportedCountMeta,
        lastSmsImportedCount.isAcceptableOrUnknown(
          data['last_sms_imported_count']!,
          _lastSmsImportedCountMeta,
        ),
      );
    }
    if (data.containsKey('last_sms_skipped_count')) {
      context.handle(
        _lastSmsSkippedCountMeta,
        lastSmsSkippedCount.isAcceptableOrUnknown(
          data['last_sms_skipped_count']!,
          _lastSmsSkippedCountMeta,
        ),
      );
    }
    if (data.containsKey('last_sms_review_count')) {
      context.handle(
        _lastSmsReviewCountMeta,
        lastSmsReviewCount.isAcceptableOrUnknown(
          data['last_sms_review_count']!,
          _lastSmsReviewCountMeta,
        ),
      );
    }
    if (data.containsKey('show_amounts_in_notifications')) {
      context.handle(
        _showAmountsInNotificationsMeta,
        showAmountsInNotifications.isAcceptableOrUnknown(
          data['show_amounts_in_notifications']!,
          _showAmountsInNotificationsMeta,
        ),
      );
    }
    if (data.containsKey('sms_lookback_days')) {
      context.handle(
        _smsLookbackDaysMeta,
        smsLookbackDays.isAcceptableOrUnknown(
          data['sms_lookback_days']!,
          _smsLookbackDaysMeta,
        ),
      );
    }
    if (data.containsKey('sms_permission_prompt_dismissed')) {
      context.handle(
        _smsPermissionPromptDismissedMeta,
        smsPermissionPromptDismissed.isAcceptableOrUnknown(
          data['sms_permission_prompt_dismissed']!,
          _smsPermissionPromptDismissedMeta,
        ),
      );
    }
    if (data.containsKey('auto_confirm_outgoing_expenses')) {
      context.handle(
        _autoConfirmOutgoingExpensesMeta,
        autoConfirmOutgoingExpenses.isAcceptableOrUnknown(
          data['auto_confirm_outgoing_expenses']!,
          _autoConfirmOutgoingExpensesMeta,
        ),
      );
    }
    if (data.containsKey('auto_confirm_incoming_transactions')) {
      context.handle(
        _autoConfirmIncomingTransactionsMeta,
        autoConfirmIncomingTransactions.isAcceptableOrUnknown(
          data['auto_confirm_incoming_transactions']!,
          _autoConfirmIncomingTransactionsMeta,
        ),
      );
    }
    if (data.containsKey('auto_classify_internal_transfers')) {
      context.handle(
        _autoClassifyInternalTransfersMeta,
        autoClassifyInternalTransfers.isAcceptableOrUnknown(
          data['auto_classify_internal_transfers']!,
          _autoClassifyInternalTransfersMeta,
        ),
      );
    }
    if (data.containsKey('send_uncertain_to_attention')) {
      context.handle(
        _sendUncertainToAttentionMeta,
        sendUncertainToAttention.isAcceptableOrUnknown(
          data['send_uncertain_to_attention']!,
          _sendUncertainToAttentionMeta,
        ),
      );
    }
    if (data.containsKey('notify_on_auto_confirm')) {
      context.handle(
        _notifyOnAutoConfirmMeta,
        notifyOnAutoConfirm.isAcceptableOrUnknown(
          data['notify_on_auto_confirm']!,
          _notifyOnAutoConfirmMeta,
        ),
      );
    }
    if (data.containsKey('notify_on_attention')) {
      context.handle(
        _notifyOnAttentionMeta,
        notifyOnAttention.isAcceptableOrUnknown(
          data['notify_on_attention']!,
          _notifyOnAttentionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      notificationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_enabled'],
      )!,
      warningThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warning_threshold'],
      )!,
      criticalThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}critical_threshold'],
      )!,
      biometricEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}biometric_enabled'],
      )!,
      cloudAIEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cloud_a_i_enabled'],
      )!,
      monthlySavingsTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_savings_target'],
      )!,
      quietHoursStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_hours_start'],
      ),
      quietHoursEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_hours_end'],
      ),
      disabledNotificationCategories: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disabled_notification_categories'],
      )!,
      smsSyncCheckpointMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sms_sync_checkpoint_ms'],
      )!,
      lastSmsSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sms_sync_at'],
      ),
      lastSmsImportedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sms_imported_count'],
      )!,
      lastSmsSkippedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sms_skipped_count'],
      )!,
      lastSmsReviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sms_review_count'],
      )!,
      showAmountsInNotifications: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_amounts_in_notifications'],
      )!,
      smsLookbackDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sms_lookback_days'],
      )!,
      smsPermissionPromptDismissed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sms_permission_prompt_dismissed'],
      )!,
      autoConfirmOutgoingExpenses: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_confirm_outgoing_expenses'],
      )!,
      autoConfirmIncomingTransactions: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_confirm_incoming_transactions'],
      )!,
      autoClassifyInternalTransfers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_classify_internal_transfers'],
      )!,
      sendUncertainToAttention: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}send_uncertain_to_attention'],
      )!,
      notifyOnAutoConfirm: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_on_auto_confirm'],
      )!,
      notifyOnAttention: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_on_attention'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final int id;
  final String currency;
  final String themeMode;
  final bool notificationEnabled;
  final int warningThreshold;
  final int criticalThreshold;
  final bool biometricEnabled;
  final bool cloudAIEnabled;

  /// Monthly savings target in minor units (e.g. cents).
  final int monthlySavingsTarget;
  final int? quietHoursStart;
  final int? quietHoursEnd;
  final String disabledNotificationCategories;

  /// Epoch ms of the latest SMS message successfully processed during inbox sync.
  final int smsSyncCheckpointMs;
  final DateTime? lastSmsSyncAt;
  final int lastSmsImportedCount;
  final int lastSmsSkippedCount;
  final int lastSmsReviewCount;

  /// Whether local notifications may include exact monetary amounts (off by default for lock-screen privacy).
  final bool showAmountsInNotifications;
  final int smsLookbackDays;
  final bool smsPermissionPromptDismissed;
  final bool autoConfirmOutgoingExpenses;
  final bool autoConfirmIncomingTransactions;
  final bool autoClassifyInternalTransfers;
  final bool sendUncertainToAttention;
  final bool notifyOnAutoConfirm;
  final bool notifyOnAttention;
  const Setting({
    required this.id,
    required this.currency,
    required this.themeMode,
    required this.notificationEnabled,
    required this.warningThreshold,
    required this.criticalThreshold,
    required this.biometricEnabled,
    required this.cloudAIEnabled,
    required this.monthlySavingsTarget,
    this.quietHoursStart,
    this.quietHoursEnd,
    required this.disabledNotificationCategories,
    required this.smsSyncCheckpointMs,
    this.lastSmsSyncAt,
    required this.lastSmsImportedCount,
    required this.lastSmsSkippedCount,
    required this.lastSmsReviewCount,
    required this.showAmountsInNotifications,
    required this.smsLookbackDays,
    required this.smsPermissionPromptDismissed,
    required this.autoConfirmOutgoingExpenses,
    required this.autoConfirmIncomingTransactions,
    required this.autoClassifyInternalTransfers,
    required this.sendUncertainToAttention,
    required this.notifyOnAutoConfirm,
    required this.notifyOnAttention,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['currency'] = Variable<String>(currency);
    map['theme_mode'] = Variable<String>(themeMode);
    map['notification_enabled'] = Variable<bool>(notificationEnabled);
    map['warning_threshold'] = Variable<int>(warningThreshold);
    map['critical_threshold'] = Variable<int>(criticalThreshold);
    map['biometric_enabled'] = Variable<bool>(biometricEnabled);
    map['cloud_a_i_enabled'] = Variable<bool>(cloudAIEnabled);
    map['monthly_savings_target'] = Variable<int>(monthlySavingsTarget);
    if (!nullToAbsent || quietHoursStart != null) {
      map['quiet_hours_start'] = Variable<int>(quietHoursStart);
    }
    if (!nullToAbsent || quietHoursEnd != null) {
      map['quiet_hours_end'] = Variable<int>(quietHoursEnd);
    }
    map['disabled_notification_categories'] = Variable<String>(
      disabledNotificationCategories,
    );
    map['sms_sync_checkpoint_ms'] = Variable<int>(smsSyncCheckpointMs);
    if (!nullToAbsent || lastSmsSyncAt != null) {
      map['last_sms_sync_at'] = Variable<DateTime>(lastSmsSyncAt);
    }
    map['last_sms_imported_count'] = Variable<int>(lastSmsImportedCount);
    map['last_sms_skipped_count'] = Variable<int>(lastSmsSkippedCount);
    map['last_sms_review_count'] = Variable<int>(lastSmsReviewCount);
    map['show_amounts_in_notifications'] = Variable<bool>(
      showAmountsInNotifications,
    );
    map['sms_lookback_days'] = Variable<int>(smsLookbackDays);
    map['sms_permission_prompt_dismissed'] = Variable<bool>(
      smsPermissionPromptDismissed,
    );
    map['auto_confirm_outgoing_expenses'] = Variable<bool>(
      autoConfirmOutgoingExpenses,
    );
    map['auto_confirm_incoming_transactions'] = Variable<bool>(
      autoConfirmIncomingTransactions,
    );
    map['auto_classify_internal_transfers'] = Variable<bool>(
      autoClassifyInternalTransfers,
    );
    map['send_uncertain_to_attention'] = Variable<bool>(
      sendUncertainToAttention,
    );
    map['notify_on_auto_confirm'] = Variable<bool>(notifyOnAutoConfirm);
    map['notify_on_attention'] = Variable<bool>(notifyOnAttention);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      currency: Value(currency),
      themeMode: Value(themeMode),
      notificationEnabled: Value(notificationEnabled),
      warningThreshold: Value(warningThreshold),
      criticalThreshold: Value(criticalThreshold),
      biometricEnabled: Value(biometricEnabled),
      cloudAIEnabled: Value(cloudAIEnabled),
      monthlySavingsTarget: Value(monthlySavingsTarget),
      quietHoursStart: quietHoursStart == null && nullToAbsent
          ? const Value.absent()
          : Value(quietHoursStart),
      quietHoursEnd: quietHoursEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(quietHoursEnd),
      disabledNotificationCategories: Value(disabledNotificationCategories),
      smsSyncCheckpointMs: Value(smsSyncCheckpointMs),
      lastSmsSyncAt: lastSmsSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSmsSyncAt),
      lastSmsImportedCount: Value(lastSmsImportedCount),
      lastSmsSkippedCount: Value(lastSmsSkippedCount),
      lastSmsReviewCount: Value(lastSmsReviewCount),
      showAmountsInNotifications: Value(showAmountsInNotifications),
      smsLookbackDays: Value(smsLookbackDays),
      smsPermissionPromptDismissed: Value(smsPermissionPromptDismissed),
      autoConfirmOutgoingExpenses: Value(autoConfirmOutgoingExpenses),
      autoConfirmIncomingTransactions: Value(autoConfirmIncomingTransactions),
      autoClassifyInternalTransfers: Value(autoClassifyInternalTransfers),
      sendUncertainToAttention: Value(sendUncertainToAttention),
      notifyOnAutoConfirm: Value(notifyOnAutoConfirm),
      notifyOnAttention: Value(notifyOnAttention),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      id: serializer.fromJson<int>(json['id']),
      currency: serializer.fromJson<String>(json['currency']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      notificationEnabled: serializer.fromJson<bool>(
        json['notificationEnabled'],
      ),
      warningThreshold: serializer.fromJson<int>(json['warningThreshold']),
      criticalThreshold: serializer.fromJson<int>(json['criticalThreshold']),
      biometricEnabled: serializer.fromJson<bool>(json['biometricEnabled']),
      cloudAIEnabled: serializer.fromJson<bool>(json['cloudAIEnabled']),
      monthlySavingsTarget: serializer.fromJson<int>(
        json['monthlySavingsTarget'],
      ),
      quietHoursStart: serializer.fromJson<int?>(json['quietHoursStart']),
      quietHoursEnd: serializer.fromJson<int?>(json['quietHoursEnd']),
      disabledNotificationCategories: serializer.fromJson<String>(
        json['disabledNotificationCategories'],
      ),
      smsSyncCheckpointMs: serializer.fromJson<int>(
        json['smsSyncCheckpointMs'],
      ),
      lastSmsSyncAt: serializer.fromJson<DateTime?>(json['lastSmsSyncAt']),
      lastSmsImportedCount: serializer.fromJson<int>(
        json['lastSmsImportedCount'],
      ),
      lastSmsSkippedCount: serializer.fromJson<int>(
        json['lastSmsSkippedCount'],
      ),
      lastSmsReviewCount: serializer.fromJson<int>(json['lastSmsReviewCount']),
      showAmountsInNotifications: serializer.fromJson<bool>(
        json['showAmountsInNotifications'],
      ),
      smsLookbackDays: serializer.fromJson<int>(json['smsLookbackDays']),
      smsPermissionPromptDismissed: serializer.fromJson<bool>(
        json['smsPermissionPromptDismissed'],
      ),
      autoConfirmOutgoingExpenses: serializer.fromJson<bool>(
        json['autoConfirmOutgoingExpenses'],
      ),
      autoConfirmIncomingTransactions: serializer.fromJson<bool>(
        json['autoConfirmIncomingTransactions'],
      ),
      autoClassifyInternalTransfers: serializer.fromJson<bool>(
        json['autoClassifyInternalTransfers'],
      ),
      sendUncertainToAttention: serializer.fromJson<bool>(
        json['sendUncertainToAttention'],
      ),
      notifyOnAutoConfirm: serializer.fromJson<bool>(
        json['notifyOnAutoConfirm'],
      ),
      notifyOnAttention: serializer.fromJson<bool>(json['notifyOnAttention']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currency': serializer.toJson<String>(currency),
      'themeMode': serializer.toJson<String>(themeMode),
      'notificationEnabled': serializer.toJson<bool>(notificationEnabled),
      'warningThreshold': serializer.toJson<int>(warningThreshold),
      'criticalThreshold': serializer.toJson<int>(criticalThreshold),
      'biometricEnabled': serializer.toJson<bool>(biometricEnabled),
      'cloudAIEnabled': serializer.toJson<bool>(cloudAIEnabled),
      'monthlySavingsTarget': serializer.toJson<int>(monthlySavingsTarget),
      'quietHoursStart': serializer.toJson<int?>(quietHoursStart),
      'quietHoursEnd': serializer.toJson<int?>(quietHoursEnd),
      'disabledNotificationCategories': serializer.toJson<String>(
        disabledNotificationCategories,
      ),
      'smsSyncCheckpointMs': serializer.toJson<int>(smsSyncCheckpointMs),
      'lastSmsSyncAt': serializer.toJson<DateTime?>(lastSmsSyncAt),
      'lastSmsImportedCount': serializer.toJson<int>(lastSmsImportedCount),
      'lastSmsSkippedCount': serializer.toJson<int>(lastSmsSkippedCount),
      'lastSmsReviewCount': serializer.toJson<int>(lastSmsReviewCount),
      'showAmountsInNotifications': serializer.toJson<bool>(
        showAmountsInNotifications,
      ),
      'smsLookbackDays': serializer.toJson<int>(smsLookbackDays),
      'smsPermissionPromptDismissed': serializer.toJson<bool>(
        smsPermissionPromptDismissed,
      ),
      'autoConfirmOutgoingExpenses': serializer.toJson<bool>(
        autoConfirmOutgoingExpenses,
      ),
      'autoConfirmIncomingTransactions': serializer.toJson<bool>(
        autoConfirmIncomingTransactions,
      ),
      'autoClassifyInternalTransfers': serializer.toJson<bool>(
        autoClassifyInternalTransfers,
      ),
      'sendUncertainToAttention': serializer.toJson<bool>(
        sendUncertainToAttention,
      ),
      'notifyOnAutoConfirm': serializer.toJson<bool>(notifyOnAutoConfirm),
      'notifyOnAttention': serializer.toJson<bool>(notifyOnAttention),
    };
  }

  Setting copyWith({
    int? id,
    String? currency,
    String? themeMode,
    bool? notificationEnabled,
    int? warningThreshold,
    int? criticalThreshold,
    bool? biometricEnabled,
    bool? cloudAIEnabled,
    int? monthlySavingsTarget,
    Value<int?> quietHoursStart = const Value.absent(),
    Value<int?> quietHoursEnd = const Value.absent(),
    String? disabledNotificationCategories,
    int? smsSyncCheckpointMs,
    Value<DateTime?> lastSmsSyncAt = const Value.absent(),
    int? lastSmsImportedCount,
    int? lastSmsSkippedCount,
    int? lastSmsReviewCount,
    bool? showAmountsInNotifications,
    int? smsLookbackDays,
    bool? smsPermissionPromptDismissed,
    bool? autoConfirmOutgoingExpenses,
    bool? autoConfirmIncomingTransactions,
    bool? autoClassifyInternalTransfers,
    bool? sendUncertainToAttention,
    bool? notifyOnAutoConfirm,
    bool? notifyOnAttention,
  }) => Setting(
    id: id ?? this.id,
    currency: currency ?? this.currency,
    themeMode: themeMode ?? this.themeMode,
    notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    warningThreshold: warningThreshold ?? this.warningThreshold,
    criticalThreshold: criticalThreshold ?? this.criticalThreshold,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    cloudAIEnabled: cloudAIEnabled ?? this.cloudAIEnabled,
    monthlySavingsTarget: monthlySavingsTarget ?? this.monthlySavingsTarget,
    quietHoursStart: quietHoursStart.present
        ? quietHoursStart.value
        : this.quietHoursStart,
    quietHoursEnd: quietHoursEnd.present
        ? quietHoursEnd.value
        : this.quietHoursEnd,
    disabledNotificationCategories:
        disabledNotificationCategories ?? this.disabledNotificationCategories,
    smsSyncCheckpointMs: smsSyncCheckpointMs ?? this.smsSyncCheckpointMs,
    lastSmsSyncAt: lastSmsSyncAt.present
        ? lastSmsSyncAt.value
        : this.lastSmsSyncAt,
    lastSmsImportedCount: lastSmsImportedCount ?? this.lastSmsImportedCount,
    lastSmsSkippedCount: lastSmsSkippedCount ?? this.lastSmsSkippedCount,
    lastSmsReviewCount: lastSmsReviewCount ?? this.lastSmsReviewCount,
    showAmountsInNotifications:
        showAmountsInNotifications ?? this.showAmountsInNotifications,
    smsLookbackDays: smsLookbackDays ?? this.smsLookbackDays,
    smsPermissionPromptDismissed:
        smsPermissionPromptDismissed ?? this.smsPermissionPromptDismissed,
    autoConfirmOutgoingExpenses:
        autoConfirmOutgoingExpenses ?? this.autoConfirmOutgoingExpenses,
    autoConfirmIncomingTransactions:
        autoConfirmIncomingTransactions ?? this.autoConfirmIncomingTransactions,
    autoClassifyInternalTransfers:
        autoClassifyInternalTransfers ?? this.autoClassifyInternalTransfers,
    sendUncertainToAttention:
        sendUncertainToAttention ?? this.sendUncertainToAttention,
    notifyOnAutoConfirm: notifyOnAutoConfirm ?? this.notifyOnAutoConfirm,
    notifyOnAttention: notifyOnAttention ?? this.notifyOnAttention,
  );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      id: data.id.present ? data.id.value : this.id,
      currency: data.currency.present ? data.currency.value : this.currency,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      notificationEnabled: data.notificationEnabled.present
          ? data.notificationEnabled.value
          : this.notificationEnabled,
      warningThreshold: data.warningThreshold.present
          ? data.warningThreshold.value
          : this.warningThreshold,
      criticalThreshold: data.criticalThreshold.present
          ? data.criticalThreshold.value
          : this.criticalThreshold,
      biometricEnabled: data.biometricEnabled.present
          ? data.biometricEnabled.value
          : this.biometricEnabled,
      cloudAIEnabled: data.cloudAIEnabled.present
          ? data.cloudAIEnabled.value
          : this.cloudAIEnabled,
      monthlySavingsTarget: data.monthlySavingsTarget.present
          ? data.monthlySavingsTarget.value
          : this.monthlySavingsTarget,
      quietHoursStart: data.quietHoursStart.present
          ? data.quietHoursStart.value
          : this.quietHoursStart,
      quietHoursEnd: data.quietHoursEnd.present
          ? data.quietHoursEnd.value
          : this.quietHoursEnd,
      disabledNotificationCategories:
          data.disabledNotificationCategories.present
          ? data.disabledNotificationCategories.value
          : this.disabledNotificationCategories,
      smsSyncCheckpointMs: data.smsSyncCheckpointMs.present
          ? data.smsSyncCheckpointMs.value
          : this.smsSyncCheckpointMs,
      lastSmsSyncAt: data.lastSmsSyncAt.present
          ? data.lastSmsSyncAt.value
          : this.lastSmsSyncAt,
      lastSmsImportedCount: data.lastSmsImportedCount.present
          ? data.lastSmsImportedCount.value
          : this.lastSmsImportedCount,
      lastSmsSkippedCount: data.lastSmsSkippedCount.present
          ? data.lastSmsSkippedCount.value
          : this.lastSmsSkippedCount,
      lastSmsReviewCount: data.lastSmsReviewCount.present
          ? data.lastSmsReviewCount.value
          : this.lastSmsReviewCount,
      showAmountsInNotifications: data.showAmountsInNotifications.present
          ? data.showAmountsInNotifications.value
          : this.showAmountsInNotifications,
      smsLookbackDays: data.smsLookbackDays.present
          ? data.smsLookbackDays.value
          : this.smsLookbackDays,
      smsPermissionPromptDismissed: data.smsPermissionPromptDismissed.present
          ? data.smsPermissionPromptDismissed.value
          : this.smsPermissionPromptDismissed,
      autoConfirmOutgoingExpenses: data.autoConfirmOutgoingExpenses.present
          ? data.autoConfirmOutgoingExpenses.value
          : this.autoConfirmOutgoingExpenses,
      autoConfirmIncomingTransactions:
          data.autoConfirmIncomingTransactions.present
          ? data.autoConfirmIncomingTransactions.value
          : this.autoConfirmIncomingTransactions,
      autoClassifyInternalTransfers: data.autoClassifyInternalTransfers.present
          ? data.autoClassifyInternalTransfers.value
          : this.autoClassifyInternalTransfers,
      sendUncertainToAttention: data.sendUncertainToAttention.present
          ? data.sendUncertainToAttention.value
          : this.sendUncertainToAttention,
      notifyOnAutoConfirm: data.notifyOnAutoConfirm.present
          ? data.notifyOnAutoConfirm.value
          : this.notifyOnAutoConfirm,
      notifyOnAttention: data.notifyOnAttention.present
          ? data.notifyOnAttention.value
          : this.notifyOnAttention,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('id: $id, ')
          ..write('currency: $currency, ')
          ..write('themeMode: $themeMode, ')
          ..write('notificationEnabled: $notificationEnabled, ')
          ..write('warningThreshold: $warningThreshold, ')
          ..write('criticalThreshold: $criticalThreshold, ')
          ..write('biometricEnabled: $biometricEnabled, ')
          ..write('cloudAIEnabled: $cloudAIEnabled, ')
          ..write('monthlySavingsTarget: $monthlySavingsTarget, ')
          ..write('quietHoursStart: $quietHoursStart, ')
          ..write('quietHoursEnd: $quietHoursEnd, ')
          ..write(
            'disabledNotificationCategories: $disabledNotificationCategories, ',
          )
          ..write('smsSyncCheckpointMs: $smsSyncCheckpointMs, ')
          ..write('lastSmsSyncAt: $lastSmsSyncAt, ')
          ..write('lastSmsImportedCount: $lastSmsImportedCount, ')
          ..write('lastSmsSkippedCount: $lastSmsSkippedCount, ')
          ..write('lastSmsReviewCount: $lastSmsReviewCount, ')
          ..write('showAmountsInNotifications: $showAmountsInNotifications, ')
          ..write('smsLookbackDays: $smsLookbackDays, ')
          ..write(
            'smsPermissionPromptDismissed: $smsPermissionPromptDismissed, ',
          )
          ..write('autoConfirmOutgoingExpenses: $autoConfirmOutgoingExpenses, ')
          ..write(
            'autoConfirmIncomingTransactions: $autoConfirmIncomingTransactions, ',
          )
          ..write(
            'autoClassifyInternalTransfers: $autoClassifyInternalTransfers, ',
          )
          ..write('sendUncertainToAttention: $sendUncertainToAttention, ')
          ..write('notifyOnAutoConfirm: $notifyOnAutoConfirm, ')
          ..write('notifyOnAttention: $notifyOnAttention')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    currency,
    themeMode,
    notificationEnabled,
    warningThreshold,
    criticalThreshold,
    biometricEnabled,
    cloudAIEnabled,
    monthlySavingsTarget,
    quietHoursStart,
    quietHoursEnd,
    disabledNotificationCategories,
    smsSyncCheckpointMs,
    lastSmsSyncAt,
    lastSmsImportedCount,
    lastSmsSkippedCount,
    lastSmsReviewCount,
    showAmountsInNotifications,
    smsLookbackDays,
    smsPermissionPromptDismissed,
    autoConfirmOutgoingExpenses,
    autoConfirmIncomingTransactions,
    autoClassifyInternalTransfers,
    sendUncertainToAttention,
    notifyOnAutoConfirm,
    notifyOnAttention,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.id == this.id &&
          other.currency == this.currency &&
          other.themeMode == this.themeMode &&
          other.notificationEnabled == this.notificationEnabled &&
          other.warningThreshold == this.warningThreshold &&
          other.criticalThreshold == this.criticalThreshold &&
          other.biometricEnabled == this.biometricEnabled &&
          other.cloudAIEnabled == this.cloudAIEnabled &&
          other.monthlySavingsTarget == this.monthlySavingsTarget &&
          other.quietHoursStart == this.quietHoursStart &&
          other.quietHoursEnd == this.quietHoursEnd &&
          other.disabledNotificationCategories ==
              this.disabledNotificationCategories &&
          other.smsSyncCheckpointMs == this.smsSyncCheckpointMs &&
          other.lastSmsSyncAt == this.lastSmsSyncAt &&
          other.lastSmsImportedCount == this.lastSmsImportedCount &&
          other.lastSmsSkippedCount == this.lastSmsSkippedCount &&
          other.lastSmsReviewCount == this.lastSmsReviewCount &&
          other.showAmountsInNotifications == this.showAmountsInNotifications &&
          other.smsLookbackDays == this.smsLookbackDays &&
          other.smsPermissionPromptDismissed ==
              this.smsPermissionPromptDismissed &&
          other.autoConfirmOutgoingExpenses ==
              this.autoConfirmOutgoingExpenses &&
          other.autoConfirmIncomingTransactions ==
              this.autoConfirmIncomingTransactions &&
          other.autoClassifyInternalTransfers ==
              this.autoClassifyInternalTransfers &&
          other.sendUncertainToAttention == this.sendUncertainToAttention &&
          other.notifyOnAutoConfirm == this.notifyOnAutoConfirm &&
          other.notifyOnAttention == this.notifyOnAttention);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<int> id;
  final Value<String> currency;
  final Value<String> themeMode;
  final Value<bool> notificationEnabled;
  final Value<int> warningThreshold;
  final Value<int> criticalThreshold;
  final Value<bool> biometricEnabled;
  final Value<bool> cloudAIEnabled;
  final Value<int> monthlySavingsTarget;
  final Value<int?> quietHoursStart;
  final Value<int?> quietHoursEnd;
  final Value<String> disabledNotificationCategories;
  final Value<int> smsSyncCheckpointMs;
  final Value<DateTime?> lastSmsSyncAt;
  final Value<int> lastSmsImportedCount;
  final Value<int> lastSmsSkippedCount;
  final Value<int> lastSmsReviewCount;
  final Value<bool> showAmountsInNotifications;
  final Value<int> smsLookbackDays;
  final Value<bool> smsPermissionPromptDismissed;
  final Value<bool> autoConfirmOutgoingExpenses;
  final Value<bool> autoConfirmIncomingTransactions;
  final Value<bool> autoClassifyInternalTransfers;
  final Value<bool> sendUncertainToAttention;
  final Value<bool> notifyOnAutoConfirm;
  final Value<bool> notifyOnAttention;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.currency = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.notificationEnabled = const Value.absent(),
    this.warningThreshold = const Value.absent(),
    this.criticalThreshold = const Value.absent(),
    this.biometricEnabled = const Value.absent(),
    this.cloudAIEnabled = const Value.absent(),
    this.monthlySavingsTarget = const Value.absent(),
    this.quietHoursStart = const Value.absent(),
    this.quietHoursEnd = const Value.absent(),
    this.disabledNotificationCategories = const Value.absent(),
    this.smsSyncCheckpointMs = const Value.absent(),
    this.lastSmsSyncAt = const Value.absent(),
    this.lastSmsImportedCount = const Value.absent(),
    this.lastSmsSkippedCount = const Value.absent(),
    this.lastSmsReviewCount = const Value.absent(),
    this.showAmountsInNotifications = const Value.absent(),
    this.smsLookbackDays = const Value.absent(),
    this.smsPermissionPromptDismissed = const Value.absent(),
    this.autoConfirmOutgoingExpenses = const Value.absent(),
    this.autoConfirmIncomingTransactions = const Value.absent(),
    this.autoClassifyInternalTransfers = const Value.absent(),
    this.sendUncertainToAttention = const Value.absent(),
    this.notifyOnAutoConfirm = const Value.absent(),
    this.notifyOnAttention = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    this.currency = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.notificationEnabled = const Value.absent(),
    this.warningThreshold = const Value.absent(),
    this.criticalThreshold = const Value.absent(),
    this.biometricEnabled = const Value.absent(),
    this.cloudAIEnabled = const Value.absent(),
    this.monthlySavingsTarget = const Value.absent(),
    this.quietHoursStart = const Value.absent(),
    this.quietHoursEnd = const Value.absent(),
    this.disabledNotificationCategories = const Value.absent(),
    this.smsSyncCheckpointMs = const Value.absent(),
    this.lastSmsSyncAt = const Value.absent(),
    this.lastSmsImportedCount = const Value.absent(),
    this.lastSmsSkippedCount = const Value.absent(),
    this.lastSmsReviewCount = const Value.absent(),
    this.showAmountsInNotifications = const Value.absent(),
    this.smsLookbackDays = const Value.absent(),
    this.smsPermissionPromptDismissed = const Value.absent(),
    this.autoConfirmOutgoingExpenses = const Value.absent(),
    this.autoConfirmIncomingTransactions = const Value.absent(),
    this.autoClassifyInternalTransfers = const Value.absent(),
    this.sendUncertainToAttention = const Value.absent(),
    this.notifyOnAutoConfirm = const Value.absent(),
    this.notifyOnAttention = const Value.absent(),
  });
  static Insertable<Setting> custom({
    Expression<int>? id,
    Expression<String>? currency,
    Expression<String>? themeMode,
    Expression<bool>? notificationEnabled,
    Expression<int>? warningThreshold,
    Expression<int>? criticalThreshold,
    Expression<bool>? biometricEnabled,
    Expression<bool>? cloudAIEnabled,
    Expression<int>? monthlySavingsTarget,
    Expression<int>? quietHoursStart,
    Expression<int>? quietHoursEnd,
    Expression<String>? disabledNotificationCategories,
    Expression<int>? smsSyncCheckpointMs,
    Expression<DateTime>? lastSmsSyncAt,
    Expression<int>? lastSmsImportedCount,
    Expression<int>? lastSmsSkippedCount,
    Expression<int>? lastSmsReviewCount,
    Expression<bool>? showAmountsInNotifications,
    Expression<int>? smsLookbackDays,
    Expression<bool>? smsPermissionPromptDismissed,
    Expression<bool>? autoConfirmOutgoingExpenses,
    Expression<bool>? autoConfirmIncomingTransactions,
    Expression<bool>? autoClassifyInternalTransfers,
    Expression<bool>? sendUncertainToAttention,
    Expression<bool>? notifyOnAutoConfirm,
    Expression<bool>? notifyOnAttention,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currency != null) 'currency': currency,
      if (themeMode != null) 'theme_mode': themeMode,
      if (notificationEnabled != null)
        'notification_enabled': notificationEnabled,
      if (warningThreshold != null) 'warning_threshold': warningThreshold,
      if (criticalThreshold != null) 'critical_threshold': criticalThreshold,
      if (biometricEnabled != null) 'biometric_enabled': biometricEnabled,
      if (cloudAIEnabled != null) 'cloud_a_i_enabled': cloudAIEnabled,
      if (monthlySavingsTarget != null)
        'monthly_savings_target': monthlySavingsTarget,
      if (quietHoursStart != null) 'quiet_hours_start': quietHoursStart,
      if (quietHoursEnd != null) 'quiet_hours_end': quietHoursEnd,
      if (disabledNotificationCategories != null)
        'disabled_notification_categories': disabledNotificationCategories,
      if (smsSyncCheckpointMs != null)
        'sms_sync_checkpoint_ms': smsSyncCheckpointMs,
      if (lastSmsSyncAt != null) 'last_sms_sync_at': lastSmsSyncAt,
      if (lastSmsImportedCount != null)
        'last_sms_imported_count': lastSmsImportedCount,
      if (lastSmsSkippedCount != null)
        'last_sms_skipped_count': lastSmsSkippedCount,
      if (lastSmsReviewCount != null)
        'last_sms_review_count': lastSmsReviewCount,
      if (showAmountsInNotifications != null)
        'show_amounts_in_notifications': showAmountsInNotifications,
      if (smsLookbackDays != null) 'sms_lookback_days': smsLookbackDays,
      if (smsPermissionPromptDismissed != null)
        'sms_permission_prompt_dismissed': smsPermissionPromptDismissed,
      if (autoConfirmOutgoingExpenses != null)
        'auto_confirm_outgoing_expenses': autoConfirmOutgoingExpenses,
      if (autoConfirmIncomingTransactions != null)
        'auto_confirm_incoming_transactions': autoConfirmIncomingTransactions,
      if (autoClassifyInternalTransfers != null)
        'auto_classify_internal_transfers': autoClassifyInternalTransfers,
      if (sendUncertainToAttention != null)
        'send_uncertain_to_attention': sendUncertainToAttention,
      if (notifyOnAutoConfirm != null)
        'notify_on_auto_confirm': notifyOnAutoConfirm,
      if (notifyOnAttention != null) 'notify_on_attention': notifyOnAttention,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? currency,
    Value<String>? themeMode,
    Value<bool>? notificationEnabled,
    Value<int>? warningThreshold,
    Value<int>? criticalThreshold,
    Value<bool>? biometricEnabled,
    Value<bool>? cloudAIEnabled,
    Value<int>? monthlySavingsTarget,
    Value<int?>? quietHoursStart,
    Value<int?>? quietHoursEnd,
    Value<String>? disabledNotificationCategories,
    Value<int>? smsSyncCheckpointMs,
    Value<DateTime?>? lastSmsSyncAt,
    Value<int>? lastSmsImportedCount,
    Value<int>? lastSmsSkippedCount,
    Value<int>? lastSmsReviewCount,
    Value<bool>? showAmountsInNotifications,
    Value<int>? smsLookbackDays,
    Value<bool>? smsPermissionPromptDismissed,
    Value<bool>? autoConfirmOutgoingExpenses,
    Value<bool>? autoConfirmIncomingTransactions,
    Value<bool>? autoClassifyInternalTransfers,
    Value<bool>? sendUncertainToAttention,
    Value<bool>? notifyOnAutoConfirm,
    Value<bool>? notifyOnAttention,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      currency: currency ?? this.currency,
      themeMode: themeMode ?? this.themeMode,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      warningThreshold: warningThreshold ?? this.warningThreshold,
      criticalThreshold: criticalThreshold ?? this.criticalThreshold,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      cloudAIEnabled: cloudAIEnabled ?? this.cloudAIEnabled,
      monthlySavingsTarget: monthlySavingsTarget ?? this.monthlySavingsTarget,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      disabledNotificationCategories:
          disabledNotificationCategories ?? this.disabledNotificationCategories,
      smsSyncCheckpointMs: smsSyncCheckpointMs ?? this.smsSyncCheckpointMs,
      lastSmsSyncAt: lastSmsSyncAt ?? this.lastSmsSyncAt,
      lastSmsImportedCount: lastSmsImportedCount ?? this.lastSmsImportedCount,
      lastSmsSkippedCount: lastSmsSkippedCount ?? this.lastSmsSkippedCount,
      lastSmsReviewCount: lastSmsReviewCount ?? this.lastSmsReviewCount,
      showAmountsInNotifications:
          showAmountsInNotifications ?? this.showAmountsInNotifications,
      smsLookbackDays: smsLookbackDays ?? this.smsLookbackDays,
      smsPermissionPromptDismissed:
          smsPermissionPromptDismissed ?? this.smsPermissionPromptDismissed,
      autoConfirmOutgoingExpenses:
          autoConfirmOutgoingExpenses ?? this.autoConfirmOutgoingExpenses,
      autoConfirmIncomingTransactions:
          autoConfirmIncomingTransactions ??
          this.autoConfirmIncomingTransactions,
      autoClassifyInternalTransfers:
          autoClassifyInternalTransfers ?? this.autoClassifyInternalTransfers,
      sendUncertainToAttention:
          sendUncertainToAttention ?? this.sendUncertainToAttention,
      notifyOnAutoConfirm: notifyOnAutoConfirm ?? this.notifyOnAutoConfirm,
      notifyOnAttention: notifyOnAttention ?? this.notifyOnAttention,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (notificationEnabled.present) {
      map['notification_enabled'] = Variable<bool>(notificationEnabled.value);
    }
    if (warningThreshold.present) {
      map['warning_threshold'] = Variable<int>(warningThreshold.value);
    }
    if (criticalThreshold.present) {
      map['critical_threshold'] = Variable<int>(criticalThreshold.value);
    }
    if (biometricEnabled.present) {
      map['biometric_enabled'] = Variable<bool>(biometricEnabled.value);
    }
    if (cloudAIEnabled.present) {
      map['cloud_a_i_enabled'] = Variable<bool>(cloudAIEnabled.value);
    }
    if (monthlySavingsTarget.present) {
      map['monthly_savings_target'] = Variable<int>(monthlySavingsTarget.value);
    }
    if (quietHoursStart.present) {
      map['quiet_hours_start'] = Variable<int>(quietHoursStart.value);
    }
    if (quietHoursEnd.present) {
      map['quiet_hours_end'] = Variable<int>(quietHoursEnd.value);
    }
    if (disabledNotificationCategories.present) {
      map['disabled_notification_categories'] = Variable<String>(
        disabledNotificationCategories.value,
      );
    }
    if (smsSyncCheckpointMs.present) {
      map['sms_sync_checkpoint_ms'] = Variable<int>(smsSyncCheckpointMs.value);
    }
    if (lastSmsSyncAt.present) {
      map['last_sms_sync_at'] = Variable<DateTime>(lastSmsSyncAt.value);
    }
    if (lastSmsImportedCount.present) {
      map['last_sms_imported_count'] = Variable<int>(
        lastSmsImportedCount.value,
      );
    }
    if (lastSmsSkippedCount.present) {
      map['last_sms_skipped_count'] = Variable<int>(lastSmsSkippedCount.value);
    }
    if (lastSmsReviewCount.present) {
      map['last_sms_review_count'] = Variable<int>(lastSmsReviewCount.value);
    }
    if (showAmountsInNotifications.present) {
      map['show_amounts_in_notifications'] = Variable<bool>(
        showAmountsInNotifications.value,
      );
    }
    if (smsLookbackDays.present) {
      map['sms_lookback_days'] = Variable<int>(smsLookbackDays.value);
    }
    if (smsPermissionPromptDismissed.present) {
      map['sms_permission_prompt_dismissed'] = Variable<bool>(
        smsPermissionPromptDismissed.value,
      );
    }
    if (autoConfirmOutgoingExpenses.present) {
      map['auto_confirm_outgoing_expenses'] = Variable<bool>(
        autoConfirmOutgoingExpenses.value,
      );
    }
    if (autoConfirmIncomingTransactions.present) {
      map['auto_confirm_incoming_transactions'] = Variable<bool>(
        autoConfirmIncomingTransactions.value,
      );
    }
    if (autoClassifyInternalTransfers.present) {
      map['auto_classify_internal_transfers'] = Variable<bool>(
        autoClassifyInternalTransfers.value,
      );
    }
    if (sendUncertainToAttention.present) {
      map['send_uncertain_to_attention'] = Variable<bool>(
        sendUncertainToAttention.value,
      );
    }
    if (notifyOnAutoConfirm.present) {
      map['notify_on_auto_confirm'] = Variable<bool>(notifyOnAutoConfirm.value);
    }
    if (notifyOnAttention.present) {
      map['notify_on_attention'] = Variable<bool>(notifyOnAttention.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('currency: $currency, ')
          ..write('themeMode: $themeMode, ')
          ..write('notificationEnabled: $notificationEnabled, ')
          ..write('warningThreshold: $warningThreshold, ')
          ..write('criticalThreshold: $criticalThreshold, ')
          ..write('biometricEnabled: $biometricEnabled, ')
          ..write('cloudAIEnabled: $cloudAIEnabled, ')
          ..write('monthlySavingsTarget: $monthlySavingsTarget, ')
          ..write('quietHoursStart: $quietHoursStart, ')
          ..write('quietHoursEnd: $quietHoursEnd, ')
          ..write(
            'disabledNotificationCategories: $disabledNotificationCategories, ',
          )
          ..write('smsSyncCheckpointMs: $smsSyncCheckpointMs, ')
          ..write('lastSmsSyncAt: $lastSmsSyncAt, ')
          ..write('lastSmsImportedCount: $lastSmsImportedCount, ')
          ..write('lastSmsSkippedCount: $lastSmsSkippedCount, ')
          ..write('lastSmsReviewCount: $lastSmsReviewCount, ')
          ..write('showAmountsInNotifications: $showAmountsInNotifications, ')
          ..write('smsLookbackDays: $smsLookbackDays, ')
          ..write(
            'smsPermissionPromptDismissed: $smsPermissionPromptDismissed, ',
          )
          ..write('autoConfirmOutgoingExpenses: $autoConfirmOutgoingExpenses, ')
          ..write(
            'autoConfirmIncomingTransactions: $autoConfirmIncomingTransactions, ',
          )
          ..write(
            'autoClassifyInternalTransfers: $autoClassifyInternalTransfers, ',
          )
          ..write('sendUncertainToAttention: $sendUncertainToAttention, ')
          ..write('notifyOnAutoConfirm: $notifyOnAutoConfirm, ')
          ..write('notifyOnAttention: $notifyOnAttention')
          ..write(')'))
        .toString();
  }
}

class $PendingOperationsTable extends PendingOperations
    with TableInfo<$PendingOperationsTable, PendingOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientId,
    entityType,
    action,
    payload,
    localId,
    serverId,
    status,
    errorMessage,
    retryCount,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOperation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PendingOperationsTable createAlias(String alias) {
    return $PendingOperationsTable(attachedDatabase, alias);
  }
}

class PendingOperation extends DataClass
    implements Insertable<PendingOperation> {
  final int id;

  /// Client-generated UUID - server idempotency key.
  final String clientId;

  /// INCOME, EXPENSE, SAVING, SAVINGS_GOAL, BUDGET.
  final String entityType;

  /// CREATE, UPDATE, DELETE.
  final String action;

  /// JSON payload mirroring the backend request DTO.
  final String payload;

  /// Local row id of the affected record (Drift id).
  final int? localId;

  /// Server id once the record has been synchronized.
  final int? serverId;

  /// pending, inFlight, applied, conflict, error.
  final String status;
  final String? errorMessage;
  final int retryCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PendingOperation({
    required this.id,
    required this.clientId,
    required this.entityType,
    required this.action,
    required this.payload,
    this.localId,
    this.serverId,
    required this.status,
    this.errorMessage,
    required this.retryCount,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_id'] = Variable<String>(clientId);
    map['entity_type'] = Variable<String>(entityType);
    map['action'] = Variable<String>(action);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || localId != null) {
      map['local_id'] = Variable<int>(localId);
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PendingOperationsCompanion toCompanion(bool nullToAbsent) {
    return PendingOperationsCompanion(
      id: Value(id),
      clientId: Value(clientId),
      entityType: Value(entityType),
      action: Value(action),
      payload: Value(payload),
      localId: localId == null && nullToAbsent
          ? const Value.absent()
          : Value(localId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      status: Value(status),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PendingOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOperation(
      id: serializer.fromJson<int>(json['id']),
      clientId: serializer.fromJson<String>(json['clientId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      action: serializer.fromJson<String>(json['action']),
      payload: serializer.fromJson<String>(json['payload']),
      localId: serializer.fromJson<int?>(json['localId']),
      serverId: serializer.fromJson<int?>(json['serverId']),
      status: serializer.fromJson<String>(json['status']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientId': serializer.toJson<String>(clientId),
      'entityType': serializer.toJson<String>(entityType),
      'action': serializer.toJson<String>(action),
      'payload': serializer.toJson<String>(payload),
      'localId': serializer.toJson<int?>(localId),
      'serverId': serializer.toJson<int?>(serverId),
      'status': serializer.toJson<String>(status),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PendingOperation copyWith({
    int? id,
    String? clientId,
    String? entityType,
    String? action,
    String? payload,
    Value<int?> localId = const Value.absent(),
    Value<int?> serverId = const Value.absent(),
    String? status,
    Value<String?> errorMessage = const Value.absent(),
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PendingOperation(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    entityType: entityType ?? this.entityType,
    action: action ?? this.action,
    payload: payload ?? this.payload,
    localId: localId.present ? localId.value : this.localId,
    serverId: serverId.present ? serverId.value : this.serverId,
    status: status ?? this.status,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    retryCount: retryCount ?? this.retryCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PendingOperation copyWithCompanion(PendingOperationsCompanion data) {
    return PendingOperation(
      id: data.id.present ? data.id.value : this.id,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      action: data.action.present ? data.action.value : this.action,
      payload: data.payload.present ? data.payload.value : this.payload,
      localId: data.localId.present ? data.localId.value : this.localId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      status: data.status.present ? data.status.value : this.status,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperation(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('entityType: $entityType, ')
          ..write('action: $action, ')
          ..write('payload: $payload, ')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clientId,
    entityType,
    action,
    payload,
    localId,
    serverId,
    status,
    errorMessage,
    retryCount,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOperation &&
          other.id == this.id &&
          other.clientId == this.clientId &&
          other.entityType == this.entityType &&
          other.action == this.action &&
          other.payload == this.payload &&
          other.localId == this.localId &&
          other.serverId == this.serverId &&
          other.status == this.status &&
          other.errorMessage == this.errorMessage &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PendingOperationsCompanion extends UpdateCompanion<PendingOperation> {
  final Value<int> id;
  final Value<String> clientId;
  final Value<String> entityType;
  final Value<String> action;
  final Value<String> payload;
  final Value<int?> localId;
  final Value<int?> serverId;
  final Value<String> status;
  final Value<String?> errorMessage;
  final Value<int> retryCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PendingOperationsCompanion({
    this.id = const Value.absent(),
    this.clientId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.action = const Value.absent(),
    this.payload = const Value.absent(),
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PendingOperationsCompanion.insert({
    this.id = const Value.absent(),
    required String clientId,
    required String entityType,
    required String action,
    required String payload,
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : clientId = Value(clientId),
       entityType = Value(entityType),
       action = Value(action),
       payload = Value(payload);
  static Insertable<PendingOperation> custom({
    Expression<int>? id,
    Expression<String>? clientId,
    Expression<String>? entityType,
    Expression<String>? action,
    Expression<String>? payload,
    Expression<int>? localId,
    Expression<int>? serverId,
    Expression<String>? status,
    Expression<String>? errorMessage,
    Expression<int>? retryCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientId != null) 'client_id': clientId,
      if (entityType != null) 'entity_type': entityType,
      if (action != null) 'action': action,
      if (payload != null) 'payload': payload,
      if (localId != null) 'local_id': localId,
      if (serverId != null) 'server_id': serverId,
      if (status != null) 'status': status,
      if (errorMessage != null) 'error_message': errorMessage,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PendingOperationsCompanion copyWith({
    Value<int>? id,
    Value<String>? clientId,
    Value<String>? entityType,
    Value<String>? action,
    Value<String>? payload,
    Value<int?>? localId,
    Value<int?>? serverId,
    Value<String>? status,
    Value<String?>? errorMessage,
    Value<int>? retryCount,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PendingOperationsCompanion(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      entityType: entityType ?? this.entityType,
      action: action ?? this.action,
      payload: payload ?? this.payload,
      localId: localId ?? this.localId,
      serverId: serverId ?? this.serverId,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationsCompanion(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('entityType: $entityType, ')
          ..write('action: $action, ')
          ..write('payload: $payload, ')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SmsPendingTransactionsTable extends SmsPendingTransactions
    with TableInfo<$SmsPendingTransactionsTable, SmsPendingTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsPendingTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionReferenceMeta =
      const VerificationMeta('transactionReference');
  @override
  late final GeneratedColumn<String> transactionReference =
      GeneratedColumn<String>(
        'transaction_reference',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionTypeMeta = const VerificationMeta(
    'transactionType',
  );
  @override
  late final GeneratedColumn<String> transactionType = GeneratedColumn<String>(
    'transaction_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceFeeMinorMeta = const VerificationMeta(
    'serviceFeeMinor',
  );
  @override
  late final GeneratedColumn<int> serviceFeeMinor = GeneratedColumn<int>(
    'service_fee_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vatMinorMeta = const VerificationMeta(
    'vatMinor',
  );
  @override
  late final GeneratedColumn<int> vatMinor = GeneratedColumn<int>(
    'vat_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _additionalFeesMinorMeta =
      const VerificationMeta('additionalFeesMinor');
  @override
  late final GeneratedColumn<int> additionalFeesMinor = GeneratedColumn<int>(
    'additional_fees_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalDeductedMinorMeta =
      const VerificationMeta('totalDeductedMinor');
  @override
  late final GeneratedColumn<int> totalDeductedMinor = GeneratedColumn<int>(
    'total_deducted_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta(
    'balanceMinor',
  );
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ETB'),
  );
  static const VerificationMeta _counterpartyMeta = const VerificationMeta(
    'counterparty',
  );
  @override
  late final GeneratedColumn<String> counterparty = GeneratedColumn<String>(
    'counterparty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountIdentifierMeta = const VerificationMeta(
    'accountIdentifier',
  );
  @override
  late final GeneratedColumn<String> accountIdentifier =
      GeneratedColumn<String>(
        'account_identifier',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _transactionDateMeta = const VerificationMeta(
    'transactionDate',
  );
  @override
  late final GeneratedColumn<DateTime> transactionDate =
      GeneratedColumn<DateTime>(
        'transaction_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _dedupKeyMeta = const VerificationMeta(
    'dedupKey',
  );
  @override
  late final GeneratedColumn<String> dedupKey = GeneratedColumn<String>(
    'dedup_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _rawMessageMeta = const VerificationMeta(
    'rawMessage',
  );
  @override
  late final GeneratedColumn<String> rawMessage = GeneratedColumn<String>(
    'raw_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validationWarningsMeta =
      const VerificationMeta('validationWarnings');
  @override
  late final GeneratedColumn<String> validationWarnings =
      GeneratedColumn<String>(
        'validation_warnings',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _confirmedLedgerTypeMeta =
      const VerificationMeta('confirmedLedgerType');
  @override
  late final GeneratedColumn<String> confirmedLedgerType =
      GeneratedColumn<String>(
        'confirmed_ledger_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _confirmedLedgerIdMeta = const VerificationMeta(
    'confirmedLedgerId',
  );
  @override
  late final GeneratedColumn<int> confirmedLedgerId = GeneratedColumn<int>(
    'confirmed_ledger_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nativeQueueKeyMeta = const VerificationMeta(
    'nativeQueueKey',
  );
  @override
  late final GeneratedColumn<String> nativeQueueKey = GeneratedColumn<String>(
    'native_queue_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _processingStatusMeta = const VerificationMeta(
    'processingStatus',
  );
  @override
  late final GeneratedColumn<String> processingStatus = GeneratedColumn<String>(
    'processing_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending_review'),
  );
  static const VerificationMeta _classificationMeta = const VerificationMeta(
    'classification',
  );
  @override
  late final GeneratedColumn<String> classification = GeneratedColumn<String>(
    'classification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _reviewReasonMeta = const VerificationMeta(
    'reviewReason',
  );
  @override
  late final GeneratedColumn<String> reviewReason = GeneratedColumn<String>(
    'review_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _needsManualReviewMeta = const VerificationMeta(
    'needsManualReview',
  );
  @override
  late final GeneratedColumn<bool> needsManualReview = GeneratedColumn<bool>(
    'needs_manual_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_manual_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoConfirmedMeta = const VerificationMeta(
    'autoConfirmed',
  );
  @override
  late final GeneratedColumn<bool> autoConfirmed = GeneratedColumn<bool>(
    'auto_confirmed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_confirmed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _linkedTransactionIdMeta =
      const VerificationMeta('linkedTransactionId');
  @override
  late final GeneratedColumn<int> linkedTransactionId = GeneratedColumn<int>(
    'linked_transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _failureReasonMeta = const VerificationMeta(
    'failureReason',
  );
  @override
  late final GeneratedColumn<String> failureReason = GeneratedColumn<String>(
    'failure_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAttemptedAtMeta = const VerificationMeta(
    'lastAttemptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptedAt =
      GeneratedColumn<DateTime>(
        'last_attempted_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deadLetterCategoryMeta =
      const VerificationMeta('deadLetterCategory');
  @override
  late final GeneratedColumn<String> deadLetterCategory =
      GeneratedColumn<String>(
        'dead_letter_category',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    providerId,
    sender,
    transactionReference,
    direction,
    transactionType,
    amountMinor,
    serviceFeeMinor,
    vatMinor,
    additionalFeesMinor,
    totalDeductedMinor,
    balanceMinor,
    currency,
    counterparty,
    accountIdentifier,
    transactionDate,
    receivedAt,
    description,
    confidence,
    status,
    dedupKey,
    rawMessage,
    validationWarnings,
    confirmedLedgerType,
    confirmedLedgerId,
    nativeQueueKey,
    processingStatus,
    classification,
    reviewReason,
    needsManualReview,
    autoConfirmed,
    linkedTransactionId,
    retryCount,
    failureReason,
    lastAttemptedAt,
    deadLetterCategory,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_pending_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SmsPendingTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('transaction_reference')) {
      context.handle(
        _transactionReferenceMeta,
        transactionReference.isAcceptableOrUnknown(
          data['transaction_reference']!,
          _transactionReferenceMeta,
        ),
      );
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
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
    if (data.containsKey('service_fee_minor')) {
      context.handle(
        _serviceFeeMinorMeta,
        serviceFeeMinor.isAcceptableOrUnknown(
          data['service_fee_minor']!,
          _serviceFeeMinorMeta,
        ),
      );
    }
    if (data.containsKey('vat_minor')) {
      context.handle(
        _vatMinorMeta,
        vatMinor.isAcceptableOrUnknown(data['vat_minor']!, _vatMinorMeta),
      );
    }
    if (data.containsKey('additional_fees_minor')) {
      context.handle(
        _additionalFeesMinorMeta,
        additionalFeesMinor.isAcceptableOrUnknown(
          data['additional_fees_minor']!,
          _additionalFeesMinorMeta,
        ),
      );
    }
    if (data.containsKey('total_deducted_minor')) {
      context.handle(
        _totalDeductedMinorMeta,
        totalDeductedMinor.isAcceptableOrUnknown(
          data['total_deducted_minor']!,
          _totalDeductedMinorMeta,
        ),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(
          data['balance_minor']!,
          _balanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('counterparty')) {
      context.handle(
        _counterpartyMeta,
        counterparty.isAcceptableOrUnknown(
          data['counterparty']!,
          _counterpartyMeta,
        ),
      );
    }
    if (data.containsKey('account_identifier')) {
      context.handle(
        _accountIdentifierMeta,
        accountIdentifier.isAcceptableOrUnknown(
          data['account_identifier']!,
          _accountIdentifierMeta,
        ),
      );
    }
    if (data.containsKey('transaction_date')) {
      context.handle(
        _transactionDateMeta,
        transactionDate.isAcceptableOrUnknown(
          data['transaction_date']!,
          _transactionDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionDateMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('dedup_key')) {
      context.handle(
        _dedupKeyMeta,
        dedupKey.isAcceptableOrUnknown(data['dedup_key']!, _dedupKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupKeyMeta);
    }
    if (data.containsKey('raw_message')) {
      context.handle(
        _rawMessageMeta,
        rawMessage.isAcceptableOrUnknown(data['raw_message']!, _rawMessageMeta),
      );
    }
    if (data.containsKey('validation_warnings')) {
      context.handle(
        _validationWarningsMeta,
        validationWarnings.isAcceptableOrUnknown(
          data['validation_warnings']!,
          _validationWarningsMeta,
        ),
      );
    }
    if (data.containsKey('confirmed_ledger_type')) {
      context.handle(
        _confirmedLedgerTypeMeta,
        confirmedLedgerType.isAcceptableOrUnknown(
          data['confirmed_ledger_type']!,
          _confirmedLedgerTypeMeta,
        ),
      );
    }
    if (data.containsKey('confirmed_ledger_id')) {
      context.handle(
        _confirmedLedgerIdMeta,
        confirmedLedgerId.isAcceptableOrUnknown(
          data['confirmed_ledger_id']!,
          _confirmedLedgerIdMeta,
        ),
      );
    }
    if (data.containsKey('native_queue_key')) {
      context.handle(
        _nativeQueueKeyMeta,
        nativeQueueKey.isAcceptableOrUnknown(
          data['native_queue_key']!,
          _nativeQueueKeyMeta,
        ),
      );
    }
    if (data.containsKey('processing_status')) {
      context.handle(
        _processingStatusMeta,
        processingStatus.isAcceptableOrUnknown(
          data['processing_status']!,
          _processingStatusMeta,
        ),
      );
    }
    if (data.containsKey('classification')) {
      context.handle(
        _classificationMeta,
        classification.isAcceptableOrUnknown(
          data['classification']!,
          _classificationMeta,
        ),
      );
    }
    if (data.containsKey('review_reason')) {
      context.handle(
        _reviewReasonMeta,
        reviewReason.isAcceptableOrUnknown(
          data['review_reason']!,
          _reviewReasonMeta,
        ),
      );
    }
    if (data.containsKey('needs_manual_review')) {
      context.handle(
        _needsManualReviewMeta,
        needsManualReview.isAcceptableOrUnknown(
          data['needs_manual_review']!,
          _needsManualReviewMeta,
        ),
      );
    }
    if (data.containsKey('auto_confirmed')) {
      context.handle(
        _autoConfirmedMeta,
        autoConfirmed.isAcceptableOrUnknown(
          data['auto_confirmed']!,
          _autoConfirmedMeta,
        ),
      );
    }
    if (data.containsKey('linked_transaction_id')) {
      context.handle(
        _linkedTransactionIdMeta,
        linkedTransactionId.isAcceptableOrUnknown(
          data['linked_transaction_id']!,
          _linkedTransactionIdMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('failure_reason')) {
      context.handle(
        _failureReasonMeta,
        failureReason.isAcceptableOrUnknown(
          data['failure_reason']!,
          _failureReasonMeta,
        ),
      );
    }
    if (data.containsKey('last_attempted_at')) {
      context.handle(
        _lastAttemptedAtMeta,
        lastAttemptedAt.isAcceptableOrUnknown(
          data['last_attempted_at']!,
          _lastAttemptedAtMeta,
        ),
      );
    }
    if (data.containsKey('dead_letter_category')) {
      context.handle(
        _deadLetterCategoryMeta,
        deadLetterCategory.isAcceptableOrUnknown(
          data['dead_letter_category']!,
          _deadLetterCategoryMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SmsPendingTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsPendingTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      transactionReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_reference'],
      ),
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      transactionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_type'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      serviceFeeMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_fee_minor'],
      ),
      vatMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vat_minor'],
      ),
      additionalFeesMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}additional_fees_minor'],
      ),
      totalDeductedMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_deducted_minor'],
      ),
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      counterparty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty'],
      ),
      accountIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_identifier'],
      ),
      transactionDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}transaction_date'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dedupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_key'],
      )!,
      rawMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_message'],
      ),
      validationWarnings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}validation_warnings'],
      )!,
      confirmedLedgerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confirmed_ledger_type'],
      ),
      confirmedLedgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confirmed_ledger_id'],
      ),
      nativeQueueKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_queue_key'],
      ),
      processingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processing_status'],
      )!,
      classification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification'],
      )!,
      reviewReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_reason'],
      ),
      needsManualReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_manual_review'],
      )!,
      autoConfirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_confirmed'],
      )!,
      linkedTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_transaction_id'],
      ),
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      failureReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_reason'],
      ),
      lastAttemptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempted_at'],
      ),
      deadLetterCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dead_letter_category'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SmsPendingTransactionsTable createAlias(String alias) {
    return $SmsPendingTransactionsTable(attachedDatabase, alias);
  }
}

class SmsPendingTransaction extends DataClass
    implements Insertable<SmsPendingTransaction> {
  final String id;
  final String providerId;
  final String sender;
  final String? transactionReference;
  final String direction;
  final String transactionType;
  final int amountMinor;
  final int? serviceFeeMinor;
  final int? vatMinor;
  final int? additionalFeesMinor;
  final int? totalDeductedMinor;
  final int? balanceMinor;
  final String currency;
  final String? counterparty;
  final String? accountIdentifier;
  final DateTime transactionDate;
  final DateTime? receivedAt;
  final String? description;
  final double confidence;
  final String status;
  final String dedupKey;
  final String? rawMessage;
  final String validationWarnings;
  final String? confirmedLedgerType;
  final int? confirmedLedgerId;
  final String? nativeQueueKey;
  final String processingStatus;
  final String classification;
  final String? reviewReason;
  final bool needsManualReview;
  final bool autoConfirmed;
  final int? linkedTransactionId;
  final int retryCount;
  final String? failureReason;
  final DateTime? lastAttemptedAt;
  final String? deadLetterCategory;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SmsPendingTransaction({
    required this.id,
    required this.providerId,
    required this.sender,
    this.transactionReference,
    required this.direction,
    required this.transactionType,
    required this.amountMinor,
    this.serviceFeeMinor,
    this.vatMinor,
    this.additionalFeesMinor,
    this.totalDeductedMinor,
    this.balanceMinor,
    required this.currency,
    this.counterparty,
    this.accountIdentifier,
    required this.transactionDate,
    this.receivedAt,
    this.description,
    required this.confidence,
    required this.status,
    required this.dedupKey,
    this.rawMessage,
    required this.validationWarnings,
    this.confirmedLedgerType,
    this.confirmedLedgerId,
    this.nativeQueueKey,
    required this.processingStatus,
    required this.classification,
    this.reviewReason,
    required this.needsManualReview,
    required this.autoConfirmed,
    this.linkedTransactionId,
    required this.retryCount,
    this.failureReason,
    this.lastAttemptedAt,
    this.deadLetterCategory,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['provider_id'] = Variable<String>(providerId);
    map['sender'] = Variable<String>(sender);
    if (!nullToAbsent || transactionReference != null) {
      map['transaction_reference'] = Variable<String>(transactionReference);
    }
    map['direction'] = Variable<String>(direction);
    map['transaction_type'] = Variable<String>(transactionType);
    map['amount_minor'] = Variable<int>(amountMinor);
    if (!nullToAbsent || serviceFeeMinor != null) {
      map['service_fee_minor'] = Variable<int>(serviceFeeMinor);
    }
    if (!nullToAbsent || vatMinor != null) {
      map['vat_minor'] = Variable<int>(vatMinor);
    }
    if (!nullToAbsent || additionalFeesMinor != null) {
      map['additional_fees_minor'] = Variable<int>(additionalFeesMinor);
    }
    if (!nullToAbsent || totalDeductedMinor != null) {
      map['total_deducted_minor'] = Variable<int>(totalDeductedMinor);
    }
    if (!nullToAbsent || balanceMinor != null) {
      map['balance_minor'] = Variable<int>(balanceMinor);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || counterparty != null) {
      map['counterparty'] = Variable<String>(counterparty);
    }
    if (!nullToAbsent || accountIdentifier != null) {
      map['account_identifier'] = Variable<String>(accountIdentifier);
    }
    map['transaction_date'] = Variable<DateTime>(transactionDate);
    if (!nullToAbsent || receivedAt != null) {
      map['received_at'] = Variable<DateTime>(receivedAt);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['confidence'] = Variable<double>(confidence);
    map['status'] = Variable<String>(status);
    map['dedup_key'] = Variable<String>(dedupKey);
    if (!nullToAbsent || rawMessage != null) {
      map['raw_message'] = Variable<String>(rawMessage);
    }
    map['validation_warnings'] = Variable<String>(validationWarnings);
    if (!nullToAbsent || confirmedLedgerType != null) {
      map['confirmed_ledger_type'] = Variable<String>(confirmedLedgerType);
    }
    if (!nullToAbsent || confirmedLedgerId != null) {
      map['confirmed_ledger_id'] = Variable<int>(confirmedLedgerId);
    }
    if (!nullToAbsent || nativeQueueKey != null) {
      map['native_queue_key'] = Variable<String>(nativeQueueKey);
    }
    map['processing_status'] = Variable<String>(processingStatus);
    map['classification'] = Variable<String>(classification);
    if (!nullToAbsent || reviewReason != null) {
      map['review_reason'] = Variable<String>(reviewReason);
    }
    map['needs_manual_review'] = Variable<bool>(needsManualReview);
    map['auto_confirmed'] = Variable<bool>(autoConfirmed);
    if (!nullToAbsent || linkedTransactionId != null) {
      map['linked_transaction_id'] = Variable<int>(linkedTransactionId);
    }
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || failureReason != null) {
      map['failure_reason'] = Variable<String>(failureReason);
    }
    if (!nullToAbsent || lastAttemptedAt != null) {
      map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt);
    }
    if (!nullToAbsent || deadLetterCategory != null) {
      map['dead_letter_category'] = Variable<String>(deadLetterCategory);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SmsPendingTransactionsCompanion toCompanion(bool nullToAbsent) {
    return SmsPendingTransactionsCompanion(
      id: Value(id),
      providerId: Value(providerId),
      sender: Value(sender),
      transactionReference: transactionReference == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionReference),
      direction: Value(direction),
      transactionType: Value(transactionType),
      amountMinor: Value(amountMinor),
      serviceFeeMinor: serviceFeeMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceFeeMinor),
      vatMinor: vatMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(vatMinor),
      additionalFeesMinor: additionalFeesMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(additionalFeesMinor),
      totalDeductedMinor: totalDeductedMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(totalDeductedMinor),
      balanceMinor: balanceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceMinor),
      currency: Value(currency),
      counterparty: counterparty == null && nullToAbsent
          ? const Value.absent()
          : Value(counterparty),
      accountIdentifier: accountIdentifier == null && nullToAbsent
          ? const Value.absent()
          : Value(accountIdentifier),
      transactionDate: Value(transactionDate),
      receivedAt: receivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedAt),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      confidence: Value(confidence),
      status: Value(status),
      dedupKey: Value(dedupKey),
      rawMessage: rawMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(rawMessage),
      validationWarnings: Value(validationWarnings),
      confirmedLedgerType: confirmedLedgerType == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmedLedgerType),
      confirmedLedgerId: confirmedLedgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmedLedgerId),
      nativeQueueKey: nativeQueueKey == null && nullToAbsent
          ? const Value.absent()
          : Value(nativeQueueKey),
      processingStatus: Value(processingStatus),
      classification: Value(classification),
      reviewReason: reviewReason == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewReason),
      needsManualReview: Value(needsManualReview),
      autoConfirmed: Value(autoConfirmed),
      linkedTransactionId: linkedTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedTransactionId),
      retryCount: Value(retryCount),
      failureReason: failureReason == null && nullToAbsent
          ? const Value.absent()
          : Value(failureReason),
      lastAttemptedAt: lastAttemptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptedAt),
      deadLetterCategory: deadLetterCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(deadLetterCategory),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SmsPendingTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmsPendingTransaction(
      id: serializer.fromJson<String>(json['id']),
      providerId: serializer.fromJson<String>(json['providerId']),
      sender: serializer.fromJson<String>(json['sender']),
      transactionReference: serializer.fromJson<String?>(
        json['transactionReference'],
      ),
      direction: serializer.fromJson<String>(json['direction']),
      transactionType: serializer.fromJson<String>(json['transactionType']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      serviceFeeMinor: serializer.fromJson<int?>(json['serviceFeeMinor']),
      vatMinor: serializer.fromJson<int?>(json['vatMinor']),
      additionalFeesMinor: serializer.fromJson<int?>(
        json['additionalFeesMinor'],
      ),
      totalDeductedMinor: serializer.fromJson<int?>(json['totalDeductedMinor']),
      balanceMinor: serializer.fromJson<int?>(json['balanceMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      counterparty: serializer.fromJson<String?>(json['counterparty']),
      accountIdentifier: serializer.fromJson<String?>(
        json['accountIdentifier'],
      ),
      transactionDate: serializer.fromJson<DateTime>(json['transactionDate']),
      receivedAt: serializer.fromJson<DateTime?>(json['receivedAt']),
      description: serializer.fromJson<String?>(json['description']),
      confidence: serializer.fromJson<double>(json['confidence']),
      status: serializer.fromJson<String>(json['status']),
      dedupKey: serializer.fromJson<String>(json['dedupKey']),
      rawMessage: serializer.fromJson<String?>(json['rawMessage']),
      validationWarnings: serializer.fromJson<String>(
        json['validationWarnings'],
      ),
      confirmedLedgerType: serializer.fromJson<String?>(
        json['confirmedLedgerType'],
      ),
      confirmedLedgerId: serializer.fromJson<int?>(json['confirmedLedgerId']),
      nativeQueueKey: serializer.fromJson<String?>(json['nativeQueueKey']),
      processingStatus: serializer.fromJson<String>(json['processingStatus']),
      classification: serializer.fromJson<String>(json['classification']),
      reviewReason: serializer.fromJson<String?>(json['reviewReason']),
      needsManualReview: serializer.fromJson<bool>(json['needsManualReview']),
      autoConfirmed: serializer.fromJson<bool>(json['autoConfirmed']),
      linkedTransactionId: serializer.fromJson<int?>(
        json['linkedTransactionId'],
      ),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      failureReason: serializer.fromJson<String?>(json['failureReason']),
      lastAttemptedAt: serializer.fromJson<DateTime?>(json['lastAttemptedAt']),
      deadLetterCategory: serializer.fromJson<String?>(
        json['deadLetterCategory'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'providerId': serializer.toJson<String>(providerId),
      'sender': serializer.toJson<String>(sender),
      'transactionReference': serializer.toJson<String?>(transactionReference),
      'direction': serializer.toJson<String>(direction),
      'transactionType': serializer.toJson<String>(transactionType),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'serviceFeeMinor': serializer.toJson<int?>(serviceFeeMinor),
      'vatMinor': serializer.toJson<int?>(vatMinor),
      'additionalFeesMinor': serializer.toJson<int?>(additionalFeesMinor),
      'totalDeductedMinor': serializer.toJson<int?>(totalDeductedMinor),
      'balanceMinor': serializer.toJson<int?>(balanceMinor),
      'currency': serializer.toJson<String>(currency),
      'counterparty': serializer.toJson<String?>(counterparty),
      'accountIdentifier': serializer.toJson<String?>(accountIdentifier),
      'transactionDate': serializer.toJson<DateTime>(transactionDate),
      'receivedAt': serializer.toJson<DateTime?>(receivedAt),
      'description': serializer.toJson<String?>(description),
      'confidence': serializer.toJson<double>(confidence),
      'status': serializer.toJson<String>(status),
      'dedupKey': serializer.toJson<String>(dedupKey),
      'rawMessage': serializer.toJson<String?>(rawMessage),
      'validationWarnings': serializer.toJson<String>(validationWarnings),
      'confirmedLedgerType': serializer.toJson<String?>(confirmedLedgerType),
      'confirmedLedgerId': serializer.toJson<int?>(confirmedLedgerId),
      'nativeQueueKey': serializer.toJson<String?>(nativeQueueKey),
      'processingStatus': serializer.toJson<String>(processingStatus),
      'classification': serializer.toJson<String>(classification),
      'reviewReason': serializer.toJson<String?>(reviewReason),
      'needsManualReview': serializer.toJson<bool>(needsManualReview),
      'autoConfirmed': serializer.toJson<bool>(autoConfirmed),
      'linkedTransactionId': serializer.toJson<int?>(linkedTransactionId),
      'retryCount': serializer.toJson<int>(retryCount),
      'failureReason': serializer.toJson<String?>(failureReason),
      'lastAttemptedAt': serializer.toJson<DateTime?>(lastAttemptedAt),
      'deadLetterCategory': serializer.toJson<String?>(deadLetterCategory),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SmsPendingTransaction copyWith({
    String? id,
    String? providerId,
    String? sender,
    Value<String?> transactionReference = const Value.absent(),
    String? direction,
    String? transactionType,
    int? amountMinor,
    Value<int?> serviceFeeMinor = const Value.absent(),
    Value<int?> vatMinor = const Value.absent(),
    Value<int?> additionalFeesMinor = const Value.absent(),
    Value<int?> totalDeductedMinor = const Value.absent(),
    Value<int?> balanceMinor = const Value.absent(),
    String? currency,
    Value<String?> counterparty = const Value.absent(),
    Value<String?> accountIdentifier = const Value.absent(),
    DateTime? transactionDate,
    Value<DateTime?> receivedAt = const Value.absent(),
    Value<String?> description = const Value.absent(),
    double? confidence,
    String? status,
    String? dedupKey,
    Value<String?> rawMessage = const Value.absent(),
    String? validationWarnings,
    Value<String?> confirmedLedgerType = const Value.absent(),
    Value<int?> confirmedLedgerId = const Value.absent(),
    Value<String?> nativeQueueKey = const Value.absent(),
    String? processingStatus,
    String? classification,
    Value<String?> reviewReason = const Value.absent(),
    bool? needsManualReview,
    bool? autoConfirmed,
    Value<int?> linkedTransactionId = const Value.absent(),
    int? retryCount,
    Value<String?> failureReason = const Value.absent(),
    Value<DateTime?> lastAttemptedAt = const Value.absent(),
    Value<String?> deadLetterCategory = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SmsPendingTransaction(
    id: id ?? this.id,
    providerId: providerId ?? this.providerId,
    sender: sender ?? this.sender,
    transactionReference: transactionReference.present
        ? transactionReference.value
        : this.transactionReference,
    direction: direction ?? this.direction,
    transactionType: transactionType ?? this.transactionType,
    amountMinor: amountMinor ?? this.amountMinor,
    serviceFeeMinor: serviceFeeMinor.present
        ? serviceFeeMinor.value
        : this.serviceFeeMinor,
    vatMinor: vatMinor.present ? vatMinor.value : this.vatMinor,
    additionalFeesMinor: additionalFeesMinor.present
        ? additionalFeesMinor.value
        : this.additionalFeesMinor,
    totalDeductedMinor: totalDeductedMinor.present
        ? totalDeductedMinor.value
        : this.totalDeductedMinor,
    balanceMinor: balanceMinor.present ? balanceMinor.value : this.balanceMinor,
    currency: currency ?? this.currency,
    counterparty: counterparty.present ? counterparty.value : this.counterparty,
    accountIdentifier: accountIdentifier.present
        ? accountIdentifier.value
        : this.accountIdentifier,
    transactionDate: transactionDate ?? this.transactionDate,
    receivedAt: receivedAt.present ? receivedAt.value : this.receivedAt,
    description: description.present ? description.value : this.description,
    confidence: confidence ?? this.confidence,
    status: status ?? this.status,
    dedupKey: dedupKey ?? this.dedupKey,
    rawMessage: rawMessage.present ? rawMessage.value : this.rawMessage,
    validationWarnings: validationWarnings ?? this.validationWarnings,
    confirmedLedgerType: confirmedLedgerType.present
        ? confirmedLedgerType.value
        : this.confirmedLedgerType,
    confirmedLedgerId: confirmedLedgerId.present
        ? confirmedLedgerId.value
        : this.confirmedLedgerId,
    nativeQueueKey: nativeQueueKey.present
        ? nativeQueueKey.value
        : this.nativeQueueKey,
    processingStatus: processingStatus ?? this.processingStatus,
    classification: classification ?? this.classification,
    reviewReason: reviewReason.present ? reviewReason.value : this.reviewReason,
    needsManualReview: needsManualReview ?? this.needsManualReview,
    autoConfirmed: autoConfirmed ?? this.autoConfirmed,
    linkedTransactionId: linkedTransactionId.present
        ? linkedTransactionId.value
        : this.linkedTransactionId,
    retryCount: retryCount ?? this.retryCount,
    failureReason: failureReason.present
        ? failureReason.value
        : this.failureReason,
    lastAttemptedAt: lastAttemptedAt.present
        ? lastAttemptedAt.value
        : this.lastAttemptedAt,
    deadLetterCategory: deadLetterCategory.present
        ? deadLetterCategory.value
        : this.deadLetterCategory,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SmsPendingTransaction copyWithCompanion(
    SmsPendingTransactionsCompanion data,
  ) {
    return SmsPendingTransaction(
      id: data.id.present ? data.id.value : this.id,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      sender: data.sender.present ? data.sender.value : this.sender,
      transactionReference: data.transactionReference.present
          ? data.transactionReference.value
          : this.transactionReference,
      direction: data.direction.present ? data.direction.value : this.direction,
      transactionType: data.transactionType.present
          ? data.transactionType.value
          : this.transactionType,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      serviceFeeMinor: data.serviceFeeMinor.present
          ? data.serviceFeeMinor.value
          : this.serviceFeeMinor,
      vatMinor: data.vatMinor.present ? data.vatMinor.value : this.vatMinor,
      additionalFeesMinor: data.additionalFeesMinor.present
          ? data.additionalFeesMinor.value
          : this.additionalFeesMinor,
      totalDeductedMinor: data.totalDeductedMinor.present
          ? data.totalDeductedMinor.value
          : this.totalDeductedMinor,
      balanceMinor: data.balanceMinor.present
          ? data.balanceMinor.value
          : this.balanceMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      counterparty: data.counterparty.present
          ? data.counterparty.value
          : this.counterparty,
      accountIdentifier: data.accountIdentifier.present
          ? data.accountIdentifier.value
          : this.accountIdentifier,
      transactionDate: data.transactionDate.present
          ? data.transactionDate.value
          : this.transactionDate,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      description: data.description.present
          ? data.description.value
          : this.description,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      status: data.status.present ? data.status.value : this.status,
      dedupKey: data.dedupKey.present ? data.dedupKey.value : this.dedupKey,
      rawMessage: data.rawMessage.present
          ? data.rawMessage.value
          : this.rawMessage,
      validationWarnings: data.validationWarnings.present
          ? data.validationWarnings.value
          : this.validationWarnings,
      confirmedLedgerType: data.confirmedLedgerType.present
          ? data.confirmedLedgerType.value
          : this.confirmedLedgerType,
      confirmedLedgerId: data.confirmedLedgerId.present
          ? data.confirmedLedgerId.value
          : this.confirmedLedgerId,
      nativeQueueKey: data.nativeQueueKey.present
          ? data.nativeQueueKey.value
          : this.nativeQueueKey,
      processingStatus: data.processingStatus.present
          ? data.processingStatus.value
          : this.processingStatus,
      classification: data.classification.present
          ? data.classification.value
          : this.classification,
      reviewReason: data.reviewReason.present
          ? data.reviewReason.value
          : this.reviewReason,
      needsManualReview: data.needsManualReview.present
          ? data.needsManualReview.value
          : this.needsManualReview,
      autoConfirmed: data.autoConfirmed.present
          ? data.autoConfirmed.value
          : this.autoConfirmed,
      linkedTransactionId: data.linkedTransactionId.present
          ? data.linkedTransactionId.value
          : this.linkedTransactionId,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      failureReason: data.failureReason.present
          ? data.failureReason.value
          : this.failureReason,
      lastAttemptedAt: data.lastAttemptedAt.present
          ? data.lastAttemptedAt.value
          : this.lastAttemptedAt,
      deadLetterCategory: data.deadLetterCategory.present
          ? data.deadLetterCategory.value
          : this.deadLetterCategory,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmsPendingTransaction(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('sender: $sender, ')
          ..write('transactionReference: $transactionReference, ')
          ..write('direction: $direction, ')
          ..write('transactionType: $transactionType, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('serviceFeeMinor: $serviceFeeMinor, ')
          ..write('vatMinor: $vatMinor, ')
          ..write('additionalFeesMinor: $additionalFeesMinor, ')
          ..write('totalDeductedMinor: $totalDeductedMinor, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('currency: $currency, ')
          ..write('counterparty: $counterparty, ')
          ..write('accountIdentifier: $accountIdentifier, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('description: $description, ')
          ..write('confidence: $confidence, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('rawMessage: $rawMessage, ')
          ..write('validationWarnings: $validationWarnings, ')
          ..write('confirmedLedgerType: $confirmedLedgerType, ')
          ..write('confirmedLedgerId: $confirmedLedgerId, ')
          ..write('nativeQueueKey: $nativeQueueKey, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('classification: $classification, ')
          ..write('reviewReason: $reviewReason, ')
          ..write('needsManualReview: $needsManualReview, ')
          ..write('autoConfirmed: $autoConfirmed, ')
          ..write('linkedTransactionId: $linkedTransactionId, ')
          ..write('retryCount: $retryCount, ')
          ..write('failureReason: $failureReason, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('deadLetterCategory: $deadLetterCategory, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    providerId,
    sender,
    transactionReference,
    direction,
    transactionType,
    amountMinor,
    serviceFeeMinor,
    vatMinor,
    additionalFeesMinor,
    totalDeductedMinor,
    balanceMinor,
    currency,
    counterparty,
    accountIdentifier,
    transactionDate,
    receivedAt,
    description,
    confidence,
    status,
    dedupKey,
    rawMessage,
    validationWarnings,
    confirmedLedgerType,
    confirmedLedgerId,
    nativeQueueKey,
    processingStatus,
    classification,
    reviewReason,
    needsManualReview,
    autoConfirmed,
    linkedTransactionId,
    retryCount,
    failureReason,
    lastAttemptedAt,
    deadLetterCategory,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmsPendingTransaction &&
          other.id == this.id &&
          other.providerId == this.providerId &&
          other.sender == this.sender &&
          other.transactionReference == this.transactionReference &&
          other.direction == this.direction &&
          other.transactionType == this.transactionType &&
          other.amountMinor == this.amountMinor &&
          other.serviceFeeMinor == this.serviceFeeMinor &&
          other.vatMinor == this.vatMinor &&
          other.additionalFeesMinor == this.additionalFeesMinor &&
          other.totalDeductedMinor == this.totalDeductedMinor &&
          other.balanceMinor == this.balanceMinor &&
          other.currency == this.currency &&
          other.counterparty == this.counterparty &&
          other.accountIdentifier == this.accountIdentifier &&
          other.transactionDate == this.transactionDate &&
          other.receivedAt == this.receivedAt &&
          other.description == this.description &&
          other.confidence == this.confidence &&
          other.status == this.status &&
          other.dedupKey == this.dedupKey &&
          other.rawMessage == this.rawMessage &&
          other.validationWarnings == this.validationWarnings &&
          other.confirmedLedgerType == this.confirmedLedgerType &&
          other.confirmedLedgerId == this.confirmedLedgerId &&
          other.nativeQueueKey == this.nativeQueueKey &&
          other.processingStatus == this.processingStatus &&
          other.classification == this.classification &&
          other.reviewReason == this.reviewReason &&
          other.needsManualReview == this.needsManualReview &&
          other.autoConfirmed == this.autoConfirmed &&
          other.linkedTransactionId == this.linkedTransactionId &&
          other.retryCount == this.retryCount &&
          other.failureReason == this.failureReason &&
          other.lastAttemptedAt == this.lastAttemptedAt &&
          other.deadLetterCategory == this.deadLetterCategory &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SmsPendingTransactionsCompanion
    extends UpdateCompanion<SmsPendingTransaction> {
  final Value<String> id;
  final Value<String> providerId;
  final Value<String> sender;
  final Value<String?> transactionReference;
  final Value<String> direction;
  final Value<String> transactionType;
  final Value<int> amountMinor;
  final Value<int?> serviceFeeMinor;
  final Value<int?> vatMinor;
  final Value<int?> additionalFeesMinor;
  final Value<int?> totalDeductedMinor;
  final Value<int?> balanceMinor;
  final Value<String> currency;
  final Value<String?> counterparty;
  final Value<String?> accountIdentifier;
  final Value<DateTime> transactionDate;
  final Value<DateTime?> receivedAt;
  final Value<String?> description;
  final Value<double> confidence;
  final Value<String> status;
  final Value<String> dedupKey;
  final Value<String?> rawMessage;
  final Value<String> validationWarnings;
  final Value<String?> confirmedLedgerType;
  final Value<int?> confirmedLedgerId;
  final Value<String?> nativeQueueKey;
  final Value<String> processingStatus;
  final Value<String> classification;
  final Value<String?> reviewReason;
  final Value<bool> needsManualReview;
  final Value<bool> autoConfirmed;
  final Value<int?> linkedTransactionId;
  final Value<int> retryCount;
  final Value<String?> failureReason;
  final Value<DateTime?> lastAttemptedAt;
  final Value<String?> deadLetterCategory;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SmsPendingTransactionsCompanion({
    this.id = const Value.absent(),
    this.providerId = const Value.absent(),
    this.sender = const Value.absent(),
    this.transactionReference = const Value.absent(),
    this.direction = const Value.absent(),
    this.transactionType = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.serviceFeeMinor = const Value.absent(),
    this.vatMinor = const Value.absent(),
    this.additionalFeesMinor = const Value.absent(),
    this.totalDeductedMinor = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.accountIdentifier = const Value.absent(),
    this.transactionDate = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.description = const Value.absent(),
    this.confidence = const Value.absent(),
    this.status = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.rawMessage = const Value.absent(),
    this.validationWarnings = const Value.absent(),
    this.confirmedLedgerType = const Value.absent(),
    this.confirmedLedgerId = const Value.absent(),
    this.nativeQueueKey = const Value.absent(),
    this.processingStatus = const Value.absent(),
    this.classification = const Value.absent(),
    this.reviewReason = const Value.absent(),
    this.needsManualReview = const Value.absent(),
    this.autoConfirmed = const Value.absent(),
    this.linkedTransactionId = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.lastAttemptedAt = const Value.absent(),
    this.deadLetterCategory = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SmsPendingTransactionsCompanion.insert({
    required String id,
    required String providerId,
    required String sender,
    this.transactionReference = const Value.absent(),
    required String direction,
    required String transactionType,
    required int amountMinor,
    this.serviceFeeMinor = const Value.absent(),
    this.vatMinor = const Value.absent(),
    this.additionalFeesMinor = const Value.absent(),
    this.totalDeductedMinor = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.accountIdentifier = const Value.absent(),
    required DateTime transactionDate,
    this.receivedAt = const Value.absent(),
    this.description = const Value.absent(),
    this.confidence = const Value.absent(),
    this.status = const Value.absent(),
    required String dedupKey,
    this.rawMessage = const Value.absent(),
    this.validationWarnings = const Value.absent(),
    this.confirmedLedgerType = const Value.absent(),
    this.confirmedLedgerId = const Value.absent(),
    this.nativeQueueKey = const Value.absent(),
    this.processingStatus = const Value.absent(),
    this.classification = const Value.absent(),
    this.reviewReason = const Value.absent(),
    this.needsManualReview = const Value.absent(),
    this.autoConfirmed = const Value.absent(),
    this.linkedTransactionId = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.lastAttemptedAt = const Value.absent(),
    this.deadLetterCategory = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       providerId = Value(providerId),
       sender = Value(sender),
       direction = Value(direction),
       transactionType = Value(transactionType),
       amountMinor = Value(amountMinor),
       transactionDate = Value(transactionDate),
       dedupKey = Value(dedupKey);
  static Insertable<SmsPendingTransaction> custom({
    Expression<String>? id,
    Expression<String>? providerId,
    Expression<String>? sender,
    Expression<String>? transactionReference,
    Expression<String>? direction,
    Expression<String>? transactionType,
    Expression<int>? amountMinor,
    Expression<int>? serviceFeeMinor,
    Expression<int>? vatMinor,
    Expression<int>? additionalFeesMinor,
    Expression<int>? totalDeductedMinor,
    Expression<int>? balanceMinor,
    Expression<String>? currency,
    Expression<String>? counterparty,
    Expression<String>? accountIdentifier,
    Expression<DateTime>? transactionDate,
    Expression<DateTime>? receivedAt,
    Expression<String>? description,
    Expression<double>? confidence,
    Expression<String>? status,
    Expression<String>? dedupKey,
    Expression<String>? rawMessage,
    Expression<String>? validationWarnings,
    Expression<String>? confirmedLedgerType,
    Expression<int>? confirmedLedgerId,
    Expression<String>? nativeQueueKey,
    Expression<String>? processingStatus,
    Expression<String>? classification,
    Expression<String>? reviewReason,
    Expression<bool>? needsManualReview,
    Expression<bool>? autoConfirmed,
    Expression<int>? linkedTransactionId,
    Expression<int>? retryCount,
    Expression<String>? failureReason,
    Expression<DateTime>? lastAttemptedAt,
    Expression<String>? deadLetterCategory,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (sender != null) 'sender': sender,
      if (transactionReference != null)
        'transaction_reference': transactionReference,
      if (direction != null) 'direction': direction,
      if (transactionType != null) 'transaction_type': transactionType,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (serviceFeeMinor != null) 'service_fee_minor': serviceFeeMinor,
      if (vatMinor != null) 'vat_minor': vatMinor,
      if (additionalFeesMinor != null)
        'additional_fees_minor': additionalFeesMinor,
      if (totalDeductedMinor != null)
        'total_deducted_minor': totalDeductedMinor,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (currency != null) 'currency': currency,
      if (counterparty != null) 'counterparty': counterparty,
      if (accountIdentifier != null) 'account_identifier': accountIdentifier,
      if (transactionDate != null) 'transaction_date': transactionDate,
      if (receivedAt != null) 'received_at': receivedAt,
      if (description != null) 'description': description,
      if (confidence != null) 'confidence': confidence,
      if (status != null) 'status': status,
      if (dedupKey != null) 'dedup_key': dedupKey,
      if (rawMessage != null) 'raw_message': rawMessage,
      if (validationWarnings != null) 'validation_warnings': validationWarnings,
      if (confirmedLedgerType != null)
        'confirmed_ledger_type': confirmedLedgerType,
      if (confirmedLedgerId != null) 'confirmed_ledger_id': confirmedLedgerId,
      if (nativeQueueKey != null) 'native_queue_key': nativeQueueKey,
      if (processingStatus != null) 'processing_status': processingStatus,
      if (classification != null) 'classification': classification,
      if (reviewReason != null) 'review_reason': reviewReason,
      if (needsManualReview != null) 'needs_manual_review': needsManualReview,
      if (autoConfirmed != null) 'auto_confirmed': autoConfirmed,
      if (linkedTransactionId != null)
        'linked_transaction_id': linkedTransactionId,
      if (retryCount != null) 'retry_count': retryCount,
      if (failureReason != null) 'failure_reason': failureReason,
      if (lastAttemptedAt != null) 'last_attempted_at': lastAttemptedAt,
      if (deadLetterCategory != null)
        'dead_letter_category': deadLetterCategory,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SmsPendingTransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? providerId,
    Value<String>? sender,
    Value<String?>? transactionReference,
    Value<String>? direction,
    Value<String>? transactionType,
    Value<int>? amountMinor,
    Value<int?>? serviceFeeMinor,
    Value<int?>? vatMinor,
    Value<int?>? additionalFeesMinor,
    Value<int?>? totalDeductedMinor,
    Value<int?>? balanceMinor,
    Value<String>? currency,
    Value<String?>? counterparty,
    Value<String?>? accountIdentifier,
    Value<DateTime>? transactionDate,
    Value<DateTime?>? receivedAt,
    Value<String?>? description,
    Value<double>? confidence,
    Value<String>? status,
    Value<String>? dedupKey,
    Value<String?>? rawMessage,
    Value<String>? validationWarnings,
    Value<String?>? confirmedLedgerType,
    Value<int?>? confirmedLedgerId,
    Value<String?>? nativeQueueKey,
    Value<String>? processingStatus,
    Value<String>? classification,
    Value<String?>? reviewReason,
    Value<bool>? needsManualReview,
    Value<bool>? autoConfirmed,
    Value<int?>? linkedTransactionId,
    Value<int>? retryCount,
    Value<String?>? failureReason,
    Value<DateTime?>? lastAttemptedAt,
    Value<String?>? deadLetterCategory,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SmsPendingTransactionsCompanion(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      sender: sender ?? this.sender,
      transactionReference: transactionReference ?? this.transactionReference,
      direction: direction ?? this.direction,
      transactionType: transactionType ?? this.transactionType,
      amountMinor: amountMinor ?? this.amountMinor,
      serviceFeeMinor: serviceFeeMinor ?? this.serviceFeeMinor,
      vatMinor: vatMinor ?? this.vatMinor,
      additionalFeesMinor: additionalFeesMinor ?? this.additionalFeesMinor,
      totalDeductedMinor: totalDeductedMinor ?? this.totalDeductedMinor,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      currency: currency ?? this.currency,
      counterparty: counterparty ?? this.counterparty,
      accountIdentifier: accountIdentifier ?? this.accountIdentifier,
      transactionDate: transactionDate ?? this.transactionDate,
      receivedAt: receivedAt ?? this.receivedAt,
      description: description ?? this.description,
      confidence: confidence ?? this.confidence,
      status: status ?? this.status,
      dedupKey: dedupKey ?? this.dedupKey,
      rawMessage: rawMessage ?? this.rawMessage,
      validationWarnings: validationWarnings ?? this.validationWarnings,
      confirmedLedgerType: confirmedLedgerType ?? this.confirmedLedgerType,
      confirmedLedgerId: confirmedLedgerId ?? this.confirmedLedgerId,
      nativeQueueKey: nativeQueueKey ?? this.nativeQueueKey,
      processingStatus: processingStatus ?? this.processingStatus,
      classification: classification ?? this.classification,
      reviewReason: reviewReason ?? this.reviewReason,
      needsManualReview: needsManualReview ?? this.needsManualReview,
      autoConfirmed: autoConfirmed ?? this.autoConfirmed,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      retryCount: retryCount ?? this.retryCount,
      failureReason: failureReason ?? this.failureReason,
      lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
      deadLetterCategory: deadLetterCategory ?? this.deadLetterCategory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (transactionReference.present) {
      map['transaction_reference'] = Variable<String>(
        transactionReference.value,
      );
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (transactionType.present) {
      map['transaction_type'] = Variable<String>(transactionType.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (serviceFeeMinor.present) {
      map['service_fee_minor'] = Variable<int>(serviceFeeMinor.value);
    }
    if (vatMinor.present) {
      map['vat_minor'] = Variable<int>(vatMinor.value);
    }
    if (additionalFeesMinor.present) {
      map['additional_fees_minor'] = Variable<int>(additionalFeesMinor.value);
    }
    if (totalDeductedMinor.present) {
      map['total_deducted_minor'] = Variable<int>(totalDeductedMinor.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (counterparty.present) {
      map['counterparty'] = Variable<String>(counterparty.value);
    }
    if (accountIdentifier.present) {
      map['account_identifier'] = Variable<String>(accountIdentifier.value);
    }
    if (transactionDate.present) {
      map['transaction_date'] = Variable<DateTime>(transactionDate.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dedupKey.present) {
      map['dedup_key'] = Variable<String>(dedupKey.value);
    }
    if (rawMessage.present) {
      map['raw_message'] = Variable<String>(rawMessage.value);
    }
    if (validationWarnings.present) {
      map['validation_warnings'] = Variable<String>(validationWarnings.value);
    }
    if (confirmedLedgerType.present) {
      map['confirmed_ledger_type'] = Variable<String>(
        confirmedLedgerType.value,
      );
    }
    if (confirmedLedgerId.present) {
      map['confirmed_ledger_id'] = Variable<int>(confirmedLedgerId.value);
    }
    if (nativeQueueKey.present) {
      map['native_queue_key'] = Variable<String>(nativeQueueKey.value);
    }
    if (processingStatus.present) {
      map['processing_status'] = Variable<String>(processingStatus.value);
    }
    if (classification.present) {
      map['classification'] = Variable<String>(classification.value);
    }
    if (reviewReason.present) {
      map['review_reason'] = Variable<String>(reviewReason.value);
    }
    if (needsManualReview.present) {
      map['needs_manual_review'] = Variable<bool>(needsManualReview.value);
    }
    if (autoConfirmed.present) {
      map['auto_confirmed'] = Variable<bool>(autoConfirmed.value);
    }
    if (linkedTransactionId.present) {
      map['linked_transaction_id'] = Variable<int>(linkedTransactionId.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (failureReason.present) {
      map['failure_reason'] = Variable<String>(failureReason.value);
    }
    if (lastAttemptedAt.present) {
      map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt.value);
    }
    if (deadLetterCategory.present) {
      map['dead_letter_category'] = Variable<String>(deadLetterCategory.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SmsPendingTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('sender: $sender, ')
          ..write('transactionReference: $transactionReference, ')
          ..write('direction: $direction, ')
          ..write('transactionType: $transactionType, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('serviceFeeMinor: $serviceFeeMinor, ')
          ..write('vatMinor: $vatMinor, ')
          ..write('additionalFeesMinor: $additionalFeesMinor, ')
          ..write('totalDeductedMinor: $totalDeductedMinor, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('currency: $currency, ')
          ..write('counterparty: $counterparty, ')
          ..write('accountIdentifier: $accountIdentifier, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('description: $description, ')
          ..write('confidence: $confidence, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('rawMessage: $rawMessage, ')
          ..write('validationWarnings: $validationWarnings, ')
          ..write('confirmedLedgerType: $confirmedLedgerType, ')
          ..write('confirmedLedgerId: $confirmedLedgerId, ')
          ..write('nativeQueueKey: $nativeQueueKey, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('classification: $classification, ')
          ..write('reviewReason: $reviewReason, ')
          ..write('needsManualReview: $needsManualReview, ')
          ..write('autoConfirmed: $autoConfirmed, ')
          ..write('linkedTransactionId: $linkedTransactionId, ')
          ..write('retryCount: $retryCount, ')
          ..write('failureReason: $failureReason, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('deadLetterCategory: $deadLetterCategory, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SmsDeadLettersTable extends SmsDeadLetters
    with TableInfo<$SmsDeadLettersTable, SmsDeadLetter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsDeadLettersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nativeQueueKeyMeta = const VerificationMeta(
    'nativeQueueKey',
  );
  @override
  late final GeneratedColumn<String> nativeQueueKey = GeneratedColumn<String>(
    'native_queue_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _processingStatusMeta = const VerificationMeta(
    'processingStatus',
  );
  @override
  late final GeneratedColumn<String> processingStatus = GeneratedColumn<String>(
    'processing_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('retrying'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstReceivedAtMeta = const VerificationMeta(
    'firstReceivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstReceivedAt =
      GeneratedColumn<DateTime>(
        'first_received_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastAttemptedAtMeta = const VerificationMeta(
    'lastAttemptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptedAt =
      GeneratedColumn<DateTime>(
        'last_attempted_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _nextRetryAtMeta = const VerificationMeta(
    'nextRetryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
    'next_retry_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diagnosticInfoMeta = const VerificationMeta(
    'diagnosticInfo',
  );
  @override
  late final GeneratedColumn<String> diagnosticInfo = GeneratedColumn<String>(
    'diagnostic_info',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _needsManualReviewMeta = const VerificationMeta(
    'needsManualReview',
  );
  @override
  late final GeneratedColumn<bool> needsManualReview = GeneratedColumn<bool>(
    'needs_manual_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_manual_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nativeQueueKey,
    providerId,
    sender,
    processingStatus,
    retryCount,
    firstReceivedAt,
    lastAttemptedAt,
    nextRetryAt,
    lastError,
    diagnosticInfo,
    needsManualReview,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_dead_letters';
  @override
  VerificationContext validateIntegrity(
    Insertable<SmsDeadLetter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('native_queue_key')) {
      context.handle(
        _nativeQueueKeyMeta,
        nativeQueueKey.isAcceptableOrUnknown(
          data['native_queue_key']!,
          _nativeQueueKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nativeQueueKeyMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('processing_status')) {
      context.handle(
        _processingStatusMeta,
        processingStatus.isAcceptableOrUnknown(
          data['processing_status']!,
          _processingStatusMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('first_received_at')) {
      context.handle(
        _firstReceivedAtMeta,
        firstReceivedAt.isAcceptableOrUnknown(
          data['first_received_at']!,
          _firstReceivedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstReceivedAtMeta);
    }
    if (data.containsKey('last_attempted_at')) {
      context.handle(
        _lastAttemptedAtMeta,
        lastAttemptedAt.isAcceptableOrUnknown(
          data['last_attempted_at']!,
          _lastAttemptedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAttemptedAtMeta);
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
        _nextRetryAtMeta,
        nextRetryAt.isAcceptableOrUnknown(
          data['next_retry_at']!,
          _nextRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('diagnostic_info')) {
      context.handle(
        _diagnosticInfoMeta,
        diagnosticInfo.isAcceptableOrUnknown(
          data['diagnostic_info']!,
          _diagnosticInfoMeta,
        ),
      );
    }
    if (data.containsKey('needs_manual_review')) {
      context.handle(
        _needsManualReviewMeta,
        needsManualReview.isAcceptableOrUnknown(
          data['needs_manual_review']!,
          _needsManualReviewMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SmsDeadLetter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsDeadLetter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nativeQueueKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_queue_key'],
      )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      ),
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      processingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processing_status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      firstReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_received_at'],
      )!,
      lastAttemptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempted_at'],
      )!,
      nextRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_retry_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      diagnosticInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnostic_info'],
      ),
      needsManualReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_manual_review'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SmsDeadLettersTable createAlias(String alias) {
    return $SmsDeadLettersTable(attachedDatabase, alias);
  }
}

class SmsDeadLetter extends DataClass implements Insertable<SmsDeadLetter> {
  final String id;
  final String nativeQueueKey;
  final String? providerId;
  final String sender;
  final String processingStatus;
  final int retryCount;
  final DateTime firstReceivedAt;
  final DateTime lastAttemptedAt;
  final DateTime? nextRetryAt;
  final String? lastError;
  final String? diagnosticInfo;
  final bool needsManualReview;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SmsDeadLetter({
    required this.id,
    required this.nativeQueueKey,
    this.providerId,
    required this.sender,
    required this.processingStatus,
    required this.retryCount,
    required this.firstReceivedAt,
    required this.lastAttemptedAt,
    this.nextRetryAt,
    this.lastError,
    this.diagnosticInfo,
    required this.needsManualReview,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['native_queue_key'] = Variable<String>(nativeQueueKey);
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<String>(providerId);
    }
    map['sender'] = Variable<String>(sender);
    map['processing_status'] = Variable<String>(processingStatus);
    map['retry_count'] = Variable<int>(retryCount);
    map['first_received_at'] = Variable<DateTime>(firstReceivedAt);
    map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || diagnosticInfo != null) {
      map['diagnostic_info'] = Variable<String>(diagnosticInfo);
    }
    map['needs_manual_review'] = Variable<bool>(needsManualReview);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SmsDeadLettersCompanion toCompanion(bool nullToAbsent) {
    return SmsDeadLettersCompanion(
      id: Value(id),
      nativeQueueKey: Value(nativeQueueKey),
      providerId: providerId == null && nullToAbsent
          ? const Value.absent()
          : Value(providerId),
      sender: Value(sender),
      processingStatus: Value(processingStatus),
      retryCount: Value(retryCount),
      firstReceivedAt: Value(firstReceivedAt),
      lastAttemptedAt: Value(lastAttemptedAt),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      diagnosticInfo: diagnosticInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(diagnosticInfo),
      needsManualReview: Value(needsManualReview),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SmsDeadLetter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmsDeadLetter(
      id: serializer.fromJson<String>(json['id']),
      nativeQueueKey: serializer.fromJson<String>(json['nativeQueueKey']),
      providerId: serializer.fromJson<String?>(json['providerId']),
      sender: serializer.fromJson<String>(json['sender']),
      processingStatus: serializer.fromJson<String>(json['processingStatus']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      firstReceivedAt: serializer.fromJson<DateTime>(json['firstReceivedAt']),
      lastAttemptedAt: serializer.fromJson<DateTime>(json['lastAttemptedAt']),
      nextRetryAt: serializer.fromJson<DateTime?>(json['nextRetryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      diagnosticInfo: serializer.fromJson<String?>(json['diagnosticInfo']),
      needsManualReview: serializer.fromJson<bool>(json['needsManualReview']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nativeQueueKey': serializer.toJson<String>(nativeQueueKey),
      'providerId': serializer.toJson<String?>(providerId),
      'sender': serializer.toJson<String>(sender),
      'processingStatus': serializer.toJson<String>(processingStatus),
      'retryCount': serializer.toJson<int>(retryCount),
      'firstReceivedAt': serializer.toJson<DateTime>(firstReceivedAt),
      'lastAttemptedAt': serializer.toJson<DateTime>(lastAttemptedAt),
      'nextRetryAt': serializer.toJson<DateTime?>(nextRetryAt),
      'lastError': serializer.toJson<String?>(lastError),
      'diagnosticInfo': serializer.toJson<String?>(diagnosticInfo),
      'needsManualReview': serializer.toJson<bool>(needsManualReview),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SmsDeadLetter copyWith({
    String? id,
    String? nativeQueueKey,
    Value<String?> providerId = const Value.absent(),
    String? sender,
    String? processingStatus,
    int? retryCount,
    DateTime? firstReceivedAt,
    DateTime? lastAttemptedAt,
    Value<DateTime?> nextRetryAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    Value<String?> diagnosticInfo = const Value.absent(),
    bool? needsManualReview,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SmsDeadLetter(
    id: id ?? this.id,
    nativeQueueKey: nativeQueueKey ?? this.nativeQueueKey,
    providerId: providerId.present ? providerId.value : this.providerId,
    sender: sender ?? this.sender,
    processingStatus: processingStatus ?? this.processingStatus,
    retryCount: retryCount ?? this.retryCount,
    firstReceivedAt: firstReceivedAt ?? this.firstReceivedAt,
    lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
    nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    diagnosticInfo: diagnosticInfo.present
        ? diagnosticInfo.value
        : this.diagnosticInfo,
    needsManualReview: needsManualReview ?? this.needsManualReview,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SmsDeadLetter copyWithCompanion(SmsDeadLettersCompanion data) {
    return SmsDeadLetter(
      id: data.id.present ? data.id.value : this.id,
      nativeQueueKey: data.nativeQueueKey.present
          ? data.nativeQueueKey.value
          : this.nativeQueueKey,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      sender: data.sender.present ? data.sender.value : this.sender,
      processingStatus: data.processingStatus.present
          ? data.processingStatus.value
          : this.processingStatus,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      firstReceivedAt: data.firstReceivedAt.present
          ? data.firstReceivedAt.value
          : this.firstReceivedAt,
      lastAttemptedAt: data.lastAttemptedAt.present
          ? data.lastAttemptedAt.value
          : this.lastAttemptedAt,
      nextRetryAt: data.nextRetryAt.present
          ? data.nextRetryAt.value
          : this.nextRetryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      diagnosticInfo: data.diagnosticInfo.present
          ? data.diagnosticInfo.value
          : this.diagnosticInfo,
      needsManualReview: data.needsManualReview.present
          ? data.needsManualReview.value
          : this.needsManualReview,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmsDeadLetter(')
          ..write('id: $id, ')
          ..write('nativeQueueKey: $nativeQueueKey, ')
          ..write('providerId: $providerId, ')
          ..write('sender: $sender, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('firstReceivedAt: $firstReceivedAt, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('diagnosticInfo: $diagnosticInfo, ')
          ..write('needsManualReview: $needsManualReview, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nativeQueueKey,
    providerId,
    sender,
    processingStatus,
    retryCount,
    firstReceivedAt,
    lastAttemptedAt,
    nextRetryAt,
    lastError,
    diagnosticInfo,
    needsManualReview,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmsDeadLetter &&
          other.id == this.id &&
          other.nativeQueueKey == this.nativeQueueKey &&
          other.providerId == this.providerId &&
          other.sender == this.sender &&
          other.processingStatus == this.processingStatus &&
          other.retryCount == this.retryCount &&
          other.firstReceivedAt == this.firstReceivedAt &&
          other.lastAttemptedAt == this.lastAttemptedAt &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastError == this.lastError &&
          other.diagnosticInfo == this.diagnosticInfo &&
          other.needsManualReview == this.needsManualReview &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SmsDeadLettersCompanion extends UpdateCompanion<SmsDeadLetter> {
  final Value<String> id;
  final Value<String> nativeQueueKey;
  final Value<String?> providerId;
  final Value<String> sender;
  final Value<String> processingStatus;
  final Value<int> retryCount;
  final Value<DateTime> firstReceivedAt;
  final Value<DateTime> lastAttemptedAt;
  final Value<DateTime?> nextRetryAt;
  final Value<String?> lastError;
  final Value<String?> diagnosticInfo;
  final Value<bool> needsManualReview;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SmsDeadLettersCompanion({
    this.id = const Value.absent(),
    this.nativeQueueKey = const Value.absent(),
    this.providerId = const Value.absent(),
    this.sender = const Value.absent(),
    this.processingStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.firstReceivedAt = const Value.absent(),
    this.lastAttemptedAt = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.diagnosticInfo = const Value.absent(),
    this.needsManualReview = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SmsDeadLettersCompanion.insert({
    required String id,
    required String nativeQueueKey,
    this.providerId = const Value.absent(),
    required String sender,
    this.processingStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    required DateTime firstReceivedAt,
    required DateTime lastAttemptedAt,
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.diagnosticInfo = const Value.absent(),
    this.needsManualReview = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nativeQueueKey = Value(nativeQueueKey),
       sender = Value(sender),
       firstReceivedAt = Value(firstReceivedAt),
       lastAttemptedAt = Value(lastAttemptedAt);
  static Insertable<SmsDeadLetter> custom({
    Expression<String>? id,
    Expression<String>? nativeQueueKey,
    Expression<String>? providerId,
    Expression<String>? sender,
    Expression<String>? processingStatus,
    Expression<int>? retryCount,
    Expression<DateTime>? firstReceivedAt,
    Expression<DateTime>? lastAttemptedAt,
    Expression<DateTime>? nextRetryAt,
    Expression<String>? lastError,
    Expression<String>? diagnosticInfo,
    Expression<bool>? needsManualReview,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nativeQueueKey != null) 'native_queue_key': nativeQueueKey,
      if (providerId != null) 'provider_id': providerId,
      if (sender != null) 'sender': sender,
      if (processingStatus != null) 'processing_status': processingStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (firstReceivedAt != null) 'first_received_at': firstReceivedAt,
      if (lastAttemptedAt != null) 'last_attempted_at': lastAttemptedAt,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastError != null) 'last_error': lastError,
      if (diagnosticInfo != null) 'diagnostic_info': diagnosticInfo,
      if (needsManualReview != null) 'needs_manual_review': needsManualReview,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SmsDeadLettersCompanion copyWith({
    Value<String>? id,
    Value<String>? nativeQueueKey,
    Value<String?>? providerId,
    Value<String>? sender,
    Value<String>? processingStatus,
    Value<int>? retryCount,
    Value<DateTime>? firstReceivedAt,
    Value<DateTime>? lastAttemptedAt,
    Value<DateTime?>? nextRetryAt,
    Value<String?>? lastError,
    Value<String?>? diagnosticInfo,
    Value<bool>? needsManualReview,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SmsDeadLettersCompanion(
      id: id ?? this.id,
      nativeQueueKey: nativeQueueKey ?? this.nativeQueueKey,
      providerId: providerId ?? this.providerId,
      sender: sender ?? this.sender,
      processingStatus: processingStatus ?? this.processingStatus,
      retryCount: retryCount ?? this.retryCount,
      firstReceivedAt: firstReceivedAt ?? this.firstReceivedAt,
      lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastError: lastError ?? this.lastError,
      diagnosticInfo: diagnosticInfo ?? this.diagnosticInfo,
      needsManualReview: needsManualReview ?? this.needsManualReview,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nativeQueueKey.present) {
      map['native_queue_key'] = Variable<String>(nativeQueueKey.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (processingStatus.present) {
      map['processing_status'] = Variable<String>(processingStatus.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (firstReceivedAt.present) {
      map['first_received_at'] = Variable<DateTime>(firstReceivedAt.value);
    }
    if (lastAttemptedAt.present) {
      map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (diagnosticInfo.present) {
      map['diagnostic_info'] = Variable<String>(diagnosticInfo.value);
    }
    if (needsManualReview.present) {
      map['needs_manual_review'] = Variable<bool>(needsManualReview.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SmsDeadLettersCompanion(')
          ..write('id: $id, ')
          ..write('nativeQueueKey: $nativeQueueKey, ')
          ..write('providerId: $providerId, ')
          ..write('sender: $sender, ')
          ..write('processingStatus: $processingStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('firstReceivedAt: $firstReceivedAt, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('diagnosticInfo: $diagnosticInfo, ')
          ..write('needsManualReview: $needsManualReview, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OwnAccountTransfersTable extends OwnAccountTransfers
    with TableInfo<$OwnAccountTransfersTable, OwnAccountTransfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnAccountTransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceAccountMeta = const VerificationMeta(
    'sourceAccount',
  );
  @override
  late final GeneratedColumn<String> sourceAccount = GeneratedColumn<String>(
    'source_account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationAccountMeta =
      const VerificationMeta('destinationAccount');
  @override
  late final GeneratedColumn<String> destinationAccount =
      GeneratedColumn<String>(
        'destination_account',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeMinorMeta = const VerificationMeta(
    'feeMinor',
  );
  @override
  late final GeneratedColumn<int> feeMinor = GeneratedColumn<int>(
    'fee_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _transferDateMeta = const VerificationMeta(
    'transferDate',
  );
  @override
  late final GeneratedColumn<DateTime> transferDate = GeneratedColumn<DateTime>(
    'transfer_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('confirmed'),
  );
  static const VerificationMeta _dedupKeyMeta = const VerificationMeta(
    'dedupKey',
  );
  @override
  late final GeneratedColumn<String> dedupKey = GeneratedColumn<String>(
    'dedup_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _feeExpenseIdMeta = const VerificationMeta(
    'feeExpenseId',
  );
  @override
  late final GeneratedColumn<int> feeExpenseId = GeneratedColumn<int>(
    'fee_expense_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceAccount,
    destinationAccount,
    amountMinor,
    feeMinor,
    transferDate,
    reference,
    status,
    dedupKey,
    feeExpenseId,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'own_account_transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnAccountTransfer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_account')) {
      context.handle(
        _sourceAccountMeta,
        sourceAccount.isAcceptableOrUnknown(
          data['source_account']!,
          _sourceAccountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceAccountMeta);
    }
    if (data.containsKey('destination_account')) {
      context.handle(
        _destinationAccountMeta,
        destinationAccount.isAcceptableOrUnknown(
          data['destination_account']!,
          _destinationAccountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationAccountMeta);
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
    if (data.containsKey('fee_minor')) {
      context.handle(
        _feeMinorMeta,
        feeMinor.isAcceptableOrUnknown(data['fee_minor']!, _feeMinorMeta),
      );
    }
    if (data.containsKey('transfer_date')) {
      context.handle(
        _transferDateMeta,
        transferDate.isAcceptableOrUnknown(
          data['transfer_date']!,
          _transferDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transferDateMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('dedup_key')) {
      context.handle(
        _dedupKeyMeta,
        dedupKey.isAcceptableOrUnknown(data['dedup_key']!, _dedupKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupKeyMeta);
    }
    if (data.containsKey('fee_expense_id')) {
      context.handle(
        _feeExpenseIdMeta,
        feeExpenseId.isAcceptableOrUnknown(
          data['fee_expense_id']!,
          _feeExpenseIdMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OwnAccountTransfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnAccountTransfer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_account'],
      )!,
      destinationAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_account'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      feeMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_minor'],
      )!,
      transferDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}transfer_date'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dedupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_key'],
      )!,
      feeExpenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_expense_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OwnAccountTransfersTable createAlias(String alias) {
    return $OwnAccountTransfersTable(attachedDatabase, alias);
  }
}

class OwnAccountTransfer extends DataClass
    implements Insertable<OwnAccountTransfer> {
  final int id;
  final String sourceAccount;
  final String destinationAccount;
  final int amountMinor;
  final int feeMinor;
  final DateTime transferDate;
  final String? reference;
  final String status;
  final String dedupKey;
  final int? feeExpenseId;
  final String? notes;
  final DateTime createdAt;
  const OwnAccountTransfer({
    required this.id,
    required this.sourceAccount,
    required this.destinationAccount,
    required this.amountMinor,
    required this.feeMinor,
    required this.transferDate,
    this.reference,
    required this.status,
    required this.dedupKey,
    this.feeExpenseId,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_account'] = Variable<String>(sourceAccount);
    map['destination_account'] = Variable<String>(destinationAccount);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['fee_minor'] = Variable<int>(feeMinor);
    map['transfer_date'] = Variable<DateTime>(transferDate);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['status'] = Variable<String>(status);
    map['dedup_key'] = Variable<String>(dedupKey);
    if (!nullToAbsent || feeExpenseId != null) {
      map['fee_expense_id'] = Variable<int>(feeExpenseId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OwnAccountTransfersCompanion toCompanion(bool nullToAbsent) {
    return OwnAccountTransfersCompanion(
      id: Value(id),
      sourceAccount: Value(sourceAccount),
      destinationAccount: Value(destinationAccount),
      amountMinor: Value(amountMinor),
      feeMinor: Value(feeMinor),
      transferDate: Value(transferDate),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      status: Value(status),
      dedupKey: Value(dedupKey),
      feeExpenseId: feeExpenseId == null && nullToAbsent
          ? const Value.absent()
          : Value(feeExpenseId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory OwnAccountTransfer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnAccountTransfer(
      id: serializer.fromJson<int>(json['id']),
      sourceAccount: serializer.fromJson<String>(json['sourceAccount']),
      destinationAccount: serializer.fromJson<String>(
        json['destinationAccount'],
      ),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      feeMinor: serializer.fromJson<int>(json['feeMinor']),
      transferDate: serializer.fromJson<DateTime>(json['transferDate']),
      reference: serializer.fromJson<String?>(json['reference']),
      status: serializer.fromJson<String>(json['status']),
      dedupKey: serializer.fromJson<String>(json['dedupKey']),
      feeExpenseId: serializer.fromJson<int?>(json['feeExpenseId']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceAccount': serializer.toJson<String>(sourceAccount),
      'destinationAccount': serializer.toJson<String>(destinationAccount),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'feeMinor': serializer.toJson<int>(feeMinor),
      'transferDate': serializer.toJson<DateTime>(transferDate),
      'reference': serializer.toJson<String?>(reference),
      'status': serializer.toJson<String>(status),
      'dedupKey': serializer.toJson<String>(dedupKey),
      'feeExpenseId': serializer.toJson<int?>(feeExpenseId),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OwnAccountTransfer copyWith({
    int? id,
    String? sourceAccount,
    String? destinationAccount,
    int? amountMinor,
    int? feeMinor,
    DateTime? transferDate,
    Value<String?> reference = const Value.absent(),
    String? status,
    String? dedupKey,
    Value<int?> feeExpenseId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => OwnAccountTransfer(
    id: id ?? this.id,
    sourceAccount: sourceAccount ?? this.sourceAccount,
    destinationAccount: destinationAccount ?? this.destinationAccount,
    amountMinor: amountMinor ?? this.amountMinor,
    feeMinor: feeMinor ?? this.feeMinor,
    transferDate: transferDate ?? this.transferDate,
    reference: reference.present ? reference.value : this.reference,
    status: status ?? this.status,
    dedupKey: dedupKey ?? this.dedupKey,
    feeExpenseId: feeExpenseId.present ? feeExpenseId.value : this.feeExpenseId,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  OwnAccountTransfer copyWithCompanion(OwnAccountTransfersCompanion data) {
    return OwnAccountTransfer(
      id: data.id.present ? data.id.value : this.id,
      sourceAccount: data.sourceAccount.present
          ? data.sourceAccount.value
          : this.sourceAccount,
      destinationAccount: data.destinationAccount.present
          ? data.destinationAccount.value
          : this.destinationAccount,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      feeMinor: data.feeMinor.present ? data.feeMinor.value : this.feeMinor,
      transferDate: data.transferDate.present
          ? data.transferDate.value
          : this.transferDate,
      reference: data.reference.present ? data.reference.value : this.reference,
      status: data.status.present ? data.status.value : this.status,
      dedupKey: data.dedupKey.present ? data.dedupKey.value : this.dedupKey,
      feeExpenseId: data.feeExpenseId.present
          ? data.feeExpenseId.value
          : this.feeExpenseId,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnAccountTransfer(')
          ..write('id: $id, ')
          ..write('sourceAccount: $sourceAccount, ')
          ..write('destinationAccount: $destinationAccount, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('feeMinor: $feeMinor, ')
          ..write('transferDate: $transferDate, ')
          ..write('reference: $reference, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('feeExpenseId: $feeExpenseId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceAccount,
    destinationAccount,
    amountMinor,
    feeMinor,
    transferDate,
    reference,
    status,
    dedupKey,
    feeExpenseId,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnAccountTransfer &&
          other.id == this.id &&
          other.sourceAccount == this.sourceAccount &&
          other.destinationAccount == this.destinationAccount &&
          other.amountMinor == this.amountMinor &&
          other.feeMinor == this.feeMinor &&
          other.transferDate == this.transferDate &&
          other.reference == this.reference &&
          other.status == this.status &&
          other.dedupKey == this.dedupKey &&
          other.feeExpenseId == this.feeExpenseId &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class OwnAccountTransfersCompanion extends UpdateCompanion<OwnAccountTransfer> {
  final Value<int> id;
  final Value<String> sourceAccount;
  final Value<String> destinationAccount;
  final Value<int> amountMinor;
  final Value<int> feeMinor;
  final Value<DateTime> transferDate;
  final Value<String?> reference;
  final Value<String> status;
  final Value<String> dedupKey;
  final Value<int?> feeExpenseId;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const OwnAccountTransfersCompanion({
    this.id = const Value.absent(),
    this.sourceAccount = const Value.absent(),
    this.destinationAccount = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.feeMinor = const Value.absent(),
    this.transferDate = const Value.absent(),
    this.reference = const Value.absent(),
    this.status = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.feeExpenseId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OwnAccountTransfersCompanion.insert({
    this.id = const Value.absent(),
    required String sourceAccount,
    required String destinationAccount,
    required int amountMinor,
    this.feeMinor = const Value.absent(),
    required DateTime transferDate,
    this.reference = const Value.absent(),
    this.status = const Value.absent(),
    required String dedupKey,
    this.feeExpenseId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : sourceAccount = Value(sourceAccount),
       destinationAccount = Value(destinationAccount),
       amountMinor = Value(amountMinor),
       transferDate = Value(transferDate),
       dedupKey = Value(dedupKey);
  static Insertable<OwnAccountTransfer> custom({
    Expression<int>? id,
    Expression<String>? sourceAccount,
    Expression<String>? destinationAccount,
    Expression<int>? amountMinor,
    Expression<int>? feeMinor,
    Expression<DateTime>? transferDate,
    Expression<String>? reference,
    Expression<String>? status,
    Expression<String>? dedupKey,
    Expression<int>? feeExpenseId,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceAccount != null) 'source_account': sourceAccount,
      if (destinationAccount != null) 'destination_account': destinationAccount,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (feeMinor != null) 'fee_minor': feeMinor,
      if (transferDate != null) 'transfer_date': transferDate,
      if (reference != null) 'reference': reference,
      if (status != null) 'status': status,
      if (dedupKey != null) 'dedup_key': dedupKey,
      if (feeExpenseId != null) 'fee_expense_id': feeExpenseId,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OwnAccountTransfersCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceAccount,
    Value<String>? destinationAccount,
    Value<int>? amountMinor,
    Value<int>? feeMinor,
    Value<DateTime>? transferDate,
    Value<String?>? reference,
    Value<String>? status,
    Value<String>? dedupKey,
    Value<int?>? feeExpenseId,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return OwnAccountTransfersCompanion(
      id: id ?? this.id,
      sourceAccount: sourceAccount ?? this.sourceAccount,
      destinationAccount: destinationAccount ?? this.destinationAccount,
      amountMinor: amountMinor ?? this.amountMinor,
      feeMinor: feeMinor ?? this.feeMinor,
      transferDate: transferDate ?? this.transferDate,
      reference: reference ?? this.reference,
      status: status ?? this.status,
      dedupKey: dedupKey ?? this.dedupKey,
      feeExpenseId: feeExpenseId ?? this.feeExpenseId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceAccount.present) {
      map['source_account'] = Variable<String>(sourceAccount.value);
    }
    if (destinationAccount.present) {
      map['destination_account'] = Variable<String>(destinationAccount.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (feeMinor.present) {
      map['fee_minor'] = Variable<int>(feeMinor.value);
    }
    if (transferDate.present) {
      map['transfer_date'] = Variable<DateTime>(transferDate.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dedupKey.present) {
      map['dedup_key'] = Variable<String>(dedupKey.value);
    }
    if (feeExpenseId.present) {
      map['fee_expense_id'] = Variable<int>(feeExpenseId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnAccountTransfersCompanion(')
          ..write('id: $id, ')
          ..write('sourceAccount: $sourceAccount, ')
          ..write('destinationAccount: $destinationAccount, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('feeMinor: $feeMinor, ')
          ..write('transferDate: $transferDate, ')
          ..write('reference: $reference, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('feeExpenseId: $feeExpenseId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionAdjustmentsTable extends TransactionAdjustments
    with TableInfo<$TransactionAdjustmentsTable, TransactionAdjustment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionAdjustmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _adjustmentTypeMeta = const VerificationMeta(
    'adjustmentType',
  );
  @override
  late final GeneratedColumn<String> adjustmentType = GeneratedColumn<String>(
    'adjustment_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalLedgerTypeMeta =
      const VerificationMeta('originalLedgerType');
  @override
  late final GeneratedColumn<String> originalLedgerType =
      GeneratedColumn<String>(
        'original_ledger_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _originalLedgerIdMeta = const VerificationMeta(
    'originalLedgerId',
  );
  @override
  late final GeneratedColumn<int> originalLedgerId = GeneratedColumn<int>(
    'original_ledger_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalAmountMinorMeta =
      const VerificationMeta('originalAmountMinor');
  @override
  late final GeneratedColumn<int> originalAmountMinor = GeneratedColumn<int>(
    'original_amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adjustedAmountMinorMeta =
      const VerificationMeta('adjustedAmountMinor');
  @override
  late final GeneratedColumn<int> adjustedAmountMinor = GeneratedColumn<int>(
    'adjusted_amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingAmountMinorMeta =
      const VerificationMeta('remainingAmountMinor');
  @override
  late final GeneratedColumn<int> remainingAmountMinor = GeneratedColumn<int>(
    'remaining_amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adjustmentDateMeta = const VerificationMeta(
    'adjustmentDate',
  );
  @override
  late final GeneratedColumn<DateTime> adjustmentDate =
      GeneratedColumn<DateTime>(
        'adjustment_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('confirmed'),
  );
  static const VerificationMeta _dedupKeyMeta = const VerificationMeta(
    'dedupKey',
  );
  @override
  late final GeneratedColumn<String> dedupKey = GeneratedColumn<String>(
    'dedup_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    adjustmentType,
    originalLedgerType,
    originalLedgerId,
    originalAmountMinor,
    adjustedAmountMinor,
    remainingAmountMinor,
    reference,
    adjustmentDate,
    status,
    dedupKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_adjustments';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionAdjustment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('adjustment_type')) {
      context.handle(
        _adjustmentTypeMeta,
        adjustmentType.isAcceptableOrUnknown(
          data['adjustment_type']!,
          _adjustmentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_adjustmentTypeMeta);
    }
    if (data.containsKey('original_ledger_type')) {
      context.handle(
        _originalLedgerTypeMeta,
        originalLedgerType.isAcceptableOrUnknown(
          data['original_ledger_type']!,
          _originalLedgerTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalLedgerTypeMeta);
    }
    if (data.containsKey('original_ledger_id')) {
      context.handle(
        _originalLedgerIdMeta,
        originalLedgerId.isAcceptableOrUnknown(
          data['original_ledger_id']!,
          _originalLedgerIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalLedgerIdMeta);
    }
    if (data.containsKey('original_amount_minor')) {
      context.handle(
        _originalAmountMinorMeta,
        originalAmountMinor.isAcceptableOrUnknown(
          data['original_amount_minor']!,
          _originalAmountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalAmountMinorMeta);
    }
    if (data.containsKey('adjusted_amount_minor')) {
      context.handle(
        _adjustedAmountMinorMeta,
        adjustedAmountMinor.isAcceptableOrUnknown(
          data['adjusted_amount_minor']!,
          _adjustedAmountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_adjustedAmountMinorMeta);
    }
    if (data.containsKey('remaining_amount_minor')) {
      context.handle(
        _remainingAmountMinorMeta,
        remainingAmountMinor.isAcceptableOrUnknown(
          data['remaining_amount_minor']!,
          _remainingAmountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingAmountMinorMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('adjustment_date')) {
      context.handle(
        _adjustmentDateMeta,
        adjustmentDate.isAcceptableOrUnknown(
          data['adjustment_date']!,
          _adjustmentDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_adjustmentDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('dedup_key')) {
      context.handle(
        _dedupKeyMeta,
        dedupKey.isAcceptableOrUnknown(data['dedup_key']!, _dedupKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionAdjustment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionAdjustment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      adjustmentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adjustment_type'],
      )!,
      originalLedgerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_ledger_type'],
      )!,
      originalLedgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_ledger_id'],
      )!,
      originalAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_amount_minor'],
      )!,
      adjustedAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}adjusted_amount_minor'],
      )!,
      remainingAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remaining_amount_minor'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      adjustmentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}adjustment_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dedupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TransactionAdjustmentsTable createAlias(String alias) {
    return $TransactionAdjustmentsTable(attachedDatabase, alias);
  }
}

class TransactionAdjustment extends DataClass
    implements Insertable<TransactionAdjustment> {
  final int id;
  final String adjustmentType;
  final String originalLedgerType;
  final int originalLedgerId;
  final int originalAmountMinor;
  final int adjustedAmountMinor;
  final int remainingAmountMinor;
  final String? reference;
  final DateTime adjustmentDate;
  final String status;
  final String dedupKey;
  final DateTime createdAt;
  const TransactionAdjustment({
    required this.id,
    required this.adjustmentType,
    required this.originalLedgerType,
    required this.originalLedgerId,
    required this.originalAmountMinor,
    required this.adjustedAmountMinor,
    required this.remainingAmountMinor,
    this.reference,
    required this.adjustmentDate,
    required this.status,
    required this.dedupKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['adjustment_type'] = Variable<String>(adjustmentType);
    map['original_ledger_type'] = Variable<String>(originalLedgerType);
    map['original_ledger_id'] = Variable<int>(originalLedgerId);
    map['original_amount_minor'] = Variable<int>(originalAmountMinor);
    map['adjusted_amount_minor'] = Variable<int>(adjustedAmountMinor);
    map['remaining_amount_minor'] = Variable<int>(remainingAmountMinor);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['adjustment_date'] = Variable<DateTime>(adjustmentDate);
    map['status'] = Variable<String>(status);
    map['dedup_key'] = Variable<String>(dedupKey);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransactionAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return TransactionAdjustmentsCompanion(
      id: Value(id),
      adjustmentType: Value(adjustmentType),
      originalLedgerType: Value(originalLedgerType),
      originalLedgerId: Value(originalLedgerId),
      originalAmountMinor: Value(originalAmountMinor),
      adjustedAmountMinor: Value(adjustedAmountMinor),
      remainingAmountMinor: Value(remainingAmountMinor),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      adjustmentDate: Value(adjustmentDate),
      status: Value(status),
      dedupKey: Value(dedupKey),
      createdAt: Value(createdAt),
    );
  }

  factory TransactionAdjustment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionAdjustment(
      id: serializer.fromJson<int>(json['id']),
      adjustmentType: serializer.fromJson<String>(json['adjustmentType']),
      originalLedgerType: serializer.fromJson<String>(
        json['originalLedgerType'],
      ),
      originalLedgerId: serializer.fromJson<int>(json['originalLedgerId']),
      originalAmountMinor: serializer.fromJson<int>(
        json['originalAmountMinor'],
      ),
      adjustedAmountMinor: serializer.fromJson<int>(
        json['adjustedAmountMinor'],
      ),
      remainingAmountMinor: serializer.fromJson<int>(
        json['remainingAmountMinor'],
      ),
      reference: serializer.fromJson<String?>(json['reference']),
      adjustmentDate: serializer.fromJson<DateTime>(json['adjustmentDate']),
      status: serializer.fromJson<String>(json['status']),
      dedupKey: serializer.fromJson<String>(json['dedupKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'adjustmentType': serializer.toJson<String>(adjustmentType),
      'originalLedgerType': serializer.toJson<String>(originalLedgerType),
      'originalLedgerId': serializer.toJson<int>(originalLedgerId),
      'originalAmountMinor': serializer.toJson<int>(originalAmountMinor),
      'adjustedAmountMinor': serializer.toJson<int>(adjustedAmountMinor),
      'remainingAmountMinor': serializer.toJson<int>(remainingAmountMinor),
      'reference': serializer.toJson<String?>(reference),
      'adjustmentDate': serializer.toJson<DateTime>(adjustmentDate),
      'status': serializer.toJson<String>(status),
      'dedupKey': serializer.toJson<String>(dedupKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TransactionAdjustment copyWith({
    int? id,
    String? adjustmentType,
    String? originalLedgerType,
    int? originalLedgerId,
    int? originalAmountMinor,
    int? adjustedAmountMinor,
    int? remainingAmountMinor,
    Value<String?> reference = const Value.absent(),
    DateTime? adjustmentDate,
    String? status,
    String? dedupKey,
    DateTime? createdAt,
  }) => TransactionAdjustment(
    id: id ?? this.id,
    adjustmentType: adjustmentType ?? this.adjustmentType,
    originalLedgerType: originalLedgerType ?? this.originalLedgerType,
    originalLedgerId: originalLedgerId ?? this.originalLedgerId,
    originalAmountMinor: originalAmountMinor ?? this.originalAmountMinor,
    adjustedAmountMinor: adjustedAmountMinor ?? this.adjustedAmountMinor,
    remainingAmountMinor: remainingAmountMinor ?? this.remainingAmountMinor,
    reference: reference.present ? reference.value : this.reference,
    adjustmentDate: adjustmentDate ?? this.adjustmentDate,
    status: status ?? this.status,
    dedupKey: dedupKey ?? this.dedupKey,
    createdAt: createdAt ?? this.createdAt,
  );
  TransactionAdjustment copyWithCompanion(
    TransactionAdjustmentsCompanion data,
  ) {
    return TransactionAdjustment(
      id: data.id.present ? data.id.value : this.id,
      adjustmentType: data.adjustmentType.present
          ? data.adjustmentType.value
          : this.adjustmentType,
      originalLedgerType: data.originalLedgerType.present
          ? data.originalLedgerType.value
          : this.originalLedgerType,
      originalLedgerId: data.originalLedgerId.present
          ? data.originalLedgerId.value
          : this.originalLedgerId,
      originalAmountMinor: data.originalAmountMinor.present
          ? data.originalAmountMinor.value
          : this.originalAmountMinor,
      adjustedAmountMinor: data.adjustedAmountMinor.present
          ? data.adjustedAmountMinor.value
          : this.adjustedAmountMinor,
      remainingAmountMinor: data.remainingAmountMinor.present
          ? data.remainingAmountMinor.value
          : this.remainingAmountMinor,
      reference: data.reference.present ? data.reference.value : this.reference,
      adjustmentDate: data.adjustmentDate.present
          ? data.adjustmentDate.value
          : this.adjustmentDate,
      status: data.status.present ? data.status.value : this.status,
      dedupKey: data.dedupKey.present ? data.dedupKey.value : this.dedupKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionAdjustment(')
          ..write('id: $id, ')
          ..write('adjustmentType: $adjustmentType, ')
          ..write('originalLedgerType: $originalLedgerType, ')
          ..write('originalLedgerId: $originalLedgerId, ')
          ..write('originalAmountMinor: $originalAmountMinor, ')
          ..write('adjustedAmountMinor: $adjustedAmountMinor, ')
          ..write('remainingAmountMinor: $remainingAmountMinor, ')
          ..write('reference: $reference, ')
          ..write('adjustmentDate: $adjustmentDate, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    adjustmentType,
    originalLedgerType,
    originalLedgerId,
    originalAmountMinor,
    adjustedAmountMinor,
    remainingAmountMinor,
    reference,
    adjustmentDate,
    status,
    dedupKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionAdjustment &&
          other.id == this.id &&
          other.adjustmentType == this.adjustmentType &&
          other.originalLedgerType == this.originalLedgerType &&
          other.originalLedgerId == this.originalLedgerId &&
          other.originalAmountMinor == this.originalAmountMinor &&
          other.adjustedAmountMinor == this.adjustedAmountMinor &&
          other.remainingAmountMinor == this.remainingAmountMinor &&
          other.reference == this.reference &&
          other.adjustmentDate == this.adjustmentDate &&
          other.status == this.status &&
          other.dedupKey == this.dedupKey &&
          other.createdAt == this.createdAt);
}

class TransactionAdjustmentsCompanion
    extends UpdateCompanion<TransactionAdjustment> {
  final Value<int> id;
  final Value<String> adjustmentType;
  final Value<String> originalLedgerType;
  final Value<int> originalLedgerId;
  final Value<int> originalAmountMinor;
  final Value<int> adjustedAmountMinor;
  final Value<int> remainingAmountMinor;
  final Value<String?> reference;
  final Value<DateTime> adjustmentDate;
  final Value<String> status;
  final Value<String> dedupKey;
  final Value<DateTime> createdAt;
  const TransactionAdjustmentsCompanion({
    this.id = const Value.absent(),
    this.adjustmentType = const Value.absent(),
    this.originalLedgerType = const Value.absent(),
    this.originalLedgerId = const Value.absent(),
    this.originalAmountMinor = const Value.absent(),
    this.adjustedAmountMinor = const Value.absent(),
    this.remainingAmountMinor = const Value.absent(),
    this.reference = const Value.absent(),
    this.adjustmentDate = const Value.absent(),
    this.status = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TransactionAdjustmentsCompanion.insert({
    this.id = const Value.absent(),
    required String adjustmentType,
    required String originalLedgerType,
    required int originalLedgerId,
    required int originalAmountMinor,
    required int adjustedAmountMinor,
    required int remainingAmountMinor,
    this.reference = const Value.absent(),
    required DateTime adjustmentDate,
    this.status = const Value.absent(),
    required String dedupKey,
    this.createdAt = const Value.absent(),
  }) : adjustmentType = Value(adjustmentType),
       originalLedgerType = Value(originalLedgerType),
       originalLedgerId = Value(originalLedgerId),
       originalAmountMinor = Value(originalAmountMinor),
       adjustedAmountMinor = Value(adjustedAmountMinor),
       remainingAmountMinor = Value(remainingAmountMinor),
       adjustmentDate = Value(adjustmentDate),
       dedupKey = Value(dedupKey);
  static Insertable<TransactionAdjustment> custom({
    Expression<int>? id,
    Expression<String>? adjustmentType,
    Expression<String>? originalLedgerType,
    Expression<int>? originalLedgerId,
    Expression<int>? originalAmountMinor,
    Expression<int>? adjustedAmountMinor,
    Expression<int>? remainingAmountMinor,
    Expression<String>? reference,
    Expression<DateTime>? adjustmentDate,
    Expression<String>? status,
    Expression<String>? dedupKey,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (adjustmentType != null) 'adjustment_type': adjustmentType,
      if (originalLedgerType != null)
        'original_ledger_type': originalLedgerType,
      if (originalLedgerId != null) 'original_ledger_id': originalLedgerId,
      if (originalAmountMinor != null)
        'original_amount_minor': originalAmountMinor,
      if (adjustedAmountMinor != null)
        'adjusted_amount_minor': adjustedAmountMinor,
      if (remainingAmountMinor != null)
        'remaining_amount_minor': remainingAmountMinor,
      if (reference != null) 'reference': reference,
      if (adjustmentDate != null) 'adjustment_date': adjustmentDate,
      if (status != null) 'status': status,
      if (dedupKey != null) 'dedup_key': dedupKey,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TransactionAdjustmentsCompanion copyWith({
    Value<int>? id,
    Value<String>? adjustmentType,
    Value<String>? originalLedgerType,
    Value<int>? originalLedgerId,
    Value<int>? originalAmountMinor,
    Value<int>? adjustedAmountMinor,
    Value<int>? remainingAmountMinor,
    Value<String?>? reference,
    Value<DateTime>? adjustmentDate,
    Value<String>? status,
    Value<String>? dedupKey,
    Value<DateTime>? createdAt,
  }) {
    return TransactionAdjustmentsCompanion(
      id: id ?? this.id,
      adjustmentType: adjustmentType ?? this.adjustmentType,
      originalLedgerType: originalLedgerType ?? this.originalLedgerType,
      originalLedgerId: originalLedgerId ?? this.originalLedgerId,
      originalAmountMinor: originalAmountMinor ?? this.originalAmountMinor,
      adjustedAmountMinor: adjustedAmountMinor ?? this.adjustedAmountMinor,
      remainingAmountMinor: remainingAmountMinor ?? this.remainingAmountMinor,
      reference: reference ?? this.reference,
      adjustmentDate: adjustmentDate ?? this.adjustmentDate,
      status: status ?? this.status,
      dedupKey: dedupKey ?? this.dedupKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (adjustmentType.present) {
      map['adjustment_type'] = Variable<String>(adjustmentType.value);
    }
    if (originalLedgerType.present) {
      map['original_ledger_type'] = Variable<String>(originalLedgerType.value);
    }
    if (originalLedgerId.present) {
      map['original_ledger_id'] = Variable<int>(originalLedgerId.value);
    }
    if (originalAmountMinor.present) {
      map['original_amount_minor'] = Variable<int>(originalAmountMinor.value);
    }
    if (adjustedAmountMinor.present) {
      map['adjusted_amount_minor'] = Variable<int>(adjustedAmountMinor.value);
    }
    if (remainingAmountMinor.present) {
      map['remaining_amount_minor'] = Variable<int>(remainingAmountMinor.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (adjustmentDate.present) {
      map['adjustment_date'] = Variable<DateTime>(adjustmentDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dedupKey.present) {
      map['dedup_key'] = Variable<String>(dedupKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionAdjustmentsCompanion(')
          ..write('id: $id, ')
          ..write('adjustmentType: $adjustmentType, ')
          ..write('originalLedgerType: $originalLedgerType, ')
          ..write('originalLedgerId: $originalLedgerId, ')
          ..write('originalAmountMinor: $originalAmountMinor, ')
          ..write('adjustedAmountMinor: $adjustedAmountMinor, ')
          ..write('remainingAmountMinor: $remainingAmountMinor, ')
          ..write('reference: $reference, ')
          ..write('adjustmentDate: $adjustmentDate, ')
          ..write('status: $status, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$SalaryWiseDatabase extends GeneratedDatabase {
  _$SalaryWiseDatabase(QueryExecutor e) : super(e);
  $SalaryWiseDatabaseManager get managers => $SalaryWiseDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $IncomeTable income = $IncomeTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $SavingsGoalsTable savingsGoals = $SavingsGoalsTable(this);
  late final $SavingsTable savings = $SavingsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $FinancialAnalysisTable financialAnalysis =
      $FinancialAnalysisTable(this);
  late final $AppNotificationsTable appNotifications = $AppNotificationsTable(
    this,
  );
  late final $SettingsTable settings = $SettingsTable(this);
  late final $PendingOperationsTable pendingOperations =
      $PendingOperationsTable(this);
  late final $SmsPendingTransactionsTable smsPendingTransactions =
      $SmsPendingTransactionsTable(this);
  late final $SmsDeadLettersTable smsDeadLetters = $SmsDeadLettersTable(this);
  late final $OwnAccountTransfersTable ownAccountTransfers =
      $OwnAccountTransfersTable(this);
  late final $TransactionAdjustmentsTable transactionAdjustments =
      $TransactionAdjustmentsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    income,
    expenseCategories,
    expenses,
    savingsGoals,
    savings,
    budgets,
    financialAnalysis,
    appNotifications,
    settings,
    pendingOperations,
    smsPendingTransactions,
    smsDeadLetters,
    ownAccountTransfers,
    transactionAdjustments,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      required String name,
      Value<String> currency,
      Value<int?> salaryAmount,
      Value<String> salaryFrequency,
      Value<int> salaryPaymentDate,
      Value<DateTime> createdAt,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> currency,
      Value<int?> salaryAmount,
      Value<String> salaryFrequency,
      Value<int> salaryPaymentDate,
      Value<DateTime> createdAt,
    });

class $$UsersTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salaryAmount => $composableBuilder(
    column: $table.salaryAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get salaryFrequency => $composableBuilder(
    column: $table.salaryFrequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salaryPaymentDate => $composableBuilder(
    column: $table.salaryPaymentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salaryAmount => $composableBuilder(
    column: $table.salaryAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salaryFrequency => $composableBuilder(
    column: $table.salaryFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salaryPaymentDate => $composableBuilder(
    column: $table.salaryPaymentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get salaryAmount => $composableBuilder(
    column: $table.salaryAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get salaryFrequency => $composableBuilder(
    column: $table.salaryFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salaryPaymentDate => $composableBuilder(
    column: $table.salaryPaymentDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$SalaryWiseDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$SalaryWiseDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int?> salaryAmount = const Value.absent(),
                Value<String> salaryFrequency = const Value.absent(),
                Value<int> salaryPaymentDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                name: name,
                currency: currency,
                salaryAmount: salaryAmount,
                salaryFrequency: salaryFrequency,
                salaryPaymentDate: salaryPaymentDate,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> currency = const Value.absent(),
                Value<int?> salaryAmount = const Value.absent(),
                Value<String> salaryFrequency = const Value.absent(),
                Value<int> salaryPaymentDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                name: name,
                currency: currency,
                salaryAmount: salaryAmount,
                salaryFrequency: salaryFrequency,
                salaryPaymentDate: salaryPaymentDate,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  BaseReferences<_$SalaryWiseDatabase, $UsersTable, User>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$SalaryWiseDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$IncomeTableCreateCompanionBuilder =
    IncomeCompanion Function({
      Value<int> id,
      required String title,
      required int amount,
      required String category,
      required DateTime date,
      Value<String?> description,
      required String incomeType,
      Value<String> status,
      Value<String?> dedupKey,
      Value<DateTime> createdAt,
    });
typedef $$IncomeTableUpdateCompanionBuilder =
    IncomeCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> amount,
      Value<String> category,
      Value<DateTime> date,
      Value<String?> description,
      Value<String> incomeType,
      Value<String> status,
      Value<String?> dedupKey,
      Value<DateTime> createdAt,
    });

class $$IncomeTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $IncomeTable> {
  $$IncomeTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IncomeTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $IncomeTable> {
  $$IncomeTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IncomeTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $IncomeTable> {
  $$IncomeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dedupKey =>
      $composableBuilder(column: $table.dedupKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$IncomeTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $IncomeTable,
          IncomeData,
          $$IncomeTableFilterComposer,
          $$IncomeTableOrderingComposer,
          $$IncomeTableAnnotationComposer,
          $$IncomeTableCreateCompanionBuilder,
          $$IncomeTableUpdateCompanionBuilder,
          (
            IncomeData,
            BaseReferences<_$SalaryWiseDatabase, $IncomeTable, IncomeData>,
          ),
          IncomeData,
          PrefetchHooks Function()
        > {
  $$IncomeTableTableManager(_$SalaryWiseDatabase db, $IncomeTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomeTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> incomeType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> dedupKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => IncomeCompanion(
                id: id,
                title: title,
                amount: amount,
                category: category,
                date: date,
                description: description,
                incomeType: incomeType,
                status: status,
                dedupKey: dedupKey,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int amount,
                required String category,
                required DateTime date,
                Value<String?> description = const Value.absent(),
                required String incomeType,
                Value<String> status = const Value.absent(),
                Value<String?> dedupKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => IncomeCompanion.insert(
                id: id,
                title: title,
                amount: amount,
                category: category,
                date: date,
                description: description,
                incomeType: incomeType,
                status: status,
                dedupKey: dedupKey,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncomeTable, IncomeData>(table),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $IncomeTable,
                    IncomeData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IncomeTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $IncomeTable,
      IncomeData,
      $$IncomeTableFilterComposer,
      $$IncomeTableOrderingComposer,
      $$IncomeTableAnnotationComposer,
      $$IncomeTableCreateCompanionBuilder,
      $$IncomeTableUpdateCompanionBuilder,
      (
        IncomeData,
        BaseReferences<_$SalaryWiseDatabase, $IncomeTable, IncomeData>,
      ),
      IncomeData,
      PrefetchHooks Function()
    >;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<int> id,
      required String name,
      Value<String> categoryType,
      Value<String> color,
      Value<String> icon,
      Value<bool> isDefault,
    });
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> categoryType,
      Value<String> color,
      Value<String> icon,
      Value<bool> isDefault,
    });

final class $$ExpenseCategoriesTableReferences
    extends
        BaseReferences<
          _$SalaryWiseDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategory
        > {
  $$ExpenseCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$SalaryWiseDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'expense_categories__id__expenses__category_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BudgetsTable, List<Budget>> _budgetsRefsTable(
    _$SalaryWiseDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.budgets,
    aliasName: 'expense_categories__id__budgets__category_id',
  );

  $$BudgetsTableProcessedTableManager get budgetsRefs {
    final manager = $$BudgetsTableTableManager(
      $_db,
      $_db.budgets,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryType => $composableBuilder(
    column: $table.categoryType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> budgetsRefs(
    Expression<bool> Function($$BudgetsTableFilterComposer f) f,
  ) {
    final $$BudgetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetsTableFilterComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryType => $composableBuilder(
    column: $table.categoryType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryType => $composableBuilder(
    column: $table.categoryType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> budgetsRefs<T extends Object>(
    Expression<T> Function($$BudgetsTableAnnotationComposer a) f,
  ) {
    final $$BudgetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategory,
          $$ExpenseCategoriesTableFilterComposer,
          $$ExpenseCategoriesTableOrderingComposer,
          $$ExpenseCategoriesTableAnnotationComposer,
          $$ExpenseCategoriesTableCreateCompanionBuilder,
          $$ExpenseCategoriesTableUpdateCompanionBuilder,
          (ExpenseCategory, $$ExpenseCategoriesTableReferences),
          ExpenseCategory,
          PrefetchHooks Function({bool expensesRefs, bool budgetsRefs})
        > {
  $$ExpenseCategoriesTableTableManager(
    _$SalaryWiseDatabase db,
    $ExpenseCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryType = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
              }) => ExpenseCategoriesCompanion(
                id: id,
                name: name,
                categoryType: categoryType,
                color: color,
                icon: icon,
                isDefault: isDefault,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> categoryType = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
              }) => ExpenseCategoriesCompanion.insert(
                id: id,
                name: name,
                categoryType: categoryType,
                color: color,
                icon: icon,
                isDefault: isDefault,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseCategoriesTable, ExpenseCategory>(table),
                  $$ExpenseCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({expensesRefs = false, budgetsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (expensesRefs) db.expenses,
                if (budgetsRefs) db.budgets,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (expensesRefs)
                    await $_getPrefetchedDataByColumns<
                      ExpenseCategory,
                      $ExpenseCategoriesTable,
                      Expense,
                      $ExpensesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExpenseCategoriesTableReferences
                          ._expensesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExpenseCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).expensesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                  if (budgetsRefs)
                    await $_getPrefetchedDataByColumns<
                      ExpenseCategory,
                      $ExpenseCategoriesTable,
                      Budget,
                      $BudgetsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExpenseCategoriesTableReferences
                          ._budgetsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExpenseCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).budgetsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExpenseCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $ExpenseCategoriesTable,
      ExpenseCategory,
      $$ExpenseCategoriesTableFilterComposer,
      $$ExpenseCategoriesTableOrderingComposer,
      $$ExpenseCategoriesTableAnnotationComposer,
      $$ExpenseCategoriesTableCreateCompanionBuilder,
      $$ExpenseCategoriesTableUpdateCompanionBuilder,
      (ExpenseCategory, $$ExpenseCategoriesTableReferences),
      ExpenseCategory,
      PrefetchHooks Function({bool expensesRefs, bool budgetsRefs})
    >;
typedef $$ExpensesTableCreateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> id,
      required String title,
      required int amount,
      required int categoryId,
      required DateTime date,
      required String paymentMethod,
      Value<String?> description,
      Value<bool> isRecurring,
      Value<String?> dedupKey,
      Value<DateTime> createdAt,
    });
typedef $$ExpensesTableUpdateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> amount,
      Value<int> categoryId,
      Value<DateTime> date,
      Value<String> paymentMethod,
      Value<String?> description,
      Value<bool> isRecurring,
      Value<String?> dedupKey,
      Value<DateTime> createdAt,
    });

final class $$ExpensesTableReferences
    extends BaseReferences<_$SalaryWiseDatabase, $ExpensesTable, Expense> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExpenseCategoriesTable _categoryIdTable(_$SalaryWiseDatabase db) => db
      .expenseCategories
      .createAlias('expenses__category_id__expense_categories__id');

  $$ExpenseCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpensesTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRecurring => $composableBuilder(
    column: $table.isRecurring,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRecurring => $composableBuilder(
    column: $table.isRecurring,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRecurring => $composableBuilder(
    column: $table.isRecurring,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dedupKey =>
      $composableBuilder(column: $table.dedupKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $ExpensesTable,
          Expense,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (Expense, $$ExpensesTableReferences),
          Expense,
          PrefetchHooks Function({bool categoryId})
        > {
  $$ExpensesTableTableManager(_$SalaryWiseDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isRecurring = const Value.absent(),
                Value<String?> dedupKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                title: title,
                amount: amount,
                categoryId: categoryId,
                date: date,
                paymentMethod: paymentMethod,
                description: description,
                isRecurring: isRecurring,
                dedupKey: dedupKey,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int amount,
                required int categoryId,
                required DateTime date,
                required String paymentMethod,
                Value<String?> description = const Value.absent(),
                Value<bool> isRecurring = const Value.absent(),
                Value<String?> dedupKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                title: title,
                amount: amount,
                categoryId: categoryId,
                date: date,
                paymentMethod: paymentMethod,
                description: description,
                isRecurring: isRecurring,
                dedupKey: dedupKey,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, Expense>(table),
                  $$ExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable: $$ExpensesTableReferences
                                    ._categoryIdTable(db),
                                referencedColumn: $$ExpensesTableReferences
                                    ._categoryIdTable(db)
                                    .id,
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

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $ExpensesTable,
      Expense,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (Expense, $$ExpensesTableReferences),
      Expense,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$SavingsGoalsTableCreateCompanionBuilder =
    SavingsGoalsCompanion Function({
      Value<int> id,
      required String title,
      required int targetAmount,
      Value<int> currentAmount,
      Value<DateTime?> targetDate,
      Value<String> status,
      Value<bool> isCompleted,
      Value<DateTime> createdAt,
    });
typedef $$SavingsGoalsTableUpdateCompanionBuilder =
    SavingsGoalsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> targetAmount,
      Value<int> currentAmount,
      Value<DateTime?> targetDate,
      Value<String> status,
      Value<bool> isCompleted,
      Value<DateTime> createdAt,
    });

final class $$SavingsGoalsTableReferences
    extends
        BaseReferences<_$SalaryWiseDatabase, $SavingsGoalsTable, SavingsGoal> {
  $$SavingsGoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SavingsTable, List<Saving>> _savingsRefsTable(
    _$SalaryWiseDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.savings,
    aliasName: 'savings_goals__id__savings__goal_id',
  );

  $$SavingsTableProcessedTableManager get savingsRefs {
    final manager = $$SavingsTableTableManager(
      $_db,
      $_db.savings,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_savingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavingsGoalsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentAmount => $composableBuilder(
    column: $table.currentAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> savingsRefs(
    Expression<bool> Function($$SavingsTableFilterComposer f) f,
  ) {
    final $$SavingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savings,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsTableFilterComposer(
            $db: $db,
            $table: $db.savings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavingsGoalsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentAmount => $composableBuilder(
    column: $table.currentAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavingsGoalsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentAmount => $composableBuilder(
    column: $table.currentAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> savingsRefs<T extends Object>(
    Expression<T> Function($$SavingsTableAnnotationComposer a) f,
  ) {
    final $$SavingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savings,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsTableAnnotationComposer(
            $db: $db,
            $table: $db.savings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavingsGoalsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $SavingsGoalsTable,
          SavingsGoal,
          $$SavingsGoalsTableFilterComposer,
          $$SavingsGoalsTableOrderingComposer,
          $$SavingsGoalsTableAnnotationComposer,
          $$SavingsGoalsTableCreateCompanionBuilder,
          $$SavingsGoalsTableUpdateCompanionBuilder,
          (SavingsGoal, $$SavingsGoalsTableReferences),
          SavingsGoal,
          PrefetchHooks Function({bool savingsRefs})
        > {
  $$SavingsGoalsTableTableManager(
    _$SalaryWiseDatabase db,
    $SavingsGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> targetAmount = const Value.absent(),
                Value<int> currentAmount = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SavingsGoalsCompanion(
                id: id,
                title: title,
                targetAmount: targetAmount,
                currentAmount: currentAmount,
                targetDate: targetDate,
                status: status,
                isCompleted: isCompleted,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int targetAmount,
                Value<int> currentAmount = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SavingsGoalsCompanion.insert(
                id: id,
                title: title,
                targetAmount: targetAmount,
                currentAmount: currentAmount,
                targetDate: targetDate,
                status: status,
                isCompleted: isCompleted,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingsGoalsTable, SavingsGoal>(table),
                  $$SavingsGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({savingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (savingsRefs) db.savings],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (savingsRefs)
                    await $_getPrefetchedDataByColumns<
                      SavingsGoal,
                      $SavingsGoalsTable,
                      Saving,
                      $SavingsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SavingsGoalsTableReferences
                          ._savingsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SavingsGoalsTableReferences(
                            db,
                            table,
                            p0,
                          ).savingsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'goal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SavingsGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $SavingsGoalsTable,
      SavingsGoal,
      $$SavingsGoalsTableFilterComposer,
      $$SavingsGoalsTableOrderingComposer,
      $$SavingsGoalsTableAnnotationComposer,
      $$SavingsGoalsTableCreateCompanionBuilder,
      $$SavingsGoalsTableUpdateCompanionBuilder,
      (SavingsGoal, $$SavingsGoalsTableReferences),
      SavingsGoal,
      PrefetchHooks Function({bool savingsRefs})
    >;
typedef $$SavingsTableCreateCompanionBuilder =
    SavingsCompanion Function({
      Value<int> id,
      required int amount,
      required DateTime date,
      Value<String> savingsType,
      Value<int?> goalId,
      Value<String?> description,
      Value<DateTime> createdAt,
    });
typedef $$SavingsTableUpdateCompanionBuilder =
    SavingsCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<DateTime> date,
      Value<String> savingsType,
      Value<int?> goalId,
      Value<String?> description,
      Value<DateTime> createdAt,
    });

final class $$SavingsTableReferences
    extends BaseReferences<_$SalaryWiseDatabase, $SavingsTable, Saving> {
  $$SavingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SavingsGoalsTable _goalIdTable(_$SalaryWiseDatabase db) =>
      db.savingsGoals.createAlias('savings__goal_id__savings_goals__id');

  $$SavingsGoalsTableProcessedTableManager? get goalId {
    final $_column = $_itemColumn<int>('goal_id');
    if ($_column == null) return null;
    final manager = $$SavingsGoalsTableTableManager(
      $_db,
      $_db.savingsGoals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavingsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $SavingsTable> {
  $$SavingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savingsType => $composableBuilder(
    column: $table.savingsType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SavingsGoalsTableFilterComposer get goalId {
    final $$SavingsGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableFilterComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $SavingsTable> {
  $$SavingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savingsType => $composableBuilder(
    column: $table.savingsType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavingsGoalsTableOrderingComposer get goalId {
    final $$SavingsGoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableOrderingComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $SavingsTable> {
  $$SavingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get savingsType => $composableBuilder(
    column: $table.savingsType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SavingsGoalsTableAnnotationComposer get goalId {
    final $$SavingsGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $SavingsTable,
          Saving,
          $$SavingsTableFilterComposer,
          $$SavingsTableOrderingComposer,
          $$SavingsTableAnnotationComposer,
          $$SavingsTableCreateCompanionBuilder,
          $$SavingsTableUpdateCompanionBuilder,
          (Saving, $$SavingsTableReferences),
          Saving,
          PrefetchHooks Function({bool goalId})
        > {
  $$SavingsTableTableManager(_$SalaryWiseDatabase db, $SavingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> savingsType = const Value.absent(),
                Value<int?> goalId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SavingsCompanion(
                id: id,
                amount: amount,
                date: date,
                savingsType: savingsType,
                goalId: goalId,
                description: description,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required DateTime date,
                Value<String> savingsType = const Value.absent(),
                Value<int?> goalId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SavingsCompanion.insert(
                id: id,
                amount: amount,
                date: date,
                savingsType: savingsType,
                goalId: goalId,
                description: description,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingsTable, Saving>(table),
                  $$SavingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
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
                    if (goalId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.goalId,
                                referencedTable: $$SavingsTableReferences
                                    ._goalIdTable(db),
                                referencedColumn: $$SavingsTableReferences
                                    ._goalIdTable(db)
                                    .id,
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

typedef $$SavingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $SavingsTable,
      Saving,
      $$SavingsTableFilterComposer,
      $$SavingsTableOrderingComposer,
      $$SavingsTableAnnotationComposer,
      $$SavingsTableCreateCompanionBuilder,
      $$SavingsTableUpdateCompanionBuilder,
      (Saving, $$SavingsTableReferences),
      Saving,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$BudgetsTableCreateCompanionBuilder =
    BudgetsCompanion Function({
      Value<int> id,
      Value<int?> categoryId,
      Value<String> categoryName,
      required int allocatedAmount,
      required DateTime periodStart,
      required DateTime periodEnd,
    });
typedef $$BudgetsTableUpdateCompanionBuilder =
    BudgetsCompanion Function({
      Value<int> id,
      Value<int?> categoryId,
      Value<String> categoryName,
      Value<int> allocatedAmount,
      Value<DateTime> periodStart,
      Value<DateTime> periodEnd,
    });

final class $$BudgetsTableReferences
    extends BaseReferences<_$SalaryWiseDatabase, $BudgetsTable, Budget> {
  $$BudgetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExpenseCategoriesTable _categoryIdTable(_$SalaryWiseDatabase db) => db
      .expenseCategories
      .createAlias('budgets__category_id__expense_categories__id');

  $$ExpenseCategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BudgetsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get allocatedAmount => $composableBuilder(
    column: $table.allocatedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get allocatedAmount => $composableBuilder(
    column: $table.allocatedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get allocatedAmount => $composableBuilder(
    column: $table.allocatedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$BudgetsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $BudgetsTable,
          Budget,
          $$BudgetsTableFilterComposer,
          $$BudgetsTableOrderingComposer,
          $$BudgetsTableAnnotationComposer,
          $$BudgetsTableCreateCompanionBuilder,
          $$BudgetsTableUpdateCompanionBuilder,
          (Budget, $$BudgetsTableReferences),
          Budget,
          PrefetchHooks Function({bool categoryId})
        > {
  $$BudgetsTableTableManager(_$SalaryWiseDatabase db, $BudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<int> allocatedAmount = const Value.absent(),
                Value<DateTime> periodStart = const Value.absent(),
                Value<DateTime> periodEnd = const Value.absent(),
              }) => BudgetsCompanion(
                id: id,
                categoryId: categoryId,
                categoryName: categoryName,
                allocatedAmount: allocatedAmount,
                periodStart: periodStart,
                periodEnd: periodEnd,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                required int allocatedAmount,
                required DateTime periodStart,
                required DateTime periodEnd,
              }) => BudgetsCompanion.insert(
                id: id,
                categoryId: categoryId,
                categoryName: categoryName,
                allocatedAmount: allocatedAmount,
                periodStart: periodStart,
                periodEnd: periodEnd,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetsTable, Budget>(table),
                  $$BudgetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable: $$BudgetsTableReferences
                                    ._categoryIdTable(db),
                                referencedColumn: $$BudgetsTableReferences
                                    ._categoryIdTable(db)
                                    .id,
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

typedef $$BudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $BudgetsTable,
      Budget,
      $$BudgetsTableFilterComposer,
      $$BudgetsTableOrderingComposer,
      $$BudgetsTableAnnotationComposer,
      $$BudgetsTableCreateCompanionBuilder,
      $$BudgetsTableUpdateCompanionBuilder,
      (Budget, $$BudgetsTableReferences),
      Budget,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$FinancialAnalysisTableCreateCompanionBuilder =
    FinancialAnalysisCompanion Function({
      Value<int> id,
      Value<DateTime> analysisDate,
      required DateTime periodStart,
      required DateTime periodEnd,
      required int totalIncome,
      required int totalExpenses,
      required int availableBalance,
      required int averageDailySpending,
      required int predictedExpenses,
      required int predictedEndBalance,
      Value<DateTime?> predictedDepletionDate,
      Value<String?> savingsRecommendation,
      required String financialRiskLevel,
      Value<String?> analysisSummary,
      Value<DateTime?> lastAnalyzedTransactionAt,
      Value<int> analysisVersion,
      Value<DateTime?> nextScheduledAnalysisAt,
    });
typedef $$FinancialAnalysisTableUpdateCompanionBuilder =
    FinancialAnalysisCompanion Function({
      Value<int> id,
      Value<DateTime> analysisDate,
      Value<DateTime> periodStart,
      Value<DateTime> periodEnd,
      Value<int> totalIncome,
      Value<int> totalExpenses,
      Value<int> availableBalance,
      Value<int> averageDailySpending,
      Value<int> predictedExpenses,
      Value<int> predictedEndBalance,
      Value<DateTime?> predictedDepletionDate,
      Value<String?> savingsRecommendation,
      Value<String> financialRiskLevel,
      Value<String?> analysisSummary,
      Value<DateTime?> lastAnalyzedTransactionAt,
      Value<int> analysisVersion,
      Value<DateTime?> nextScheduledAnalysisAt,
    });

class $$FinancialAnalysisTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $FinancialAnalysisTable> {
  $$FinancialAnalysisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get analysisDate => $composableBuilder(
    column: $table.analysisDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalExpenses => $composableBuilder(
    column: $table.totalExpenses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get availableBalance => $composableBuilder(
    column: $table.availableBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averageDailySpending => $composableBuilder(
    column: $table.averageDailySpending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get predictedExpenses => $composableBuilder(
    column: $table.predictedExpenses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get predictedEndBalance => $composableBuilder(
    column: $table.predictedEndBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get predictedDepletionDate => $composableBuilder(
    column: $table.predictedDepletionDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savingsRecommendation => $composableBuilder(
    column: $table.savingsRecommendation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get financialRiskLevel => $composableBuilder(
    column: $table.financialRiskLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get analysisSummary => $composableBuilder(
    column: $table.analysisSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAnalyzedTransactionAt => $composableBuilder(
    column: $table.lastAnalyzedTransactionAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get analysisVersion => $composableBuilder(
    column: $table.analysisVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextScheduledAnalysisAt => $composableBuilder(
    column: $table.nextScheduledAnalysisAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FinancialAnalysisTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $FinancialAnalysisTable> {
  $$FinancialAnalysisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get analysisDate => $composableBuilder(
    column: $table.analysisDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalExpenses => $composableBuilder(
    column: $table.totalExpenses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableBalance => $composableBuilder(
    column: $table.availableBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averageDailySpending => $composableBuilder(
    column: $table.averageDailySpending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get predictedExpenses => $composableBuilder(
    column: $table.predictedExpenses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get predictedEndBalance => $composableBuilder(
    column: $table.predictedEndBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get predictedDepletionDate => $composableBuilder(
    column: $table.predictedDepletionDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savingsRecommendation => $composableBuilder(
    column: $table.savingsRecommendation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get financialRiskLevel => $composableBuilder(
    column: $table.financialRiskLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get analysisSummary => $composableBuilder(
    column: $table.analysisSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAnalyzedTransactionAt => $composableBuilder(
    column: $table.lastAnalyzedTransactionAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get analysisVersion => $composableBuilder(
    column: $table.analysisVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextScheduledAnalysisAt => $composableBuilder(
    column: $table.nextScheduledAnalysisAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FinancialAnalysisTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $FinancialAnalysisTable> {
  $$FinancialAnalysisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get analysisDate => $composableBuilder(
    column: $table.analysisDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalExpenses => $composableBuilder(
    column: $table.totalExpenses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get availableBalance => $composableBuilder(
    column: $table.availableBalance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get averageDailySpending => $composableBuilder(
    column: $table.averageDailySpending,
    builder: (column) => column,
  );

  GeneratedColumn<int> get predictedExpenses => $composableBuilder(
    column: $table.predictedExpenses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get predictedEndBalance => $composableBuilder(
    column: $table.predictedEndBalance,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get predictedDepletionDate => $composableBuilder(
    column: $table.predictedDepletionDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get savingsRecommendation => $composableBuilder(
    column: $table.savingsRecommendation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get financialRiskLevel => $composableBuilder(
    column: $table.financialRiskLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get analysisSummary => $composableBuilder(
    column: $table.analysisSummary,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAnalyzedTransactionAt => $composableBuilder(
    column: $table.lastAnalyzedTransactionAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get analysisVersion => $composableBuilder(
    column: $table.analysisVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextScheduledAnalysisAt => $composableBuilder(
    column: $table.nextScheduledAnalysisAt,
    builder: (column) => column,
  );
}

class $$FinancialAnalysisTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $FinancialAnalysisTable,
          FinancialAnalysi,
          $$FinancialAnalysisTableFilterComposer,
          $$FinancialAnalysisTableOrderingComposer,
          $$FinancialAnalysisTableAnnotationComposer,
          $$FinancialAnalysisTableCreateCompanionBuilder,
          $$FinancialAnalysisTableUpdateCompanionBuilder,
          (
            FinancialAnalysi,
            BaseReferences<
              _$SalaryWiseDatabase,
              $FinancialAnalysisTable,
              FinancialAnalysi
            >,
          ),
          FinancialAnalysi,
          PrefetchHooks Function()
        > {
  $$FinancialAnalysisTableTableManager(
    _$SalaryWiseDatabase db,
    $FinancialAnalysisTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialAnalysisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinancialAnalysisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinancialAnalysisTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> analysisDate = const Value.absent(),
                Value<DateTime> periodStart = const Value.absent(),
                Value<DateTime> periodEnd = const Value.absent(),
                Value<int> totalIncome = const Value.absent(),
                Value<int> totalExpenses = const Value.absent(),
                Value<int> availableBalance = const Value.absent(),
                Value<int> averageDailySpending = const Value.absent(),
                Value<int> predictedExpenses = const Value.absent(),
                Value<int> predictedEndBalance = const Value.absent(),
                Value<DateTime?> predictedDepletionDate = const Value.absent(),
                Value<String?> savingsRecommendation = const Value.absent(),
                Value<String> financialRiskLevel = const Value.absent(),
                Value<String?> analysisSummary = const Value.absent(),
                Value<DateTime?> lastAnalyzedTransactionAt =
                    const Value.absent(),
                Value<int> analysisVersion = const Value.absent(),
                Value<DateTime?> nextScheduledAnalysisAt = const Value.absent(),
              }) => FinancialAnalysisCompanion(
                id: id,
                analysisDate: analysisDate,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                totalExpenses: totalExpenses,
                availableBalance: availableBalance,
                averageDailySpending: averageDailySpending,
                predictedExpenses: predictedExpenses,
                predictedEndBalance: predictedEndBalance,
                predictedDepletionDate: predictedDepletionDate,
                savingsRecommendation: savingsRecommendation,
                financialRiskLevel: financialRiskLevel,
                analysisSummary: analysisSummary,
                lastAnalyzedTransactionAt: lastAnalyzedTransactionAt,
                analysisVersion: analysisVersion,
                nextScheduledAnalysisAt: nextScheduledAnalysisAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> analysisDate = const Value.absent(),
                required DateTime periodStart,
                required DateTime periodEnd,
                required int totalIncome,
                required int totalExpenses,
                required int availableBalance,
                required int averageDailySpending,
                required int predictedExpenses,
                required int predictedEndBalance,
                Value<DateTime?> predictedDepletionDate = const Value.absent(),
                Value<String?> savingsRecommendation = const Value.absent(),
                required String financialRiskLevel,
                Value<String?> analysisSummary = const Value.absent(),
                Value<DateTime?> lastAnalyzedTransactionAt =
                    const Value.absent(),
                Value<int> analysisVersion = const Value.absent(),
                Value<DateTime?> nextScheduledAnalysisAt = const Value.absent(),
              }) => FinancialAnalysisCompanion.insert(
                id: id,
                analysisDate: analysisDate,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                totalExpenses: totalExpenses,
                availableBalance: availableBalance,
                averageDailySpending: averageDailySpending,
                predictedExpenses: predictedExpenses,
                predictedEndBalance: predictedEndBalance,
                predictedDepletionDate: predictedDepletionDate,
                savingsRecommendation: savingsRecommendation,
                financialRiskLevel: financialRiskLevel,
                analysisSummary: analysisSummary,
                lastAnalyzedTransactionAt: lastAnalyzedTransactionAt,
                analysisVersion: analysisVersion,
                nextScheduledAnalysisAt: nextScheduledAnalysisAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FinancialAnalysisTable, FinancialAnalysi>(table),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $FinancialAnalysisTable,
                    FinancialAnalysi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FinancialAnalysisTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $FinancialAnalysisTable,
      FinancialAnalysi,
      $$FinancialAnalysisTableFilterComposer,
      $$FinancialAnalysisTableOrderingComposer,
      $$FinancialAnalysisTableAnnotationComposer,
      $$FinancialAnalysisTableCreateCompanionBuilder,
      $$FinancialAnalysisTableUpdateCompanionBuilder,
      (
        FinancialAnalysi,
        BaseReferences<
          _$SalaryWiseDatabase,
          $FinancialAnalysisTable,
          FinancialAnalysi
        >,
      ),
      FinancialAnalysi,
      PrefetchHooks Function()
    >;
typedef $$AppNotificationsTableCreateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<int> id,
      required String title,
      required String message,
      required String notificationType,
      Value<DateTime> createdAt,
      Value<bool> isRead,
    });
typedef $$AppNotificationsTableUpdateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> message,
      Value<String> notificationType,
      Value<DateTime> createdAt,
      Value<bool> isRead,
    });

class $$AppNotificationsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notificationType => $composableBuilder(
    column: $table.notificationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppNotificationsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationType => $composableBuilder(
    column: $table.notificationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppNotificationsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get notificationType => $composableBuilder(
    column: $table.notificationType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);
}

class $$AppNotificationsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $AppNotificationsTable,
          AppNotification,
          $$AppNotificationsTableFilterComposer,
          $$AppNotificationsTableOrderingComposer,
          $$AppNotificationsTableAnnotationComposer,
          $$AppNotificationsTableCreateCompanionBuilder,
          $$AppNotificationsTableUpdateCompanionBuilder,
          (
            AppNotification,
            BaseReferences<
              _$SalaryWiseDatabase,
              $AppNotificationsTable,
              AppNotification
            >,
          ),
          AppNotification,
          PrefetchHooks Function()
        > {
  $$AppNotificationsTableTableManager(
    _$SalaryWiseDatabase db,
    $AppNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppNotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppNotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String> notificationType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
              }) => AppNotificationsCompanion(
                id: id,
                title: title,
                message: message,
                notificationType: notificationType,
                createdAt: createdAt,
                isRead: isRead,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String message,
                required String notificationType,
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
              }) => AppNotificationsCompanion.insert(
                id: id,
                title: title,
                message: message,
                notificationType: notificationType,
                createdAt: createdAt,
                isRead: isRead,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppNotificationsTable, AppNotification>(table),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $AppNotificationsTable,
                    AppNotification
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $AppNotificationsTable,
      AppNotification,
      $$AppNotificationsTableFilterComposer,
      $$AppNotificationsTableOrderingComposer,
      $$AppNotificationsTableAnnotationComposer,
      $$AppNotificationsTableCreateCompanionBuilder,
      $$AppNotificationsTableUpdateCompanionBuilder,
      (
        AppNotification,
        BaseReferences<
          _$SalaryWiseDatabase,
          $AppNotificationsTable,
          AppNotification
        >,
      ),
      AppNotification,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<String> currency,
      Value<String> themeMode,
      Value<bool> notificationEnabled,
      Value<int> warningThreshold,
      Value<int> criticalThreshold,
      Value<bool> biometricEnabled,
      Value<bool> cloudAIEnabled,
      Value<int> monthlySavingsTarget,
      Value<int?> quietHoursStart,
      Value<int?> quietHoursEnd,
      Value<String> disabledNotificationCategories,
      Value<int> smsSyncCheckpointMs,
      Value<DateTime?> lastSmsSyncAt,
      Value<int> lastSmsImportedCount,
      Value<int> lastSmsSkippedCount,
      Value<int> lastSmsReviewCount,
      Value<bool> showAmountsInNotifications,
      Value<int> smsLookbackDays,
      Value<bool> smsPermissionPromptDismissed,
      Value<bool> autoConfirmOutgoingExpenses,
      Value<bool> autoConfirmIncomingTransactions,
      Value<bool> autoClassifyInternalTransfers,
      Value<bool> sendUncertainToAttention,
      Value<bool> notifyOnAutoConfirm,
      Value<bool> notifyOnAttention,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<String> currency,
      Value<String> themeMode,
      Value<bool> notificationEnabled,
      Value<int> warningThreshold,
      Value<int> criticalThreshold,
      Value<bool> biometricEnabled,
      Value<bool> cloudAIEnabled,
      Value<int> monthlySavingsTarget,
      Value<int?> quietHoursStart,
      Value<int?> quietHoursEnd,
      Value<String> disabledNotificationCategories,
      Value<int> smsSyncCheckpointMs,
      Value<DateTime?> lastSmsSyncAt,
      Value<int> lastSmsImportedCount,
      Value<int> lastSmsSkippedCount,
      Value<int> lastSmsReviewCount,
      Value<bool> showAmountsInNotifications,
      Value<int> smsLookbackDays,
      Value<bool> smsPermissionPromptDismissed,
      Value<bool> autoConfirmOutgoingExpenses,
      Value<bool> autoConfirmIncomingTransactions,
      Value<bool> autoClassifyInternalTransfers,
      Value<bool> sendUncertainToAttention,
      Value<bool> notifyOnAutoConfirm,
      Value<bool> notifyOnAttention,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationEnabled => $composableBuilder(
    column: $table.notificationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warningThreshold => $composableBuilder(
    column: $table.warningThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get criticalThreshold => $composableBuilder(
    column: $table.criticalThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cloudAIEnabled => $composableBuilder(
    column: $table.cloudAIEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlySavingsTarget => $composableBuilder(
    column: $table.monthlySavingsTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietHoursStart => $composableBuilder(
    column: $table.quietHoursStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quietHoursEnd => $composableBuilder(
    column: $table.quietHoursEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disabledNotificationCategories =>
      $composableBuilder(
        column: $table.disabledNotificationCategories,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<int> get smsSyncCheckpointMs => $composableBuilder(
    column: $table.smsSyncCheckpointMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSmsSyncAt => $composableBuilder(
    column: $table.lastSmsSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSmsImportedCount => $composableBuilder(
    column: $table.lastSmsImportedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSmsSkippedCount => $composableBuilder(
    column: $table.lastSmsSkippedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSmsReviewCount => $composableBuilder(
    column: $table.lastSmsReviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showAmountsInNotifications => $composableBuilder(
    column: $table.showAmountsInNotifications,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get smsLookbackDays => $composableBuilder(
    column: $table.smsLookbackDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smsPermissionPromptDismissed => $composableBuilder(
    column: $table.smsPermissionPromptDismissed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoConfirmOutgoingExpenses => $composableBuilder(
    column: $table.autoConfirmOutgoingExpenses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoConfirmIncomingTransactions => $composableBuilder(
    column: $table.autoConfirmIncomingTransactions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoClassifyInternalTransfers => $composableBuilder(
    column: $table.autoClassifyInternalTransfers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sendUncertainToAttention => $composableBuilder(
    column: $table.sendUncertainToAttention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyOnAutoConfirm => $composableBuilder(
    column: $table.notifyOnAutoConfirm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyOnAttention => $composableBuilder(
    column: $table.notifyOnAttention,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationEnabled => $composableBuilder(
    column: $table.notificationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warningThreshold => $composableBuilder(
    column: $table.warningThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get criticalThreshold => $composableBuilder(
    column: $table.criticalThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cloudAIEnabled => $composableBuilder(
    column: $table.cloudAIEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlySavingsTarget => $composableBuilder(
    column: $table.monthlySavingsTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietHoursStart => $composableBuilder(
    column: $table.quietHoursStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietHoursEnd => $composableBuilder(
    column: $table.quietHoursEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disabledNotificationCategories =>
      $composableBuilder(
        column: $table.disabledNotificationCategories,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<int> get smsSyncCheckpointMs => $composableBuilder(
    column: $table.smsSyncCheckpointMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSmsSyncAt => $composableBuilder(
    column: $table.lastSmsSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSmsImportedCount => $composableBuilder(
    column: $table.lastSmsImportedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSmsSkippedCount => $composableBuilder(
    column: $table.lastSmsSkippedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSmsReviewCount => $composableBuilder(
    column: $table.lastSmsReviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showAmountsInNotifications => $composableBuilder(
    column: $table.showAmountsInNotifications,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get smsLookbackDays => $composableBuilder(
    column: $table.smsLookbackDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smsPermissionPromptDismissed => $composableBuilder(
    column: $table.smsPermissionPromptDismissed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoConfirmOutgoingExpenses => $composableBuilder(
    column: $table.autoConfirmOutgoingExpenses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoConfirmIncomingTransactions =>
      $composableBuilder(
        column: $table.autoConfirmIncomingTransactions,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<bool> get autoClassifyInternalTransfers => $composableBuilder(
    column: $table.autoClassifyInternalTransfers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sendUncertainToAttention => $composableBuilder(
    column: $table.sendUncertainToAttention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyOnAutoConfirm => $composableBuilder(
    column: $table.notifyOnAutoConfirm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyOnAttention => $composableBuilder(
    column: $table.notifyOnAttention,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get notificationEnabled => $composableBuilder(
    column: $table.notificationEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get warningThreshold => $composableBuilder(
    column: $table.warningThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<int> get criticalThreshold => $composableBuilder(
    column: $table.criticalThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get biometricEnabled => $composableBuilder(
    column: $table.biometricEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get cloudAIEnabled => $composableBuilder(
    column: $table.cloudAIEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlySavingsTarget => $composableBuilder(
    column: $table.monthlySavingsTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietHoursStart => $composableBuilder(
    column: $table.quietHoursStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quietHoursEnd => $composableBuilder(
    column: $table.quietHoursEnd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get disabledNotificationCategories =>
      $composableBuilder(
        column: $table.disabledNotificationCategories,
        builder: (column) => column,
      );

  GeneratedColumn<int> get smsSyncCheckpointMs => $composableBuilder(
    column: $table.smsSyncCheckpointMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSmsSyncAt => $composableBuilder(
    column: $table.lastSmsSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSmsImportedCount => $composableBuilder(
    column: $table.lastSmsImportedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSmsSkippedCount => $composableBuilder(
    column: $table.lastSmsSkippedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSmsReviewCount => $composableBuilder(
    column: $table.lastSmsReviewCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showAmountsInNotifications => $composableBuilder(
    column: $table.showAmountsInNotifications,
    builder: (column) => column,
  );

  GeneratedColumn<int> get smsLookbackDays => $composableBuilder(
    column: $table.smsLookbackDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get smsPermissionPromptDismissed => $composableBuilder(
    column: $table.smsPermissionPromptDismissed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoConfirmOutgoingExpenses => $composableBuilder(
    column: $table.autoConfirmOutgoingExpenses,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoConfirmIncomingTransactions =>
      $composableBuilder(
        column: $table.autoConfirmIncomingTransactions,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get autoClassifyInternalTransfers => $composableBuilder(
    column: $table.autoClassifyInternalTransfers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sendUncertainToAttention => $composableBuilder(
    column: $table.sendUncertainToAttention,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyOnAutoConfirm => $composableBuilder(
    column: $table.notifyOnAutoConfirm,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyOnAttention => $composableBuilder(
    column: $table.notifyOnAttention,
    builder: (column) => column,
  );
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            Setting,
            BaseReferences<_$SalaryWiseDatabase, $SettingsTable, Setting>,
          ),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$SalaryWiseDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> notificationEnabled = const Value.absent(),
                Value<int> warningThreshold = const Value.absent(),
                Value<int> criticalThreshold = const Value.absent(),
                Value<bool> biometricEnabled = const Value.absent(),
                Value<bool> cloudAIEnabled = const Value.absent(),
                Value<int> monthlySavingsTarget = const Value.absent(),
                Value<int?> quietHoursStart = const Value.absent(),
                Value<int?> quietHoursEnd = const Value.absent(),
                Value<String> disabledNotificationCategories =
                    const Value.absent(),
                Value<int> smsSyncCheckpointMs = const Value.absent(),
                Value<DateTime?> lastSmsSyncAt = const Value.absent(),
                Value<int> lastSmsImportedCount = const Value.absent(),
                Value<int> lastSmsSkippedCount = const Value.absent(),
                Value<int> lastSmsReviewCount = const Value.absent(),
                Value<bool> showAmountsInNotifications = const Value.absent(),
                Value<int> smsLookbackDays = const Value.absent(),
                Value<bool> smsPermissionPromptDismissed = const Value.absent(),
                Value<bool> autoConfirmOutgoingExpenses = const Value.absent(),
                Value<bool> autoConfirmIncomingTransactions =
                    const Value.absent(),
                Value<bool> autoClassifyInternalTransfers =
                    const Value.absent(),
                Value<bool> sendUncertainToAttention = const Value.absent(),
                Value<bool> notifyOnAutoConfirm = const Value.absent(),
                Value<bool> notifyOnAttention = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                currency: currency,
                themeMode: themeMode,
                notificationEnabled: notificationEnabled,
                warningThreshold: warningThreshold,
                criticalThreshold: criticalThreshold,
                biometricEnabled: biometricEnabled,
                cloudAIEnabled: cloudAIEnabled,
                monthlySavingsTarget: monthlySavingsTarget,
                quietHoursStart: quietHoursStart,
                quietHoursEnd: quietHoursEnd,
                disabledNotificationCategories: disabledNotificationCategories,
                smsSyncCheckpointMs: smsSyncCheckpointMs,
                lastSmsSyncAt: lastSmsSyncAt,
                lastSmsImportedCount: lastSmsImportedCount,
                lastSmsSkippedCount: lastSmsSkippedCount,
                lastSmsReviewCount: lastSmsReviewCount,
                showAmountsInNotifications: showAmountsInNotifications,
                smsLookbackDays: smsLookbackDays,
                smsPermissionPromptDismissed: smsPermissionPromptDismissed,
                autoConfirmOutgoingExpenses: autoConfirmOutgoingExpenses,
                autoConfirmIncomingTransactions:
                    autoConfirmIncomingTransactions,
                autoClassifyInternalTransfers: autoClassifyInternalTransfers,
                sendUncertainToAttention: sendUncertainToAttention,
                notifyOnAutoConfirm: notifyOnAutoConfirm,
                notifyOnAttention: notifyOnAttention,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> notificationEnabled = const Value.absent(),
                Value<int> warningThreshold = const Value.absent(),
                Value<int> criticalThreshold = const Value.absent(),
                Value<bool> biometricEnabled = const Value.absent(),
                Value<bool> cloudAIEnabled = const Value.absent(),
                Value<int> monthlySavingsTarget = const Value.absent(),
                Value<int?> quietHoursStart = const Value.absent(),
                Value<int?> quietHoursEnd = const Value.absent(),
                Value<String> disabledNotificationCategories =
                    const Value.absent(),
                Value<int> smsSyncCheckpointMs = const Value.absent(),
                Value<DateTime?> lastSmsSyncAt = const Value.absent(),
                Value<int> lastSmsImportedCount = const Value.absent(),
                Value<int> lastSmsSkippedCount = const Value.absent(),
                Value<int> lastSmsReviewCount = const Value.absent(),
                Value<bool> showAmountsInNotifications = const Value.absent(),
                Value<int> smsLookbackDays = const Value.absent(),
                Value<bool> smsPermissionPromptDismissed = const Value.absent(),
                Value<bool> autoConfirmOutgoingExpenses = const Value.absent(),
                Value<bool> autoConfirmIncomingTransactions =
                    const Value.absent(),
                Value<bool> autoClassifyInternalTransfers =
                    const Value.absent(),
                Value<bool> sendUncertainToAttention = const Value.absent(),
                Value<bool> notifyOnAutoConfirm = const Value.absent(),
                Value<bool> notifyOnAttention = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                currency: currency,
                themeMode: themeMode,
                notificationEnabled: notificationEnabled,
                warningThreshold: warningThreshold,
                criticalThreshold: criticalThreshold,
                biometricEnabled: biometricEnabled,
                cloudAIEnabled: cloudAIEnabled,
                monthlySavingsTarget: monthlySavingsTarget,
                quietHoursStart: quietHoursStart,
                quietHoursEnd: quietHoursEnd,
                disabledNotificationCategories: disabledNotificationCategories,
                smsSyncCheckpointMs: smsSyncCheckpointMs,
                lastSmsSyncAt: lastSmsSyncAt,
                lastSmsImportedCount: lastSmsImportedCount,
                lastSmsSkippedCount: lastSmsSkippedCount,
                lastSmsReviewCount: lastSmsReviewCount,
                showAmountsInNotifications: showAmountsInNotifications,
                smsLookbackDays: smsLookbackDays,
                smsPermissionPromptDismissed: smsPermissionPromptDismissed,
                autoConfirmOutgoingExpenses: autoConfirmOutgoingExpenses,
                autoConfirmIncomingTransactions:
                    autoConfirmIncomingTransactions,
                autoClassifyInternalTransfers: autoClassifyInternalTransfers,
                sendUncertainToAttention: sendUncertainToAttention,
                notifyOnAutoConfirm: notifyOnAutoConfirm,
                notifyOnAttention: notifyOnAttention,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$SalaryWiseDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$SalaryWiseDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$PendingOperationsTableCreateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<int> id,
      required String clientId,
      required String entityType,
      required String action,
      required String payload,
      Value<int?> localId,
      Value<int?> serverId,
      Value<String> status,
      Value<String?> errorMessage,
      Value<int> retryCount,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$PendingOperationsTableUpdateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<int> id,
      Value<String> clientId,
      Value<String> entityType,
      Value<String> action,
      Value<String> payload,
      Value<int?> localId,
      Value<int?> serverId,
      Value<String> status,
      Value<String?> errorMessage,
      Value<int> retryCount,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$PendingOperationsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingOperationsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingOperationsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PendingOperationsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $PendingOperationsTable,
          PendingOperation,
          $$PendingOperationsTableFilterComposer,
          $$PendingOperationsTableOrderingComposer,
          $$PendingOperationsTableAnnotationComposer,
          $$PendingOperationsTableCreateCompanionBuilder,
          $$PendingOperationsTableUpdateCompanionBuilder,
          (
            PendingOperation,
            BaseReferences<
              _$SalaryWiseDatabase,
              $PendingOperationsTable,
              PendingOperation
            >,
          ),
          PendingOperation,
          PrefetchHooks Function()
        > {
  $$PendingOperationsTableTableManager(
    _$SalaryWiseDatabase db,
    $PendingOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingOperationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int?> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PendingOperationsCompanion(
                id: id,
                clientId: clientId,
                entityType: entityType,
                action: action,
                payload: payload,
                localId: localId,
                serverId: serverId,
                status: status,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clientId,
                required String entityType,
                required String action,
                required String payload,
                Value<int?> localId = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PendingOperationsCompanion.insert(
                id: id,
                clientId: clientId,
                entityType: entityType,
                action: action,
                payload: payload,
                localId: localId,
                serverId: serverId,
                status: status,
                errorMessage: errorMessage,
                retryCount: retryCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingOperationsTable, PendingOperation>(table),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $PendingOperationsTable,
                    PendingOperation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $PendingOperationsTable,
      PendingOperation,
      $$PendingOperationsTableFilterComposer,
      $$PendingOperationsTableOrderingComposer,
      $$PendingOperationsTableAnnotationComposer,
      $$PendingOperationsTableCreateCompanionBuilder,
      $$PendingOperationsTableUpdateCompanionBuilder,
      (
        PendingOperation,
        BaseReferences<
          _$SalaryWiseDatabase,
          $PendingOperationsTable,
          PendingOperation
        >,
      ),
      PendingOperation,
      PrefetchHooks Function()
    >;
typedef $$SmsPendingTransactionsTableCreateCompanionBuilder =
    SmsPendingTransactionsCompanion Function({
      required String id,
      required String providerId,
      required String sender,
      Value<String?> transactionReference,
      required String direction,
      required String transactionType,
      required int amountMinor,
      Value<int?> serviceFeeMinor,
      Value<int?> vatMinor,
      Value<int?> additionalFeesMinor,
      Value<int?> totalDeductedMinor,
      Value<int?> balanceMinor,
      Value<String> currency,
      Value<String?> counterparty,
      Value<String?> accountIdentifier,
      required DateTime transactionDate,
      Value<DateTime?> receivedAt,
      Value<String?> description,
      Value<double> confidence,
      Value<String> status,
      required String dedupKey,
      Value<String?> rawMessage,
      Value<String> validationWarnings,
      Value<String?> confirmedLedgerType,
      Value<int?> confirmedLedgerId,
      Value<String?> nativeQueueKey,
      Value<String> processingStatus,
      Value<String> classification,
      Value<String?> reviewReason,
      Value<bool> needsManualReview,
      Value<bool> autoConfirmed,
      Value<int?> linkedTransactionId,
      Value<int> retryCount,
      Value<String?> failureReason,
      Value<DateTime?> lastAttemptedAt,
      Value<String?> deadLetterCategory,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$SmsPendingTransactionsTableUpdateCompanionBuilder =
    SmsPendingTransactionsCompanion Function({
      Value<String> id,
      Value<String> providerId,
      Value<String> sender,
      Value<String?> transactionReference,
      Value<String> direction,
      Value<String> transactionType,
      Value<int> amountMinor,
      Value<int?> serviceFeeMinor,
      Value<int?> vatMinor,
      Value<int?> additionalFeesMinor,
      Value<int?> totalDeductedMinor,
      Value<int?> balanceMinor,
      Value<String> currency,
      Value<String?> counterparty,
      Value<String?> accountIdentifier,
      Value<DateTime> transactionDate,
      Value<DateTime?> receivedAt,
      Value<String?> description,
      Value<double> confidence,
      Value<String> status,
      Value<String> dedupKey,
      Value<String?> rawMessage,
      Value<String> validationWarnings,
      Value<String?> confirmedLedgerType,
      Value<int?> confirmedLedgerId,
      Value<String?> nativeQueueKey,
      Value<String> processingStatus,
      Value<String> classification,
      Value<String?> reviewReason,
      Value<bool> needsManualReview,
      Value<bool> autoConfirmed,
      Value<int?> linkedTransactionId,
      Value<int> retryCount,
      Value<String?> failureReason,
      Value<DateTime?> lastAttemptedAt,
      Value<String?> deadLetterCategory,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SmsPendingTransactionsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $SmsPendingTransactionsTable> {
  $$SmsPendingTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionReference => $composableBuilder(
    column: $table.transactionReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceFeeMinor => $composableBuilder(
    column: $table.serviceFeeMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vatMinor => $composableBuilder(
    column: $table.vatMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get additionalFeesMinor => $composableBuilder(
    column: $table.additionalFeesMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDeductedMinor => $composableBuilder(
    column: $table.totalDeductedMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountIdentifier => $composableBuilder(
    column: $table.accountIdentifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawMessage => $composableBuilder(
    column: $table.rawMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validationWarnings => $composableBuilder(
    column: $table.validationWarnings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confirmedLedgerType => $composableBuilder(
    column: $table.confirmedLedgerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confirmedLedgerId => $composableBuilder(
    column: $table.confirmedLedgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeQueueKey => $composableBuilder(
    column: $table.nativeQueueKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classification => $composableBuilder(
    column: $table.classification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewReason => $composableBuilder(
    column: $table.reviewReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsManualReview => $composableBuilder(
    column: $table.needsManualReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoConfirmed => $composableBuilder(
    column: $table.autoConfirmed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get linkedTransactionId => $composableBuilder(
    column: $table.linkedTransactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deadLetterCategory => $composableBuilder(
    column: $table.deadLetterCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SmsPendingTransactionsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $SmsPendingTransactionsTable> {
  $$SmsPendingTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionReference => $composableBuilder(
    column: $table.transactionReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceFeeMinor => $composableBuilder(
    column: $table.serviceFeeMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vatMinor => $composableBuilder(
    column: $table.vatMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get additionalFeesMinor => $composableBuilder(
    column: $table.additionalFeesMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDeductedMinor => $composableBuilder(
    column: $table.totalDeductedMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountIdentifier => $composableBuilder(
    column: $table.accountIdentifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawMessage => $composableBuilder(
    column: $table.rawMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validationWarnings => $composableBuilder(
    column: $table.validationWarnings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confirmedLedgerType => $composableBuilder(
    column: $table.confirmedLedgerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confirmedLedgerId => $composableBuilder(
    column: $table.confirmedLedgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeQueueKey => $composableBuilder(
    column: $table.nativeQueueKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classification => $composableBuilder(
    column: $table.classification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewReason => $composableBuilder(
    column: $table.reviewReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsManualReview => $composableBuilder(
    column: $table.needsManualReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoConfirmed => $composableBuilder(
    column: $table.autoConfirmed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get linkedTransactionId => $composableBuilder(
    column: $table.linkedTransactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deadLetterCategory => $composableBuilder(
    column: $table.deadLetterCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SmsPendingTransactionsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $SmsPendingTransactionsTable> {
  $$SmsPendingTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get transactionReference => $composableBuilder(
    column: $table.transactionReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serviceFeeMinor => $composableBuilder(
    column: $table.serviceFeeMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get vatMinor =>
      $composableBuilder(column: $table.vatMinor, builder: (column) => column);

  GeneratedColumn<int> get additionalFeesMinor => $composableBuilder(
    column: $table.additionalFeesMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalDeductedMinor => $composableBuilder(
    column: $table.totalDeductedMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountIdentifier => $composableBuilder(
    column: $table.accountIdentifier,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dedupKey =>
      $composableBuilder(column: $table.dedupKey, builder: (column) => column);

  GeneratedColumn<String> get rawMessage => $composableBuilder(
    column: $table.rawMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get validationWarnings => $composableBuilder(
    column: $table.validationWarnings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confirmedLedgerType => $composableBuilder(
    column: $table.confirmedLedgerType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get confirmedLedgerId => $composableBuilder(
    column: $table.confirmedLedgerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nativeQueueKey => $composableBuilder(
    column: $table.nativeQueueKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classification => $composableBuilder(
    column: $table.classification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewReason => $composableBuilder(
    column: $table.reviewReason,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsManualReview => $composableBuilder(
    column: $table.needsManualReview,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoConfirmed => $composableBuilder(
    column: $table.autoConfirmed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get linkedTransactionId => $composableBuilder(
    column: $table.linkedTransactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deadLetterCategory => $composableBuilder(
    column: $table.deadLetterCategory,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SmsPendingTransactionsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $SmsPendingTransactionsTable,
          SmsPendingTransaction,
          $$SmsPendingTransactionsTableFilterComposer,
          $$SmsPendingTransactionsTableOrderingComposer,
          $$SmsPendingTransactionsTableAnnotationComposer,
          $$SmsPendingTransactionsTableCreateCompanionBuilder,
          $$SmsPendingTransactionsTableUpdateCompanionBuilder,
          (
            SmsPendingTransaction,
            BaseReferences<
              _$SalaryWiseDatabase,
              $SmsPendingTransactionsTable,
              SmsPendingTransaction
            >,
          ),
          SmsPendingTransaction,
          PrefetchHooks Function()
        > {
  $$SmsPendingTransactionsTableTableManager(
    _$SalaryWiseDatabase db,
    $SmsPendingTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsPendingTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SmsPendingTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SmsPendingTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String?> transactionReference = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> transactionType = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<int?> serviceFeeMinor = const Value.absent(),
                Value<int?> vatMinor = const Value.absent(),
                Value<int?> additionalFeesMinor = const Value.absent(),
                Value<int?> totalDeductedMinor = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> counterparty = const Value.absent(),
                Value<String?> accountIdentifier = const Value.absent(),
                Value<DateTime> transactionDate = const Value.absent(),
                Value<DateTime?> receivedAt = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> dedupKey = const Value.absent(),
                Value<String?> rawMessage = const Value.absent(),
                Value<String> validationWarnings = const Value.absent(),
                Value<String?> confirmedLedgerType = const Value.absent(),
                Value<int?> confirmedLedgerId = const Value.absent(),
                Value<String?> nativeQueueKey = const Value.absent(),
                Value<String> processingStatus = const Value.absent(),
                Value<String> classification = const Value.absent(),
                Value<String?> reviewReason = const Value.absent(),
                Value<bool> needsManualReview = const Value.absent(),
                Value<bool> autoConfirmed = const Value.absent(),
                Value<int?> linkedTransactionId = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                Value<DateTime?> lastAttemptedAt = const Value.absent(),
                Value<String?> deadLetterCategory = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmsPendingTransactionsCompanion(
                id: id,
                providerId: providerId,
                sender: sender,
                transactionReference: transactionReference,
                direction: direction,
                transactionType: transactionType,
                amountMinor: amountMinor,
                serviceFeeMinor: serviceFeeMinor,
                vatMinor: vatMinor,
                additionalFeesMinor: additionalFeesMinor,
                totalDeductedMinor: totalDeductedMinor,
                balanceMinor: balanceMinor,
                currency: currency,
                counterparty: counterparty,
                accountIdentifier: accountIdentifier,
                transactionDate: transactionDate,
                receivedAt: receivedAt,
                description: description,
                confidence: confidence,
                status: status,
                dedupKey: dedupKey,
                rawMessage: rawMessage,
                validationWarnings: validationWarnings,
                confirmedLedgerType: confirmedLedgerType,
                confirmedLedgerId: confirmedLedgerId,
                nativeQueueKey: nativeQueueKey,
                processingStatus: processingStatus,
                classification: classification,
                reviewReason: reviewReason,
                needsManualReview: needsManualReview,
                autoConfirmed: autoConfirmed,
                linkedTransactionId: linkedTransactionId,
                retryCount: retryCount,
                failureReason: failureReason,
                lastAttemptedAt: lastAttemptedAt,
                deadLetterCategory: deadLetterCategory,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String providerId,
                required String sender,
                Value<String?> transactionReference = const Value.absent(),
                required String direction,
                required String transactionType,
                required int amountMinor,
                Value<int?> serviceFeeMinor = const Value.absent(),
                Value<int?> vatMinor = const Value.absent(),
                Value<int?> additionalFeesMinor = const Value.absent(),
                Value<int?> totalDeductedMinor = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> counterparty = const Value.absent(),
                Value<String?> accountIdentifier = const Value.absent(),
                required DateTime transactionDate,
                Value<DateTime?> receivedAt = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> status = const Value.absent(),
                required String dedupKey,
                Value<String?> rawMessage = const Value.absent(),
                Value<String> validationWarnings = const Value.absent(),
                Value<String?> confirmedLedgerType = const Value.absent(),
                Value<int?> confirmedLedgerId = const Value.absent(),
                Value<String?> nativeQueueKey = const Value.absent(),
                Value<String> processingStatus = const Value.absent(),
                Value<String> classification = const Value.absent(),
                Value<String?> reviewReason = const Value.absent(),
                Value<bool> needsManualReview = const Value.absent(),
                Value<bool> autoConfirmed = const Value.absent(),
                Value<int?> linkedTransactionId = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                Value<DateTime?> lastAttemptedAt = const Value.absent(),
                Value<String?> deadLetterCategory = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmsPendingTransactionsCompanion.insert(
                id: id,
                providerId: providerId,
                sender: sender,
                transactionReference: transactionReference,
                direction: direction,
                transactionType: transactionType,
                amountMinor: amountMinor,
                serviceFeeMinor: serviceFeeMinor,
                vatMinor: vatMinor,
                additionalFeesMinor: additionalFeesMinor,
                totalDeductedMinor: totalDeductedMinor,
                balanceMinor: balanceMinor,
                currency: currency,
                counterparty: counterparty,
                accountIdentifier: accountIdentifier,
                transactionDate: transactionDate,
                receivedAt: receivedAt,
                description: description,
                confidence: confidence,
                status: status,
                dedupKey: dedupKey,
                rawMessage: rawMessage,
                validationWarnings: validationWarnings,
                confirmedLedgerType: confirmedLedgerType,
                confirmedLedgerId: confirmedLedgerId,
                nativeQueueKey: nativeQueueKey,
                processingStatus: processingStatus,
                classification: classification,
                reviewReason: reviewReason,
                needsManualReview: needsManualReview,
                autoConfirmed: autoConfirmed,
                linkedTransactionId: linkedTransactionId,
                retryCount: retryCount,
                failureReason: failureReason,
                lastAttemptedAt: lastAttemptedAt,
                deadLetterCategory: deadLetterCategory,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SmsPendingTransactionsTable,
                    SmsPendingTransaction
                  >(table),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $SmsPendingTransactionsTable,
                    SmsPendingTransaction
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SmsPendingTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $SmsPendingTransactionsTable,
      SmsPendingTransaction,
      $$SmsPendingTransactionsTableFilterComposer,
      $$SmsPendingTransactionsTableOrderingComposer,
      $$SmsPendingTransactionsTableAnnotationComposer,
      $$SmsPendingTransactionsTableCreateCompanionBuilder,
      $$SmsPendingTransactionsTableUpdateCompanionBuilder,
      (
        SmsPendingTransaction,
        BaseReferences<
          _$SalaryWiseDatabase,
          $SmsPendingTransactionsTable,
          SmsPendingTransaction
        >,
      ),
      SmsPendingTransaction,
      PrefetchHooks Function()
    >;
typedef $$SmsDeadLettersTableCreateCompanionBuilder =
    SmsDeadLettersCompanion Function({
      required String id,
      required String nativeQueueKey,
      Value<String?> providerId,
      required String sender,
      Value<String> processingStatus,
      Value<int> retryCount,
      required DateTime firstReceivedAt,
      required DateTime lastAttemptedAt,
      Value<DateTime?> nextRetryAt,
      Value<String?> lastError,
      Value<String?> diagnosticInfo,
      Value<bool> needsManualReview,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$SmsDeadLettersTableUpdateCompanionBuilder =
    SmsDeadLettersCompanion Function({
      Value<String> id,
      Value<String> nativeQueueKey,
      Value<String?> providerId,
      Value<String> sender,
      Value<String> processingStatus,
      Value<int> retryCount,
      Value<DateTime> firstReceivedAt,
      Value<DateTime> lastAttemptedAt,
      Value<DateTime?> nextRetryAt,
      Value<String?> lastError,
      Value<String?> diagnosticInfo,
      Value<bool> needsManualReview,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SmsDeadLettersTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $SmsDeadLettersTable> {
  $$SmsDeadLettersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeQueueKey => $composableBuilder(
    column: $table.nativeQueueKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstReceivedAt => $composableBuilder(
    column: $table.firstReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosticInfo => $composableBuilder(
    column: $table.diagnosticInfo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsManualReview => $composableBuilder(
    column: $table.needsManualReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SmsDeadLettersTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $SmsDeadLettersTable> {
  $$SmsDeadLettersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeQueueKey => $composableBuilder(
    column: $table.nativeQueueKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstReceivedAt => $composableBuilder(
    column: $table.firstReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosticInfo => $composableBuilder(
    column: $table.diagnosticInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsManualReview => $composableBuilder(
    column: $table.needsManualReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SmsDeadLettersTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $SmsDeadLettersTable> {
  $$SmsDeadLettersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nativeQueueKey => $composableBuilder(
    column: $table.nativeQueueKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get processingStatus => $composableBuilder(
    column: $table.processingStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstReceivedAt => $composableBuilder(
    column: $table.firstReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get diagnosticInfo => $composableBuilder(
    column: $table.diagnosticInfo,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsManualReview => $composableBuilder(
    column: $table.needsManualReview,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SmsDeadLettersTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $SmsDeadLettersTable,
          SmsDeadLetter,
          $$SmsDeadLettersTableFilterComposer,
          $$SmsDeadLettersTableOrderingComposer,
          $$SmsDeadLettersTableAnnotationComposer,
          $$SmsDeadLettersTableCreateCompanionBuilder,
          $$SmsDeadLettersTableUpdateCompanionBuilder,
          (
            SmsDeadLetter,
            BaseReferences<
              _$SalaryWiseDatabase,
              $SmsDeadLettersTable,
              SmsDeadLetter
            >,
          ),
          SmsDeadLetter,
          PrefetchHooks Function()
        > {
  $$SmsDeadLettersTableTableManager(
    _$SalaryWiseDatabase db,
    $SmsDeadLettersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsDeadLettersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmsDeadLettersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmsDeadLettersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nativeQueueKey = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> processingStatus = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime> firstReceivedAt = const Value.absent(),
                Value<DateTime> lastAttemptedAt = const Value.absent(),
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> diagnosticInfo = const Value.absent(),
                Value<bool> needsManualReview = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmsDeadLettersCompanion(
                id: id,
                nativeQueueKey: nativeQueueKey,
                providerId: providerId,
                sender: sender,
                processingStatus: processingStatus,
                retryCount: retryCount,
                firstReceivedAt: firstReceivedAt,
                lastAttemptedAt: lastAttemptedAt,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                diagnosticInfo: diagnosticInfo,
                needsManualReview: needsManualReview,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nativeQueueKey,
                Value<String?> providerId = const Value.absent(),
                required String sender,
                Value<String> processingStatus = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                required DateTime firstReceivedAt,
                required DateTime lastAttemptedAt,
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> diagnosticInfo = const Value.absent(),
                Value<bool> needsManualReview = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmsDeadLettersCompanion.insert(
                id: id,
                nativeQueueKey: nativeQueueKey,
                providerId: providerId,
                sender: sender,
                processingStatus: processingStatus,
                retryCount: retryCount,
                firstReceivedAt: firstReceivedAt,
                lastAttemptedAt: lastAttemptedAt,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                diagnosticInfo: diagnosticInfo,
                needsManualReview: needsManualReview,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SmsDeadLettersTable, SmsDeadLetter>(table),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $SmsDeadLettersTable,
                    SmsDeadLetter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SmsDeadLettersTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $SmsDeadLettersTable,
      SmsDeadLetter,
      $$SmsDeadLettersTableFilterComposer,
      $$SmsDeadLettersTableOrderingComposer,
      $$SmsDeadLettersTableAnnotationComposer,
      $$SmsDeadLettersTableCreateCompanionBuilder,
      $$SmsDeadLettersTableUpdateCompanionBuilder,
      (
        SmsDeadLetter,
        BaseReferences<
          _$SalaryWiseDatabase,
          $SmsDeadLettersTable,
          SmsDeadLetter
        >,
      ),
      SmsDeadLetter,
      PrefetchHooks Function()
    >;
typedef $$OwnAccountTransfersTableCreateCompanionBuilder =
    OwnAccountTransfersCompanion Function({
      Value<int> id,
      required String sourceAccount,
      required String destinationAccount,
      required int amountMinor,
      Value<int> feeMinor,
      required DateTime transferDate,
      Value<String?> reference,
      Value<String> status,
      required String dedupKey,
      Value<int?> feeExpenseId,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$OwnAccountTransfersTableUpdateCompanionBuilder =
    OwnAccountTransfersCompanion Function({
      Value<int> id,
      Value<String> sourceAccount,
      Value<String> destinationAccount,
      Value<int> amountMinor,
      Value<int> feeMinor,
      Value<DateTime> transferDate,
      Value<String?> reference,
      Value<String> status,
      Value<String> dedupKey,
      Value<int?> feeExpenseId,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

class $$OwnAccountTransfersTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $OwnAccountTransfersTable> {
  $$OwnAccountTransfersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceAccount => $composableBuilder(
    column: $table.sourceAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationAccount => $composableBuilder(
    column: $table.destinationAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeMinor => $composableBuilder(
    column: $table.feeMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get transferDate => $composableBuilder(
    column: $table.transferDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeExpenseId => $composableBuilder(
    column: $table.feeExpenseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OwnAccountTransfersTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $OwnAccountTransfersTable> {
  $$OwnAccountTransfersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceAccount => $composableBuilder(
    column: $table.sourceAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationAccount => $composableBuilder(
    column: $table.destinationAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeMinor => $composableBuilder(
    column: $table.feeMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get transferDate => $composableBuilder(
    column: $table.transferDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeExpenseId => $composableBuilder(
    column: $table.feeExpenseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OwnAccountTransfersTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $OwnAccountTransfersTable> {
  $$OwnAccountTransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceAccount => $composableBuilder(
    column: $table.sourceAccount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationAccount => $composableBuilder(
    column: $table.destinationAccount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feeMinor =>
      $composableBuilder(column: $table.feeMinor, builder: (column) => column);

  GeneratedColumn<DateTime> get transferDate => $composableBuilder(
    column: $table.transferDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dedupKey =>
      $composableBuilder(column: $table.dedupKey, builder: (column) => column);

  GeneratedColumn<int> get feeExpenseId => $composableBuilder(
    column: $table.feeExpenseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OwnAccountTransfersTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $OwnAccountTransfersTable,
          OwnAccountTransfer,
          $$OwnAccountTransfersTableFilterComposer,
          $$OwnAccountTransfersTableOrderingComposer,
          $$OwnAccountTransfersTableAnnotationComposer,
          $$OwnAccountTransfersTableCreateCompanionBuilder,
          $$OwnAccountTransfersTableUpdateCompanionBuilder,
          (
            OwnAccountTransfer,
            BaseReferences<
              _$SalaryWiseDatabase,
              $OwnAccountTransfersTable,
              OwnAccountTransfer
            >,
          ),
          OwnAccountTransfer,
          PrefetchHooks Function()
        > {
  $$OwnAccountTransfersTableTableManager(
    _$SalaryWiseDatabase db,
    $OwnAccountTransfersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnAccountTransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnAccountTransfersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OwnAccountTransfersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceAccount = const Value.absent(),
                Value<String> destinationAccount = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<int> feeMinor = const Value.absent(),
                Value<DateTime> transferDate = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> dedupKey = const Value.absent(),
                Value<int?> feeExpenseId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OwnAccountTransfersCompanion(
                id: id,
                sourceAccount: sourceAccount,
                destinationAccount: destinationAccount,
                amountMinor: amountMinor,
                feeMinor: feeMinor,
                transferDate: transferDate,
                reference: reference,
                status: status,
                dedupKey: dedupKey,
                feeExpenseId: feeExpenseId,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceAccount,
                required String destinationAccount,
                required int amountMinor,
                Value<int> feeMinor = const Value.absent(),
                required DateTime transferDate,
                Value<String?> reference = const Value.absent(),
                Value<String> status = const Value.absent(),
                required String dedupKey,
                Value<int?> feeExpenseId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OwnAccountTransfersCompanion.insert(
                id: id,
                sourceAccount: sourceAccount,
                destinationAccount: destinationAccount,
                amountMinor: amountMinor,
                feeMinor: feeMinor,
                transferDate: transferDate,
                reference: reference,
                status: status,
                dedupKey: dedupKey,
                feeExpenseId: feeExpenseId,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnAccountTransfersTable, OwnAccountTransfer>(
                    table,
                  ),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $OwnAccountTransfersTable,
                    OwnAccountTransfer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OwnAccountTransfersTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $OwnAccountTransfersTable,
      OwnAccountTransfer,
      $$OwnAccountTransfersTableFilterComposer,
      $$OwnAccountTransfersTableOrderingComposer,
      $$OwnAccountTransfersTableAnnotationComposer,
      $$OwnAccountTransfersTableCreateCompanionBuilder,
      $$OwnAccountTransfersTableUpdateCompanionBuilder,
      (
        OwnAccountTransfer,
        BaseReferences<
          _$SalaryWiseDatabase,
          $OwnAccountTransfersTable,
          OwnAccountTransfer
        >,
      ),
      OwnAccountTransfer,
      PrefetchHooks Function()
    >;
typedef $$TransactionAdjustmentsTableCreateCompanionBuilder =
    TransactionAdjustmentsCompanion Function({
      Value<int> id,
      required String adjustmentType,
      required String originalLedgerType,
      required int originalLedgerId,
      required int originalAmountMinor,
      required int adjustedAmountMinor,
      required int remainingAmountMinor,
      Value<String?> reference,
      required DateTime adjustmentDate,
      Value<String> status,
      required String dedupKey,
      Value<DateTime> createdAt,
    });
typedef $$TransactionAdjustmentsTableUpdateCompanionBuilder =
    TransactionAdjustmentsCompanion Function({
      Value<int> id,
      Value<String> adjustmentType,
      Value<String> originalLedgerType,
      Value<int> originalLedgerId,
      Value<int> originalAmountMinor,
      Value<int> adjustedAmountMinor,
      Value<int> remainingAmountMinor,
      Value<String?> reference,
      Value<DateTime> adjustmentDate,
      Value<String> status,
      Value<String> dedupKey,
      Value<DateTime> createdAt,
    });

class $$TransactionAdjustmentsTableFilterComposer
    extends Composer<_$SalaryWiseDatabase, $TransactionAdjustmentsTable> {
  $$TransactionAdjustmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adjustmentType => $composableBuilder(
    column: $table.adjustmentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalLedgerType => $composableBuilder(
    column: $table.originalLedgerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalLedgerId => $composableBuilder(
    column: $table.originalLedgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalAmountMinor => $composableBuilder(
    column: $table.originalAmountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get adjustedAmountMinor => $composableBuilder(
    column: $table.adjustedAmountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remainingAmountMinor => $composableBuilder(
    column: $table.remainingAmountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get adjustmentDate => $composableBuilder(
    column: $table.adjustmentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionAdjustmentsTableOrderingComposer
    extends Composer<_$SalaryWiseDatabase, $TransactionAdjustmentsTable> {
  $$TransactionAdjustmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adjustmentType => $composableBuilder(
    column: $table.adjustmentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalLedgerType => $composableBuilder(
    column: $table.originalLedgerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalLedgerId => $composableBuilder(
    column: $table.originalLedgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalAmountMinor => $composableBuilder(
    column: $table.originalAmountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get adjustedAmountMinor => $composableBuilder(
    column: $table.adjustedAmountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingAmountMinor => $composableBuilder(
    column: $table.remainingAmountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get adjustmentDate => $composableBuilder(
    column: $table.adjustmentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionAdjustmentsTableAnnotationComposer
    extends Composer<_$SalaryWiseDatabase, $TransactionAdjustmentsTable> {
  $$TransactionAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get adjustmentType => $composableBuilder(
    column: $table.adjustmentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalLedgerType => $composableBuilder(
    column: $table.originalLedgerType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originalLedgerId => $composableBuilder(
    column: $table.originalLedgerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originalAmountMinor => $composableBuilder(
    column: $table.originalAmountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get adjustedAmountMinor => $composableBuilder(
    column: $table.adjustedAmountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remainingAmountMinor => $composableBuilder(
    column: $table.remainingAmountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<DateTime> get adjustmentDate => $composableBuilder(
    column: $table.adjustmentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dedupKey =>
      $composableBuilder(column: $table.dedupKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TransactionAdjustmentsTableTableManager
    extends
        RootTableManager<
          _$SalaryWiseDatabase,
          $TransactionAdjustmentsTable,
          TransactionAdjustment,
          $$TransactionAdjustmentsTableFilterComposer,
          $$TransactionAdjustmentsTableOrderingComposer,
          $$TransactionAdjustmentsTableAnnotationComposer,
          $$TransactionAdjustmentsTableCreateCompanionBuilder,
          $$TransactionAdjustmentsTableUpdateCompanionBuilder,
          (
            TransactionAdjustment,
            BaseReferences<
              _$SalaryWiseDatabase,
              $TransactionAdjustmentsTable,
              TransactionAdjustment
            >,
          ),
          TransactionAdjustment,
          PrefetchHooks Function()
        > {
  $$TransactionAdjustmentsTableTableManager(
    _$SalaryWiseDatabase db,
    $TransactionAdjustmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionAdjustmentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$TransactionAdjustmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TransactionAdjustmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> adjustmentType = const Value.absent(),
                Value<String> originalLedgerType = const Value.absent(),
                Value<int> originalLedgerId = const Value.absent(),
                Value<int> originalAmountMinor = const Value.absent(),
                Value<int> adjustedAmountMinor = const Value.absent(),
                Value<int> remainingAmountMinor = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<DateTime> adjustmentDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> dedupKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TransactionAdjustmentsCompanion(
                id: id,
                adjustmentType: adjustmentType,
                originalLedgerType: originalLedgerType,
                originalLedgerId: originalLedgerId,
                originalAmountMinor: originalAmountMinor,
                adjustedAmountMinor: adjustedAmountMinor,
                remainingAmountMinor: remainingAmountMinor,
                reference: reference,
                adjustmentDate: adjustmentDate,
                status: status,
                dedupKey: dedupKey,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String adjustmentType,
                required String originalLedgerType,
                required int originalLedgerId,
                required int originalAmountMinor,
                required int adjustedAmountMinor,
                required int remainingAmountMinor,
                Value<String?> reference = const Value.absent(),
                required DateTime adjustmentDate,
                Value<String> status = const Value.absent(),
                required String dedupKey,
                Value<DateTime> createdAt = const Value.absent(),
              }) => TransactionAdjustmentsCompanion.insert(
                id: id,
                adjustmentType: adjustmentType,
                originalLedgerType: originalLedgerType,
                originalLedgerId: originalLedgerId,
                originalAmountMinor: originalAmountMinor,
                adjustedAmountMinor: adjustedAmountMinor,
                remainingAmountMinor: remainingAmountMinor,
                reference: reference,
                adjustmentDate: adjustmentDate,
                status: status,
                dedupKey: dedupKey,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $TransactionAdjustmentsTable,
                    TransactionAdjustment
                  >(table),
                  BaseReferences<
                    _$SalaryWiseDatabase,
                    $TransactionAdjustmentsTable,
                    TransactionAdjustment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionAdjustmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$SalaryWiseDatabase,
      $TransactionAdjustmentsTable,
      TransactionAdjustment,
      $$TransactionAdjustmentsTableFilterComposer,
      $$TransactionAdjustmentsTableOrderingComposer,
      $$TransactionAdjustmentsTableAnnotationComposer,
      $$TransactionAdjustmentsTableCreateCompanionBuilder,
      $$TransactionAdjustmentsTableUpdateCompanionBuilder,
      (
        TransactionAdjustment,
        BaseReferences<
          _$SalaryWiseDatabase,
          $TransactionAdjustmentsTable,
          TransactionAdjustment
        >,
      ),
      TransactionAdjustment,
      PrefetchHooks Function()
    >;

class $SalaryWiseDatabaseManager {
  final _$SalaryWiseDatabase _db;
  $SalaryWiseDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$IncomeTableTableManager get income =>
      $$IncomeTableTableManager(_db, _db.income);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$SavingsGoalsTableTableManager get savingsGoals =>
      $$SavingsGoalsTableTableManager(_db, _db.savingsGoals);
  $$SavingsTableTableManager get savings =>
      $$SavingsTableTableManager(_db, _db.savings);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$FinancialAnalysisTableTableManager get financialAnalysis =>
      $$FinancialAnalysisTableTableManager(_db, _db.financialAnalysis);
  $$AppNotificationsTableTableManager get appNotifications =>
      $$AppNotificationsTableTableManager(_db, _db.appNotifications);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$PendingOperationsTableTableManager get pendingOperations =>
      $$PendingOperationsTableTableManager(_db, _db.pendingOperations);
  $$SmsPendingTransactionsTableTableManager get smsPendingTransactions =>
      $$SmsPendingTransactionsTableTableManager(
        _db,
        _db.smsPendingTransactions,
      );
  $$SmsDeadLettersTableTableManager get smsDeadLetters =>
      $$SmsDeadLettersTableTableManager(_db, _db.smsDeadLetters);
  $$OwnAccountTransfersTableTableManager get ownAccountTransfers =>
      $$OwnAccountTransfersTableTableManager(_db, _db.ownAccountTransfers);
  $$TransactionAdjustmentsTableTableManager get transactionAdjustments =>
      $$TransactionAdjustmentsTableTableManager(
        _db,
        _db.transactionAdjustments,
      );
}
