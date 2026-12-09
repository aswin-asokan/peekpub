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
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discontinuedMeta = const VerificationMeta(
    'discontinued',
  );
  @override
  late final GeneratedColumn<bool> discontinued = GeneratedColumn<bool>(
    'discontinued',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("discontinued" IN (0, 1))',
    ),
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
    publishedAt,
    discontinued,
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
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    }
    if (data.containsKey('discontinued')) {
      context.handle(
        _discontinuedMeta,
        discontinued.isAcceptableOrUnknown(
          data['discontinued']!,
          _discontinuedMeta,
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
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      ),
      discontinued: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}discontinued'],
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
  final DateTime? publishedAt;
  final bool? discontinued;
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
    this.publishedAt,
    this.discontinued,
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
    if (!nullToAbsent || publishedAt != null) {
      map['published_at'] = Variable<DateTime>(publishedAt);
    }
    if (!nullToAbsent || discontinued != null) {
      map['discontinued'] = Variable<bool>(discontinued);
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
      publishedAt: publishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(publishedAt),
      discontinued: discontinued == null && nullToAbsent
          ? const Value.absent()
          : Value(discontinued),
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
      publishedAt: serializer.fromJson<DateTime?>(json['publishedAt']),
      discontinued: serializer.fromJson<bool?>(json['discontinued']),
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
      'publishedAt': serializer.toJson<DateTime?>(publishedAt),
      'discontinued': serializer.toJson<bool?>(discontinued),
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
    Value<DateTime?> publishedAt = const Value.absent(),
    Value<bool?> discontinued = const Value.absent(),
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
    publishedAt: publishedAt.present ? publishedAt.value : this.publishedAt,
    discontinued: discontinued.present ? discontinued.value : this.discontinued,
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
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      discontinued: data.discontinued.present
          ? data.discontinued.value
          : this.discontinued,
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
          ..write('publishedAt: $publishedAt, ')
          ..write('discontinued: $discontinued, ')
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
    publishedAt,
    discontinued,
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
          other.publishedAt == this.publishedAt &&
          other.discontinued == this.discontinued &&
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
  final Value<DateTime?> publishedAt;
  final Value<bool?> discontinued;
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
    this.publishedAt = const Value.absent(),
    this.discontinued = const Value.absent(),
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
    this.publishedAt = const Value.absent(),
    this.discontinued = const Value.absent(),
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
    Expression<DateTime>? publishedAt,
    Expression<bool>? discontinued,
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
      if (publishedAt != null) 'published_at': publishedAt,
      if (discontinued != null) 'discontinued': discontinued,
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
    Value<DateTime?>? publishedAt,
    Value<bool?>? discontinued,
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
      publishedAt: publishedAt ?? this.publishedAt,
      discontinued: discontinued ?? this.discontinued,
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
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (discontinued.present) {
      map['discontinued'] = Variable<bool>(discontinued.value);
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
          ..write('publishedAt: $publishedAt, ')
          ..write('discontinued: $discontinued, ')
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
  static const VerificationMeta _projectNotificationsEnabledMeta =
      const VerificationMeta('projectNotificationsEnabled');
  @override
  late final GeneratedColumn<bool> projectNotificationsEnabled =
      GeneratedColumn<bool>(
        'project_notifications_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("project_notifications_enabled" IN (0, 1))',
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
    projectNotificationsEnabled,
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
    if (data.containsKey('project_notifications_enabled')) {
      context.handle(
        _projectNotificationsEnabledMeta,
        projectNotificationsEnabled.isAcceptableOrUnknown(
          data['project_notifications_enabled']!,
          _projectNotificationsEnabledMeta,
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
      projectNotificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}project_notifications_enabled'],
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
  final bool projectNotificationsEnabled;
  final int leaseUntil;
  final DateTime? throttledUntil;
  const UpdateSettingsData({
    required this.id,
    required this.notificationsEnabled,
    required this.projectNotificationsEnabled,
    required this.leaseUntil,
    this.throttledUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['project_notifications_enabled'] = Variable<bool>(
      projectNotificationsEnabled,
    );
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
      projectNotificationsEnabled: Value(projectNotificationsEnabled),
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
      projectNotificationsEnabled: serializer.fromJson<bool>(
        json['projectNotificationsEnabled'],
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
      'projectNotificationsEnabled': serializer.toJson<bool>(
        projectNotificationsEnabled,
      ),
      'leaseUntil': serializer.toJson<int>(leaseUntil),
      'throttledUntil': serializer.toJson<DateTime?>(throttledUntil),
    };
  }

  UpdateSettingsData copyWith({
    int? id,
    bool? notificationsEnabled,
    bool? projectNotificationsEnabled,
    int? leaseUntil,
    Value<DateTime?> throttledUntil = const Value.absent(),
  }) => UpdateSettingsData(
    id: id ?? this.id,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    projectNotificationsEnabled:
        projectNotificationsEnabled ?? this.projectNotificationsEnabled,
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
      projectNotificationsEnabled: data.projectNotificationsEnabled.present
          ? data.projectNotificationsEnabled.value
          : this.projectNotificationsEnabled,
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
          ..write('projectNotificationsEnabled: $projectNotificationsEnabled, ')
          ..write('leaseUntil: $leaseUntil, ')
          ..write('throttledUntil: $throttledUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    notificationsEnabled,
    projectNotificationsEnabled,
    leaseUntil,
    throttledUntil,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UpdateSettingsData &&
          other.id == this.id &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.projectNotificationsEnabled ==
              this.projectNotificationsEnabled &&
          other.leaseUntil == this.leaseUntil &&
          other.throttledUntil == this.throttledUntil);
}

class UpdateSettingsCompanion extends UpdateCompanion<UpdateSettingsData> {
  final Value<int> id;
  final Value<bool> notificationsEnabled;
  final Value<bool> projectNotificationsEnabled;
  final Value<int> leaseUntil;
  final Value<DateTime?> throttledUntil;
  const UpdateSettingsCompanion({
    this.id = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.projectNotificationsEnabled = const Value.absent(),
    this.leaseUntil = const Value.absent(),
    this.throttledUntil = const Value.absent(),
  });
  UpdateSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.projectNotificationsEnabled = const Value.absent(),
    this.leaseUntil = const Value.absent(),
    this.throttledUntil = const Value.absent(),
  });
  static Insertable<UpdateSettingsData> custom({
    Expression<int>? id,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? projectNotificationsEnabled,
    Expression<int>? leaseUntil,
    Expression<DateTime>? throttledUntil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (projectNotificationsEnabled != null)
        'project_notifications_enabled': projectNotificationsEnabled,
      if (leaseUntil != null) 'lease_until': leaseUntil,
      if (throttledUntil != null) 'throttled_until': throttledUntil,
    });
  }

  UpdateSettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? notificationsEnabled,
    Value<bool>? projectNotificationsEnabled,
    Value<int>? leaseUntil,
    Value<DateTime?>? throttledUntil,
  }) {
    return UpdateSettingsCompanion(
      id: id ?? this.id,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      projectNotificationsEnabled:
          projectNotificationsEnabled ?? this.projectNotificationsEnabled,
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
    if (projectNotificationsEnabled.present) {
      map['project_notifications_enabled'] = Variable<bool>(
        projectNotificationsEnabled.value,
      );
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
          ..write('projectNotificationsEnabled: $projectNotificationsEnabled, ')
          ..write('leaseUntil: $leaseUntil, ')
          ..write('throttledUntil: $throttledUntil')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects
    with TableInfo<$ProjectsTable, ProjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  @override
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, revision, snapshot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      )!,
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class ProjectRow extends DataClass implements Insertable<ProjectRow> {
  final int id;
  final int revision;
  final String snapshot;
  const ProjectRow({
    required this.id,
    required this.revision,
    required this.snapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['revision'] = Variable<int>(revision);
    map['snapshot'] = Variable<String>(snapshot);
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      revision: Value(revision),
      snapshot: Value(snapshot),
    );
  }

  factory ProjectRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectRow(
      id: serializer.fromJson<int>(json['id']),
      revision: serializer.fromJson<int>(json['revision']),
      snapshot: serializer.fromJson<String>(json['snapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'revision': serializer.toJson<int>(revision),
      'snapshot': serializer.toJson<String>(snapshot),
    };
  }

  ProjectRow copyWith({int? id, int? revision, String? snapshot}) => ProjectRow(
    id: id ?? this.id,
    revision: revision ?? this.revision,
    snapshot: snapshot ?? this.snapshot,
  );
  ProjectRow copyWithCompanion(ProjectsCompanion data) {
    return ProjectRow(
      id: data.id.present ? data.id.value : this.id,
      revision: data.revision.present ? data.revision.value : this.revision,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRow(')
          ..write('id: $id, ')
          ..write('revision: $revision, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, revision, snapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectRow &&
          other.id == this.id &&
          other.revision == this.revision &&
          other.snapshot == this.snapshot);
}

class ProjectsCompanion extends UpdateCompanion<ProjectRow> {
  final Value<int> id;
  final Value<int> revision;
  final Value<String> snapshot;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.revision = const Value.absent(),
    this.snapshot = const Value.absent(),
  });
  ProjectsCompanion.insert({
    this.id = const Value.absent(),
    this.revision = const Value.absent(),
    required String snapshot,
  }) : snapshot = Value(snapshot);
  static Insertable<ProjectRow> custom({
    Expression<int>? id,
    Expression<int>? revision,
    Expression<String>? snapshot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (revision != null) 'revision': revision,
      if (snapshot != null) 'snapshot': snapshot,
    });
  }

  ProjectsCompanion copyWith({
    Value<int>? id,
    Value<int>? revision,
    Value<String>? snapshot,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      revision: revision ?? this.revision,
      snapshot: snapshot ?? this.snapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('revision: $revision, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }
}

class $ProjectPackagesTable extends ProjectPackages
    with TableInfo<$ProjectPackagesTable, ProjectPackage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectPackagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _latestMeta = const VerificationMeta('latest');
  @override
  late final GeneratedColumn<String> latest = GeneratedColumn<String>(
    'latest',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discontinuedMeta = const VerificationMeta(
    'discontinued',
  );
  @override
  late final GeneratedColumn<bool> discontinued = GeneratedColumn<bool>(
    'discontinued',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("discontinued" IN (0, 1))',
    ),
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingMeta = const VerificationMeta(
    'pending',
  );
  @override
  late final GeneratedColumn<bool> pending = GeneratedColumn<bool>(
    'pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _unavailableMeta = const VerificationMeta(
    'unavailable',
  );
  @override
  late final GeneratedColumn<bool> unavailable = GeneratedColumn<bool>(
    'unavailable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unavailable" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    latest,
    publishedAt,
    discontinued,
    checked,
    pending,
    unavailable,
    lastCheckedAt,
    nextCheckAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_packages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectPackage> instance, {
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
    if (data.containsKey('latest')) {
      context.handle(
        _latestMeta,
        latest.isAcceptableOrUnknown(data['latest']!, _latestMeta),
      );
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    }
    if (data.containsKey('discontinued')) {
      context.handle(
        _discontinuedMeta,
        discontinued.isAcceptableOrUnknown(
          data['discontinued']!,
          _discontinuedMeta,
        ),
      );
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    }
    if (data.containsKey('pending')) {
      context.handle(
        _pendingMeta,
        pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta),
      );
    }
    if (data.containsKey('unavailable')) {
      context.handle(
        _unavailableMeta,
        unavailable.isAcceptableOrUnknown(
          data['unavailable']!,
          _unavailableMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectPackage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectPackage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest'],
      ),
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      ),
      discontinued: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}discontinued'],
      ),
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      )!,
      pending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending'],
      )!,
      unavailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unavailable'],
      )!,
      lastCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_checked_at'],
      ),
      nextCheckAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_check_at'],
      ),
    );
  }

  @override
  $ProjectPackagesTable createAlias(String alias) {
    return $ProjectPackagesTable(attachedDatabase, alias);
  }
}

class ProjectPackage extends DataClass implements Insertable<ProjectPackage> {
  final int id;
  final String name;
  final String? latest;
  final DateTime? publishedAt;
  final bool? discontinued;
  final bool checked;
  final bool pending;
  final bool unavailable;
  final DateTime? lastCheckedAt;
  final DateTime? nextCheckAt;
  const ProjectPackage({
    required this.id,
    required this.name,
    this.latest,
    this.publishedAt,
    this.discontinued,
    required this.checked,
    required this.pending,
    required this.unavailable,
    this.lastCheckedAt,
    this.nextCheckAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || latest != null) {
      map['latest'] = Variable<String>(latest);
    }
    if (!nullToAbsent || publishedAt != null) {
      map['published_at'] = Variable<DateTime>(publishedAt);
    }
    if (!nullToAbsent || discontinued != null) {
      map['discontinued'] = Variable<bool>(discontinued);
    }
    map['checked'] = Variable<bool>(checked);
    map['pending'] = Variable<bool>(pending);
    map['unavailable'] = Variable<bool>(unavailable);
    if (!nullToAbsent || lastCheckedAt != null) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt);
    }
    if (!nullToAbsent || nextCheckAt != null) {
      map['next_check_at'] = Variable<DateTime>(nextCheckAt);
    }
    return map;
  }

  ProjectPackagesCompanion toCompanion(bool nullToAbsent) {
    return ProjectPackagesCompanion(
      id: Value(id),
      name: Value(name),
      latest: latest == null && nullToAbsent
          ? const Value.absent()
          : Value(latest),
      publishedAt: publishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(publishedAt),
      discontinued: discontinued == null && nullToAbsent
          ? const Value.absent()
          : Value(discontinued),
      checked: Value(checked),
      pending: Value(pending),
      unavailable: Value(unavailable),
      lastCheckedAt: lastCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckedAt),
      nextCheckAt: nextCheckAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextCheckAt),
    );
  }

  factory ProjectPackage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectPackage(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      latest: serializer.fromJson<String?>(json['latest']),
      publishedAt: serializer.fromJson<DateTime?>(json['publishedAt']),
      discontinued: serializer.fromJson<bool?>(json['discontinued']),
      checked: serializer.fromJson<bool>(json['checked']),
      pending: serializer.fromJson<bool>(json['pending']),
      unavailable: serializer.fromJson<bool>(json['unavailable']),
      lastCheckedAt: serializer.fromJson<DateTime?>(json['lastCheckedAt']),
      nextCheckAt: serializer.fromJson<DateTime?>(json['nextCheckAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'latest': serializer.toJson<String?>(latest),
      'publishedAt': serializer.toJson<DateTime?>(publishedAt),
      'discontinued': serializer.toJson<bool?>(discontinued),
      'checked': serializer.toJson<bool>(checked),
      'pending': serializer.toJson<bool>(pending),
      'unavailable': serializer.toJson<bool>(unavailable),
      'lastCheckedAt': serializer.toJson<DateTime?>(lastCheckedAt),
      'nextCheckAt': serializer.toJson<DateTime?>(nextCheckAt),
    };
  }

  ProjectPackage copyWith({
    int? id,
    String? name,
    Value<String?> latest = const Value.absent(),
    Value<DateTime?> publishedAt = const Value.absent(),
    Value<bool?> discontinued = const Value.absent(),
    bool? checked,
    bool? pending,
    bool? unavailable,
    Value<DateTime?> lastCheckedAt = const Value.absent(),
    Value<DateTime?> nextCheckAt = const Value.absent(),
  }) => ProjectPackage(
    id: id ?? this.id,
    name: name ?? this.name,
    latest: latest.present ? latest.value : this.latest,
    publishedAt: publishedAt.present ? publishedAt.value : this.publishedAt,
    discontinued: discontinued.present ? discontinued.value : this.discontinued,
    checked: checked ?? this.checked,
    pending: pending ?? this.pending,
    unavailable: unavailable ?? this.unavailable,
    lastCheckedAt: lastCheckedAt.present
        ? lastCheckedAt.value
        : this.lastCheckedAt,
    nextCheckAt: nextCheckAt.present ? nextCheckAt.value : this.nextCheckAt,
  );
  ProjectPackage copyWithCompanion(ProjectPackagesCompanion data) {
    return ProjectPackage(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      latest: data.latest.present ? data.latest.value : this.latest,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      discontinued: data.discontinued.present
          ? data.discontinued.value
          : this.discontinued,
      checked: data.checked.present ? data.checked.value : this.checked,
      pending: data.pending.present ? data.pending.value : this.pending,
      unavailable: data.unavailable.present
          ? data.unavailable.value
          : this.unavailable,
      lastCheckedAt: data.lastCheckedAt.present
          ? data.lastCheckedAt.value
          : this.lastCheckedAt,
      nextCheckAt: data.nextCheckAt.present
          ? data.nextCheckAt.value
          : this.nextCheckAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectPackage(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latest: $latest, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('discontinued: $discontinued, ')
          ..write('checked: $checked, ')
          ..write('pending: $pending, ')
          ..write('unavailable: $unavailable, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('nextCheckAt: $nextCheckAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    latest,
    publishedAt,
    discontinued,
    checked,
    pending,
    unavailable,
    lastCheckedAt,
    nextCheckAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectPackage &&
          other.id == this.id &&
          other.name == this.name &&
          other.latest == this.latest &&
          other.publishedAt == this.publishedAt &&
          other.discontinued == this.discontinued &&
          other.checked == this.checked &&
          other.pending == this.pending &&
          other.unavailable == this.unavailable &&
          other.lastCheckedAt == this.lastCheckedAt &&
          other.nextCheckAt == this.nextCheckAt);
}

class ProjectPackagesCompanion extends UpdateCompanion<ProjectPackage> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> latest;
  final Value<DateTime?> publishedAt;
  final Value<bool?> discontinued;
  final Value<bool> checked;
  final Value<bool> pending;
  final Value<bool> unavailable;
  final Value<DateTime?> lastCheckedAt;
  final Value<DateTime?> nextCheckAt;
  const ProjectPackagesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.latest = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.discontinued = const Value.absent(),
    this.checked = const Value.absent(),
    this.pending = const Value.absent(),
    this.unavailable = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.nextCheckAt = const Value.absent(),
  });
  ProjectPackagesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.latest = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.discontinued = const Value.absent(),
    this.checked = const Value.absent(),
    this.pending = const Value.absent(),
    this.unavailable = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.nextCheckAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ProjectPackage> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? latest,
    Expression<DateTime>? publishedAt,
    Expression<bool>? discontinued,
    Expression<bool>? checked,
    Expression<bool>? pending,
    Expression<bool>? unavailable,
    Expression<DateTime>? lastCheckedAt,
    Expression<DateTime>? nextCheckAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (latest != null) 'latest': latest,
      if (publishedAt != null) 'published_at': publishedAt,
      if (discontinued != null) 'discontinued': discontinued,
      if (checked != null) 'checked': checked,
      if (pending != null) 'pending': pending,
      if (unavailable != null) 'unavailable': unavailable,
      if (lastCheckedAt != null) 'last_checked_at': lastCheckedAt,
      if (nextCheckAt != null) 'next_check_at': nextCheckAt,
    });
  }

  ProjectPackagesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? latest,
    Value<DateTime?>? publishedAt,
    Value<bool?>? discontinued,
    Value<bool>? checked,
    Value<bool>? pending,
    Value<bool>? unavailable,
    Value<DateTime?>? lastCheckedAt,
    Value<DateTime?>? nextCheckAt,
  }) {
    return ProjectPackagesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      latest: latest ?? this.latest,
      publishedAt: publishedAt ?? this.publishedAt,
      discontinued: discontinued ?? this.discontinued,
      checked: checked ?? this.checked,
      pending: pending ?? this.pending,
      unavailable: unavailable ?? this.unavailable,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      nextCheckAt: nextCheckAt ?? this.nextCheckAt,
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
    if (latest.present) {
      map['latest'] = Variable<String>(latest.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (discontinued.present) {
      map['discontinued'] = Variable<bool>(discontinued.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
    }
    if (pending.present) {
      map['pending'] = Variable<bool>(pending.value);
    }
    if (unavailable.present) {
      map['unavailable'] = Variable<bool>(unavailable.value);
    }
    if (lastCheckedAt.present) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt.value);
    }
    if (nextCheckAt.present) {
      map['next_check_at'] = Variable<DateTime>(nextCheckAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectPackagesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latest: $latest, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('discontinued: $discontinued, ')
          ..write('checked: $checked, ')
          ..write('pending: $pending, ')
          ..write('unavailable: $unavailable, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('nextCheckAt: $nextCheckAt')
          ..write(')'))
        .toString();
  }
}

class $ProjectSdkFeedsTable extends ProjectSdkFeeds
    with TableInfo<$ProjectSdkFeedsTable, ProjectSdkFeed> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectSdkFeedsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bundledDartMeta = const VerificationMeta(
    'bundledDart',
  );
  @override
  late final GeneratedColumn<String> bundledDart = GeneratedColumn<String>(
    'bundled_dart',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staleMeta = const VerificationMeta('stale');
  @override
  late final GeneratedColumn<bool> stale = GeneratedColumn<bool>(
    'stale',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stale" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    name,
    version,
    bundledDart,
    checkedAt,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_sdk_feeds';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectSdkFeed> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('bundled_dart')) {
      context.handle(
        _bundledDartMeta,
        bundledDart.isAcceptableOrUnknown(
          data['bundled_dart']!,
          _bundledDartMeta,
        ),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('stale')) {
      context.handle(
        _staleMeta,
        stale.isAcceptableOrUnknown(data['stale']!, _staleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  ProjectSdkFeed map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectSdkFeed(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      bundledDart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bundled_dart'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_at'],
      )!,
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
    );
  }

  @override
  $ProjectSdkFeedsTable createAlias(String alias) {
    return $ProjectSdkFeedsTable(attachedDatabase, alias);
  }
}

class ProjectSdkFeed extends DataClass implements Insertable<ProjectSdkFeed> {
  final String name;
  final String version;
  final String? bundledDart;
  final DateTime checkedAt;
  final bool stale;
  const ProjectSdkFeed({
    required this.name,
    required this.version,
    this.bundledDart,
    required this.checkedAt,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['version'] = Variable<String>(version);
    if (!nullToAbsent || bundledDart != null) {
      map['bundled_dart'] = Variable<String>(bundledDart);
    }
    map['checked_at'] = Variable<DateTime>(checkedAt);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  ProjectSdkFeedsCompanion toCompanion(bool nullToAbsent) {
    return ProjectSdkFeedsCompanion(
      name: Value(name),
      version: Value(version),
      bundledDart: bundledDart == null && nullToAbsent
          ? const Value.absent()
          : Value(bundledDart),
      checkedAt: Value(checkedAt),
      stale: Value(stale),
    );
  }

  factory ProjectSdkFeed.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectSdkFeed(
      name: serializer.fromJson<String>(json['name']),
      version: serializer.fromJson<String>(json['version']),
      bundledDart: serializer.fromJson<String?>(json['bundledDart']),
      checkedAt: serializer.fromJson<DateTime>(json['checkedAt']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'version': serializer.toJson<String>(version),
      'bundledDart': serializer.toJson<String?>(bundledDart),
      'checkedAt': serializer.toJson<DateTime>(checkedAt),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  ProjectSdkFeed copyWith({
    String? name,
    String? version,
    Value<String?> bundledDart = const Value.absent(),
    DateTime? checkedAt,
    bool? stale,
  }) => ProjectSdkFeed(
    name: name ?? this.name,
    version: version ?? this.version,
    bundledDart: bundledDart.present ? bundledDart.value : this.bundledDart,
    checkedAt: checkedAt ?? this.checkedAt,
    stale: stale ?? this.stale,
  );
  ProjectSdkFeed copyWithCompanion(ProjectSdkFeedsCompanion data) {
    return ProjectSdkFeed(
      name: data.name.present ? data.name.value : this.name,
      version: data.version.present ? data.version.value : this.version,
      bundledDart: data.bundledDart.present
          ? data.bundledDart.value
          : this.bundledDart,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectSdkFeed(')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('bundledDart: $bundledDart, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, version, bundledDart, checkedAt, stale);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectSdkFeed &&
          other.name == this.name &&
          other.version == this.version &&
          other.bundledDart == this.bundledDart &&
          other.checkedAt == this.checkedAt &&
          other.stale == this.stale);
}

class ProjectSdkFeedsCompanion extends UpdateCompanion<ProjectSdkFeed> {
  final Value<String> name;
  final Value<String> version;
  final Value<String?> bundledDart;
  final Value<DateTime> checkedAt;
  final Value<bool> stale;
  final Value<int> rowid;
  const ProjectSdkFeedsCompanion({
    this.name = const Value.absent(),
    this.version = const Value.absent(),
    this.bundledDart = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectSdkFeedsCompanion.insert({
    required String name,
    required String version,
    this.bundledDart = const Value.absent(),
    required DateTime checkedAt,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       version = Value(version),
       checkedAt = Value(checkedAt);
  static Insertable<ProjectSdkFeed> custom({
    Expression<String>? name,
    Expression<String>? version,
    Expression<String>? bundledDart,
    Expression<DateTime>? checkedAt,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (version != null) 'version': version,
      if (bundledDart != null) 'bundled_dart': bundledDart,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectSdkFeedsCompanion copyWith({
    Value<String>? name,
    Value<String>? version,
    Value<String?>? bundledDart,
    Value<DateTime>? checkedAt,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return ProjectSdkFeedsCompanion(
      name: name ?? this.name,
      version: version ?? this.version,
      bundledDart: bundledDart ?? this.bundledDart,
      checkedAt: checkedAt ?? this.checkedAt,
      stale: stale ?? this.stale,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (bundledDart.present) {
      map['bundled_dart'] = Variable<String>(bundledDart.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (stale.present) {
      map['stale'] = Variable<bool>(stale.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectSdkFeedsCompanion(')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('bundledDart: $bundledDart, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$FavoritesDatabase extends GeneratedDatabase {
  _$FavoritesDatabase(QueryExecutor e) : super(e);
  $FavoritesDatabaseManager get managers => $FavoritesDatabaseManager(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $UpdateSettingsTable updateSettings = $UpdateSettingsTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $ProjectPackagesTable projectPackages = $ProjectPackagesTable(
    this,
  );
  late final $ProjectSdkFeedsTable projectSdkFeeds = $ProjectSdkFeedsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    favorites,
    updateSettings,
    projects,
    projectPackages,
    projectSdkFeeds,
  ];
}

typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  Value<int> id,
  required String name,
  required String savedVersion,
  required DateTime savedAt,
  Value<String?> latestVersion,
  Value<DateTime?> publishedAt,
  Value<bool?> discontinued,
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
  Value<DateTime?> publishedAt,
  Value<bool?> discontinued,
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

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get discontinued => $composableBuilder(
    column: $table.discontinued,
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

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get discontinued => $composableBuilder(
    column: $table.discontinued,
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

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get discontinued => $composableBuilder(
    column: $table.discontinued,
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
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<bool?> discontinued = const Value.absent(),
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
                publishedAt: publishedAt,
                discontinued: discontinued,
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
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<bool?> discontinued = const Value.absent(),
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
                publishedAt: publishedAt,
                discontinued: discontinued,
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
      Value<bool> projectNotificationsEnabled,
      Value<int> leaseUntil,
      Value<DateTime?> throttledUntil,
    });
typedef $$UpdateSettingsTableUpdateCompanionBuilder =
    UpdateSettingsCompanion Function({
      Value<int> id,
      Value<bool> notificationsEnabled,
      Value<bool> projectNotificationsEnabled,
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

  ColumnFilters<bool> get projectNotificationsEnabled => $composableBuilder(
    column: $table.projectNotificationsEnabled,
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

  ColumnOrderings<bool> get projectNotificationsEnabled => $composableBuilder(
    column: $table.projectNotificationsEnabled,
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

  GeneratedColumn<bool> get projectNotificationsEnabled => $composableBuilder(
    column: $table.projectNotificationsEnabled,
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
                Value<bool> projectNotificationsEnabled = const Value.absent(),
                Value<int> leaseUntil = const Value.absent(),
                Value<DateTime?> throttledUntil = const Value.absent(),
              }) => UpdateSettingsCompanion(
                id: id,
                notificationsEnabled: notificationsEnabled,
                projectNotificationsEnabled: projectNotificationsEnabled,
                leaseUntil: leaseUntil,
                throttledUntil: throttledUntil,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> projectNotificationsEnabled = const Value.absent(),
                Value<int> leaseUntil = const Value.absent(),
                Value<DateTime?> throttledUntil = const Value.absent(),
              }) => UpdateSettingsCompanion.insert(
                id: id,
                notificationsEnabled: notificationsEnabled,
                projectNotificationsEnabled: projectNotificationsEnabled,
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
typedef $$ProjectsTableCreateCompanionBuilder = ProjectsCompanion Function({
  Value<int> id,
  Value<int> revision,
  required String snapshot,
});
typedef $$ProjectsTableUpdateCompanionBuilder = ProjectsCompanion Function({
  Value<int> id,
  Value<int> revision,
  Value<String> snapshot,
});

class $$ProjectsTableFilterComposer
    extends Composer<_$FavoritesDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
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

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$FavoritesDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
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

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$FavoritesDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get snapshot =>
      $composableBuilder(column: $table.snapshot, builder: (column) => column);
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$FavoritesDatabase,
          $ProjectsTable,
          ProjectRow,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (
            ProjectRow,
            BaseReferences<_$FavoritesDatabase, $ProjectsTable, ProjectRow>,
          ),
          ProjectRow,
          PrefetchHooks Function()
        > {
  $$ProjectsTableTableManager(_$FavoritesDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> snapshot = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                revision: revision,
                snapshot: snapshot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> revision = const Value.absent(),
                required String snapshot,
              }) => ProjectsCompanion.insert(
                id: id,
                revision: revision,
                snapshot: snapshot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectsTable, ProjectRow>(table),
                  BaseReferences<
                    _$FavoritesDatabase,
                    $ProjectsTable,
                    ProjectRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$FavoritesDatabase,
      $ProjectsTable,
      ProjectRow,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (
        ProjectRow,
        BaseReferences<_$FavoritesDatabase, $ProjectsTable, ProjectRow>,
      ),
      ProjectRow,
      PrefetchHooks Function()
    >;
typedef $$ProjectPackagesTableCreateCompanionBuilder =
    ProjectPackagesCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> latest,
      Value<DateTime?> publishedAt,
      Value<bool?> discontinued,
      Value<bool> checked,
      Value<bool> pending,
      Value<bool> unavailable,
      Value<DateTime?> lastCheckedAt,
      Value<DateTime?> nextCheckAt,
    });
typedef $$ProjectPackagesTableUpdateCompanionBuilder =
    ProjectPackagesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> latest,
      Value<DateTime?> publishedAt,
      Value<bool?> discontinued,
      Value<bool> checked,
      Value<bool> pending,
      Value<bool> unavailable,
      Value<DateTime?> lastCheckedAt,
      Value<DateTime?> nextCheckAt,
    });

class $$ProjectPackagesTableFilterComposer
    extends Composer<_$FavoritesDatabase, $ProjectPackagesTable> {
  $$ProjectPackagesTableFilterComposer({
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

  ColumnFilters<String> get latest => $composableBuilder(
    column: $table.latest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get discontinued => $composableBuilder(
    column: $table.discontinued,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unavailable => $composableBuilder(
    column: $table.unavailable,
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
}

class $$ProjectPackagesTableOrderingComposer
    extends Composer<_$FavoritesDatabase, $ProjectPackagesTable> {
  $$ProjectPackagesTableOrderingComposer({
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

  ColumnOrderings<String> get latest => $composableBuilder(
    column: $table.latest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get discontinued => $composableBuilder(
    column: $table.discontinued,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unavailable => $composableBuilder(
    column: $table.unavailable,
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
}

class $$ProjectPackagesTableAnnotationComposer
    extends Composer<_$FavoritesDatabase, $ProjectPackagesTable> {
  $$ProjectPackagesTableAnnotationComposer({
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

  GeneratedColumn<String> get latest =>
      $composableBuilder(column: $table.latest, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get discontinued => $composableBuilder(
    column: $table.discontinued,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumn<bool> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);

  GeneratedColumn<bool> get unavailable => $composableBuilder(
    column: $table.unavailable,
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
}

class $$ProjectPackagesTableTableManager
    extends
        RootTableManager<
          _$FavoritesDatabase,
          $ProjectPackagesTable,
          ProjectPackage,
          $$ProjectPackagesTableFilterComposer,
          $$ProjectPackagesTableOrderingComposer,
          $$ProjectPackagesTableAnnotationComposer,
          $$ProjectPackagesTableCreateCompanionBuilder,
          $$ProjectPackagesTableUpdateCompanionBuilder,
          (
            ProjectPackage,
            BaseReferences<
              _$FavoritesDatabase,
              $ProjectPackagesTable,
              ProjectPackage
            >,
          ),
          ProjectPackage,
          PrefetchHooks Function()
        > {
  $$ProjectPackagesTableTableManager(
    _$FavoritesDatabase db,
    $ProjectPackagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectPackagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectPackagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectPackagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> latest = const Value.absent(),
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<bool?> discontinued = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<bool> unavailable = const Value.absent(),
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> nextCheckAt = const Value.absent(),
              }) => ProjectPackagesCompanion(
                id: id,
                name: name,
                latest: latest,
                publishedAt: publishedAt,
                discontinued: discontinued,
                checked: checked,
                pending: pending,
                unavailable: unavailable,
                lastCheckedAt: lastCheckedAt,
                nextCheckAt: nextCheckAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> latest = const Value.absent(),
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<bool?> discontinued = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<bool> unavailable = const Value.absent(),
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> nextCheckAt = const Value.absent(),
              }) => ProjectPackagesCompanion.insert(
                id: id,
                name: name,
                latest: latest,
                publishedAt: publishedAt,
                discontinued: discontinued,
                checked: checked,
                pending: pending,
                unavailable: unavailable,
                lastCheckedAt: lastCheckedAt,
                nextCheckAt: nextCheckAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectPackagesTable, ProjectPackage>(table),
                  BaseReferences<
                    _$FavoritesDatabase,
                    $ProjectPackagesTable,
                    ProjectPackage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectPackagesTableProcessedTableManager =
    ProcessedTableManager<
      _$FavoritesDatabase,
      $ProjectPackagesTable,
      ProjectPackage,
      $$ProjectPackagesTableFilterComposer,
      $$ProjectPackagesTableOrderingComposer,
      $$ProjectPackagesTableAnnotationComposer,
      $$ProjectPackagesTableCreateCompanionBuilder,
      $$ProjectPackagesTableUpdateCompanionBuilder,
      (
        ProjectPackage,
        BaseReferences<
          _$FavoritesDatabase,
          $ProjectPackagesTable,
          ProjectPackage
        >,
      ),
      ProjectPackage,
      PrefetchHooks Function()
    >;
typedef $$ProjectSdkFeedsTableCreateCompanionBuilder =
    ProjectSdkFeedsCompanion Function({
      required String name,
      required String version,
      Value<String?> bundledDart,
      required DateTime checkedAt,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$ProjectSdkFeedsTableUpdateCompanionBuilder =
    ProjectSdkFeedsCompanion Function({
      Value<String> name,
      Value<String> version,
      Value<String?> bundledDart,
      Value<DateTime> checkedAt,
      Value<bool> stale,
      Value<int> rowid,
    });

class $$ProjectSdkFeedsTableFilterComposer
    extends Composer<_$FavoritesDatabase, $ProjectSdkFeedsTable> {
  $$ProjectSdkFeedsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bundledDart => $composableBuilder(
    column: $table.bundledDart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjectSdkFeedsTableOrderingComposer
    extends Composer<_$FavoritesDatabase, $ProjectSdkFeedsTable> {
  $$ProjectSdkFeedsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bundledDart => $composableBuilder(
    column: $table.bundledDart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectSdkFeedsTableAnnotationComposer
    extends Composer<_$FavoritesDatabase, $ProjectSdkFeedsTable> {
  $$ProjectSdkFeedsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get bundledDart => $composableBuilder(
    column: $table.bundledDart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<bool> get stale =>
      $composableBuilder(column: $table.stale, builder: (column) => column);
}

class $$ProjectSdkFeedsTableTableManager
    extends
        RootTableManager<
          _$FavoritesDatabase,
          $ProjectSdkFeedsTable,
          ProjectSdkFeed,
          $$ProjectSdkFeedsTableFilterComposer,
          $$ProjectSdkFeedsTableOrderingComposer,
          $$ProjectSdkFeedsTableAnnotationComposer,
          $$ProjectSdkFeedsTableCreateCompanionBuilder,
          $$ProjectSdkFeedsTableUpdateCompanionBuilder,
          (
            ProjectSdkFeed,
            BaseReferences<
              _$FavoritesDatabase,
              $ProjectSdkFeedsTable,
              ProjectSdkFeed
            >,
          ),
          ProjectSdkFeed,
          PrefetchHooks Function()
        > {
  $$ProjectSdkFeedsTableTableManager(
    _$FavoritesDatabase db,
    $ProjectSdkFeedsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectSdkFeedsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectSdkFeedsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectSdkFeedsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String?> bundledDart = const Value.absent(),
                Value<DateTime> checkedAt = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectSdkFeedsCompanion(
                name: name,
                version: version,
                bundledDart: bundledDart,
                checkedAt: checkedAt,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                required String version,
                Value<String?> bundledDart = const Value.absent(),
                required DateTime checkedAt,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectSdkFeedsCompanion.insert(
                name: name,
                version: version,
                bundledDart: bundledDart,
                checkedAt: checkedAt,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectSdkFeedsTable, ProjectSdkFeed>(table),
                  BaseReferences<
                    _$FavoritesDatabase,
                    $ProjectSdkFeedsTable,
                    ProjectSdkFeed
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectSdkFeedsTableProcessedTableManager =
    ProcessedTableManager<
      _$FavoritesDatabase,
      $ProjectSdkFeedsTable,
      ProjectSdkFeed,
      $$ProjectSdkFeedsTableFilterComposer,
      $$ProjectSdkFeedsTableOrderingComposer,
      $$ProjectSdkFeedsTableAnnotationComposer,
      $$ProjectSdkFeedsTableCreateCompanionBuilder,
      $$ProjectSdkFeedsTableUpdateCompanionBuilder,
      (
        ProjectSdkFeed,
        BaseReferences<
          _$FavoritesDatabase,
          $ProjectSdkFeedsTable,
          ProjectSdkFeed
        >,
      ),
      ProjectSdkFeed,
      PrefetchHooks Function()
    >;

class $FavoritesDatabaseManager {
  final _$FavoritesDatabase _db;
  $FavoritesDatabaseManager(this._db);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$UpdateSettingsTableTableManager get updateSettings =>
      $$UpdateSettingsTableTableManager(_db, _db.updateSettings);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$ProjectPackagesTableTableManager get projectPackages =>
      $$ProjectPackagesTableTableManager(_db, _db.projectPackages);
  $$ProjectSdkFeedsTableTableManager get projectSdkFeeds =>
      $$ProjectSdkFeedsTableTableManager(_db, _db.projectSdkFeeds);
}
