// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_database.dart';

// ignore_for_file: type=lint
class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _savedVersionMeta = const VerificationMeta(
    'savedVersion',
  );
  @override
  late final GeneratedColumn<String> savedVersion = GeneratedColumn<String>(
    'saved_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latestVersionMeta = const VerificationMeta(
    'latestVersion',
  );
  @override
  late final GeneratedColumn<String> latestVersion = GeneratedColumn<String>(
    'latest_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notifiedVersionMeta = const VerificationMeta(
    'notifiedVersion',
  );
  @override
  late final GeneratedColumn<String> notifiedVersion = GeneratedColumn<String>(
    'notified_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCheckedAtMeta = const VerificationMeta(
    'lastCheckedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCheckedAt =
      GeneratedColumn<DateTime>(
        'last_checked_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextCheckAtMeta = const VerificationMeta(
    'nextCheckAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextCheckAt = GeneratedColumn<DateTime>(
    'next_check_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failuresMeta = const VerificationMeta(
    'failures',
  );
  @override
  late final GeneratedColumn<int> failures = GeneratedColumn<int>(
    'failures',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    savedVersion,
    savedAt,
    latestVersion,
    notifiedVersion,
    lastCheckedAt,
    nextCheckAt,
    failures,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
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
    if (data.containsKey('saved_version')) {
      context.handle(
        _savedVersionMeta,
        savedVersion.isAcceptableOrUnknown(
          data['saved_version']!,
          _savedVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_savedVersionMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('latest_version')) {
      context.handle(
        _latestVersionMeta,
        latestVersion.isAcceptableOrUnknown(
          data['latest_version']!,
          _latestVersionMeta,
        ),
      );
    }
    if (data.containsKey('notified_version')) {
      context.handle(
        _notifiedVersionMeta,
        notifiedVersion.isAcceptableOrUnknown(
          data['notified_version']!,
          _notifiedVersionMeta,
        ),
      );
    }
    if (data.containsKey('last_checked_at')) {
      context.handle(
        _lastCheckedAtMeta,
        lastCheckedAt.isAcceptableOrUnknown(
          data['last_checked_at']!,
          _lastCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('next_check_at')) {
      context.handle(
        _nextCheckAtMeta,
        nextCheckAt.isAcceptableOrUnknown(
          data['next_check_at']!,
          _nextCheckAtMeta,
        ),
      );
    }
    if (data.containsKey('failures')) {
      context.handle(
        _failuresMeta,
        failures.isAcceptableOrUnknown(data['failures']!, _failuresMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      savedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_version'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
      latestVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_version'],
      ),
      notifiedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notified_version'],
      ),
      lastCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_checked_at'],
      ),
      nextCheckAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_check_at'],
      ),
      failures: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failures'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final int id;
  final String name;
  final String savedVersion;
  final DateTime savedAt;
  final String? latestVersion;
  final String? notifiedVersion;
  final DateTime? lastCheckedAt;
  final DateTime? nextCheckAt;
  final int failures;
  const Favorite({
    required this.id,
    required this.name,
    required this.savedVersion,
    required this.savedAt,
    this.latestVersion,
    this.notifiedVersion,
    this.lastCheckedAt,
    this.nextCheckAt,
    required this.failures,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['saved_version'] = Variable<String>(savedVersion);
    map['saved_at'] = Variable<DateTime>(savedAt);
    if (!nullToAbsent || latestVersion != null) {
      map['latest_version'] = Variable<String>(latestVersion);
    }
    if (!nullToAbsent || notifiedVersion != null) {
      map['notified_version'] = Variable<String>(notifiedVersion);
    }
    if (!nullToAbsent || lastCheckedAt != null) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt);
    }
    if (!nullToAbsent || nextCheckAt != null) {
      map['next_check_at'] = Variable<DateTime>(nextCheckAt);
    }
    map['failures'] = Variable<int>(failures);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      id: Value(id),
      name: Value(name),
      savedVersion: Value(savedVersion),
      savedAt: Value(savedAt),
      latestVersion: latestVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(latestVersion),
      notifiedVersion: notifiedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(notifiedVersion),
      lastCheckedAt: lastCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckedAt),
      nextCheckAt: nextCheckAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextCheckAt),
      failures: Value(failures),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      savedVersion: serializer.fromJson<String>(json['savedVersion']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      latestVersion: serializer.fromJson<String?>(json['latestVersion']),
      notifiedVersion: serializer.fromJson<String?>(json['notifiedVersion']),
      lastCheckedAt: serializer.fromJson<DateTime?>(json['lastCheckedAt']),
      nextCheckAt: serializer.fromJson<DateTime?>(json['nextCheckAt']),
      failures: serializer.fromJson<int>(json['failures']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'savedVersion': serializer.toJson<String>(savedVersion),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'latestVersion': serializer.toJson<String?>(latestVersion),
      'notifiedVersion': serializer.toJson<String?>(notifiedVersion),
      'lastCheckedAt': serializer.toJson<DateTime?>(lastCheckedAt),
      'nextCheckAt': serializer.toJson<DateTime?>(nextCheckAt),
      'failures': serializer.toJson<int>(failures),
    };
  }

  Favorite copyWith({
    int? id,
    String? name,
    String? savedVersion,
    DateTime? savedAt,
    Value<String?> latestVersion = const Value.absent(),
    Value<String?> notifiedVersion = const Value.absent(),
    Value<DateTime?> lastCheckedAt = const Value.absent(),
    Value<DateTime?> nextCheckAt = const Value.absent(),
    int? failures,
  }) => Favorite(
    id: id ?? this.id,
    name: name ?? this.name,
    savedVersion: savedVersion ?? this.savedVersion,
    savedAt: savedAt ?? this.savedAt,
    latestVersion: latestVersion.present
        ? latestVersion.value
        : this.latestVersion,
    notifiedVersion: notifiedVersion.present
        ? notifiedVersion.value
        : this.notifiedVersion,
    lastCheckedAt: lastCheckedAt.present
        ? lastCheckedAt.value
        : this.lastCheckedAt,
    nextCheckAt: nextCheckAt.present ? nextCheckAt.value : this.nextCheckAt,
    failures: failures ?? this.failures,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      savedVersion: data.savedVersion.present
          ? data.savedVersion.value
          : this.savedVersion,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      latestVersion: data.latestVersion.present
          ? data.latestVersion.value
          : this.latestVersion,
      notifiedVersion: data.notifiedVersion.present
          ? data.notifiedVersion.value
          : this.notifiedVersion,
      lastCheckedAt: data.lastCheckedAt.present
          ? data.lastCheckedAt.value
          : this.lastCheckedAt,
      nextCheckAt: data.nextCheckAt.present
          ? data.nextCheckAt.value
          : this.nextCheckAt,
      failures: data.failures.present ? data.failures.value : this.failures,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('savedVersion: $savedVersion, ')
          ..write('savedAt: $savedAt, ')
          ..write('latestVersion: $latestVersion, ')
          ..write('notifiedVersion: $notifiedVersion, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('nextCheckAt: $nextCheckAt, ')
          ..write('failures: $failures')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    savedVersion,
    savedAt,
    latestVersion,
    notifiedVersion,
    lastCheckedAt,
    nextCheckAt,
    failures,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.id == this.id &&
          other.name == this.name &&
          other.savedVersion == this.savedVersion &&
          other.savedAt == this.savedAt &&
          other.latestVersion == this.latestVersion &&
          other.notifiedVersion == this.notifiedVersion &&
          other.lastCheckedAt == this.lastCheckedAt &&
          other.nextCheckAt == this.nextCheckAt &&
          other.failures == this.failures);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> savedVersion;
  final Value<DateTime> savedAt;
  final Value<String?> latestVersion;
  final Value<String?> notifiedVersion;
  final Value<DateTime?> lastCheckedAt;
  final Value<DateTime?> nextCheckAt;
  final Value<int> failures;
  const FavoritesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.savedVersion = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.latestVersion = const Value.absent(),
    this.notifiedVersion = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.nextCheckAt = const Value.absent(),
    this.failures = const Value.absent(),
  });
  FavoritesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String savedVersion,
    required DateTime savedAt,
    this.latestVersion = const Value.absent(),
    this.notifiedVersion = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.nextCheckAt = const Value.absent(),
    this.failures = const Value.absent(),
  }) : name = Value(name),
       savedVersion = Value(savedVersion),
       savedAt = Value(savedAt);
  static Insertable<Favorite> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? savedVersion,
    Expression<DateTime>? savedAt,
    Expression<String>? latestVersion,
    Expression<String>? notifiedVersion,
    Expression<DateTime>? lastCheckedAt,
    Expression<DateTime>? nextCheckAt,
    Expression<int>? failures,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (savedVersion != null) 'saved_version': savedVersion,
      if (savedAt != null) 'saved_at': savedAt,
      if (latestVersion != null) 'latest_version': latestVersion,
      if (notifiedVersion != null) 'notified_version': notifiedVersion,
      if (lastCheckedAt != null) 'last_checked_at': lastCheckedAt,
      if (nextCheckAt != null) 'next_check_at': nextCheckAt,
      if (failures != null) 'failures': failures,
    });
  }

  FavoritesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? savedVersion,
    Value<DateTime>? savedAt,
    Value<String?>? latestVersion,
    Value<String?>? notifiedVersion,
    Value<DateTime?>? lastCheckedAt,
    Value<DateTime?>? nextCheckAt,
    Value<int>? failures,
  }) {
    return FavoritesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      savedVersion: savedVersion ?? this.savedVersion,
      savedAt: savedAt ?? this.savedAt,
      latestVersion: latestVersion ?? this.latestVersion,
      notifiedVersion: notifiedVersion ?? this.notifiedVersion,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      nextCheckAt: nextCheckAt ?? this.nextCheckAt,
      failures: failures ?? this.failures,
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
    if (savedVersion.present) {
      map['saved_version'] = Variable<String>(savedVersion.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (latestVersion.present) {
      map['latest_version'] = Variable<String>(latestVersion.value);
    }
    if (notifiedVersion.present) {
      map['notified_version'] = Variable<String>(notifiedVersion.value);
    }
    if (lastCheckedAt.present) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt.value);
    }
    if (nextCheckAt.present) {
      map['next_check_at'] = Variable<DateTime>(nextCheckAt.value);
    }
    if (failures.present) {
      map['failures'] = Variable<int>(failures.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('savedVersion: $savedVersion, ')
          ..write('savedAt: $savedAt, ')
          ..write('latestVersion: $latestVersion, ')
          ..write('notifiedVersion: $notifiedVersion, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('nextCheckAt: $nextCheckAt, ')
          ..write('failures: $failures')
          ..write(')'))
        .toString();
  }
}

class $UpdateSettingsTable extends UpdateSettings
    with TableInfo<$UpdateSettingsTable, UpdateSettingsData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UpdateSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _leaseUntilMeta = const VerificationMeta(
    'leaseUntil',
  );
  @override
  late final GeneratedColumn<int> leaseUntil = GeneratedColumn<int>(
    'lease_until',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _throttledUntilMeta = const VerificationMeta(
    'throttledUntil',
  );
  @override
  late final GeneratedColumn<DateTime> throttledUntil =
      GeneratedColumn<DateTime>(
        'throttled_until',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    notificationsEnabled,
    leaseUntil,
    throttledUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'update_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UpdateSettingsData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('lease_until')) {
      context.handle(
        _leaseUntilMeta,
        leaseUntil.isAcceptableOrUnknown(data['lease_until']!, _leaseUntilMeta),
      );
    }
    if (data.containsKey('throttled_until')) {
      context.handle(
        _throttledUntilMeta,
        throttledUntil.isAcceptableOrUnknown(
          data['throttled_until']!,
          _throttledUntilMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UpdateSettingsData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UpdateSettingsData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      leaseUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lease_until'],
      )!,
      throttledUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}throttled_until'],
      ),
    );
  }

  @override
  $UpdateSettingsTable createAlias(String alias) {
    return $UpdateSettingsTable(attachedDatabase, alias);
  }
}

