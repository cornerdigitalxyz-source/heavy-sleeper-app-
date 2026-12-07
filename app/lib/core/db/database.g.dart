// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $EscalationProfilesTable extends EscalationProfiles
    with TableInfo<$EscalationProfilesTable, EscalationProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EscalationProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _stagesMeta = const VerificationMeta('stages');
  @override
  late final GeneratedColumn<String> stages = GeneratedColumn<String>(
    'stages',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, stages];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'escalation_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<EscalationProfile> instance, {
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
    if (data.containsKey('stages')) {
      context.handle(
        _stagesMeta,
        stages.isAcceptableOrUnknown(data['stages']!, _stagesMeta),
      );
    } else if (isInserting) {
      context.missing(_stagesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EscalationProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EscalationProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      stages: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stages'],
      )!,
    );
  }

  @override
  $EscalationProfilesTable createAlias(String alias) {
    return $EscalationProfilesTable(attachedDatabase, alias);
  }
}

class EscalationProfile extends DataClass
    implements Insertable<EscalationProfile> {
  final int id;
  final String name;

  /// JSON list of stages.
  final String stages;
  const EscalationProfile({
    required this.id,
    required this.name,
    required this.stages,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['stages'] = Variable<String>(stages);
    return map;
  }

  EscalationProfilesCompanion toCompanion(bool nullToAbsent) {
    return EscalationProfilesCompanion(
      id: Value(id),
      name: Value(name),
      stages: Value(stages),
    );
  }

  factory EscalationProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EscalationProfile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      stages: serializer.fromJson<String>(json['stages']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'stages': serializer.toJson<String>(stages),
    };
  }

  EscalationProfile copyWith({int? id, String? name, String? stages}) =>
      EscalationProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        stages: stages ?? this.stages,
      );
  EscalationProfile copyWithCompanion(EscalationProfilesCompanion data) {
    return EscalationProfile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      stages: data.stages.present ? data.stages.value : this.stages,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EscalationProfile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('stages: $stages')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, stages);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EscalationProfile &&
          other.id == this.id &&
          other.name == this.name &&
          other.stages == this.stages);
}

class EscalationProfilesCompanion extends UpdateCompanion<EscalationProfile> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> stages;
  const EscalationProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.stages = const Value.absent(),
  });
  EscalationProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String stages,
  }) : name = Value(name),
       stages = Value(stages);
  static Insertable<EscalationProfile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? stages,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (stages != null) 'stages': stages,
    });
  }

  EscalationProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? stages,
  }) {
    return EscalationProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      stages: stages ?? this.stages,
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
    if (stages.present) {
      map['stages'] = Variable<String>(stages.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EscalationProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('stages: $stages')
          ..write(')'))
        .toString();
  }
}

