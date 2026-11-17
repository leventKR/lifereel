// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ChannelsTable extends Channels with TableInfo<$ChannelsTable, Channel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelsTable(this.attachedDatabase, [this._alias]);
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
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorArgbMeta = const VerificationMeta(
    'colorArgb',
  );
  @override
  late final GeneratedColumn<int> colorArgb = GeneratedColumn<int>(
    'color_argb',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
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
    name,
    colorArgb,
    avatarPath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<Channel> instance, {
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
    if (data.containsKey('color_argb')) {
      context.handle(
        _colorArgbMeta,
        colorArgb.isAcceptableOrUnknown(data['color_argb']!, _colorArgbMeta),
      );
    } else if (isInserting) {
      context.missing(_colorArgbMeta);
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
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
  Channel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Channel(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorArgb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_argb'],
      )!,
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChannelsTable createAlias(String alias) {
    return $ChannelsTable(attachedDatabase, alias);
  }
}

class Channel extends DataClass implements Insertable<Channel> {
  final int id;
  final String name;
  final int colorArgb;
  final String? avatarPath;
  final DateTime createdAt;
  const Channel({
    required this.id,
    required this.name,
    required this.colorArgb,
    this.avatarPath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['color_argb'] = Variable<int>(colorArgb);
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChannelsCompanion toCompanion(bool nullToAbsent) {
    return ChannelsCompanion(
      id: Value(id),
      name: Value(name),
      colorArgb: Value(colorArgb),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      createdAt: Value(createdAt),
    );
  }

  factory Channel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Channel(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorArgb: serializer.fromJson<int>(json['colorArgb']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'colorArgb': serializer.toJson<int>(colorArgb),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Channel copyWith({
    int? id,
    String? name,
    int? colorArgb,
    Value<String?> avatarPath = const Value.absent(),
    DateTime? createdAt,
  }) => Channel(
    id: id ?? this.id,
    name: name ?? this.name,
    colorArgb: colorArgb ?? this.colorArgb,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    createdAt: createdAt ?? this.createdAt,
  );
  Channel copyWithCompanion(ChannelsCompanion data) {
    return Channel(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorArgb: data.colorArgb.present ? data.colorArgb.value : this.colorArgb,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Channel(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorArgb: $colorArgb, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, colorArgb, avatarPath, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Channel &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorArgb == this.colorArgb &&
          other.avatarPath == this.avatarPath &&
          other.createdAt == this.createdAt);
}

class ChannelsCompanion extends UpdateCompanion<Channel> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> colorArgb;
  final Value<String?> avatarPath;
  final Value<DateTime> createdAt;
  const ChannelsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorArgb = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChannelsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int colorArgb,
    this.avatarPath = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       colorArgb = Value(colorArgb);
  static Insertable<Channel> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? colorArgb,
    Expression<String>? avatarPath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorArgb != null) 'color_argb': colorArgb,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChannelsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? colorArgb,
    Value<String?>? avatarPath,
    Value<DateTime>? createdAt,
  }) {
    return ChannelsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorArgb: colorArgb ?? this.colorArgb,
      avatarPath: avatarPath ?? this.avatarPath,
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
    if (colorArgb.present) {
      map['color_argb'] = Variable<int>(colorArgb.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorArgb: $colorArgb, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DayMomentsTable extends DayMoments
    with TableInfo<$DayMomentsTable, DayMoment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayMomentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _channelIdMeta = const VerificationMeta(
    'channelId',
  );
  @override
  late final GeneratedColumn<int> channelId = GeneratedColumn<int>(
    'channel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayIdMeta = const VerificationMeta('dayId');
  @override
  late final GeneratedColumn<String> dayId = GeneratedColumn<String>(
    'day_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUriMeta = const VerificationMeta(
    'sourceUri',
  );
  @override
  late final GeneratedColumn<String> sourceUri = GeneratedColumn<String>(
    'source_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceKindMeta = const VerificationMeta(
    'sourceKind',
  );
  @override
  late final GeneratedColumn<String> sourceKind = GeneratedColumn<String>(
    'source_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _effectIdMeta = const VerificationMeta(
    'effectId',
  );
  @override
  late final GeneratedColumn<int> effectId = GeneratedColumn<int>(
    'effect_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clipPathMeta = const VerificationMeta(
    'clipPath',
  );
  @override
  late final GeneratedColumn<String> clipPath = GeneratedColumn<String>(
    'clip_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbPathMeta = const VerificationMeta(
    'thumbPath',
  );
  @override
  late final GeneratedColumn<String> thumbPath = GeneratedColumn<String>(
    'thumb_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codecFingerprintMeta = const VerificationMeta(
    'codecFingerprint',
  );
  @override
  late final GeneratedColumn<String> codecFingerprint = GeneratedColumn<String>(
    'codec_fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1000),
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
    channelId,
    dayId,
    sourceUri,
    sourceKind,
    startMs,
    effectId,
    clipPath,
    thumbPath,
    codecFingerprint,
    durationMs,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_moments';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayMoment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('channel_id')) {
      context.handle(
        _channelIdMeta,
        channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('day_id')) {
      context.handle(
        _dayIdMeta,
        dayId.isAcceptableOrUnknown(data['day_id']!, _dayIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dayIdMeta);
    }
    if (data.containsKey('source_uri')) {
      context.handle(
        _sourceUriMeta,
        sourceUri.isAcceptableOrUnknown(data['source_uri']!, _sourceUriMeta),
      );
    }
    if (data.containsKey('source_kind')) {
      context.handle(
        _sourceKindMeta,
        sourceKind.isAcceptableOrUnknown(data['source_kind']!, _sourceKindMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKindMeta);
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    }
    if (data.containsKey('effect_id')) {
      context.handle(
        _effectIdMeta,
        effectId.isAcceptableOrUnknown(data['effect_id']!, _effectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_effectIdMeta);
    }
    if (data.containsKey('clip_path')) {
      context.handle(
        _clipPathMeta,
        clipPath.isAcceptableOrUnknown(data['clip_path']!, _clipPathMeta),
      );
    } else if (isInserting) {
      context.missing(_clipPathMeta);
    }
    if (data.containsKey('thumb_path')) {
      context.handle(
        _thumbPathMeta,
        thumbPath.isAcceptableOrUnknown(data['thumb_path']!, _thumbPathMeta),
      );
    } else if (isInserting) {
      context.missing(_thumbPathMeta);
    }
    if (data.containsKey('codec_fingerprint')) {
      context.handle(
        _codecFingerprintMeta,
        codecFingerprint.isAcceptableOrUnknown(
          data['codec_fingerprint']!,
          _codecFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {channelId, dayId},
  ];
  @override
  DayMoment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayMoment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      channelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}channel_id'],
      )!,
      dayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_id'],
      )!,
      sourceUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_uri'],
      ),
      sourceKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_kind'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      effectId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effect_id'],
      )!,
      clipPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clip_path'],
      )!,
      thumbPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_path'],
      )!,
      codecFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codec_fingerprint'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DayMomentsTable createAlias(String alias) {
    return $DayMomentsTable(attachedDatabase, alias);
  }
}

class DayMoment extends DataClass implements Insertable<DayMoment> {
  final int id;
  final int channelId;

  /// Local calendar day as `yyyy-MM-dd`.
  final String dayId;
  final String? sourceUri;
  final String sourceKind;
  final int startMs;
  final int effectId;
  final String clipPath;
  final String thumbPath;
  final String? codecFingerprint;

  /// Clip length in ms (Plus: 1000, 1200, 1500, 2000, 2500). Older rows are 1 s.
  final int durationMs;
  final DateTime createdAt;
  const DayMoment({
    required this.id,
    required this.channelId,
    required this.dayId,
    this.sourceUri,
    required this.sourceKind,
    required this.startMs,
    required this.effectId,
    required this.clipPath,
    required this.thumbPath,
    this.codecFingerprint,
    required this.durationMs,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['channel_id'] = Variable<int>(channelId);
    map['day_id'] = Variable<String>(dayId);
    if (!nullToAbsent || sourceUri != null) {
      map['source_uri'] = Variable<String>(sourceUri);
    }
    map['source_kind'] = Variable<String>(sourceKind);
    map['start_ms'] = Variable<int>(startMs);
    map['effect_id'] = Variable<int>(effectId);
    map['clip_path'] = Variable<String>(clipPath);
    map['thumb_path'] = Variable<String>(thumbPath);
    if (!nullToAbsent || codecFingerprint != null) {
      map['codec_fingerprint'] = Variable<String>(codecFingerprint);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DayMomentsCompanion toCompanion(bool nullToAbsent) {
    return DayMomentsCompanion(
      id: Value(id),
      channelId: Value(channelId),
      dayId: Value(dayId),
      sourceUri: sourceUri == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUri),
      sourceKind: Value(sourceKind),
      startMs: Value(startMs),
      effectId: Value(effectId),
      clipPath: Value(clipPath),
      thumbPath: Value(thumbPath),
      codecFingerprint: codecFingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(codecFingerprint),
      durationMs: Value(durationMs),
      createdAt: Value(createdAt),
    );
  }

  factory DayMoment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayMoment(
      id: serializer.fromJson<int>(json['id']),
      channelId: serializer.fromJson<int>(json['channelId']),
      dayId: serializer.fromJson<String>(json['dayId']),
      sourceUri: serializer.fromJson<String?>(json['sourceUri']),
      sourceKind: serializer.fromJson<String>(json['sourceKind']),
      startMs: serializer.fromJson<int>(json['startMs']),
      effectId: serializer.fromJson<int>(json['effectId']),
      clipPath: serializer.fromJson<String>(json['clipPath']),
      thumbPath: serializer.fromJson<String>(json['thumbPath']),
      codecFingerprint: serializer.fromJson<String?>(json['codecFingerprint']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'channelId': serializer.toJson<int>(channelId),
      'dayId': serializer.toJson<String>(dayId),
      'sourceUri': serializer.toJson<String?>(sourceUri),
      'sourceKind': serializer.toJson<String>(sourceKind),
      'startMs': serializer.toJson<int>(startMs),
      'effectId': serializer.toJson<int>(effectId),
      'clipPath': serializer.toJson<String>(clipPath),
      'thumbPath': serializer.toJson<String>(thumbPath),
      'codecFingerprint': serializer.toJson<String?>(codecFingerprint),
      'durationMs': serializer.toJson<int>(durationMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DayMoment copyWith({
    int? id,
    int? channelId,
    String? dayId,
    Value<String?> sourceUri = const Value.absent(),
    String? sourceKind,
    int? startMs,
    int? effectId,
    String? clipPath,
    String? thumbPath,
    Value<String?> codecFingerprint = const Value.absent(),
    int? durationMs,
    DateTime? createdAt,
  }) => DayMoment(
    id: id ?? this.id,
    channelId: channelId ?? this.channelId,
    dayId: dayId ?? this.dayId,
    sourceUri: sourceUri.present ? sourceUri.value : this.sourceUri,
    sourceKind: sourceKind ?? this.sourceKind,
    startMs: startMs ?? this.startMs,
    effectId: effectId ?? this.effectId,
    clipPath: clipPath ?? this.clipPath,
    thumbPath: thumbPath ?? this.thumbPath,
    codecFingerprint: codecFingerprint.present
        ? codecFingerprint.value
        : this.codecFingerprint,
    durationMs: durationMs ?? this.durationMs,
    createdAt: createdAt ?? this.createdAt,
  );
  DayMoment copyWithCompanion(DayMomentsCompanion data) {
    return DayMoment(
      id: data.id.present ? data.id.value : this.id,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      dayId: data.dayId.present ? data.dayId.value : this.dayId,
      sourceUri: data.sourceUri.present ? data.sourceUri.value : this.sourceUri,
      sourceKind: data.sourceKind.present
          ? data.sourceKind.value
          : this.sourceKind,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      effectId: data.effectId.present ? data.effectId.value : this.effectId,
      clipPath: data.clipPath.present ? data.clipPath.value : this.clipPath,
      thumbPath: data.thumbPath.present ? data.thumbPath.value : this.thumbPath,
      codecFingerprint: data.codecFingerprint.present
          ? data.codecFingerprint.value
          : this.codecFingerprint,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayMoment(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('dayId: $dayId, ')
          ..write('sourceUri: $sourceUri, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('startMs: $startMs, ')
          ..write('effectId: $effectId, ')
          ..write('clipPath: $clipPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('codecFingerprint: $codecFingerprint, ')
          ..write('durationMs: $durationMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    channelId,
    dayId,
    sourceUri,
    sourceKind,
    startMs,
    effectId,
    clipPath,
    thumbPath,
    codecFingerprint,
    durationMs,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayMoment &&
          other.id == this.id &&
          other.channelId == this.channelId &&
          other.dayId == this.dayId &&
          other.sourceUri == this.sourceUri &&
          other.sourceKind == this.sourceKind &&
          other.startMs == this.startMs &&
          other.effectId == this.effectId &&
          other.clipPath == this.clipPath &&
          other.thumbPath == this.thumbPath &&
          other.codecFingerprint == this.codecFingerprint &&
          other.durationMs == this.durationMs &&
          other.createdAt == this.createdAt);
}

class DayMomentsCompanion extends UpdateCompanion<DayMoment> {
  final Value<int> id;
  final Value<int> channelId;
  final Value<String> dayId;
  final Value<String?> sourceUri;
  final Value<String> sourceKind;
  final Value<int> startMs;
  final Value<int> effectId;
  final Value<String> clipPath;
  final Value<String> thumbPath;
  final Value<String?> codecFingerprint;
  final Value<int> durationMs;
  final Value<DateTime> createdAt;
  const DayMomentsCompanion({
    this.id = const Value.absent(),
    this.channelId = const Value.absent(),
    this.dayId = const Value.absent(),
    this.sourceUri = const Value.absent(),
    this.sourceKind = const Value.absent(),
    this.startMs = const Value.absent(),
    this.effectId = const Value.absent(),
    this.clipPath = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.codecFingerprint = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DayMomentsCompanion.insert({
    this.id = const Value.absent(),
    required int channelId,
    required String dayId,
    this.sourceUri = const Value.absent(),
    required String sourceKind,
    this.startMs = const Value.absent(),
    required int effectId,
    required String clipPath,
    required String thumbPath,
    this.codecFingerprint = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : channelId = Value(channelId),
       dayId = Value(dayId),
       sourceKind = Value(sourceKind),
       effectId = Value(effectId),
       clipPath = Value(clipPath),
       thumbPath = Value(thumbPath);
  static Insertable<DayMoment> custom({
    Expression<int>? id,
    Expression<int>? channelId,
    Expression<String>? dayId,
    Expression<String>? sourceUri,
    Expression<String>? sourceKind,
    Expression<int>? startMs,
    Expression<int>? effectId,
    Expression<String>? clipPath,
    Expression<String>? thumbPath,
    Expression<String>? codecFingerprint,
    Expression<int>? durationMs,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (channelId != null) 'channel_id': channelId,
      if (dayId != null) 'day_id': dayId,
      if (sourceUri != null) 'source_uri': sourceUri,
      if (sourceKind != null) 'source_kind': sourceKind,
      if (startMs != null) 'start_ms': startMs,
      if (effectId != null) 'effect_id': effectId,
      if (clipPath != null) 'clip_path': clipPath,
      if (thumbPath != null) 'thumb_path': thumbPath,
      if (codecFingerprint != null) 'codec_fingerprint': codecFingerprint,
      if (durationMs != null) 'duration_ms': durationMs,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DayMomentsCompanion copyWith({
    Value<int>? id,
    Value<int>? channelId,
    Value<String>? dayId,
    Value<String?>? sourceUri,
    Value<String>? sourceKind,
    Value<int>? startMs,
    Value<int>? effectId,
    Value<String>? clipPath,
    Value<String>? thumbPath,
    Value<String?>? codecFingerprint,
    Value<int>? durationMs,
    Value<DateTime>? createdAt,
  }) {
    return DayMomentsCompanion(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      dayId: dayId ?? this.dayId,
      sourceUri: sourceUri ?? this.sourceUri,
      sourceKind: sourceKind ?? this.sourceKind,
      startMs: startMs ?? this.startMs,
      effectId: effectId ?? this.effectId,
      clipPath: clipPath ?? this.clipPath,
      thumbPath: thumbPath ?? this.thumbPath,
      codecFingerprint: codecFingerprint ?? this.codecFingerprint,
      durationMs: durationMs ?? this.durationMs,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<int>(channelId.value);
    }
    if (dayId.present) {
      map['day_id'] = Variable<String>(dayId.value);
    }
    if (sourceUri.present) {
      map['source_uri'] = Variable<String>(sourceUri.value);
    }
    if (sourceKind.present) {
      map['source_kind'] = Variable<String>(sourceKind.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (effectId.present) {
      map['effect_id'] = Variable<int>(effectId.value);
    }
    if (clipPath.present) {
      map['clip_path'] = Variable<String>(clipPath.value);
    }
    if (thumbPath.present) {
      map['thumb_path'] = Variable<String>(thumbPath.value);
    }
    if (codecFingerprint.present) {
      map['codec_fingerprint'] = Variable<String>(codecFingerprint.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayMomentsCompanion(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('dayId: $dayId, ')
          ..write('sourceUri: $sourceUri, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('startMs: $startMs, ')
          ..write('effectId: $effectId, ')
          ..write('clipPath: $clipPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('codecFingerprint: $codecFingerprint, ')
          ..write('durationMs: $durationMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ChannelMomentLinksTable extends ChannelMomentLinks
    with TableInfo<$ChannelMomentLinksTable, ChannelMomentLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelMomentLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _channelIdMeta = const VerificationMeta(
    'channelId',
  );
  @override
  late final GeneratedColumn<int> channelId = GeneratedColumn<int>(
    'channel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _momentIdMeta = const VerificationMeta(
    'momentId',
  );
  @override
  late final GeneratedColumn<int> momentId = GeneratedColumn<int>(
    'moment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [channelId, momentId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channel_moment_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChannelMomentLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('channel_id')) {
      context.handle(
        _channelIdMeta,
        channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('moment_id')) {
      context.handle(
        _momentIdMeta,
        momentId.isAcceptableOrUnknown(data['moment_id']!, _momentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_momentIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {channelId, momentId};
  @override
  ChannelMomentLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelMomentLink(
      channelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}channel_id'],
      )!,
      momentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moment_id'],
      )!,
    );
  }

  @override
  $ChannelMomentLinksTable createAlias(String alias) {
    return $ChannelMomentLinksTable(attachedDatabase, alias);
  }
}

class ChannelMomentLink extends DataClass
    implements Insertable<ChannelMomentLink> {
  final int channelId;
  final int momentId;
  const ChannelMomentLink({required this.channelId, required this.momentId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['channel_id'] = Variable<int>(channelId);
    map['moment_id'] = Variable<int>(momentId);
    return map;
  }

  ChannelMomentLinksCompanion toCompanion(bool nullToAbsent) {
    return ChannelMomentLinksCompanion(
      channelId: Value(channelId),
      momentId: Value(momentId),
    );
  }

  factory ChannelMomentLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelMomentLink(
      channelId: serializer.fromJson<int>(json['channelId']),
      momentId: serializer.fromJson<int>(json['momentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'channelId': serializer.toJson<int>(channelId),
      'momentId': serializer.toJson<int>(momentId),
    };
  }

  ChannelMomentLink copyWith({int? channelId, int? momentId}) =>
      ChannelMomentLink(
        channelId: channelId ?? this.channelId,
        momentId: momentId ?? this.momentId,
      );
  ChannelMomentLink copyWithCompanion(ChannelMomentLinksCompanion data) {
    return ChannelMomentLink(
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      momentId: data.momentId.present ? data.momentId.value : this.momentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelMomentLink(')
          ..write('channelId: $channelId, ')
          ..write('momentId: $momentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(channelId, momentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelMomentLink &&
          other.channelId == this.channelId &&
          other.momentId == this.momentId);
}

class ChannelMomentLinksCompanion extends UpdateCompanion<ChannelMomentLink> {
  final Value<int> channelId;
  final Value<int> momentId;
  final Value<int> rowid;
  const ChannelMomentLinksCompanion({
    this.channelId = const Value.absent(),
    this.momentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChannelMomentLinksCompanion.insert({
    required int channelId,
    required int momentId,
    this.rowid = const Value.absent(),
  }) : channelId = Value(channelId),
       momentId = Value(momentId);
  static Insertable<ChannelMomentLink> custom({
    Expression<int>? channelId,
    Expression<int>? momentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (channelId != null) 'channel_id': channelId,
      if (momentId != null) 'moment_id': momentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChannelMomentLinksCompanion copyWith({
    Value<int>? channelId,
    Value<int>? momentId,
    Value<int>? rowid,
  }) {
    return ChannelMomentLinksCompanion(
      channelId: channelId ?? this.channelId,
      momentId: momentId ?? this.momentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (channelId.present) {
      map['channel_id'] = Variable<int>(channelId.value);
    }
    if (momentId.present) {
      map['moment_id'] = Variable<int>(momentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelMomentLinksCompanion(')
          ..write('channelId: $channelId, ')
          ..write('momentId: $momentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthCachesTable extends MonthCaches
    with TableInfo<$MonthCachesTable, MonthCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthCachesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _channelIdMeta = const VerificationMeta(
    'channelId',
  );
  @override
  late final GeneratedColumn<int> channelId = GeneratedColumn<int>(
    'channel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMonthMeta = const VerificationMeta(
    'yearMonth',
  );
  @override
  late final GeneratedColumn<String> yearMonth = GeneratedColumn<String>(
    'year_month',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 7,
      maxTextLength: 7,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputPathMeta = const VerificationMeta(
    'outputPath',
  );
  @override
  late final GeneratedColumn<String> outputPath = GeneratedColumn<String>(
    'output_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _renderedAtMeta = const VerificationMeta(
    'renderedAt',
  );
  @override
  late final GeneratedColumn<DateTime> renderedAt = GeneratedColumn<DateTime>(
    'rendered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    channelId,
    yearMonth,
    outputPath,
    dirty,
    renderedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'month_caches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthCache> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('channel_id')) {
      context.handle(
        _channelIdMeta,
        channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('year_month')) {
      context.handle(
        _yearMonthMeta,
        yearMonth.isAcceptableOrUnknown(data['year_month']!, _yearMonthMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMonthMeta);
    }
    if (data.containsKey('output_path')) {
      context.handle(
        _outputPathMeta,
        outputPath.isAcceptableOrUnknown(data['output_path']!, _outputPathMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rendered_at')) {
      context.handle(
        _renderedAtMeta,
        renderedAt.isAcceptableOrUnknown(data['rendered_at']!, _renderedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {channelId, yearMonth},
  ];
  @override
  MonthCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthCache(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      channelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}channel_id'],
      )!,
      yearMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year_month'],
      )!,
      outputPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_path'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      renderedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rendered_at'],
      ),
    );
  }

  @override
  $MonthCachesTable createAlias(String alias) {
    return $MonthCachesTable(attachedDatabase, alias);
  }
}

class MonthCache extends DataClass implements Insertable<MonthCache> {
  final int id;
  final int channelId;

  /// `yyyy-MM`
  final String yearMonth;
  final String? outputPath;
  final bool dirty;
  final DateTime? renderedAt;
  const MonthCache({
    required this.id,
    required this.channelId,
    required this.yearMonth,
    this.outputPath,
    required this.dirty,
    this.renderedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['channel_id'] = Variable<int>(channelId);
    map['year_month'] = Variable<String>(yearMonth);
    if (!nullToAbsent || outputPath != null) {
      map['output_path'] = Variable<String>(outputPath);
    }
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || renderedAt != null) {
      map['rendered_at'] = Variable<DateTime>(renderedAt);
    }
    return map;
  }

  MonthCachesCompanion toCompanion(bool nullToAbsent) {
    return MonthCachesCompanion(
      id: Value(id),
      channelId: Value(channelId),
      yearMonth: Value(yearMonth),
      outputPath: outputPath == null && nullToAbsent
          ? const Value.absent()
          : Value(outputPath),
      dirty: Value(dirty),
      renderedAt: renderedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(renderedAt),
    );
  }

  factory MonthCache.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthCache(
      id: serializer.fromJson<int>(json['id']),
      channelId: serializer.fromJson<int>(json['channelId']),
      yearMonth: serializer.fromJson<String>(json['yearMonth']),
      outputPath: serializer.fromJson<String?>(json['outputPath']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      renderedAt: serializer.fromJson<DateTime?>(json['renderedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'channelId': serializer.toJson<int>(channelId),
      'yearMonth': serializer.toJson<String>(yearMonth),
      'outputPath': serializer.toJson<String?>(outputPath),
      'dirty': serializer.toJson<bool>(dirty),
      'renderedAt': serializer.toJson<DateTime?>(renderedAt),
    };
  }

  MonthCache copyWith({
    int? id,
    int? channelId,
    String? yearMonth,
    Value<String?> outputPath = const Value.absent(),
    bool? dirty,
    Value<DateTime?> renderedAt = const Value.absent(),
  }) => MonthCache(
    id: id ?? this.id,
    channelId: channelId ?? this.channelId,
    yearMonth: yearMonth ?? this.yearMonth,
    outputPath: outputPath.present ? outputPath.value : this.outputPath,
    dirty: dirty ?? this.dirty,
    renderedAt: renderedAt.present ? renderedAt.value : this.renderedAt,
  );
  MonthCache copyWithCompanion(MonthCachesCompanion data) {
    return MonthCache(
      id: data.id.present ? data.id.value : this.id,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      yearMonth: data.yearMonth.present ? data.yearMonth.value : this.yearMonth,
      outputPath: data.outputPath.present
          ? data.outputPath.value
          : this.outputPath,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      renderedAt: data.renderedAt.present
          ? data.renderedAt.value
          : this.renderedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthCache(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('yearMonth: $yearMonth, ')
          ..write('outputPath: $outputPath, ')
          ..write('dirty: $dirty, ')
          ..write('renderedAt: $renderedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, channelId, yearMonth, outputPath, dirty, renderedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthCache &&
          other.id == this.id &&
          other.channelId == this.channelId &&
          other.yearMonth == this.yearMonth &&
          other.outputPath == this.outputPath &&
          other.dirty == this.dirty &&
          other.renderedAt == this.renderedAt);
}

class MonthCachesCompanion extends UpdateCompanion<MonthCache> {
  final Value<int> id;
  final Value<int> channelId;
  final Value<String> yearMonth;
  final Value<String?> outputPath;
  final Value<bool> dirty;
  final Value<DateTime?> renderedAt;
  const MonthCachesCompanion({
    this.id = const Value.absent(),
    this.channelId = const Value.absent(),
    this.yearMonth = const Value.absent(),
    this.outputPath = const Value.absent(),
    this.dirty = const Value.absent(),
    this.renderedAt = const Value.absent(),
  });
  MonthCachesCompanion.insert({
    this.id = const Value.absent(),
    required int channelId,
    required String yearMonth,
    this.outputPath = const Value.absent(),
    this.dirty = const Value.absent(),
    this.renderedAt = const Value.absent(),
  }) : channelId = Value(channelId),
       yearMonth = Value(yearMonth);
  static Insertable<MonthCache> custom({
    Expression<int>? id,
    Expression<int>? channelId,
    Expression<String>? yearMonth,
    Expression<String>? outputPath,
    Expression<bool>? dirty,
    Expression<DateTime>? renderedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (channelId != null) 'channel_id': channelId,
      if (yearMonth != null) 'year_month': yearMonth,
      if (outputPath != null) 'output_path': outputPath,
      if (dirty != null) 'dirty': dirty,
      if (renderedAt != null) 'rendered_at': renderedAt,
    });
  }

  MonthCachesCompanion copyWith({
    Value<int>? id,
    Value<int>? channelId,
    Value<String>? yearMonth,
    Value<String?>? outputPath,
    Value<bool>? dirty,
    Value<DateTime?>? renderedAt,
  }) {
    return MonthCachesCompanion(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      yearMonth: yearMonth ?? this.yearMonth,
      outputPath: outputPath ?? this.outputPath,
      dirty: dirty ?? this.dirty,
      renderedAt: renderedAt ?? this.renderedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<int>(channelId.value);
    }
    if (yearMonth.present) {
      map['year_month'] = Variable<String>(yearMonth.value);
    }
    if (outputPath.present) {
      map['output_path'] = Variable<String>(outputPath.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (renderedAt.present) {
      map['rendered_at'] = Variable<DateTime>(renderedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthCachesCompanion(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('yearMonth: $yearMonth, ')
          ..write('outputPath: $outputPath, ')
          ..write('dirty: $dirty, ')
          ..write('renderedAt: $renderedAt')
          ..write(')'))
        .toString();
  }
}

class $YearCachesTable extends YearCaches
    with TableInfo<$YearCachesTable, YearCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $YearCachesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _channelIdMeta = const VerificationMeta(
    'channelId',
  );
  @override
  late final GeneratedColumn<int> channelId = GeneratedColumn<int>(
    'channel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputPathMeta = const VerificationMeta(
    'outputPath',
  );
  @override
  late final GeneratedColumn<String> outputPath = GeneratedColumn<String>(
    'output_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _renderedAtMeta = const VerificationMeta(
    'renderedAt',
  );
  @override
  late final GeneratedColumn<DateTime> renderedAt = GeneratedColumn<DateTime>(
    'rendered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    channelId,
    year,
    outputPath,
    dirty,
    renderedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'year_caches';
  @override
  VerificationContext validateIntegrity(
    Insertable<YearCache> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('channel_id')) {
      context.handle(
        _channelIdMeta,
        channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('output_path')) {
      context.handle(
        _outputPathMeta,
        outputPath.isAcceptableOrUnknown(data['output_path']!, _outputPathMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rendered_at')) {
      context.handle(
        _renderedAtMeta,
        renderedAt.isAcceptableOrUnknown(data['rendered_at']!, _renderedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {channelId, year},
  ];
  @override
  YearCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return YearCache(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      channelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}channel_id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      outputPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_path'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      renderedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rendered_at'],
      ),
    );
  }

  @override
  $YearCachesTable createAlias(String alias) {
    return $YearCachesTable(attachedDatabase, alias);
  }
}

class YearCache extends DataClass implements Insertable<YearCache> {
  final int id;
  final int channelId;
  final int year;
  final String? outputPath;
  final bool dirty;
  final DateTime? renderedAt;
  const YearCache({
    required this.id,
    required this.channelId,
    required this.year,
    this.outputPath,
    required this.dirty,
    this.renderedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['channel_id'] = Variable<int>(channelId);
    map['year'] = Variable<int>(year);
    if (!nullToAbsent || outputPath != null) {
      map['output_path'] = Variable<String>(outputPath);
    }
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || renderedAt != null) {
      map['rendered_at'] = Variable<DateTime>(renderedAt);
    }
    return map;
  }

  YearCachesCompanion toCompanion(bool nullToAbsent) {
    return YearCachesCompanion(
      id: Value(id),
      channelId: Value(channelId),
      year: Value(year),
      outputPath: outputPath == null && nullToAbsent
          ? const Value.absent()
          : Value(outputPath),
      dirty: Value(dirty),
      renderedAt: renderedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(renderedAt),
    );
  }

  factory YearCache.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return YearCache(
      id: serializer.fromJson<int>(json['id']),
      channelId: serializer.fromJson<int>(json['channelId']),
      year: serializer.fromJson<int>(json['year']),
      outputPath: serializer.fromJson<String?>(json['outputPath']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      renderedAt: serializer.fromJson<DateTime?>(json['renderedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'channelId': serializer.toJson<int>(channelId),
      'year': serializer.toJson<int>(year),
      'outputPath': serializer.toJson<String?>(outputPath),
      'dirty': serializer.toJson<bool>(dirty),
      'renderedAt': serializer.toJson<DateTime?>(renderedAt),
    };
  }

  YearCache copyWith({
    int? id,
    int? channelId,
    int? year,
    Value<String?> outputPath = const Value.absent(),
    bool? dirty,
    Value<DateTime?> renderedAt = const Value.absent(),
  }) => YearCache(
    id: id ?? this.id,
    channelId: channelId ?? this.channelId,
    year: year ?? this.year,
    outputPath: outputPath.present ? outputPath.value : this.outputPath,
    dirty: dirty ?? this.dirty,
    renderedAt: renderedAt.present ? renderedAt.value : this.renderedAt,
  );
  YearCache copyWithCompanion(YearCachesCompanion data) {
    return YearCache(
      id: data.id.present ? data.id.value : this.id,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      year: data.year.present ? data.year.value : this.year,
      outputPath: data.outputPath.present
          ? data.outputPath.value
          : this.outputPath,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      renderedAt: data.renderedAt.present
          ? data.renderedAt.value
          : this.renderedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('YearCache(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('year: $year, ')
          ..write('outputPath: $outputPath, ')
          ..write('dirty: $dirty, ')
          ..write('renderedAt: $renderedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, channelId, year, outputPath, dirty, renderedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is YearCache &&
          other.id == this.id &&
          other.channelId == this.channelId &&
          other.year == this.year &&
          other.outputPath == this.outputPath &&
          other.dirty == this.dirty &&
          other.renderedAt == this.renderedAt);
}

class YearCachesCompanion extends UpdateCompanion<YearCache> {
  final Value<int> id;
  final Value<int> channelId;
  final Value<int> year;
  final Value<String?> outputPath;
  final Value<bool> dirty;
  final Value<DateTime?> renderedAt;
  const YearCachesCompanion({
    this.id = const Value.absent(),
    this.channelId = const Value.absent(),
    this.year = const Value.absent(),
    this.outputPath = const Value.absent(),
    this.dirty = const Value.absent(),
    this.renderedAt = const Value.absent(),
  });
  YearCachesCompanion.insert({
    this.id = const Value.absent(),
    required int channelId,
    required int year,
    this.outputPath = const Value.absent(),
    this.dirty = const Value.absent(),
    this.renderedAt = const Value.absent(),
  }) : channelId = Value(channelId),
       year = Value(year);
  static Insertable<YearCache> custom({
    Expression<int>? id,
    Expression<int>? channelId,
    Expression<int>? year,
    Expression<String>? outputPath,
    Expression<bool>? dirty,
    Expression<DateTime>? renderedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (channelId != null) 'channel_id': channelId,
      if (year != null) 'year': year,
      if (outputPath != null) 'output_path': outputPath,
      if (dirty != null) 'dirty': dirty,
      if (renderedAt != null) 'rendered_at': renderedAt,
    });
  }

  YearCachesCompanion copyWith({
    Value<int>? id,
    Value<int>? channelId,
    Value<int>? year,
    Value<String?>? outputPath,
    Value<bool>? dirty,
    Value<DateTime?>? renderedAt,
  }) {
    return YearCachesCompanion(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      year: year ?? this.year,
      outputPath: outputPath ?? this.outputPath,
      dirty: dirty ?? this.dirty,
      renderedAt: renderedAt ?? this.renderedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<int>(channelId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (outputPath.present) {
      map['output_path'] = Variable<String>(outputPath.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (renderedAt.present) {
      map['rendered_at'] = Variable<DateTime>(renderedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('YearCachesCompanion(')
          ..write('id: $id, ')
          ..write('channelId: $channelId, ')
          ..write('year: $year, ')
          ..write('outputPath: $outputPath, ')
          ..write('dirty: $dirty, ')
          ..write('renderedAt: $renderedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChannelsTable channels = $ChannelsTable(this);
  late final $DayMomentsTable dayMoments = $DayMomentsTable(this);
  late final $ChannelMomentLinksTable channelMomentLinks =
      $ChannelMomentLinksTable(this);
  late final $MonthCachesTable monthCaches = $MonthCachesTable(this);
  late final $YearCachesTable yearCaches = $YearCachesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    channels,
    dayMoments,
    channelMomentLinks,
    monthCaches,
    yearCaches,
  ];
}

typedef $$ChannelsTableCreateCompanionBuilder =
    ChannelsCompanion Function({
      Value<int> id,
      required String name,
      required int colorArgb,
      Value<String?> avatarPath,
      Value<DateTime> createdAt,
    });
typedef $$ChannelsTableUpdateCompanionBuilder =
    ChannelsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> colorArgb,
      Value<String?> avatarPath,
      Value<DateTime> createdAt,
    });

class $$ChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableFilterComposer({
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

  ColumnFilters<int> get colorArgb => $composableBuilder(
    column: $table.colorArgb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableOrderingComposer({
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

  ColumnOrderings<int> get colorArgb => $composableBuilder(
    column: $table.colorArgb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableAnnotationComposer({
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

  GeneratedColumn<int> get colorArgb =>
      $composableBuilder(column: $table.colorArgb, builder: (column) => column);

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChannelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChannelsTable,
          Channel,
          $$ChannelsTableFilterComposer,
          $$ChannelsTableOrderingComposer,
          $$ChannelsTableAnnotationComposer,
          $$ChannelsTableCreateCompanionBuilder,
          $$ChannelsTableUpdateCompanionBuilder,
          (Channel, BaseReferences<_$AppDatabase, $ChannelsTable, Channel>),
          Channel,
          PrefetchHooks Function()
        > {
  $$ChannelsTableTableManager(_$AppDatabase db, $ChannelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorArgb = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChannelsCompanion(
                id: id,
                name: name,
                colorArgb: colorArgb,
                avatarPath: avatarPath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int colorArgb,
                Value<String?> avatarPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChannelsCompanion.insert(
                id: id,
                name: name,
                colorArgb: colorArgb,
                avatarPath: avatarPath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChannelsTable,
      Channel,
      $$ChannelsTableFilterComposer,
      $$ChannelsTableOrderingComposer,
      $$ChannelsTableAnnotationComposer,
      $$ChannelsTableCreateCompanionBuilder,
      $$ChannelsTableUpdateCompanionBuilder,
      (Channel, BaseReferences<_$AppDatabase, $ChannelsTable, Channel>),
      Channel,
      PrefetchHooks Function()
    >;
typedef $$DayMomentsTableCreateCompanionBuilder =
    DayMomentsCompanion Function({
      Value<int> id,
      required int channelId,
      required String dayId,
      Value<String?> sourceUri,
      required String sourceKind,
      Value<int> startMs,
      required int effectId,
      required String clipPath,
      required String thumbPath,
      Value<String?> codecFingerprint,
      Value<int> durationMs,
      Value<DateTime> createdAt,
    });
typedef $$DayMomentsTableUpdateCompanionBuilder =
    DayMomentsCompanion Function({
      Value<int> id,
      Value<int> channelId,
      Value<String> dayId,
      Value<String?> sourceUri,
      Value<String> sourceKind,
      Value<int> startMs,
      Value<int> effectId,
      Value<String> clipPath,
      Value<String> thumbPath,
      Value<String?> codecFingerprint,
      Value<int> durationMs,
      Value<DateTime> createdAt,
    });

class $$DayMomentsTableFilterComposer
    extends Composer<_$AppDatabase, $DayMomentsTable> {
  $$DayMomentsTableFilterComposer({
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

  ColumnFilters<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUri => $composableBuilder(
    column: $table.sourceUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effectId => $composableBuilder(
    column: $table.effectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clipPath => $composableBuilder(
    column: $table.clipPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codecFingerprint => $composableBuilder(
    column: $table.codecFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayMomentsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayMomentsTable> {
  $$DayMomentsTableOrderingComposer({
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

  ColumnOrderings<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayId => $composableBuilder(
    column: $table.dayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUri => $composableBuilder(
    column: $table.sourceUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effectId => $composableBuilder(
    column: $table.effectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clipPath => $composableBuilder(
    column: $table.clipPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codecFingerprint => $composableBuilder(
    column: $table.codecFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayMomentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayMomentsTable> {
  $$DayMomentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<String> get dayId =>
      $composableBuilder(column: $table.dayId, builder: (column) => column);

  GeneratedColumn<String> get sourceUri =>
      $composableBuilder(column: $table.sourceUri, builder: (column) => column);

  GeneratedColumn<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get effectId =>
      $composableBuilder(column: $table.effectId, builder: (column) => column);

  GeneratedColumn<String> get clipPath =>
      $composableBuilder(column: $table.clipPath, builder: (column) => column);

  GeneratedColumn<String> get thumbPath =>
      $composableBuilder(column: $table.thumbPath, builder: (column) => column);

  GeneratedColumn<String> get codecFingerprint => $composableBuilder(
    column: $table.codecFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DayMomentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayMomentsTable,
          DayMoment,
          $$DayMomentsTableFilterComposer,
          $$DayMomentsTableOrderingComposer,
          $$DayMomentsTableAnnotationComposer,
          $$DayMomentsTableCreateCompanionBuilder,
          $$DayMomentsTableUpdateCompanionBuilder,
          (
            DayMoment,
            BaseReferences<_$AppDatabase, $DayMomentsTable, DayMoment>,
          ),
          DayMoment,
          PrefetchHooks Function()
        > {
  $$DayMomentsTableTableManager(_$AppDatabase db, $DayMomentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayMomentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayMomentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayMomentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> channelId = const Value.absent(),
                Value<String> dayId = const Value.absent(),
                Value<String?> sourceUri = const Value.absent(),
                Value<String> sourceKind = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> effectId = const Value.absent(),
                Value<String> clipPath = const Value.absent(),
                Value<String> thumbPath = const Value.absent(),
                Value<String?> codecFingerprint = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DayMomentsCompanion(
                id: id,
                channelId: channelId,
                dayId: dayId,
                sourceUri: sourceUri,
                sourceKind: sourceKind,
                startMs: startMs,
                effectId: effectId,
                clipPath: clipPath,
                thumbPath: thumbPath,
                codecFingerprint: codecFingerprint,
                durationMs: durationMs,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int channelId,
                required String dayId,
                Value<String?> sourceUri = const Value.absent(),
                required String sourceKind,
                Value<int> startMs = const Value.absent(),
                required int effectId,
                required String clipPath,
                required String thumbPath,
                Value<String?> codecFingerprint = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DayMomentsCompanion.insert(
                id: id,
                channelId: channelId,
                dayId: dayId,
                sourceUri: sourceUri,
                sourceKind: sourceKind,
                startMs: startMs,
                effectId: effectId,
                clipPath: clipPath,
                thumbPath: thumbPath,
                codecFingerprint: codecFingerprint,
                durationMs: durationMs,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayMomentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayMomentsTable,
      DayMoment,
      $$DayMomentsTableFilterComposer,
      $$DayMomentsTableOrderingComposer,
      $$DayMomentsTableAnnotationComposer,
      $$DayMomentsTableCreateCompanionBuilder,
      $$DayMomentsTableUpdateCompanionBuilder,
      (DayMoment, BaseReferences<_$AppDatabase, $DayMomentsTable, DayMoment>),
      DayMoment,
      PrefetchHooks Function()
    >;
typedef $$ChannelMomentLinksTableCreateCompanionBuilder =
    ChannelMomentLinksCompanion Function({
      required int channelId,
      required int momentId,
      Value<int> rowid,
    });
typedef $$ChannelMomentLinksTableUpdateCompanionBuilder =
    ChannelMomentLinksCompanion Function({
      Value<int> channelId,
      Value<int> momentId,
      Value<int> rowid,
    });

class $$ChannelMomentLinksTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelMomentLinksTable> {
  $$ChannelMomentLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get momentId => $composableBuilder(
    column: $table.momentId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChannelMomentLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelMomentLinksTable> {
  $$ChannelMomentLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get momentId => $composableBuilder(
    column: $table.momentId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChannelMomentLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelMomentLinksTable> {
  $$ChannelMomentLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<int> get momentId =>
      $composableBuilder(column: $table.momentId, builder: (column) => column);
}

class $$ChannelMomentLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChannelMomentLinksTable,
          ChannelMomentLink,
          $$ChannelMomentLinksTableFilterComposer,
          $$ChannelMomentLinksTableOrderingComposer,
          $$ChannelMomentLinksTableAnnotationComposer,
          $$ChannelMomentLinksTableCreateCompanionBuilder,
          $$ChannelMomentLinksTableUpdateCompanionBuilder,
          (
            ChannelMomentLink,
            BaseReferences<
              _$AppDatabase,
              $ChannelMomentLinksTable,
              ChannelMomentLink
            >,
          ),
          ChannelMomentLink,
          PrefetchHooks Function()
        > {
  $$ChannelMomentLinksTableTableManager(
    _$AppDatabase db,
    $ChannelMomentLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelMomentLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelMomentLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelMomentLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> channelId = const Value.absent(),
                Value<int> momentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChannelMomentLinksCompanion(
                channelId: channelId,
                momentId: momentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int channelId,
                required int momentId,
                Value<int> rowid = const Value.absent(),
              }) => ChannelMomentLinksCompanion.insert(
                channelId: channelId,
                momentId: momentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChannelMomentLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChannelMomentLinksTable,
      ChannelMomentLink,
      $$ChannelMomentLinksTableFilterComposer,
      $$ChannelMomentLinksTableOrderingComposer,
      $$ChannelMomentLinksTableAnnotationComposer,
      $$ChannelMomentLinksTableCreateCompanionBuilder,
      $$ChannelMomentLinksTableUpdateCompanionBuilder,
      (
        ChannelMomentLink,
        BaseReferences<
          _$AppDatabase,
          $ChannelMomentLinksTable,
          ChannelMomentLink
        >,
      ),
      ChannelMomentLink,
      PrefetchHooks Function()
    >;
typedef $$MonthCachesTableCreateCompanionBuilder =
    MonthCachesCompanion Function({
      Value<int> id,
      required int channelId,
      required String yearMonth,
      Value<String?> outputPath,
      Value<bool> dirty,
      Value<DateTime?> renderedAt,
    });
typedef $$MonthCachesTableUpdateCompanionBuilder =
    MonthCachesCompanion Function({
      Value<int> id,
      Value<int> channelId,
      Value<String> yearMonth,
      Value<String?> outputPath,
      Value<bool> dirty,
      Value<DateTime?> renderedAt,
    });

class $$MonthCachesTableFilterComposer
    extends Composer<_$AppDatabase, $MonthCachesTable> {
  $$MonthCachesTableFilterComposer({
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

  ColumnFilters<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yearMonth => $composableBuilder(
    column: $table.yearMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get renderedAt => $composableBuilder(
    column: $table.renderedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthCachesTable> {
  $$MonthCachesTableOrderingComposer({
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

  ColumnOrderings<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yearMonth => $composableBuilder(
    column: $table.yearMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get renderedAt => $composableBuilder(
    column: $table.renderedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthCachesTable> {
  $$MonthCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<String> get yearMonth =>
      $composableBuilder(column: $table.yearMonth, builder: (column) => column);

  GeneratedColumn<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<DateTime> get renderedAt => $composableBuilder(
    column: $table.renderedAt,
    builder: (column) => column,
  );
}

class $$MonthCachesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthCachesTable,
          MonthCache,
          $$MonthCachesTableFilterComposer,
          $$MonthCachesTableOrderingComposer,
          $$MonthCachesTableAnnotationComposer,
          $$MonthCachesTableCreateCompanionBuilder,
          $$MonthCachesTableUpdateCompanionBuilder,
          (
            MonthCache,
            BaseReferences<_$AppDatabase, $MonthCachesTable, MonthCache>,
          ),
          MonthCache,
          PrefetchHooks Function()
        > {
  $$MonthCachesTableTableManager(_$AppDatabase db, $MonthCachesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> channelId = const Value.absent(),
                Value<String> yearMonth = const Value.absent(),
                Value<String?> outputPath = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<DateTime?> renderedAt = const Value.absent(),
              }) => MonthCachesCompanion(
                id: id,
                channelId: channelId,
                yearMonth: yearMonth,
                outputPath: outputPath,
                dirty: dirty,
                renderedAt: renderedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int channelId,
                required String yearMonth,
                Value<String?> outputPath = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<DateTime?> renderedAt = const Value.absent(),
              }) => MonthCachesCompanion.insert(
                id: id,
                channelId: channelId,
                yearMonth: yearMonth,
                outputPath: outputPath,
                dirty: dirty,
                renderedAt: renderedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthCachesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthCachesTable,
      MonthCache,
      $$MonthCachesTableFilterComposer,
      $$MonthCachesTableOrderingComposer,
      $$MonthCachesTableAnnotationComposer,
      $$MonthCachesTableCreateCompanionBuilder,
      $$MonthCachesTableUpdateCompanionBuilder,
      (
        MonthCache,
        BaseReferences<_$AppDatabase, $MonthCachesTable, MonthCache>,
      ),
      MonthCache,
      PrefetchHooks Function()
    >;
typedef $$YearCachesTableCreateCompanionBuilder =
    YearCachesCompanion Function({
      Value<int> id,
      required int channelId,
      required int year,
      Value<String?> outputPath,
      Value<bool> dirty,
      Value<DateTime?> renderedAt,
    });
typedef $$YearCachesTableUpdateCompanionBuilder =
    YearCachesCompanion Function({
      Value<int> id,
      Value<int> channelId,
      Value<int> year,
      Value<String?> outputPath,
      Value<bool> dirty,
      Value<DateTime?> renderedAt,
    });

class $$YearCachesTableFilterComposer
    extends Composer<_$AppDatabase, $YearCachesTable> {
  $$YearCachesTableFilterComposer({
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

  ColumnFilters<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get renderedAt => $composableBuilder(
    column: $table.renderedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$YearCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $YearCachesTable> {
  $$YearCachesTableOrderingComposer({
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

  ColumnOrderings<int> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get renderedAt => $composableBuilder(
    column: $table.renderedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$YearCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $YearCachesTable> {
  $$YearCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<DateTime> get renderedAt => $composableBuilder(
    column: $table.renderedAt,
    builder: (column) => column,
  );
}

class $$YearCachesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $YearCachesTable,
          YearCache,
          $$YearCachesTableFilterComposer,
          $$YearCachesTableOrderingComposer,
          $$YearCachesTableAnnotationComposer,
          $$YearCachesTableCreateCompanionBuilder,
          $$YearCachesTableUpdateCompanionBuilder,
          (
            YearCache,
            BaseReferences<_$AppDatabase, $YearCachesTable, YearCache>,
          ),
          YearCache,
          PrefetchHooks Function()
        > {
  $$YearCachesTableTableManager(_$AppDatabase db, $YearCachesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$YearCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$YearCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$YearCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> channelId = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<String?> outputPath = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<DateTime?> renderedAt = const Value.absent(),
              }) => YearCachesCompanion(
                id: id,
                channelId: channelId,
                year: year,
                outputPath: outputPath,
                dirty: dirty,
                renderedAt: renderedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int channelId,
                required int year,
                Value<String?> outputPath = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<DateTime?> renderedAt = const Value.absent(),
              }) => YearCachesCompanion.insert(
                id: id,
                channelId: channelId,
                year: year,
                outputPath: outputPath,
                dirty: dirty,
                renderedAt: renderedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$YearCachesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $YearCachesTable,
      YearCache,
      $$YearCachesTableFilterComposer,
      $$YearCachesTableOrderingComposer,
      $$YearCachesTableAnnotationComposer,
      $$YearCachesTableCreateCompanionBuilder,
      $$YearCachesTableUpdateCompanionBuilder,
      (YearCache, BaseReferences<_$AppDatabase, $YearCachesTable, YearCache>),
      YearCache,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChannelsTableTableManager get channels =>
      $$ChannelsTableTableManager(_db, _db.channels);
  $$DayMomentsTableTableManager get dayMoments =>
      $$DayMomentsTableTableManager(_db, _db.dayMoments);
  $$ChannelMomentLinksTableTableManager get channelMomentLinks =>
      $$ChannelMomentLinksTableTableManager(_db, _db.channelMomentLinks);
  $$MonthCachesTableTableManager get monthCaches =>
      $$MonthCachesTableTableManager(_db, _db.monthCaches);
  $$YearCachesTableTableManager get yearCaches =>
      $$YearCachesTableTableManager(_db, _db.yearCaches);
}