class UpdateSettingsData extends DataClass
    implements Insertable<UpdateSettingsData> {
  final int id;
  final bool notificationsEnabled;
  final int leaseUntil;
  final DateTime? throttledUntil;
  const UpdateSettingsData({
    required this.id,
    required this.notificationsEnabled,
    required this.leaseUntil,
    this.throttledUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['lease_until'] = Variable<int>(leaseUntil);
    if (!nullToAbsent || throttledUntil != null) {
      map['throttled_until'] = Variable<DateTime>(throttledUntil);
    }
    return map;
  }

  UpdateSettingsCompanion toCompanion(bool nullToAbsent) {
    return UpdateSettingsCompanion(
      id: Value(id),
      notificationsEnabled: Value(notificationsEnabled),
      leaseUntil: Value(leaseUntil),
      throttledUntil: throttledUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(throttledUntil),
    );
  }

  factory UpdateSettingsData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UpdateSettingsData(
      id: serializer.fromJson<int>(json['id']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      leaseUntil: serializer.fromJson<int>(json['leaseUntil']),
      throttledUntil: serializer.fromJson<DateTime?>(json['throttledUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'leaseUntil': serializer.toJson<int>(leaseUntil),
      'throttledUntil': serializer.toJson<DateTime?>(throttledUntil),
    };
  }

  UpdateSettingsData copyWith({
    int? id,
    bool? notificationsEnabled,
    int? leaseUntil,
    Value<DateTime?> throttledUntil = const Value.absent(),
  }) => UpdateSettingsData(
    id: id ?? this.id,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    leaseUntil: leaseUntil ?? this.leaseUntil,
    throttledUntil: throttledUntil.present
        ? throttledUntil.value
        : this.throttledUntil,
  );
  UpdateSettingsData copyWithCompanion(UpdateSettingsCompanion data) {
    return UpdateSettingsData(
      id: data.id.present ? data.id.value : this.id,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      leaseUntil: data.leaseUntil.present
          ? data.leaseUntil.value
          : this.leaseUntil,
      throttledUntil: data.throttledUntil.present
          ? data.throttledUntil.value
          : this.throttledUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UpdateSettingsData(')
          ..write('id: $id, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('leaseUntil: $leaseUntil, ')
          ..write('throttledUntil: $throttledUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, notificationsEnabled, leaseUntil, throttledUntil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UpdateSettingsData &&
          other.id == this.id &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.leaseUntil == this.leaseUntil &&
          other.throttledUntil == this.throttledUntil);
}

class UpdateSettingsCompanion extends UpdateCompanion<UpdateSettingsData> {
  final Value<int> id;
  final Value<bool> notificationsEnabled;
  final Value<int> leaseUntil;
  final Value<DateTime?> throttledUntil;
  const UpdateSettingsCompanion({
    this.id = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.leaseUntil = const Value.absent(),
    this.throttledUntil = const Value.absent(),
  });
  UpdateSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.leaseUntil = const Value.absent(),
    this.throttledUntil = const Value.absent(),
  });
  static Insertable<UpdateSettingsData> custom({
    Expression<int>? id,
    Expression<bool>? notificationsEnabled,
    Expression<int>? leaseUntil,
    Expression<DateTime>? throttledUntil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (leaseUntil != null) 'lease_until': leaseUntil,
      if (throttledUntil != null) 'throttled_until': throttledUntil,
    });
  }

  UpdateSettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? notificationsEnabled,
    Value<int>? leaseUntil,
    Value<DateTime?>? throttledUntil,
  }) {
    return UpdateSettingsCompanion(
      id: id ?? this.id,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      leaseUntil: leaseUntil ?? this.leaseUntil,
      throttledUntil: throttledUntil ?? this.throttledUntil,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (leaseUntil.present) {
      map['lease_until'] = Variable<int>(leaseUntil.value);
    }
    if (throttledUntil.present) {
      map['throttled_until'] = Variable<DateTime>(throttledUntil.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UpdateSettingsCompanion(')
          ..write('id: $id, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('leaseUntil: $leaseUntil, ')
          ..write('throttledUntil: $throttledUntil')
          ..write(')'))
        .toString();
  }
}

abstract class _$FavoritesDatabase extends GeneratedDatabase {
  _$FavoritesDatabase(QueryExecutor e) : super(e);
  $FavoritesDatabaseManager get managers => $FavoritesDatabaseManager(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $UpdateSettingsTable updateSettings = $UpdateSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    favorites,
    updateSettings,
  ];
}

typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  Value<int> id,
  required String name,
  required String savedVersion,
  required DateTime savedAt,
  Value<String?> latestVersion,
  Value<String?> notifiedVersion,
  Value<DateTime?> lastCheckedAt,
  Value<DateTime?> nextCheckAt,
  Value<int> failures,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> savedVersion,
  Value<DateTime> savedAt,
  Value<String?> latestVersion,
  Value<String?> notifiedVersion,
  Value<DateTime?> lastCheckedAt,
  Value<DateTime?> nextCheckAt,
  Value<int> failures,
});

class $$FavoritesTableFilterComposer
    extends Composer<_$FavoritesDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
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

  ColumnFilters<String> get savedVersion => $composableBuilder(
    column: $table.savedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifiedVersion => $composableBuilder(
    column: $table.notifiedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextCheckAt => $composableBuilder(
    column: $table.nextCheckAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failures => $composableBuilder(
    column: $table.failures,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$FavoritesDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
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

  ColumnOrderings<String> get savedVersion => $composableBuilder(
    column: $table.savedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifiedVersion => $composableBuilder(
    column: $table.notifiedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextCheckAt => $composableBuilder(
    column: $table.nextCheckAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failures => $composableBuilder(
    column: $table.failures,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$FavoritesDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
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

  GeneratedColumn<String> get savedVersion => $composableBuilder(
    column: $table.savedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notifiedVersion => $composableBuilder(
    column: $table.notifiedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextCheckAt => $composableBuilder(
    column: $table.nextCheckAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get failures =>
      $composableBuilder(column: $table.failures, builder: (column) => column);
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$FavoritesDatabase,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (
            Favorite,
            BaseReferences<_$FavoritesDatabase, $FavoritesTable, Favorite>,
          ),
          Favorite,
          PrefetchHooks Function()
        > {
  $$FavoritesTableTableManager(_$FavoritesDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> savedVersion = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<String?> latestVersion = const Value.absent(),
                Value<String?> notifiedVersion = const Value.absent(),
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> nextCheckAt = const Value.absent(),
                Value<int> failures = const Value.absent(),
              }) => FavoritesCompanion(
                id: id,
                name: name,
                savedVersion: savedVersion,
                savedAt: savedAt,
                latestVersion: latestVersion,
                notifiedVersion: notifiedVersion,
                lastCheckedAt: lastCheckedAt,
                nextCheckAt: nextCheckAt,
                failures: failures,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String savedVersion,
                required DateTime savedAt,
                Value<String?> latestVersion = const Value.absent(),
                Value<String?> notifiedVersion = const Value.absent(),
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> nextCheckAt = const Value.absent(),
                Value<int> failures = const Value.absent(),
              }) => FavoritesCompanion.insert(
                id: id,
                name: name,
                savedVersion: savedVersion,
                savedAt: savedAt,
                latestVersion: latestVersion,
                notifiedVersion: notifiedVersion,
                lastCheckedAt: lastCheckedAt,
                nextCheckAt: nextCheckAt,
                failures: failures,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, Favorite>(table),
                  BaseReferences<
                    _$FavoritesDatabase,
                    $FavoritesTable,
                    Favorite
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$FavoritesDatabase,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (
        Favorite,
        BaseReferences<_$FavoritesDatabase, $FavoritesTable, Favorite>,
      ),
      Favorite,
      PrefetchHooks Function()
    >;
typedef $$UpdateSettingsTableCreateCompanionBuilder =
    UpdateSettingsCompanion Function({
      Value<int> id,
      Value<bool> notificationsEnabled,
      Value<int> leaseUntil,
      Value<DateTime?> throttledUntil,
    });
typedef $$UpdateSettingsTableUpdateCompanionBuilder =
    UpdateSettingsCompanion Function({
      Value<int> id,
      Value<bool> notificationsEnabled,
      Value<int> leaseUntil,
      Value<DateTime?> throttledUntil,
    });

class $$UpdateSettingsTableFilterComposer
    extends Composer<_$FavoritesDatabase, $UpdateSettingsTable> {
  $$UpdateSettingsTableFilterComposer({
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

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leaseUntil => $composableBuilder(
    column: $table.leaseUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get throttledUntil => $composableBuilder(
    column: $table.throttledUntil,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UpdateSettingsTableOrderingComposer
    extends Composer<_$FavoritesDatabase, $UpdateSettingsTable> {
  $$UpdateSettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leaseUntil => $composableBuilder(
    column: $table.leaseUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get throttledUntil => $composableBuilder(
    column: $table.throttledUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UpdateSettingsTableAnnotationComposer
    extends Composer<_$FavoritesDatabase, $UpdateSettingsTable> {
  $$UpdateSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leaseUntil => $composableBuilder(
    column: $table.leaseUntil,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get throttledUntil => $composableBuilder(
    column: $table.throttledUntil,
    builder: (column) => column,
  );
}

class $$UpdateSettingsTableTableManager
    extends
        RootTableManager<
          _$FavoritesDatabase,
          $UpdateSettingsTable,
          UpdateSettingsData,
          $$UpdateSettingsTableFilterComposer,
          $$UpdateSettingsTableOrderingComposer,
          $$UpdateSettingsTableAnnotationComposer,
          $$UpdateSettingsTableCreateCompanionBuilder,
          $$UpdateSettingsTableUpdateCompanionBuilder,
          (
            UpdateSettingsData,
            BaseReferences<
              _$FavoritesDatabase,
              $UpdateSettingsTable,
              UpdateSettingsData
            >,
          ),
          UpdateSettingsData,
          PrefetchHooks Function()
        > {
  $$UpdateSettingsTableTableManager(
    _$FavoritesDatabase db,
    $UpdateSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UpdateSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UpdateSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UpdateSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<int> leaseUntil = const Value.absent(),
                Value<DateTime?> throttledUntil = const Value.absent(),
              }) => UpdateSettingsCompanion(
                id: id,
                notificationsEnabled: notificationsEnabled,
                leaseUntil: leaseUntil,
                throttledUntil: throttledUntil,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<int> leaseUntil = const Value.absent(),
                Value<DateTime?> throttledUntil = const Value.absent(),
              }) => UpdateSettingsCompanion.insert(
                id: id,
                notificationsEnabled: notificationsEnabled,
                leaseUntil: leaseUntil,
                throttledUntil: throttledUntil,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UpdateSettingsTable, UpdateSettingsData>(table),
                  BaseReferences<
                    _$FavoritesDatabase,
                    $UpdateSettingsTable,
                    UpdateSettingsData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UpdateSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$FavoritesDatabase,
      $UpdateSettingsTable,
      UpdateSettingsData,
      $$UpdateSettingsTableFilterComposer,
      $$UpdateSettingsTableOrderingComposer,
      $$UpdateSettingsTableAnnotationComposer,
      $$UpdateSettingsTableCreateCompanionBuilder,
      $$UpdateSettingsTableUpdateCompanionBuilder,
      (
        UpdateSettingsData,
        BaseReferences<
          _$FavoritesDatabase,
          $UpdateSettingsTable,
          UpdateSettingsData
        >,
      ),
      UpdateSettingsData,
      PrefetchHooks Function()
    >;

class $FavoritesDatabaseManager {
  final _$FavoritesDatabase _db;
  $FavoritesDatabaseManager(this._db);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$UpdateSettingsTableTableManager get updateSettings =>
      $$UpdateSettingsTableTableManager(_db, _db.updateSettings);
}