class $AlarmsTable extends Alarms with TableInfo<$AlarmsTable, Alarm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<String> weekdays = GeneratedColumn<String>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wakeWindowMinutesMeta = const VerificationMeta(
    'wakeWindowMinutes',
  );
  @override
  late final GeneratedColumn<int> wakeWindowMinutes = GeneratedColumn<int>(
    'wake_window_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES escalation_profiles (id)',
    ),
  );
  static const VerificationMeta _challengeMeta = const VerificationMeta(
    'challenge',
  );
  @override
  late final GeneratedColumn<String> challenge = GeneratedColumn<String>(
    'challenge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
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
    label,
    hour,
    minute,
    weekdays,
    timeZone,
    wakeWindowMinutes,
    enabled,
    profileId,
    challenge,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarms';
  @override
  VerificationContext validateIntegrity(
    Insertable<Alarm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('wake_window_minutes')) {
      context.handle(
        _wakeWindowMinutesMeta,
        wakeWindowMinutes.isAcceptableOrUnknown(
          data['wake_window_minutes']!,
          _wakeWindowMinutesMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('challenge')) {
      context.handle(
        _challengeMeta,
        challenge.isAcceptableOrUnknown(data['challenge']!, _challengeMeta),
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
  Alarm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Alarm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekdays'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      wakeWindowMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wake_window_minutes'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      ),
      challenge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}challenge'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AlarmsTable createAlias(String alias) {
    return $AlarmsTable(attachedDatabase, alias);
  }
}

class Alarm extends DataClass implements Insertable<Alarm> {
  final int id;
  final String label;
  final int hour;
  final int minute;

  /// Comma-separated ISO weekdays (1 = Monday). Empty = one-off.
  final String weekdays;

  /// IANA zone the user set the alarm in, for example Europe/London.
  final String timeZone;
  final int wakeWindowMinutes;
  final bool enabled;
  final int? profileId;

  /// JSON challenge configuration.
  final String challenge;
  final DateTime createdAt;
  const Alarm({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    required this.weekdays,
    required this.timeZone,
    required this.wakeWindowMinutes,
    required this.enabled,
    this.profileId,
    required this.challenge,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['weekdays'] = Variable<String>(weekdays);
    map['time_zone'] = Variable<String>(timeZone);
    map['wake_window_minutes'] = Variable<int>(wakeWindowMinutes);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || profileId != null) {
      map['profile_id'] = Variable<int>(profileId);
    }
    map['challenge'] = Variable<String>(challenge);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AlarmsCompanion toCompanion(bool nullToAbsent) {
    return AlarmsCompanion(
      id: Value(id),
      label: Value(label),
      hour: Value(hour),
      minute: Value(minute),
      weekdays: Value(weekdays),
      timeZone: Value(timeZone),
      wakeWindowMinutes: Value(wakeWindowMinutes),
      enabled: Value(enabled),
      profileId: profileId == null && nullToAbsent
          ? const Value.absent()
          : Value(profileId),
      challenge: Value(challenge),
      createdAt: Value(createdAt),
    );
  }

  factory Alarm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Alarm(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      weekdays: serializer.fromJson<String>(json['weekdays']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      wakeWindowMinutes: serializer.fromJson<int>(json['wakeWindowMinutes']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      profileId: serializer.fromJson<int?>(json['profileId']),
      challenge: serializer.fromJson<String>(json['challenge']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'weekdays': serializer.toJson<String>(weekdays),
      'timeZone': serializer.toJson<String>(timeZone),
      'wakeWindowMinutes': serializer.toJson<int>(wakeWindowMinutes),
      'enabled': serializer.toJson<bool>(enabled),
      'profileId': serializer.toJson<int?>(profileId),
      'challenge': serializer.toJson<String>(challenge),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Alarm copyWith({
    int? id,
    String? label,
    int? hour,
    int? minute,
    String? weekdays,
    String? timeZone,
    int? wakeWindowMinutes,
    bool? enabled,
    Value<int?> profileId = const Value.absent(),
    String? challenge,
    DateTime? createdAt,
  }) => Alarm(
    id: id ?? this.id,
    label: label ?? this.label,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    weekdays: weekdays ?? this.weekdays,
    timeZone: timeZone ?? this.timeZone,
    wakeWindowMinutes: wakeWindowMinutes ?? this.wakeWindowMinutes,
    enabled: enabled ?? this.enabled,
    profileId: profileId.present ? profileId.value : this.profileId,
    challenge: challenge ?? this.challenge,
    createdAt: createdAt ?? this.createdAt,
  );
  Alarm copyWithCompanion(AlarmsCompanion data) {
    return Alarm(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      wakeWindowMinutes: data.wakeWindowMinutes.present
          ? data.wakeWindowMinutes.value
          : this.wakeWindowMinutes,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      challenge: data.challenge.present ? data.challenge.value : this.challenge,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Alarm(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekdays: $weekdays, ')
          ..write('timeZone: $timeZone, ')
          ..write('wakeWindowMinutes: $wakeWindowMinutes, ')
          ..write('enabled: $enabled, ')
          ..write('profileId: $profileId, ')
          ..write('challenge: $challenge, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    hour,
    minute,
    weekdays,
    timeZone,
    wakeWindowMinutes,
    enabled,
    profileId,
    challenge,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Alarm &&
          other.id == this.id &&
          other.label == this.label &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.weekdays == this.weekdays &&
          other.timeZone == this.timeZone &&
          other.wakeWindowMinutes == this.wakeWindowMinutes &&
          other.enabled == this.enabled &&
          other.profileId == this.profileId &&
          other.challenge == this.challenge &&
          other.createdAt == this.createdAt);
}

class AlarmsCompanion extends UpdateCompanion<Alarm> {
  final Value<int> id;
  final Value<String> label;
  final Value<int> hour;
  final Value<int> minute;
  final Value<String> weekdays;
  final Value<String> timeZone;
  final Value<int> wakeWindowMinutes;
  final Value<bool> enabled;
  final Value<int?> profileId;
  final Value<String> challenge;
  final Value<DateTime> createdAt;
  const AlarmsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.wakeWindowMinutes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.profileId = const Value.absent(),
    this.challenge = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AlarmsCompanion.insert({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    required int hour,
    required int minute,
    this.weekdays = const Value.absent(),
    required String timeZone,
    this.wakeWindowMinutes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.profileId = const Value.absent(),
    this.challenge = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : hour = Value(hour),
       minute = Value(minute),
       timeZone = Value(timeZone);
  static Insertable<Alarm> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<String>? weekdays,
    Expression<String>? timeZone,
    Expression<int>? wakeWindowMinutes,
    Expression<bool>? enabled,
    Expression<int>? profileId,
    Expression<String>? challenge,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (weekdays != null) 'weekdays': weekdays,
      if (timeZone != null) 'time_zone': timeZone,
      if (wakeWindowMinutes != null) 'wake_window_minutes': wakeWindowMinutes,
      if (enabled != null) 'enabled': enabled,
      if (profileId != null) 'profile_id': profileId,
      if (challenge != null) 'challenge': challenge,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AlarmsCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<int>? hour,
    Value<int>? minute,
    Value<String>? weekdays,
    Value<String>? timeZone,
    Value<int>? wakeWindowMinutes,
    Value<bool>? enabled,
    Value<int?>? profileId,
    Value<String>? challenge,
    Value<DateTime>? createdAt,
  }) {
    return AlarmsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekdays: weekdays ?? this.weekdays,
      timeZone: timeZone ?? this.timeZone,
      wakeWindowMinutes: wakeWindowMinutes ?? this.wakeWindowMinutes,
      enabled: enabled ?? this.enabled,
      profileId: profileId ?? this.profileId,
      challenge: challenge ?? this.challenge,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<String>(weekdays.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (wakeWindowMinutes.present) {
      map['wake_window_minutes'] = Variable<int>(wakeWindowMinutes.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (challenge.present) {
      map['challenge'] = Variable<String>(challenge.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekdays: $weekdays, ')
          ..write('timeZone: $timeZone, ')
          ..write('wakeWindowMinutes: $wakeWindowMinutes, ')
          ..write('enabled: $enabled, ')
          ..write('profileId: $profileId, ')
          ..write('challenge: $challenge, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AlarmInstancesTable extends AlarmInstances
    with TableInfo<$AlarmInstancesTable, AlarmInstance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmInstancesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _alarmIdMeta = const VerificationMeta(
    'alarmId',
  );
  @override
  late final GeneratedColumn<int> alarmId = GeneratedColumn<int>(
    'alarm_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alarms (id)',
    ),
  );
  static const VerificationMeta _plannedAtMeta = const VerificationMeta(
    'plannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> plannedAt = GeneratedColumn<DateTime>(
    'planned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _osRequestIdsMeta = const VerificationMeta(
    'osRequestIds',
  );
  @override
  late final GeneratedColumn<String> osRequestIds = GeneratedColumn<String>(
    'os_request_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    alarmId,
    plannedAt,
    osRequestIds,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarm_instances';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlarmInstance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('alarm_id')) {
      context.handle(
        _alarmIdMeta,
        alarmId.isAcceptableOrUnknown(data['alarm_id']!, _alarmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_alarmIdMeta);
    }
    if (data.containsKey('planned_at')) {
      context.handle(
        _plannedAtMeta,
        plannedAt.isAcceptableOrUnknown(data['planned_at']!, _plannedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_plannedAtMeta);
    }
    if (data.containsKey('os_request_ids')) {
      context.handle(
        _osRequestIdsMeta,
        osRequestIds.isAcceptableOrUnknown(
          data['os_request_ids']!,
          _osRequestIdsMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlarmInstance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlarmInstance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      alarmId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alarm_id'],
      )!,
      plannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}planned_at'],
      )!,
      osRequestIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}os_request_ids'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $AlarmInstancesTable createAlias(String alias) {
    return $AlarmInstancesTable(attachedDatabase, alias);
  }
}

class AlarmInstance extends DataClass implements Insertable<AlarmInstance> {
  final int id;
  final int alarmId;
  final DateTime plannedAt;
  final String osRequestIds;

  /// scheduled, ringing, dismissed, missed, cancelled
  final String state;
  const AlarmInstance({
    required this.id,
    required this.alarmId,
    required this.plannedAt,
    required this.osRequestIds,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['alarm_id'] = Variable<int>(alarmId);
    map['planned_at'] = Variable<DateTime>(plannedAt);
    map['os_request_ids'] = Variable<String>(osRequestIds);
    map['state'] = Variable<String>(state);
    return map;
  }

  AlarmInstancesCompanion toCompanion(bool nullToAbsent) {
    return AlarmInstancesCompanion(
      id: Value(id),
      alarmId: Value(alarmId),
      plannedAt: Value(plannedAt),
      osRequestIds: Value(osRequestIds),
      state: Value(state),
    );
  }

  factory AlarmInstance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlarmInstance(
      id: serializer.fromJson<int>(json['id']),
      alarmId: serializer.fromJson<int>(json['alarmId']),
      plannedAt: serializer.fromJson<DateTime>(json['plannedAt']),
      osRequestIds: serializer.fromJson<String>(json['osRequestIds']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'alarmId': serializer.toJson<int>(alarmId),
      'plannedAt': serializer.toJson<DateTime>(plannedAt),
      'osRequestIds': serializer.toJson<String>(osRequestIds),
      'state': serializer.toJson<String>(state),
    };
  }

  AlarmInstance copyWith({
    int? id,
    int? alarmId,
    DateTime? plannedAt,
    String? osRequestIds,
    String? state,
  }) => AlarmInstance(
    id: id ?? this.id,
    alarmId: alarmId ?? this.alarmId,
    plannedAt: plannedAt ?? this.plannedAt,
    osRequestIds: osRequestIds ?? this.osRequestIds,
    state: state ?? this.state,
  );
  AlarmInstance copyWithCompanion(AlarmInstancesCompanion data) {
    return AlarmInstance(
      id: data.id.present ? data.id.value : this.id,
      alarmId: data.alarmId.present ? data.alarmId.value : this.alarmId,
      plannedAt: data.plannedAt.present ? data.plannedAt.value : this.plannedAt,
      osRequestIds: data.osRequestIds.present
          ? data.osRequestIds.value
          : this.osRequestIds,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlarmInstance(')
          ..write('id: $id, ')
          ..write('alarmId: $alarmId, ')
          ..write('plannedAt: $plannedAt, ')
          ..write('osRequestIds: $osRequestIds, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, alarmId, plannedAt, osRequestIds, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlarmInstance &&
          other.id == this.id &&
          other.alarmId == this.alarmId &&
          other.plannedAt == this.plannedAt &&
          other.osRequestIds == this.osRequestIds &&
          other.state == this.state);
}

class AlarmInstancesCompanion extends UpdateCompanion<AlarmInstance> {
  final Value<int> id;
  final Value<int> alarmId;
  final Value<DateTime> plannedAt;
  final Value<String> osRequestIds;
  final Value<String> state;
  const AlarmInstancesCompanion({
    this.id = const Value.absent(),
    this.alarmId = const Value.absent(),
    this.plannedAt = const Value.absent(),
    this.osRequestIds = const Value.absent(),
    this.state = const Value.absent(),
  });
  AlarmInstancesCompanion.insert({
    this.id = const Value.absent(),
    required int alarmId,
    required DateTime plannedAt,
    this.osRequestIds = const Value.absent(),
    required String state,
  }) : alarmId = Value(alarmId),
       plannedAt = Value(plannedAt),
       state = Value(state);
  static Insertable<AlarmInstance> custom({
    Expression<int>? id,
    Expression<int>? alarmId,
    Expression<DateTime>? plannedAt,
    Expression<String>? osRequestIds,
    Expression<String>? state,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (alarmId != null) 'alarm_id': alarmId,
      if (plannedAt != null) 'planned_at': plannedAt,
      if (osRequestIds != null) 'os_request_ids': osRequestIds,
      if (state != null) 'state': state,
    });
  }

  AlarmInstancesCompanion copyWith({
    Value<int>? id,
    Value<int>? alarmId,
    Value<DateTime>? plannedAt,
    Value<String>? osRequestIds,
    Value<String>? state,
  }) {
    return AlarmInstancesCompanion(
      id: id ?? this.id,
      alarmId: alarmId ?? this.alarmId,
      plannedAt: plannedAt ?? this.plannedAt,
      osRequestIds: osRequestIds ?? this.osRequestIds,
      state: state ?? this.state,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (alarmId.present) {
      map['alarm_id'] = Variable<int>(alarmId.value);
    }
    if (plannedAt.present) {
      map['planned_at'] = Variable<DateTime>(plannedAt.value);
    }
    if (osRequestIds.present) {
      map['os_request_ids'] = Variable<String>(osRequestIds.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmInstancesCompanion(')
          ..write('id: $id, ')
          ..write('alarmId: $alarmId, ')
          ..write('plannedAt: $plannedAt, ')
          ..write('osRequestIds: $osRequestIds, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }
}

class $AlarmEventsTable extends AlarmEvents
    with TableInfo<$AlarmEventsTable, AlarmEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _instanceIdMeta = const VerificationMeta(
    'instanceId',
  );
  @override
  late final GeneratedColumn<int> instanceId = GeneratedColumn<int>(
    'instance_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES alarm_instances (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<int> stage = GeneratedColumn<int>(
    'stage',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, instanceId, type, stage, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarm_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlarmEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('instance_id')) {
      context.handle(
        _instanceIdMeta,
        instanceId.isAcceptableOrUnknown(data['instance_id']!, _instanceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_instanceIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlarmEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlarmEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      instanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}instance_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stage'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $AlarmEventsTable createAlias(String alias) {
    return $AlarmEventsTable(attachedDatabase, alias);
  }
}

class AlarmEvent extends DataClass implements Insertable<AlarmEvent> {
  final int id;
  final int instanceId;

  /// fired, stage, snooze, challenge_started, challenge_passed, dismissed, missed
  final String type;
  final int? stage;
  final DateTime at;
  const AlarmEvent({
    required this.id,
    required this.instanceId,
    required this.type,
    this.stage,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['instance_id'] = Variable<int>(instanceId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || stage != null) {
      map['stage'] = Variable<int>(stage);
    }
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  AlarmEventsCompanion toCompanion(bool nullToAbsent) {
    return AlarmEventsCompanion(
      id: Value(id),
      instanceId: Value(instanceId),
      type: Value(type),
      stage: stage == null && nullToAbsent
          ? const Value.absent()
          : Value(stage),
      at: Value(at),
    );
  }

  factory AlarmEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlarmEvent(
      id: serializer.fromJson<int>(json['id']),
      instanceId: serializer.fromJson<int>(json['instanceId']),
      type: serializer.fromJson<String>(json['type']),
      stage: serializer.fromJson<int?>(json['stage']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'instanceId': serializer.toJson<int>(instanceId),
      'type': serializer.toJson<String>(type),
      'stage': serializer.toJson<int?>(stage),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  AlarmEvent copyWith({
    int? id,
    int? instanceId,
    String? type,
    Value<int?> stage = const Value.absent(),
    DateTime? at,
  }) => AlarmEvent(
    id: id ?? this.id,
    instanceId: instanceId ?? this.instanceId,
    type: type ?? this.type,
    stage: stage.present ? stage.value : this.stage,
    at: at ?? this.at,
  );
  AlarmEvent copyWithCompanion(AlarmEventsCompanion data) {
    return AlarmEvent(
      id: data.id.present ? data.id.value : this.id,
      instanceId: data.instanceId.present
          ? data.instanceId.value
          : this.instanceId,
      type: data.type.present ? data.type.value : this.type,
      stage: data.stage.present ? data.stage.value : this.stage,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlarmEvent(')
          ..write('id: $id, ')
          ..write('instanceId: $instanceId, ')
          ..write('type: $type, ')
          ..write('stage: $stage, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, instanceId, type, stage, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlarmEvent &&
          other.id == this.id &&
          other.instanceId == this.instanceId &&
          other.type == this.type &&
          other.stage == this.stage &&
          other.at == this.at);
}

class AlarmEventsCompanion extends UpdateCompanion<AlarmEvent> {
  final Value<int> id;
  final Value<int> instanceId;
  final Value<String> type;
  final Value<int?> stage;
  final Value<DateTime> at;
  const AlarmEventsCompanion({
    this.id = const Value.absent(),
    this.instanceId = const Value.absent(),
    this.type = const Value.absent(),
    this.stage = const Value.absent(),
    this.at = const Value.absent(),
  });
  AlarmEventsCompanion.insert({
    this.id = const Value.absent(),
    required int instanceId,
    required String type,
    this.stage = const Value.absent(),
    required DateTime at,
  }) : instanceId = Value(instanceId),
       type = Value(type),
       at = Value(at);
  static Insertable<AlarmEvent> custom({
    Expression<int>? id,
    Expression<int>? instanceId,
    Expression<String>? type,
    Expression<int>? stage,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (instanceId != null) 'instance_id': instanceId,
      if (type != null) 'type': type,
      if (stage != null) 'stage': stage,
      if (at != null) 'at': at,
    });
  }

  AlarmEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? instanceId,
    Value<String>? type,
    Value<int?>? stage,
    Value<DateTime>? at,
  }) {
    return AlarmEventsCompanion(
      id: id ?? this.id,
      instanceId: instanceId ?? this.instanceId,
      type: type ?? this.type,
      stage: stage ?? this.stage,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (instanceId.present) {
      map['instance_id'] = Variable<int>(instanceId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>(stage.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmEventsCompanion(')
          ..write('id: $id, ')
          ..write('instanceId: $instanceId, ')
          ..write('type: $type, ')
          ..write('stage: $stage, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $SleepSessionsTable extends SleepSessions
    with TableInfo<$SleepSessionsTable, SleepSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<DateTime> end = GeneratedColumn<DateTime>(
    'end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMeasuredMeta = const VerificationMeta(
    'durationMeasured',
  );
  @override
  late final GeneratedColumn<bool> durationMeasured = GeneratedColumn<bool>(
    'duration_measured',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("duration_measured" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    start,
    end,
    source,
    durationMeasured,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SleepSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
      );
    } else if (isInserting) {
      context.missing(_endMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('duration_measured')) {
      context.handle(
        _durationMeasuredMeta,
        durationMeasured.isAcceptableOrUnknown(
          data['duration_measured']!,
          _durationMeasuredMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMeasuredMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      )!,
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      durationMeasured: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}duration_measured'],
      )!,
    );
  }

  @override
  $SleepSessionsTable createAlias(String alias) {
    return $SleepSessionsTable(attachedDatabase, alias);
  }
}

class SleepSession extends DataClass implements Insertable<SleepSession> {
  final int id;
  final DateTime start;
  final DateTime end;

  /// manual, phone, healthkit, health_connect
  final String source;

  /// True when duration came from a wearable or the user; false when estimated.
  final bool durationMeasured;
  const SleepSession({
    required this.id,
    required this.start,
    required this.end,
    required this.source,
    required this.durationMeasured,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start'] = Variable<DateTime>(start);
    map['end'] = Variable<DateTime>(end);
    map['source'] = Variable<String>(source);
    map['duration_measured'] = Variable<bool>(durationMeasured);
    return map;
  }

  SleepSessionsCompanion toCompanion(bool nullToAbsent) {
    return SleepSessionsCompanion(
      id: Value(id),
      start: Value(start),
      end: Value(end),
      source: Value(source),
      durationMeasured: Value(durationMeasured),
    );
  }

  factory SleepSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SleepSession(
      id: serializer.fromJson<int>(json['id']),
      start: serializer.fromJson<DateTime>(json['start']),
      end: serializer.fromJson<DateTime>(json['end']),
      source: serializer.fromJson<String>(json['source']),
      durationMeasured: serializer.fromJson<bool>(json['durationMeasured']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'start': serializer.toJson<DateTime>(start),
      'end': serializer.toJson<DateTime>(end),
      'source': serializer.toJson<String>(source),
      'durationMeasured': serializer.toJson<bool>(durationMeasured),
    };
  }

  SleepSession copyWith({
    int? id,
    DateTime? start,
    DateTime? end,
    String? source,
    bool? durationMeasured,
  }) => SleepSession(
    id: id ?? this.id,
    start: start ?? this.start,
    end: end ?? this.end,
    source: source ?? this.source,
    durationMeasured: durationMeasured ?? this.durationMeasured,
  );
  SleepSession copyWithCompanion(SleepSessionsCompanion data) {
    return SleepSession(
      id: data.id.present ? data.id.value : this.id,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      source: data.source.present ? data.source.value : this.source,
      durationMeasured: data.durationMeasured.present
          ? data.durationMeasured.value
          : this.durationMeasured,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SleepSession(')
          ..write('id: $id, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('source: $source, ')
          ..write('durationMeasured: $durationMeasured')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, start, end, source, durationMeasured);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SleepSession &&
          other.id == this.id &&
          other.start == this.start &&
          other.end == this.end &&
          other.source == this.source &&
          other.durationMeasured == this.durationMeasured);
}

class SleepSessionsCompanion extends UpdateCompanion<SleepSession> {
  final Value<int> id;
  final Value<DateTime> start;
  final Value<DateTime> end;
  final Value<String> source;
  final Value<bool> durationMeasured;
  const SleepSessionsCompanion({
    this.id = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.source = const Value.absent(),
    this.durationMeasured = const Value.absent(),
  });
  SleepSessionsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime start,
    required DateTime end,
    required String source,
    required bool durationMeasured,
  }) : start = Value(start),
       end = Value(end),
       source = Value(source),
       durationMeasured = Value(durationMeasured);
  static Insertable<SleepSession> custom({
    Expression<int>? id,
    Expression<DateTime>? start,
    Expression<DateTime>? end,
    Expression<String>? source,
    Expression<bool>? durationMeasured,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (source != null) 'source': source,
      if (durationMeasured != null) 'duration_measured': durationMeasured,
    });
  }

  SleepSessionsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? start,
    Value<DateTime>? end,
    Value<String>? source,
    Value<bool>? durationMeasured,
  }) {
    return SleepSessionsCompanion(
      id: id ?? this.id,
      start: start ?? this.start,
      end: end ?? this.end,
      source: source ?? this.source,
      durationMeasured: durationMeasured ?? this.durationMeasured,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<DateTime>(end.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (durationMeasured.present) {
      map['duration_measured'] = Variable<bool>(durationMeasured.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepSessionsCompanion(')
          ..write('id: $id, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('source: $source, ')
          ..write('durationMeasured: $durationMeasured')
          ..write(')'))
        .toString();
  }
}

class $DisturbanceEventsTable extends DisturbanceEvents
    with TableInfo<$DisturbanceEventsTable, DisturbanceEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DisturbanceEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sleep_sessions (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    type,
    start,
    durationSeconds,
    confidence,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'disturbance_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<DisturbanceEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DisturbanceEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DisturbanceEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
    );
  }

  @override
  $DisturbanceEventsTable createAlias(String alias) {
    return $DisturbanceEventsTable(attachedDatabase, alias);
  }
}

class DisturbanceEvent extends DataClass
    implements Insertable<DisturbanceEvent> {
  final int id;
  final int sessionId;

  /// snore, cough, noise, movement
  final String type;
  final DateTime start;
  final int durationSeconds;
  final double confidence;
  const DisturbanceEvent({
    required this.id,
    required this.sessionId,
    required this.type,
    required this.start,
    required this.durationSeconds,
    required this.confidence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['type'] = Variable<String>(type);
    map['start'] = Variable<DateTime>(start);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['confidence'] = Variable<double>(confidence);
    return map;
  }

  DisturbanceEventsCompanion toCompanion(bool nullToAbsent) {
    return DisturbanceEventsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      type: Value(type),
      start: Value(start),
      durationSeconds: Value(durationSeconds),
      confidence: Value(confidence),
    );
  }

  factory DisturbanceEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DisturbanceEvent(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      type: serializer.fromJson<String>(json['type']),
      start: serializer.fromJson<DateTime>(json['start']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      confidence: serializer.fromJson<double>(json['confidence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'type': serializer.toJson<String>(type),
      'start': serializer.toJson<DateTime>(start),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'confidence': serializer.toJson<double>(confidence),
    };
  }

  DisturbanceEvent copyWith({
    int? id,
    int? sessionId,
    String? type,
    DateTime? start,
    int? durationSeconds,
    double? confidence,
  }) => DisturbanceEvent(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    type: type ?? this.type,
    start: start ?? this.start,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    confidence: confidence ?? this.confidence,
  );
  DisturbanceEvent copyWithCompanion(DisturbanceEventsCompanion data) {
    return DisturbanceEvent(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      type: data.type.present ? data.type.value : this.type,
      start: data.start.present ? data.start.value : this.start,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DisturbanceEvent(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('type: $type, ')
          ..write('start: $start, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('confidence: $confidence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, type, start, durationSeconds, confidence);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DisturbanceEvent &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.type == this.type &&
          other.start == this.start &&
          other.durationSeconds == this.durationSeconds &&
          other.confidence == this.confidence);
}

class DisturbanceEventsCompanion extends UpdateCompanion<DisturbanceEvent> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<String> type;
  final Value<DateTime> start;
  final Value<int> durationSeconds;
  final Value<double> confidence;
  const DisturbanceEventsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.type = const Value.absent(),
    this.start = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.confidence = const Value.absent(),
  });
  DisturbanceEventsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required String type,
    required DateTime start,
    required int durationSeconds,
    required double confidence,
  }) : sessionId = Value(sessionId),
       type = Value(type),
       start = Value(start),
       durationSeconds = Value(durationSeconds),
       confidence = Value(confidence);
  static Insertable<DisturbanceEvent> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? type,
    Expression<DateTime>? start,
    Expression<int>? durationSeconds,
    Expression<double>? confidence,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (type != null) 'type': type,
      if (start != null) 'start': start,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (confidence != null) 'confidence': confidence,
    });
  }

  DisturbanceEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<String>? type,
    Value<DateTime>? start,
    Value<int>? durationSeconds,
    Value<double>? confidence,
  }) {
    return DisturbanceEventsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      type: type ?? this.type,
      start: start ?? this.start,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      confidence: confidence ?? this.confidence,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DisturbanceEventsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('type: $type, ')
          ..write('start: $start, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('confidence: $confidence')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SoundMixesTable extends SoundMixes
    with TableInfo<$SoundMixesTable, SavedMix> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundMixesTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumesJsonMeta = const VerificationMeta(
    'volumesJson',
  );
  @override
  late final GeneratedColumn<String> volumesJson = GeneratedColumn<String>(
    'volumes_json',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, volumesJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sound_mixes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMix> instance, {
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
    if (data.containsKey('volumes_json')) {
      context.handle(
        _volumesJsonMeta,
        volumesJson.isAcceptableOrUnknown(
          data['volumes_json']!,
          _volumesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_volumesJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMix map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMix(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      volumesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}volumes_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SoundMixesTable createAlias(String alias) {
    return $SoundMixesTable(attachedDatabase, alias);
  }
}

class SavedMix extends DataClass implements Insertable<SavedMix> {
  final int id;
  final String name;
  final String volumesJson;
  final DateTime createdAt;
  const SavedMix({
    required this.id,
    required this.name,
    required this.volumesJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['volumes_json'] = Variable<String>(volumesJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SoundMixesCompanion toCompanion(bool nullToAbsent) {
    return SoundMixesCompanion(
      id: Value(id),
      name: Value(name),
      volumesJson: Value(volumesJson),
      createdAt: Value(createdAt),
    );
  }

  factory SavedMix.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMix(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      volumesJson: serializer.fromJson<String>(json['volumesJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'volumesJson': serializer.toJson<String>(volumesJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavedMix copyWith({
    int? id,
    String? name,
    String? volumesJson,
    DateTime? createdAt,
  }) => SavedMix(
    id: id ?? this.id,
    name: name ?? this.name,
    volumesJson: volumesJson ?? this.volumesJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SavedMix copyWithCompanion(SoundMixesCompanion data) {
    return SavedMix(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      volumesJson: data.volumesJson.present
          ? data.volumesJson.value
          : this.volumesJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMix(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('volumesJson: $volumesJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, volumesJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMix &&
          other.id == this.id &&
          other.name == this.name &&
          other.volumesJson == this.volumesJson &&
          other.createdAt == this.createdAt);
}

class SoundMixesCompanion extends UpdateCompanion<SavedMix> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> volumesJson;
  final Value<DateTime> createdAt;
  const SoundMixesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.volumesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SoundMixesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String volumesJson,
    required DateTime createdAt,
  }) : name = Value(name),
       volumesJson = Value(volumesJson),
       createdAt = Value(createdAt);
  static Insertable<SavedMix> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? volumesJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (volumesJson != null) 'volumes_json': volumesJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SoundMixesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? volumesJson,
    Value<DateTime>? createdAt,
  }) {
    return SoundMixesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      volumesJson: volumesJson ?? this.volumesJson,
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
    if (volumesJson.present) {
      map['volumes_json'] = Variable<String>(volumesJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundMixesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('volumesJson: $volumesJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $EscalationProfilesTable escalationProfiles =
      $EscalationProfilesTable(this);
  late final $AlarmsTable alarms = $AlarmsTable(this);
  late final $AlarmInstancesTable alarmInstances = $AlarmInstancesTable(this);
  late final $AlarmEventsTable alarmEvents = $AlarmEventsTable(this);
  late final $SleepSessionsTable sleepSessions = $SleepSessionsTable(this);
  late final $DisturbanceEventsTable disturbanceEvents =
      $DisturbanceEventsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $SoundMixesTable soundMixes = $SoundMixesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    escalationProfiles,
    alarms,
    alarmInstances,
    alarmEvents,
    sleepSessions,
    disturbanceEvents,
    appSettings,
    soundMixes,
  ];
}

typedef $$EscalationProfilesTableCreateCompanionBuilder =
    EscalationProfilesCompanion Function({
      Value<int> id,
      required String name,
      required String stages,
    });
typedef $$EscalationProfilesTableUpdateCompanionBuilder =
    EscalationProfilesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> stages,
    });

final class $$EscalationProfilesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EscalationProfilesTable,
          EscalationProfile
        > {
  $$EscalationProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$AlarmsTable, List<Alarm>> _alarmsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alarms,
    aliasName: 'escalation_profiles__id__alarms__profile_id',
  );

  $$AlarmsTableProcessedTableManager get alarmsRefs {
    final manager = $$AlarmsTableTableManager(
      $_db,
      $_db.alarms,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_alarmsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EscalationProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $EscalationProfilesTable> {
  $$EscalationProfilesTableFilterComposer({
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

  ColumnFilters<String> get stages => $composableBuilder(
    column: $table.stages,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> alarmsRefs(
    Expression<bool> Function($$AlarmsTableFilterComposer f) f,
  ) {
    final $$AlarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alarms,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmsTableFilterComposer(
            $db: $db,
            $table: $db.alarms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EscalationProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $EscalationProfilesTable> {
  $$EscalationProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get stages => $composableBuilder(
    column: $table.stages,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EscalationProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EscalationProfilesTable> {
  $$EscalationProfilesTableAnnotationComposer({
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

  GeneratedColumn<String> get stages =>
      $composableBuilder(column: $table.stages, builder: (column) => column);

  Expression<T> alarmsRefs<T extends Object>(
    Expression<T> Function($$AlarmsTableAnnotationComposer a) f,
  ) {
    final $$AlarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alarms,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.alarms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EscalationProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EscalationProfilesTable,
          EscalationProfile,
          $$EscalationProfilesTableFilterComposer,
          $$EscalationProfilesTableOrderingComposer,
          $$EscalationProfilesTableAnnotationComposer,
          $$EscalationProfilesTableCreateCompanionBuilder,
          $$EscalationProfilesTableUpdateCompanionBuilder,
          (EscalationProfile, $$EscalationProfilesTableReferences),
          EscalationProfile,
          PrefetchHooks Function({bool alarmsRefs})
        > {
  $$EscalationProfilesTableTableManager(
    _$AppDatabase db,
    $EscalationProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EscalationProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EscalationProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EscalationProfilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> stages = const Value.absent(),
          }) => EscalationProfilesCompanion(id: id, name: name, stages: stages),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String stages,
              }) => EscalationProfilesCompanion.insert(
                id: id,
                name: name,
                stages: stages,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EscalationProfilesTable, EscalationProfile>(
                    table,
                  ),
                  $$EscalationProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({alarmsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (alarmsRefs) db.alarms],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (alarmsRefs)
                    await $_getPrefetchedDataByColumns<
                      EscalationProfile,
                      $EscalationProfilesTable,
                      Alarm,
                      $AlarmsTable
                    >(
                      currentTable: table,
                      referencedTable: $$EscalationProfilesTableReferences
                          ._alarmsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EscalationProfilesTableReferences(
                            db,
                            table,
                            p0,
                          ).alarmsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'profile_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EscalationProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EscalationProfilesTable,
      EscalationProfile,
      $$EscalationProfilesTableFilterComposer,
      $$EscalationProfilesTableOrderingComposer,
      $$EscalationProfilesTableAnnotationComposer,
      $$EscalationProfilesTableCreateCompanionBuilder,
      $$EscalationProfilesTableUpdateCompanionBuilder,
      (EscalationProfile, $$EscalationProfilesTableReferences),
      EscalationProfile,
      PrefetchHooks Function({bool alarmsRefs})
    >;
typedef $$AlarmsTableCreateCompanionBuilder = AlarmsCompanion Function({
  Value<int> id,
  Value<String> label,
  required int hour,
  required int minute,
  Value<String> weekdays,
  required String timeZone,
  Value<int> wakeWindowMinutes,
  Value<bool> enabled,
  Value<int?> profileId,
  Value<String> challenge,
  Value<DateTime> createdAt,
});
typedef $$AlarmsTableUpdateCompanionBuilder = AlarmsCompanion Function({
  Value<int> id,
  Value<String> label,
  Value<int> hour,
  Value<int> minute,
  Value<String> weekdays,
  Value<String> timeZone,
  Value<int> wakeWindowMinutes,
  Value<bool> enabled,
  Value<int?> profileId,
  Value<String> challenge,
  Value<DateTime> createdAt,
});

final class $$AlarmsTableReferences
    extends BaseReferences<_$AppDatabase, $AlarmsTable, Alarm> {
  $$AlarmsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EscalationProfilesTable _profileIdTable(_$AppDatabase db) => db
      .escalationProfiles
      .createAlias('alarms__profile_id__escalation_profiles__id');

  $$EscalationProfilesTableProcessedTableManager? get profileId {
    final $_column = $_itemColumn<int>('profile_id');
    if ($_column == null) return null;
    final manager = $$EscalationProfilesTableTableManager(
      $_db,
      $_db.escalationProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AlarmInstancesTable, List<AlarmInstance>>
  _alarmInstancesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alarmInstances,
    aliasName: 'alarms__id__alarm_instances__alarm_id',
  );

  $$AlarmInstancesTableProcessedTableManager get alarmInstancesRefs {
    final manager = $$AlarmInstancesTableTableManager(
      $_db,
      $_db.alarmInstances,
    ).filter((f) => f.alarmId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_alarmInstancesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AlarmsTableFilterComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wakeWindowMinutes => $composableBuilder(
    column: $table.wakeWindowMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get challenge => $composableBuilder(
    column: $table.challenge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$EscalationProfilesTableFilterComposer get profileId {
    final $$EscalationProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.escalationProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EscalationProfilesTableFilterComposer(
            $db: $db,
            $table: $db.escalationProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> alarmInstancesRefs(
    Expression<bool> Function($$AlarmInstancesTableFilterComposer f) f,
  ) {
    final $$AlarmInstancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alarmInstances,
      getReferencedColumn: (t) => t.alarmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmInstancesTableFilterComposer(
            $db: $db,
            $table: $db.alarmInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AlarmsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wakeWindowMinutes => $composableBuilder(
    column: $table.wakeWindowMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get challenge => $composableBuilder(
    column: $table.challenge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$EscalationProfilesTableOrderingComposer get profileId {
    final $$EscalationProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.escalationProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EscalationProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.escalationProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlarmsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlarmsTable> {
  $$AlarmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<int> get wakeWindowMinutes => $composableBuilder(
    column: $table.wakeWindowMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get challenge =>
      $composableBuilder(column: $table.challenge, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$EscalationProfilesTableAnnotationComposer get profileId {
    final $$EscalationProfilesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.profileId,
          referencedTable: $db.escalationProfiles,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EscalationProfilesTableAnnotationComposer(
                $db: $db,
                $table: $db.escalationProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> alarmInstancesRefs<T extends Object>(
    Expression<T> Function($$AlarmInstancesTableAnnotationComposer a) f,
  ) {
    final $$AlarmInstancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alarmInstances,
      getReferencedColumn: (t) => t.alarmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmInstancesTableAnnotationComposer(
            $db: $db,
            $table: $db.alarmInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AlarmsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlarmsTable,
          Alarm,
          $$AlarmsTableFilterComposer,
          $$AlarmsTableOrderingComposer,
          $$AlarmsTableAnnotationComposer,
          $$AlarmsTableCreateCompanionBuilder,
          $$AlarmsTableUpdateCompanionBuilder,
          (Alarm, $$AlarmsTableReferences),
          Alarm,
          PrefetchHooks Function({bool profileId, bool alarmInstancesRefs})
        > {
  $$AlarmsTableTableManager(_$AppDatabase db, $AlarmsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlarmsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlarmsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlarmsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<String> weekdays = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<int> wakeWindowMinutes = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> profileId = const Value.absent(),
                Value<String> challenge = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlarmsCompanion(
                id: id,
                label: label,
                hour: hour,
                minute: minute,
                weekdays: weekdays,
                timeZone: timeZone,
                wakeWindowMinutes: wakeWindowMinutes,
                enabled: enabled,
                profileId: profileId,
                challenge: challenge,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                required int hour,
                required int minute,
                Value<String> weekdays = const Value.absent(),
                required String timeZone,
                Value<int> wakeWindowMinutes = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> profileId = const Value.absent(),
                Value<String> challenge = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AlarmsCompanion.insert(
                id: id,
                label: label,
                hour: hour,
                minute: minute,
                weekdays: weekdays,
                timeZone: timeZone,
                wakeWindowMinutes: wakeWindowMinutes,
                enabled: enabled,
                profileId: profileId,
                challenge: challenge,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlarmsTable, Alarm>(table),
                  $$AlarmsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, alarmInstancesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (alarmInstancesRefs) db.alarmInstances,
                  ],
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
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$AlarmsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$AlarmsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (alarmInstancesRefs)
                        await $_getPrefetchedDataByColumns<
                          Alarm,
                          $AlarmsTable,
                          AlarmInstance,
                          $AlarmInstancesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AlarmsTableReferences
                              ._alarmInstancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AlarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).alarmInstancesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'alarm_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AlarmsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlarmsTable,
      Alarm,
      $$AlarmsTableFilterComposer,
      $$AlarmsTableOrderingComposer,
      $$AlarmsTableAnnotationComposer,
      $$AlarmsTableCreateCompanionBuilder,
      $$AlarmsTableUpdateCompanionBuilder,
      (Alarm, $$AlarmsTableReferences),
      Alarm,
      PrefetchHooks Function({bool profileId, bool alarmInstancesRefs})
    >;
typedef $$AlarmInstancesTableCreateCompanionBuilder =
    AlarmInstancesCompanion Function({
      Value<int> id,
      required int alarmId,
      required DateTime plannedAt,
      Value<String> osRequestIds,
      required String state,
    });
typedef $$AlarmInstancesTableUpdateCompanionBuilder =
    AlarmInstancesCompanion Function({
      Value<int> id,
      Value<int> alarmId,
      Value<DateTime> plannedAt,
      Value<String> osRequestIds,
      Value<String> state,
    });

final class $$AlarmInstancesTableReferences
    extends BaseReferences<_$AppDatabase, $AlarmInstancesTable, AlarmInstance> {
  $$AlarmInstancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AlarmsTable _alarmIdTable(_$AppDatabase db) =>
      db.alarms.createAlias('alarm_instances__alarm_id__alarms__id');

  $$AlarmsTableProcessedTableManager get alarmId {
    final $_column = $_itemColumn<int>('alarm_id')!;

    final manager = $$AlarmsTableTableManager(
      $_db,
      $_db.alarms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_alarmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AlarmEventsTable, List<AlarmEvent>>
  _alarmEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alarmEvents,
    aliasName: 'alarm_instances__id__alarm_events__instance_id',
  );

  $$AlarmEventsTableProcessedTableManager get alarmEventsRefs {
    final manager = $$AlarmEventsTableTableManager(
      $_db,
      $_db.alarmEvents,
    ).filter((f) => f.instanceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_alarmEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AlarmInstancesTableFilterComposer
    extends Composer<_$AppDatabase, $AlarmInstancesTable> {
  $$AlarmInstancesTableFilterComposer({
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

  ColumnFilters<DateTime> get plannedAt => $composableBuilder(
    column: $table.plannedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get osRequestIds => $composableBuilder(
    column: $table.osRequestIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  $$AlarmsTableFilterComposer get alarmId {
    final $$AlarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alarmId,
      referencedTable: $db.alarms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmsTableFilterComposer(
            $db: $db,
            $table: $db.alarms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> alarmEventsRefs(
    Expression<bool> Function($$AlarmEventsTableFilterComposer f) f,
  ) {
    final $$AlarmEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alarmEvents,
      getReferencedColumn: (t) => t.instanceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmEventsTableFilterComposer(
            $db: $db,
            $table: $db.alarmEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AlarmInstancesTableOrderingComposer
    extends Composer<_$AppDatabase, $AlarmInstancesTable> {
  $$AlarmInstancesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get plannedAt => $composableBuilder(
    column: $table.plannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get osRequestIds => $composableBuilder(
    column: $table.osRequestIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  $$AlarmsTableOrderingComposer get alarmId {
    final $$AlarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alarmId,
      referencedTable: $db.alarms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmsTableOrderingComposer(
            $db: $db,
            $table: $db.alarms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlarmInstancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlarmInstancesTable> {
  $$AlarmInstancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get plannedAt =>
      $composableBuilder(column: $table.plannedAt, builder: (column) => column);

  GeneratedColumn<String> get osRequestIds => $composableBuilder(
    column: $table.osRequestIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  $$AlarmsTableAnnotationComposer get alarmId {
    final $$AlarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.alarmId,
      referencedTable: $db.alarms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.alarms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> alarmEventsRefs<T extends Object>(
    Expression<T> Function($$AlarmEventsTableAnnotationComposer a) f,
  ) {
    final $$AlarmEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alarmEvents,
      getReferencedColumn: (t) => t.instanceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.alarmEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AlarmInstancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlarmInstancesTable,
          AlarmInstance,
          $$AlarmInstancesTableFilterComposer,
          $$AlarmInstancesTableOrderingComposer,
          $$AlarmInstancesTableAnnotationComposer,
          $$AlarmInstancesTableCreateCompanionBuilder,
          $$AlarmInstancesTableUpdateCompanionBuilder,
          (AlarmInstance, $$AlarmInstancesTableReferences),
          AlarmInstance,
          PrefetchHooks Function({bool alarmId, bool alarmEventsRefs})
        > {
  $$AlarmInstancesTableTableManager(
    _$AppDatabase db,
    $AlarmInstancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlarmInstancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlarmInstancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlarmInstancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> alarmId = const Value.absent(),
                Value<DateTime> plannedAt = const Value.absent(),
                Value<String> osRequestIds = const Value.absent(),
                Value<String> state = const Value.absent(),
              }) => AlarmInstancesCompanion(
                id: id,
                alarmId: alarmId,
                plannedAt: plannedAt,
                osRequestIds: osRequestIds,
                state: state,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int alarmId,
                required DateTime plannedAt,
                Value<String> osRequestIds = const Value.absent(),
                required String state,
              }) => AlarmInstancesCompanion.insert(
                id: id,
                alarmId: alarmId,
                plannedAt: plannedAt,
                osRequestIds: osRequestIds,
                state: state,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlarmInstancesTable, AlarmInstance>(table),
                  $$AlarmInstancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({alarmId = false, alarmEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (alarmEventsRefs) db.alarmEvents],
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
                    if (alarmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.alarmId,
                        referencedTable: $$AlarmInstancesTableReferences
                            ._alarmIdTable(db),
                        referencedColumn: $$AlarmInstancesTableReferences
                            ._alarmIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (alarmEventsRefs)
                    await $_getPrefetchedDataByColumns<
                      AlarmInstance,
                      $AlarmInstancesTable,
                      AlarmEvent,
                      $AlarmEventsTable
                    >(
                      currentTable: table,
                      referencedTable: $$AlarmInstancesTableReferences
                          ._alarmEventsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AlarmInstancesTableReferences(
                            db,
                            table,
                            p0,
                          ).alarmEventsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'instance_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AlarmInstancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlarmInstancesTable,
      AlarmInstance,
      $$AlarmInstancesTableFilterComposer,
      $$AlarmInstancesTableOrderingComposer,
      $$AlarmInstancesTableAnnotationComposer,
      $$AlarmInstancesTableCreateCompanionBuilder,
      $$AlarmInstancesTableUpdateCompanionBuilder,
      (AlarmInstance, $$AlarmInstancesTableReferences),
      AlarmInstance,
      PrefetchHooks Function({bool alarmId, bool alarmEventsRefs})
    >;
typedef $$AlarmEventsTableCreateCompanionBuilder =
    AlarmEventsCompanion Function({
      Value<int> id,
      required int instanceId,
      required String type,
      Value<int?> stage,
      required DateTime at,
    });
typedef $$AlarmEventsTableUpdateCompanionBuilder =
    AlarmEventsCompanion Function({
      Value<int> id,
      Value<int> instanceId,
      Value<String> type,
      Value<int?> stage,
      Value<DateTime> at,
    });

final class $$AlarmEventsTableReferences
    extends BaseReferences<_$AppDatabase, $AlarmEventsTable, AlarmEvent> {
  $$AlarmEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AlarmInstancesTable _instanceIdTable(_$AppDatabase db) => db
      .alarmInstances
      .createAlias('alarm_events__instance_id__alarm_instances__id');

  $$AlarmInstancesTableProcessedTableManager get instanceId {
    final $_column = $_itemColumn<int>('instance_id')!;

    final manager = $$AlarmInstancesTableTableManager(
      $_db,
      $_db.alarmInstances,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_instanceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlarmEventsTableFilterComposer
    extends Composer<_$AppDatabase, $AlarmEventsTable> {
  $$AlarmEventsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  $$AlarmInstancesTableFilterComposer get instanceId {
    final $$AlarmInstancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instanceId,
      referencedTable: $db.alarmInstances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmInstancesTableFilterComposer(
            $db: $db,
            $table: $db.alarmInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlarmEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlarmEventsTable> {
  $$AlarmEventsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  $$AlarmInstancesTableOrderingComposer get instanceId {
    final $$AlarmInstancesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instanceId,
      referencedTable: $db.alarmInstances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmInstancesTableOrderingComposer(
            $db: $db,
            $table: $db.alarmInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlarmEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlarmEventsTable> {
  $$AlarmEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  $$AlarmInstancesTableAnnotationComposer get instanceId {
    final $$AlarmInstancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instanceId,
      referencedTable: $db.alarmInstances,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlarmInstancesTableAnnotationComposer(
            $db: $db,
            $table: $db.alarmInstances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlarmEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlarmEventsTable,
          AlarmEvent,
          $$AlarmEventsTableFilterComposer,
          $$AlarmEventsTableOrderingComposer,
          $$AlarmEventsTableAnnotationComposer,
          $$AlarmEventsTableCreateCompanionBuilder,
          $$AlarmEventsTableUpdateCompanionBuilder,
          (AlarmEvent, $$AlarmEventsTableReferences),
          AlarmEvent,
          PrefetchHooks Function({bool instanceId})
        > {
  $$AlarmEventsTableTableManager(_$AppDatabase db, $AlarmEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlarmEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlarmEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlarmEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> instanceId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int?> stage = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => AlarmEventsCompanion(
                id: id,
                instanceId: instanceId,
                type: type,
                stage: stage,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int instanceId,
                required String type,
                Value<int?> stage = const Value.absent(),
                required DateTime at,
              }) => AlarmEventsCompanion.insert(
                id: id,
                instanceId: instanceId,
                type: type,
                stage: stage,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlarmEventsTable, AlarmEvent>(table),
                  $$AlarmEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({instanceId = false}) {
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
                    if (instanceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.instanceId,
                        referencedTable: $$AlarmEventsTableReferences
                            ._instanceIdTable(db),
                        referencedColumn: $$AlarmEventsTableReferences
                            ._instanceIdTable(db)
                            .id,
                      ) as T;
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

typedef $$AlarmEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlarmEventsTable,
      AlarmEvent,
      $$AlarmEventsTableFilterComposer,
      $$AlarmEventsTableOrderingComposer,
      $$AlarmEventsTableAnnotationComposer,
      $$AlarmEventsTableCreateCompanionBuilder,
      $$AlarmEventsTableUpdateCompanionBuilder,
      (AlarmEvent, $$AlarmEventsTableReferences),
      AlarmEvent,
      PrefetchHooks Function({bool instanceId})
    >;
typedef $$SleepSessionsTableCreateCompanionBuilder =
    SleepSessionsCompanion Function({
      Value<int> id,
      required DateTime start,
      required DateTime end,
      required String source,
      required bool durationMeasured,
    });
typedef $$SleepSessionsTableUpdateCompanionBuilder =
    SleepSessionsCompanion Function({
      Value<int> id,
      Value<DateTime> start,
      Value<DateTime> end,
      Value<String> source,
      Value<bool> durationMeasured,
    });

final class $$SleepSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SleepSessionsTable, SleepSession> {
  $$SleepSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DisturbanceEventsTable, List<DisturbanceEvent>>
  _disturbanceEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.disturbanceEvents,
        aliasName: 'sleep_sessions__id__disturbance_events__session_id',
      );

  $$DisturbanceEventsTableProcessedTableManager get disturbanceEventsRefs {
    final manager = $$DisturbanceEventsTableTableManager(
      $_db,
      $_db.disturbanceEvents,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _disturbanceEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SleepSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SleepSessionsTable> {
  $$SleepSessionsTableFilterComposer({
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

  ColumnFilters<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get durationMeasured => $composableBuilder(
    column: $table.durationMeasured,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> disturbanceEventsRefs(
    Expression<bool> Function($$DisturbanceEventsTableFilterComposer f) f,
  ) {
    final $$DisturbanceEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.disturbanceEvents,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DisturbanceEventsTableFilterComposer(
            $db: $db,
            $table: $db.disturbanceEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SleepSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepSessionsTable> {
  $$SleepSessionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get durationMeasured => $composableBuilder(
    column: $table.durationMeasured,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SleepSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepSessionsTable> {
  $$SleepSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<DateTime> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get durationMeasured => $composableBuilder(
    column: $table.durationMeasured,
    builder: (column) => column,
  );

  Expression<T> disturbanceEventsRefs<T extends Object>(
    Expression<T> Function($$DisturbanceEventsTableAnnotationComposer a) f,
  ) {
    final $$DisturbanceEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.disturbanceEvents,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DisturbanceEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.disturbanceEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SleepSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SleepSessionsTable,
          SleepSession,
          $$SleepSessionsTableFilterComposer,
          $$SleepSessionsTableOrderingComposer,
          $$SleepSessionsTableAnnotationComposer,
          $$SleepSessionsTableCreateCompanionBuilder,
          $$SleepSessionsTableUpdateCompanionBuilder,
          (SleepSession, $$SleepSessionsTableReferences),
          SleepSession,
          PrefetchHooks Function({bool disturbanceEventsRefs})
        > {
  $$SleepSessionsTableTableManager(_$AppDatabase db, $SleepSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> start = const Value.absent(),
                Value<DateTime> end = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> durationMeasured = const Value.absent(),
              }) => SleepSessionsCompanion(
                id: id,
                start: start,
                end: end,
                source: source,
                durationMeasured: durationMeasured,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime start,
                required DateTime end,
                required String source,
                required bool durationMeasured,
              }) => SleepSessionsCompanion.insert(
                id: id,
                start: start,
                end: end,
                source: source,
                durationMeasured: durationMeasured,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SleepSessionsTable, SleepSession>(table),
                  $$SleepSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({disturbanceEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (disturbanceEventsRefs) db.disturbanceEvents,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (disturbanceEventsRefs)
                    await $_getPrefetchedDataByColumns<
                      SleepSession,
                      $SleepSessionsTable,
                      DisturbanceEvent,
                      $DisturbanceEventsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SleepSessionsTableReferences
                          ._disturbanceEventsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SleepSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).disturbanceEventsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SleepSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SleepSessionsTable,
      SleepSession,
      $$SleepSessionsTableFilterComposer,
      $$SleepSessionsTableOrderingComposer,
      $$SleepSessionsTableAnnotationComposer,
      $$SleepSessionsTableCreateCompanionBuilder,
      $$SleepSessionsTableUpdateCompanionBuilder,
      (SleepSession, $$SleepSessionsTableReferences),
      SleepSession,
      PrefetchHooks Function({bool disturbanceEventsRefs})
    >;
typedef $$DisturbanceEventsTableCreateCompanionBuilder =
    DisturbanceEventsCompanion Function({
      Value<int> id,
      required int sessionId,
      required String type,
      required DateTime start,
      required int durationSeconds,
      required double confidence,
    });
typedef $$DisturbanceEventsTableUpdateCompanionBuilder =
    DisturbanceEventsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<String> type,
      Value<DateTime> start,
      Value<int> durationSeconds,
      Value<double> confidence,
    });

final class $$DisturbanceEventsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DisturbanceEventsTable,
          DisturbanceEvent
        > {
  $$DisturbanceEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SleepSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .sleepSessions
      .createAlias('disturbance_events__session_id__sleep_sessions__id');

  $$SleepSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SleepSessionsTableTableManager(
      $_db,
      $_db.sleepSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DisturbanceEventsTableFilterComposer
    extends Composer<_$AppDatabase, $DisturbanceEventsTable> {
  $$DisturbanceEventsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  $$SleepSessionsTableFilterComposer get sessionId {
    final $$SleepSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sleepSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SleepSessionsTableFilterComposer(
            $db: $db,
            $table: $db.sleepSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DisturbanceEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $DisturbanceEventsTable> {
  $$DisturbanceEventsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  $$SleepSessionsTableOrderingComposer get sessionId {
    final $$SleepSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sleepSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SleepSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sleepSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DisturbanceEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DisturbanceEventsTable> {
  $$DisturbanceEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  $$SleepSessionsTableAnnotationComposer get sessionId {
    final $$SleepSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sleepSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SleepSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sleepSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DisturbanceEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DisturbanceEventsTable,
          DisturbanceEvent,
          $$DisturbanceEventsTableFilterComposer,
          $$DisturbanceEventsTableOrderingComposer,
          $$DisturbanceEventsTableAnnotationComposer,
          $$DisturbanceEventsTableCreateCompanionBuilder,
          $$DisturbanceEventsTableUpdateCompanionBuilder,
          (DisturbanceEvent, $$DisturbanceEventsTableReferences),
          DisturbanceEvent,
          PrefetchHooks Function({bool sessionId})
        > {
  $$DisturbanceEventsTableTableManager(
    _$AppDatabase db,
    $DisturbanceEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DisturbanceEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DisturbanceEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DisturbanceEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<DateTime> start = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<double> confidence = const Value.absent(),
              }) => DisturbanceEventsCompanion(
                id: id,
                sessionId: sessionId,
                type: type,
                start: start,
                durationSeconds: durationSeconds,
                confidence: confidence,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required String type,
                required DateTime start,
                required int durationSeconds,
                required double confidence,
              }) => DisturbanceEventsCompanion.insert(
                id: id,
                sessionId: sessionId,
                type: type,
                start: start,
                durationSeconds: durationSeconds,
                confidence: confidence,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DisturbanceEventsTable, DisturbanceEvent>(table),
                  $$DisturbanceEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$DisturbanceEventsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$DisturbanceEventsTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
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

typedef $$DisturbanceEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DisturbanceEventsTable,
      DisturbanceEvent,
      $$DisturbanceEventsTableFilterComposer,
      $$DisturbanceEventsTableOrderingComposer,
      $$DisturbanceEventsTableAnnotationComposer,
      $$DisturbanceEventsTableCreateCompanionBuilder,
      $$DisturbanceEventsTableUpdateCompanionBuilder,
      (DisturbanceEvent, $$DisturbanceEventsTableReferences),
      DisturbanceEvent,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$SoundMixesTableCreateCompanionBuilder = SoundMixesCompanion Function({
  Value<int> id,
  required String name,
  required String volumesJson,
  required DateTime createdAt,
});
typedef $$SoundMixesTableUpdateCompanionBuilder = SoundMixesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> volumesJson,
  Value<DateTime> createdAt,
});

class $$SoundMixesTableFilterComposer
    extends Composer<_$AppDatabase, $SoundMixesTable> {
  $$SoundMixesTableFilterComposer({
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

  ColumnFilters<String> get volumesJson => $composableBuilder(
    column: $table.volumesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SoundMixesTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundMixesTable> {
  $$SoundMixesTableOrderingComposer({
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

  ColumnOrderings<String> get volumesJson => $composableBuilder(
    column: $table.volumesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SoundMixesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundMixesTable> {
  $$SoundMixesTableAnnotationComposer({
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

  GeneratedColumn<String> get volumesJson => $composableBuilder(
    column: $table.volumesJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SoundMixesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundMixesTable,
          SavedMix,
          $$SoundMixesTableFilterComposer,
          $$SoundMixesTableOrderingComposer,
          $$SoundMixesTableAnnotationComposer,
          $$SoundMixesTableCreateCompanionBuilder,
          $$SoundMixesTableUpdateCompanionBuilder,
          (SavedMix, BaseReferences<_$AppDatabase, $SoundMixesTable, SavedMix>),
          SavedMix,
          PrefetchHooks Function()
        > {
  $$SoundMixesTableTableManager(_$AppDatabase db, $SoundMixesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundMixesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundMixesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundMixesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> volumesJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SoundMixesCompanion(
                id: id,
                name: name,
                volumesJson: volumesJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String volumesJson,
                required DateTime createdAt,
              }) => SoundMixesCompanion.insert(
                id: id,
                name: name,
                volumesJson: volumesJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SoundMixesTable, SavedMix>(table),
                  BaseReferences<_$AppDatabase, $SoundMixesTable, SavedMix>(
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

typedef $$SoundMixesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundMixesTable,
      SavedMix,
      $$SoundMixesTableFilterComposer,
      $$SoundMixesTableOrderingComposer,
      $$SoundMixesTableAnnotationComposer,
      $$SoundMixesTableCreateCompanionBuilder,
      $$SoundMixesTableUpdateCompanionBuilder,
      (SavedMix, BaseReferences<_$AppDatabase, $SoundMixesTable, SavedMix>),
      SavedMix,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$EscalationProfilesTableTableManager get escalationProfiles =>
      $$EscalationProfilesTableTableManager(_db, _db.escalationProfiles);
  $$AlarmsTableTableManager get alarms =>
      $$AlarmsTableTableManager(_db, _db.alarms);
  $$AlarmInstancesTableTableManager get alarmInstances =>
      $$AlarmInstancesTableTableManager(_db, _db.alarmInstances);
  $$AlarmEventsTableTableManager get alarmEvents =>
      $$AlarmEventsTableTableManager(_db, _db.alarmEvents);
  $$SleepSessionsTableTableManager get sleepSessions =>
      $$SleepSessionsTableTableManager(_db, _db.sleepSessions);
  $$DisturbanceEventsTableTableManager get disturbanceEvents =>
      $$DisturbanceEventsTableTableManager(_db, _db.disturbanceEvents);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$SoundMixesTableTableManager get soundMixes =>
      $$SoundMixesTableTableManager(_db, _db.soundMixes);
}
