// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VolunteersTableTable extends VolunteersTable
    with TableInfo<$VolunteersTableTable, VolunteersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VolunteersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _volunteerIdMeta =
      const VerificationMeta('volunteerId');
  @override
  late final GeneratedColumn<String> volunteerId = GeneratedColumn<String>(
      'volunteer_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assignedEventIdMeta =
      const VerificationMeta('assignedEventId');
  @override
  late final GeneratedColumn<String> assignedEventId = GeneratedColumn<String>(
      'assigned_event_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _activeDeviceIdMeta =
      const VerificationMeta('activeDeviceId');
  @override
  late final GeneratedColumn<String> activeDeviceId = GeneratedColumn<String>(
      'active_device_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
      'token', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [volunteerId, name, assignedEventId, activeDeviceId, token];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'volunteers_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<VolunteersTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('volunteer_id')) {
      context.handle(
          _volunteerIdMeta,
          volunteerId.isAcceptableOrUnknown(
              data['volunteer_id']!, _volunteerIdMeta));
    } else if (isInserting) {
      context.missing(_volunteerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('assigned_event_id')) {
      context.handle(
          _assignedEventIdMeta,
          assignedEventId.isAcceptableOrUnknown(
              data['assigned_event_id']!, _assignedEventIdMeta));
    } else if (isInserting) {
      context.missing(_assignedEventIdMeta);
    }
    if (data.containsKey('active_device_id')) {
      context.handle(
          _activeDeviceIdMeta,
          activeDeviceId.isAcceptableOrUnknown(
              data['active_device_id']!, _activeDeviceIdMeta));
    }
    if (data.containsKey('token')) {
      context.handle(
          _tokenMeta, token.isAcceptableOrUnknown(data['token']!, _tokenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {volunteerId};
  @override
  VolunteersTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VolunteersTableData(
      volunteerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}volunteer_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      assignedEventId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}assigned_event_id'])!,
      activeDeviceId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}active_device_id']),
      token: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}token']),
    );
  }

  @override
  $VolunteersTableTable createAlias(String alias) {
    return $VolunteersTableTable(attachedDatabase, alias);
  }
}

class VolunteersTableData extends DataClass
    implements Insertable<VolunteersTableData> {
  final String volunteerId;
  final String name;
  final String assignedEventId;
  final String? activeDeviceId;
  final String? token;
  const VolunteersTableData(
      {required this.volunteerId,
      required this.name,
      required this.assignedEventId,
      this.activeDeviceId,
      this.token});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['volunteer_id'] = Variable<String>(volunteerId);
    map['name'] = Variable<String>(name);
    map['assigned_event_id'] = Variable<String>(assignedEventId);
    if (!nullToAbsent || activeDeviceId != null) {
      map['active_device_id'] = Variable<String>(activeDeviceId);
    }
    if (!nullToAbsent || token != null) {
      map['token'] = Variable<String>(token);
    }
    return map;
  }

  VolunteersTableCompanion toCompanion(bool nullToAbsent) {
    return VolunteersTableCompanion(
      volunteerId: Value(volunteerId),
      name: Value(name),
      assignedEventId: Value(assignedEventId),
      activeDeviceId: activeDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeDeviceId),
      token:
          token == null && nullToAbsent ? const Value.absent() : Value(token),
    );
  }

  factory VolunteersTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VolunteersTableData(
      volunteerId: serializer.fromJson<String>(json['volunteerId']),
      name: serializer.fromJson<String>(json['name']),
      assignedEventId: serializer.fromJson<String>(json['assignedEventId']),
      activeDeviceId: serializer.fromJson<String?>(json['activeDeviceId']),
      token: serializer.fromJson<String?>(json['token']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'volunteerId': serializer.toJson<String>(volunteerId),
      'name': serializer.toJson<String>(name),
      'assignedEventId': serializer.toJson<String>(assignedEventId),
      'activeDeviceId': serializer.toJson<String?>(activeDeviceId),
      'token': serializer.toJson<String?>(token),
    };
  }

  VolunteersTableData copyWith(
          {String? volunteerId,
          String? name,
          String? assignedEventId,
          Value<String?> activeDeviceId = const Value.absent(),
          Value<String?> token = const Value.absent()}) =>
      VolunteersTableData(
        volunteerId: volunteerId ?? this.volunteerId,
        name: name ?? this.name,
        assignedEventId: assignedEventId ?? this.assignedEventId,
        activeDeviceId:
            activeDeviceId.present ? activeDeviceId.value : this.activeDeviceId,
        token: token.present ? token.value : this.token,
      );
  VolunteersTableData copyWithCompanion(VolunteersTableCompanion data) {
    return VolunteersTableData(
      volunteerId:
          data.volunteerId.present ? data.volunteerId.value : this.volunteerId,
      name: data.name.present ? data.name.value : this.name,
      assignedEventId: data.assignedEventId.present
          ? data.assignedEventId.value
          : this.assignedEventId,
      activeDeviceId: data.activeDeviceId.present
          ? data.activeDeviceId.value
          : this.activeDeviceId,
      token: data.token.present ? data.token.value : this.token,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VolunteersTableData(')
          ..write('volunteerId: $volunteerId, ')
          ..write('name: $name, ')
          ..write('assignedEventId: $assignedEventId, ')
          ..write('activeDeviceId: $activeDeviceId, ')
          ..write('token: $token')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(volunteerId, name, assignedEventId, activeDeviceId, token);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VolunteersTableData &&
          other.volunteerId == this.volunteerId &&
          other.name == this.name &&
          other.assignedEventId == this.assignedEventId &&
          other.activeDeviceId == this.activeDeviceId &&
          other.token == this.token);
}

class VolunteersTableCompanion extends UpdateCompanion<VolunteersTableData> {
  final Value<String> volunteerId;
  final Value<String> name;
  final Value<String> assignedEventId;
  final Value<String?> activeDeviceId;
  final Value<String?> token;
  final Value<int> rowid;
  const VolunteersTableCompanion({
    this.volunteerId = const Value.absent(),
    this.name = const Value.absent(),
    this.assignedEventId = const Value.absent(),
    this.activeDeviceId = const Value.absent(),
    this.token = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VolunteersTableCompanion.insert({
    required String volunteerId,
    required String name,
    required String assignedEventId,
    this.activeDeviceId = const Value.absent(),
    this.token = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : volunteerId = Value(volunteerId),
        name = Value(name),
        assignedEventId = Value(assignedEventId);
  static Insertable<VolunteersTableData> custom({
    Expression<String>? volunteerId,
    Expression<String>? name,
    Expression<String>? assignedEventId,
    Expression<String>? activeDeviceId,
    Expression<String>? token,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (volunteerId != null) 'volunteer_id': volunteerId,
      if (name != null) 'name': name,
      if (assignedEventId != null) 'assigned_event_id': assignedEventId,
      if (activeDeviceId != null) 'active_device_id': activeDeviceId,
      if (token != null) 'token': token,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VolunteersTableCompanion copyWith(
      {Value<String>? volunteerId,
      Value<String>? name,
      Value<String>? assignedEventId,
      Value<String?>? activeDeviceId,
      Value<String?>? token,
      Value<int>? rowid}) {
    return VolunteersTableCompanion(
      volunteerId: volunteerId ?? this.volunteerId,
      name: name ?? this.name,
      assignedEventId: assignedEventId ?? this.assignedEventId,
      activeDeviceId: activeDeviceId ?? this.activeDeviceId,
      token: token ?? this.token,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (volunteerId.present) {
      map['volunteer_id'] = Variable<String>(volunteerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (assignedEventId.present) {
      map['assigned_event_id'] = Variable<String>(assignedEventId.value);
    }
    if (activeDeviceId.present) {
      map['active_device_id'] = Variable<String>(activeDeviceId.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VolunteersTableCompanion(')
          ..write('volunteerId: $volunteerId, ')
          ..write('name: $name, ')
          ..write('assignedEventId: $assignedEventId, ')
          ..write('activeDeviceId: $activeDeviceId, ')
          ..write('token: $token, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssignedEventsTableTable extends AssignedEventsTable
    with TableInfo<$AssignedEventsTableTable, AssignedEventsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssignedEventsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta =
      const VerificationMeta('eventId');
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
      'event_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _eventTypeMeta =
      const VerificationMeta('eventType');
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
      'event_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('COMPETITION'));
  static const VerificationMeta _lifecycleStateMeta =
      const VerificationMeta('lifecycleState');
  @override
  late final GeneratedColumn<String> lifecycleState = GeneratedColumn<String>(
      'lifecycle_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SCANNING_OPEN'));
  static const VerificationMeta _maxActiveDevicesMeta =
      const VerificationMeta('maxActiveDevices');
  @override
  late final GeneratedColumn<int> maxActiveDevices = GeneratedColumn<int>(
      'max_active_devices', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
      'venue', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
      'day', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _startTimeMeta =
      const VerificationMeta('startTime');
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
      'start_time', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _endTimeMeta =
      const VerificationMeta('endTime');
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
      'end_time', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        eventId,
        name,
        category,
        eventType,
        lifecycleState,
        maxActiveDevices,
        venue,
        day,
        startTime,
        endTime,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assigned_events_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<AssignedEventsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta,
          eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(_eventTypeMeta,
          eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta));
    }
    if (data.containsKey('lifecycle_state')) {
      context.handle(
          _lifecycleStateMeta,
          lifecycleState.isAcceptableOrUnknown(
              data['lifecycle_state']!, _lifecycleStateMeta));
    }
    if (data.containsKey('max_active_devices')) {
      context.handle(
          _maxActiveDevicesMeta,
          maxActiveDevices.isAcceptableOrUnknown(
              data['max_active_devices']!, _maxActiveDevicesMeta));
    }
    if (data.containsKey('venue')) {
      context.handle(
          _venueMeta, venue.isAcceptableOrUnknown(data['venue']!, _venueMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    }
    if (data.containsKey('start_time')) {
      context.handle(_startTimeMeta,
          startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta));
    }
    if (data.containsKey('end_time')) {
      context.handle(_endTimeMeta,
          endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  AssignedEventsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssignedEventsTableData(
      eventId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      eventType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_type'])!,
      lifecycleState: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}lifecycle_state'])!,
      maxActiveDevices: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}max_active_devices'])!,
      venue: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}venue']),
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day']),
      startTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_time']),
      endTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_time']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $AssignedEventsTableTable createAlias(String alias) {
    return $AssignedEventsTableTable(attachedDatabase, alias);
  }
}

class AssignedEventsTableData extends DataClass
    implements Insertable<AssignedEventsTableData> {
  final String eventId;
  final String name;
  final String category;
  final String eventType;
  final String lifecycleState;
  final int maxActiveDevices;
  final String? venue;
  final String? day;
  final String? startTime;
  final String? endTime;
  final DateTime? updatedAt;
  const AssignedEventsTableData(
      {required this.eventId,
      required this.name,
      required this.category,
      required this.eventType,
      required this.lifecycleState,
      required this.maxActiveDevices,
      this.venue,
      this.day,
      this.startTime,
      this.endTime,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['event_type'] = Variable<String>(eventType);
    map['lifecycle_state'] = Variable<String>(lifecycleState);
    map['max_active_devices'] = Variable<int>(maxActiveDevices);
    if (!nullToAbsent || venue != null) {
      map['venue'] = Variable<String>(venue);
    }
    if (!nullToAbsent || day != null) {
      map['day'] = Variable<String>(day);
    }
    if (!nullToAbsent || startTime != null) {
      map['start_time'] = Variable<String>(startTime);
    }
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<String>(endTime);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  AssignedEventsTableCompanion toCompanion(bool nullToAbsent) {
    return AssignedEventsTableCompanion(
      eventId: Value(eventId),
      name: Value(name),
      category: Value(category),
      eventType: Value(eventType),
      lifecycleState: Value(lifecycleState),
      maxActiveDevices: Value(maxActiveDevices),
      venue:
          venue == null && nullToAbsent ? const Value.absent() : Value(venue),
      day: day == null && nullToAbsent ? const Value.absent() : Value(day),
      startTime: startTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory AssignedEventsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssignedEventsTableData(
      eventId: serializer.fromJson<String>(json['eventId']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      eventType: serializer.fromJson<String>(json['eventType']),
      lifecycleState: serializer.fromJson<String>(json['lifecycleState']),
      maxActiveDevices: serializer.fromJson<int>(json['maxActiveDevices']),
      venue: serializer.fromJson<String?>(json['venue']),
      day: serializer.fromJson<String?>(json['day']),
      startTime: serializer.fromJson<String?>(json['startTime']),
      endTime: serializer.fromJson<String?>(json['endTime']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'eventType': serializer.toJson<String>(eventType),
      'lifecycleState': serializer.toJson<String>(lifecycleState),
      'maxActiveDevices': serializer.toJson<int>(maxActiveDevices),
      'venue': serializer.toJson<String?>(venue),
      'day': serializer.toJson<String?>(day),
      'startTime': serializer.toJson<String?>(startTime),
      'endTime': serializer.toJson<String?>(endTime),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  AssignedEventsTableData copyWith(
          {String? eventId,
          String? name,
          String? category,
          String? eventType,
          String? lifecycleState,
          int? maxActiveDevices,
          Value<String?> venue = const Value.absent(),
          Value<String?> day = const Value.absent(),
          Value<String?> startTime = const Value.absent(),
          Value<String?> endTime = const Value.absent(),
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      AssignedEventsTableData(
        eventId: eventId ?? this.eventId,
        name: name ?? this.name,
        category: category ?? this.category,
        eventType: eventType ?? this.eventType,
        lifecycleState: lifecycleState ?? this.lifecycleState,
        maxActiveDevices: maxActiveDevices ?? this.maxActiveDevices,
        venue: venue.present ? venue.value : this.venue,
        day: day.present ? day.value : this.day,
        startTime: startTime.present ? startTime.value : this.startTime,
        endTime: endTime.present ? endTime.value : this.endTime,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  AssignedEventsTableData copyWithCompanion(AssignedEventsTableCompanion data) {
    return AssignedEventsTableData(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      lifecycleState: data.lifecycleState.present
          ? data.lifecycleState.value
          : this.lifecycleState,
      maxActiveDevices: data.maxActiveDevices.present
          ? data.maxActiveDevices.value
          : this.maxActiveDevices,
      venue: data.venue.present ? data.venue.value : this.venue,
      day: data.day.present ? data.day.value : this.day,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssignedEventsTableData(')
          ..write('eventId: $eventId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('eventType: $eventType, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('maxActiveDevices: $maxActiveDevices, ')
          ..write('venue: $venue, ')
          ..write('day: $day, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      eventId,
      name,
      category,
      eventType,
      lifecycleState,
      maxActiveDevices,
      venue,
      day,
      startTime,
      endTime,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssignedEventsTableData &&
          other.eventId == this.eventId &&
          other.name == this.name &&
          other.category == this.category &&
          other.eventType == this.eventType &&
          other.lifecycleState == this.lifecycleState &&
          other.maxActiveDevices == this.maxActiveDevices &&
          other.venue == this.venue &&
          other.day == this.day &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.updatedAt == this.updatedAt);
}

class AssignedEventsTableCompanion
    extends UpdateCompanion<AssignedEventsTableData> {
  final Value<String> eventId;
  final Value<String> name;
  final Value<String> category;
  final Value<String> eventType;
  final Value<String> lifecycleState;
  final Value<int> maxActiveDevices;
  final Value<String?> venue;
  final Value<String?> day;
  final Value<String?> startTime;
  final Value<String?> endTime;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const AssignedEventsTableCompanion({
    this.eventId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.eventType = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.maxActiveDevices = const Value.absent(),
    this.venue = const Value.absent(),
    this.day = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssignedEventsTableCompanion.insert({
    required String eventId,
    required String name,
    required String category,
    this.eventType = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.maxActiveDevices = const Value.absent(),
    this.venue = const Value.absent(),
    this.day = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : eventId = Value(eventId),
        name = Value(name),
        category = Value(category);
  static Insertable<AssignedEventsTableData> custom({
    Expression<String>? eventId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? eventType,
    Expression<String>? lifecycleState,
    Expression<int>? maxActiveDevices,
    Expression<String>? venue,
    Expression<String>? day,
    Expression<String>? startTime,
    Expression<String>? endTime,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (eventType != null) 'event_type': eventType,
      if (lifecycleState != null) 'lifecycle_state': lifecycleState,
      if (maxActiveDevices != null) 'max_active_devices': maxActiveDevices,
      if (venue != null) 'venue': venue,
      if (day != null) 'day': day,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssignedEventsTableCompanion copyWith(
      {Value<String>? eventId,
      Value<String>? name,
      Value<String>? category,
      Value<String>? eventType,
      Value<String>? lifecycleState,
      Value<int>? maxActiveDevices,
      Value<String?>? venue,
      Value<String?>? day,
      Value<String?>? startTime,
      Value<String?>? endTime,
      Value<DateTime?>? updatedAt,
      Value<int>? rowid}) {
    return AssignedEventsTableCompanion(
      eventId: eventId ?? this.eventId,
      name: name ?? this.name,
      category: category ?? this.category,
      eventType: eventType ?? this.eventType,
      lifecycleState: lifecycleState ?? this.lifecycleState,
      maxActiveDevices: maxActiveDevices ?? this.maxActiveDevices,
      venue: venue ?? this.venue,
      day: day ?? this.day,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (lifecycleState.present) {
      map['lifecycle_state'] = Variable<String>(lifecycleState.value);
    }
    if (maxActiveDevices.present) {
      map['max_active_devices'] = Variable<int>(maxActiveDevices.value);
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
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
    return (StringBuffer('AssignedEventsTableCompanion(')
          ..write('eventId: $eventId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('eventType: $eventType, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('maxActiveDevices: $maxActiveDevices, ')
          ..write('venue: $venue, ')
          ..write('day: $day, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParticipantsTableTable extends ParticipantsTable
    with TableInfo<$ParticipantsTableTable, ParticipantsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParticipantsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _registrationIdMeta =
      const VerificationMeta('registrationId');
  @override
  late final GeneratedColumn<String> registrationId = GeneratedColumn<String>(
      'registration_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _collegeMeta =
      const VerificationMeta('college');
  @override
  late final GeneratedColumn<String> college = GeneratedColumn<String>(
      'college', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
      'gender', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _courseMeta = const VerificationMeta('course');
  @override
  late final GeneratedColumn<String> course = GeneratedColumn<String>(
      'course', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _semesterMeta =
      const VerificationMeta('semester');
  @override
  late final GeneratedColumn<String> semester = GeneratedColumn<String>(
      'semester', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<String> teamId = GeneratedColumn<String>(
      'team_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isVerifiedMeta =
      const VerificationMeta('isVerified');
  @override
  late final GeneratedColumn<bool> isVerified = GeneratedColumn<bool>(
      'is_verified', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_verified" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        registrationId,
        name,
        college,
        email,
        phone,
        gender,
        course,
        semester,
        teamId,
        isVerified
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'participants_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<ParticipantsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('registration_id')) {
      context.handle(
          _registrationIdMeta,
          registrationId.isAcceptableOrUnknown(
              data['registration_id']!, _registrationIdMeta));
    } else if (isInserting) {
      context.missing(_registrationIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('college')) {
      context.handle(_collegeMeta,
          college.isAcceptableOrUnknown(data['college']!, _collegeMeta));
    } else if (isInserting) {
      context.missing(_collegeMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta,
          gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    }
    if (data.containsKey('course')) {
      context.handle(_courseMeta,
          course.isAcceptableOrUnknown(data['course']!, _courseMeta));
    }
    if (data.containsKey('semester')) {
      context.handle(_semesterMeta,
          semester.isAcceptableOrUnknown(data['semester']!, _semesterMeta));
    }
    if (data.containsKey('team_id')) {
      context.handle(_teamIdMeta,
          teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta));
    }
    if (data.containsKey('is_verified')) {
      context.handle(
          _isVerifiedMeta,
          isVerified.isAcceptableOrUnknown(
              data['is_verified']!, _isVerifiedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {registrationId};
  @override
  ParticipantsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParticipantsTableData(
      registrationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}registration_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      college: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}college'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      gender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gender']),
      course: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}course']),
      semester: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}semester']),
      teamId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}team_id']),
      isVerified: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_verified'])!,
    );
  }

  @override
  $ParticipantsTableTable createAlias(String alias) {
    return $ParticipantsTableTable(attachedDatabase, alias);
  }
}

class ParticipantsTableData extends DataClass
    implements Insertable<ParticipantsTableData> {
  final String registrationId;
  final String name;
  final String college;
  final String? email;
  final String? phone;
  final String? gender;
  final String? course;
  final String? semester;
  final String? teamId;
  final bool isVerified;
  const ParticipantsTableData(
      {required this.registrationId,
      required this.name,
      required this.college,
      this.email,
      this.phone,
      this.gender,
      this.course,
      this.semester,
      this.teamId,
      required this.isVerified});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['registration_id'] = Variable<String>(registrationId);
    map['name'] = Variable<String>(name);
    map['college'] = Variable<String>(college);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || course != null) {
      map['course'] = Variable<String>(course);
    }
    if (!nullToAbsent || semester != null) {
      map['semester'] = Variable<String>(semester);
    }
    if (!nullToAbsent || teamId != null) {
      map['team_id'] = Variable<String>(teamId);
    }
    map['is_verified'] = Variable<bool>(isVerified);
    return map;
  }

  ParticipantsTableCompanion toCompanion(bool nullToAbsent) {
    return ParticipantsTableCompanion(
      registrationId: Value(registrationId),
      name: Value(name),
      college: Value(college),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      gender:
          gender == null && nullToAbsent ? const Value.absent() : Value(gender),
      course:
          course == null && nullToAbsent ? const Value.absent() : Value(course),
      semester: semester == null && nullToAbsent
          ? const Value.absent()
          : Value(semester),
      teamId:
          teamId == null && nullToAbsent ? const Value.absent() : Value(teamId),
      isVerified: Value(isVerified),
    );
  }

  factory ParticipantsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParticipantsTableData(
      registrationId: serializer.fromJson<String>(json['registrationId']),
      name: serializer.fromJson<String>(json['name']),
      college: serializer.fromJson<String>(json['college']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      gender: serializer.fromJson<String?>(json['gender']),
      course: serializer.fromJson<String?>(json['course']),
      semester: serializer.fromJson<String?>(json['semester']),
      teamId: serializer.fromJson<String?>(json['teamId']),
      isVerified: serializer.fromJson<bool>(json['isVerified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'registrationId': serializer.toJson<String>(registrationId),
      'name': serializer.toJson<String>(name),
      'college': serializer.toJson<String>(college),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'gender': serializer.toJson<String?>(gender),
      'course': serializer.toJson<String?>(course),
      'semester': serializer.toJson<String?>(semester),
      'teamId': serializer.toJson<String?>(teamId),
      'isVerified': serializer.toJson<bool>(isVerified),
    };
  }

  ParticipantsTableData copyWith(
          {String? registrationId,
          String? name,
          String? college,
          Value<String?> email = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> gender = const Value.absent(),
          Value<String?> course = const Value.absent(),
          Value<String?> semester = const Value.absent(),
          Value<String?> teamId = const Value.absent(),
          bool? isVerified}) =>
      ParticipantsTableData(
        registrationId: registrationId ?? this.registrationId,
        name: name ?? this.name,
        college: college ?? this.college,
        email: email.present ? email.value : this.email,
        phone: phone.present ? phone.value : this.phone,
        gender: gender.present ? gender.value : this.gender,
        course: course.present ? course.value : this.course,
        semester: semester.present ? semester.value : this.semester,
        teamId: teamId.present ? teamId.value : this.teamId,
        isVerified: isVerified ?? this.isVerified,
      );
  ParticipantsTableData copyWithCompanion(ParticipantsTableCompanion data) {
    return ParticipantsTableData(
      registrationId: data.registrationId.present
          ? data.registrationId.value
          : this.registrationId,
      name: data.name.present ? data.name.value : this.name,
      college: data.college.present ? data.college.value : this.college,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      gender: data.gender.present ? data.gender.value : this.gender,
      course: data.course.present ? data.course.value : this.course,
      semester: data.semester.present ? data.semester.value : this.semester,
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      isVerified:
          data.isVerified.present ? data.isVerified.value : this.isVerified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParticipantsTableData(')
          ..write('registrationId: $registrationId, ')
          ..write('name: $name, ')
          ..write('college: $college, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('gender: $gender, ')
          ..write('course: $course, ')
          ..write('semester: $semester, ')
          ..write('teamId: $teamId, ')
          ..write('isVerified: $isVerified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(registrationId, name, college, email, phone,
      gender, course, semester, teamId, isVerified);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParticipantsTableData &&
          other.registrationId == this.registrationId &&
          other.name == this.name &&
          other.college == this.college &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.gender == this.gender &&
          other.course == this.course &&
          other.semester == this.semester &&
          other.teamId == this.teamId &&
          other.isVerified == this.isVerified);
}

class ParticipantsTableCompanion
    extends UpdateCompanion<ParticipantsTableData> {
  final Value<String> registrationId;
  final Value<String> name;
  final Value<String> college;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<String?> gender;
  final Value<String?> course;
  final Value<String?> semester;
  final Value<String?> teamId;
  final Value<bool> isVerified;
  final Value<int> rowid;
  const ParticipantsTableCompanion({
    this.registrationId = const Value.absent(),
    this.name = const Value.absent(),
    this.college = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.gender = const Value.absent(),
    this.course = const Value.absent(),
    this.semester = const Value.absent(),
    this.teamId = const Value.absent(),
    this.isVerified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParticipantsTableCompanion.insert({
    required String registrationId,
    required String name,
    required String college,
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.gender = const Value.absent(),
    this.course = const Value.absent(),
    this.semester = const Value.absent(),
    this.teamId = const Value.absent(),
    this.isVerified = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : registrationId = Value(registrationId),
        name = Value(name),
        college = Value(college);
  static Insertable<ParticipantsTableData> custom({
    Expression<String>? registrationId,
    Expression<String>? name,
    Expression<String>? college,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<String>? gender,
    Expression<String>? course,
    Expression<String>? semester,
    Expression<String>? teamId,
    Expression<bool>? isVerified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (registrationId != null) 'registration_id': registrationId,
      if (name != null) 'name': name,
      if (college != null) 'college': college,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (gender != null) 'gender': gender,
      if (course != null) 'course': course,
      if (semester != null) 'semester': semester,
      if (teamId != null) 'team_id': teamId,
      if (isVerified != null) 'is_verified': isVerified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParticipantsTableCompanion copyWith(
      {Value<String>? registrationId,
      Value<String>? name,
      Value<String>? college,
      Value<String?>? email,
      Value<String?>? phone,
      Value<String?>? gender,
      Value<String?>? course,
      Value<String?>? semester,
      Value<String?>? teamId,
      Value<bool>? isVerified,
      Value<int>? rowid}) {
    return ParticipantsTableCompanion(
      registrationId: registrationId ?? this.registrationId,
      name: name ?? this.name,
      college: college ?? this.college,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      course: course ?? this.course,
      semester: semester ?? this.semester,
      teamId: teamId ?? this.teamId,
      isVerified: isVerified ?? this.isVerified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (registrationId.present) {
      map['registration_id'] = Variable<String>(registrationId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (college.present) {
      map['college'] = Variable<String>(college.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (course.present) {
      map['course'] = Variable<String>(course.value);
    }
    if (semester.present) {
      map['semester'] = Variable<String>(semester.value);
    }
    if (teamId.present) {
      map['team_id'] = Variable<String>(teamId.value);
    }
    if (isVerified.present) {
      map['is_verified'] = Variable<bool>(isVerified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParticipantsTableCompanion(')
          ..write('registrationId: $registrationId, ')
          ..write('name: $name, ')
          ..write('college: $college, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('gender: $gender, ')
          ..write('course: $course, ')
          ..write('semester: $semester, ')
          ..write('teamId: $teamId, ')
          ..write('isVerified: $isVerified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceTableTable extends AttendanceTable
    with TableInfo<$AttendanceTableTable, AttendanceTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _eventIdMeta =
      const VerificationMeta('eventId');
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
      'event_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _registrationIdMeta =
      const VerificationMeta('registrationId');
  @override
  late final GeneratedColumn<String> registrationId = GeneratedColumn<String>(
      'registration_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<String> teamId = GeneratedColumn<String>(
      'team_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _scannedByMeta =
      const VerificationMeta('scannedBy');
  @override
  late final GeneratedColumn<String> scannedBy = GeneratedColumn<String>(
      'scanned_by', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _scanModeMeta =
      const VerificationMeta('scanMode');
  @override
  late final GeneratedColumn<String> scanMode = GeneratedColumn<String>(
      'scan_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('ONLINE'));
  static const VerificationMeta _scanTimeMeta =
      const VerificationMeta('scanTime');
  @override
  late final GeneratedColumn<DateTime> scanTime = GeneratedColumn<DateTime>(
      'scan_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING_SYNC'));
  static const VerificationMeta _presentMeta =
      const VerificationMeta('present');
  @override
  late final GeneratedColumn<bool> present = GeneratedColumn<bool>(
      'present', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("present" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        eventId,
        registrationId,
        teamId,
        scannedBy,
        deviceId,
        scanMode,
        scanTime,
        syncStatus,
        present
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<AttendanceTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta,
          eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('registration_id')) {
      context.handle(
          _registrationIdMeta,
          registrationId.isAcceptableOrUnknown(
              data['registration_id']!, _registrationIdMeta));
    } else if (isInserting) {
      context.missing(_registrationIdMeta);
    }
    if (data.containsKey('team_id')) {
      context.handle(_teamIdMeta,
          teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta));
    }
    if (data.containsKey('scanned_by')) {
      context.handle(_scannedByMeta,
          scannedBy.isAcceptableOrUnknown(data['scanned_by']!, _scannedByMeta));
    } else if (isInserting) {
      context.missing(_scannedByMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    }
    if (data.containsKey('scan_mode')) {
      context.handle(_scanModeMeta,
          scanMode.isAcceptableOrUnknown(data['scan_mode']!, _scanModeMeta));
    }
    if (data.containsKey('scan_time')) {
      context.handle(_scanTimeMeta,
          scanTime.isAcceptableOrUnknown(data['scan_time']!, _scanTimeMeta));
    } else if (isInserting) {
      context.missing(_scanTimeMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('present')) {
      context.handle(_presentMeta,
          present.isAcceptableOrUnknown(data['present']!, _presentMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      eventId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      registrationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}registration_id'])!,
      teamId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}team_id']),
      scannedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scanned_by'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id']),
      scanMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scan_mode'])!,
      scanTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}scan_time'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      present: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}present'])!,
    );
  }

  @override
  $AttendanceTableTable createAlias(String alias) {
    return $AttendanceTableTable(attachedDatabase, alias);
  }
}

class AttendanceTableData extends DataClass
    implements Insertable<AttendanceTableData> {
  final String id;
  final String eventId;
  final String registrationId;
  final String? teamId;
  final String scannedBy;
  final String? deviceId;
  final String scanMode;
  final DateTime scanTime;
  final String syncStatus;
  final bool present;
  const AttendanceTableData(
      {required this.id,
      required this.eventId,
      required this.registrationId,
      this.teamId,
      required this.scannedBy,
      this.deviceId,
      required this.scanMode,
      required this.scanTime,
      required this.syncStatus,
      required this.present});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['registration_id'] = Variable<String>(registrationId);
    if (!nullToAbsent || teamId != null) {
      map['team_id'] = Variable<String>(teamId);
    }
    map['scanned_by'] = Variable<String>(scannedBy);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    map['scan_mode'] = Variable<String>(scanMode);
    map['scan_time'] = Variable<DateTime>(scanTime);
    map['sync_status'] = Variable<String>(syncStatus);
    map['present'] = Variable<bool>(present);
    return map;
  }

  AttendanceTableCompanion toCompanion(bool nullToAbsent) {
    return AttendanceTableCompanion(
      id: Value(id),
      eventId: Value(eventId),
      registrationId: Value(registrationId),
      teamId:
          teamId == null && nullToAbsent ? const Value.absent() : Value(teamId),
      scannedBy: Value(scannedBy),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      scanMode: Value(scanMode),
      scanTime: Value(scanTime),
      syncStatus: Value(syncStatus),
      present: Value(present),
    );
  }

  factory AttendanceTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceTableData(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      registrationId: serializer.fromJson<String>(json['registrationId']),
      teamId: serializer.fromJson<String?>(json['teamId']),
      scannedBy: serializer.fromJson<String>(json['scannedBy']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      scanMode: serializer.fromJson<String>(json['scanMode']),
      scanTime: serializer.fromJson<DateTime>(json['scanTime']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      present: serializer.fromJson<bool>(json['present']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'registrationId': serializer.toJson<String>(registrationId),
      'teamId': serializer.toJson<String?>(teamId),
      'scannedBy': serializer.toJson<String>(scannedBy),
      'deviceId': serializer.toJson<String?>(deviceId),
      'scanMode': serializer.toJson<String>(scanMode),
      'scanTime': serializer.toJson<DateTime>(scanTime),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'present': serializer.toJson<bool>(present),
    };
  }

  AttendanceTableData copyWith(
          {String? id,
          String? eventId,
          String? registrationId,
          Value<String?> teamId = const Value.absent(),
          String? scannedBy,
          Value<String?> deviceId = const Value.absent(),
          String? scanMode,
          DateTime? scanTime,
          String? syncStatus,
          bool? present}) =>
      AttendanceTableData(
        id: id ?? this.id,
        eventId: eventId ?? this.eventId,
        registrationId: registrationId ?? this.registrationId,
        teamId: teamId.present ? teamId.value : this.teamId,
        scannedBy: scannedBy ?? this.scannedBy,
        deviceId: deviceId.present ? deviceId.value : this.deviceId,
        scanMode: scanMode ?? this.scanMode,
        scanTime: scanTime ?? this.scanTime,
        syncStatus: syncStatus ?? this.syncStatus,
        present: present ?? this.present,
      );
  AttendanceTableData copyWithCompanion(AttendanceTableCompanion data) {
    return AttendanceTableData(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      registrationId: data.registrationId.present
          ? data.registrationId.value
          : this.registrationId,
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      scannedBy: data.scannedBy.present ? data.scannedBy.value : this.scannedBy,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      scanMode: data.scanMode.present ? data.scanMode.value : this.scanMode,
      scanTime: data.scanTime.present ? data.scanTime.value : this.scanTime,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      present: data.present.present ? data.present.value : this.present,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceTableData(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('registrationId: $registrationId, ')
          ..write('teamId: $teamId, ')
          ..write('scannedBy: $scannedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('scanMode: $scanMode, ')
          ..write('scanTime: $scanTime, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('present: $present')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, eventId, registrationId, teamId,
      scannedBy, deviceId, scanMode, scanTime, syncStatus, present);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceTableData &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.registrationId == this.registrationId &&
          other.teamId == this.teamId &&
          other.scannedBy == this.scannedBy &&
          other.deviceId == this.deviceId &&
          other.scanMode == this.scanMode &&
          other.scanTime == this.scanTime &&
          other.syncStatus == this.syncStatus &&
          other.present == this.present);
}

class AttendanceTableCompanion extends UpdateCompanion<AttendanceTableData> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<String> registrationId;
  final Value<String?> teamId;
  final Value<String> scannedBy;
  final Value<String?> deviceId;
  final Value<String> scanMode;
  final Value<DateTime> scanTime;
  final Value<String> syncStatus;
  final Value<bool> present;
  final Value<int> rowid;
  const AttendanceTableCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.registrationId = const Value.absent(),
    this.teamId = const Value.absent(),
    this.scannedBy = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.scanMode = const Value.absent(),
    this.scanTime = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.present = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceTableCompanion.insert({
    required String id,
    required String eventId,
    required String registrationId,
    this.teamId = const Value.absent(),
    required String scannedBy,
    this.deviceId = const Value.absent(),
    this.scanMode = const Value.absent(),
    required DateTime scanTime,
    this.syncStatus = const Value.absent(),
    this.present = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        eventId = Value(eventId),
        registrationId = Value(registrationId),
        scannedBy = Value(scannedBy),
        scanTime = Value(scanTime);
  static Insertable<AttendanceTableData> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<String>? registrationId,
    Expression<String>? teamId,
    Expression<String>? scannedBy,
    Expression<String>? deviceId,
    Expression<String>? scanMode,
    Expression<DateTime>? scanTime,
    Expression<String>? syncStatus,
    Expression<bool>? present,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (registrationId != null) 'registration_id': registrationId,
      if (teamId != null) 'team_id': teamId,
      if (scannedBy != null) 'scanned_by': scannedBy,
      if (deviceId != null) 'device_id': deviceId,
      if (scanMode != null) 'scan_mode': scanMode,
      if (scanTime != null) 'scan_time': scanTime,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (present != null) 'present': present,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? eventId,
      Value<String>? registrationId,
      Value<String?>? teamId,
      Value<String>? scannedBy,
      Value<String?>? deviceId,
      Value<String>? scanMode,
      Value<DateTime>? scanTime,
      Value<String>? syncStatus,
      Value<bool>? present,
      Value<int>? rowid}) {
    return AttendanceTableCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      registrationId: registrationId ?? this.registrationId,
      teamId: teamId ?? this.teamId,
      scannedBy: scannedBy ?? this.scannedBy,
      deviceId: deviceId ?? this.deviceId,
      scanMode: scanMode ?? this.scanMode,
      scanTime: scanTime ?? this.scanTime,
      syncStatus: syncStatus ?? this.syncStatus,
      present: present ?? this.present,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (registrationId.present) {
      map['registration_id'] = Variable<String>(registrationId.value);
    }
    if (teamId.present) {
      map['team_id'] = Variable<String>(teamId.value);
    }
    if (scannedBy.present) {
      map['scanned_by'] = Variable<String>(scannedBy.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (scanMode.present) {
      map['scan_mode'] = Variable<String>(scanMode.value);
    }
    if (scanTime.present) {
      map['scan_time'] = Variable<DateTime>(scanTime.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (present.present) {
      map['present'] = Variable<bool>(present.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceTableCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('registrationId: $registrationId, ')
          ..write('teamId: $teamId, ')
          ..write('scannedBy: $scannedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('scanMode: $scanMode, ')
          ..write('scanTime: $scanTime, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('present: $present, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WinnersTableTable extends WinnersTable
    with TableInfo<$WinnersTableTable, WinnersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WinnersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta =
      const VerificationMeta('eventId');
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
      'event_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _registrationIdMeta =
      const VerificationMeta('registrationId');
  @override
  late final GeneratedColumn<String> registrationId = GeneratedColumn<String>(
      'registration_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<String> teamId = GeneratedColumn<String>(
      'team_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _declaredByMeta =
      const VerificationMeta('declaredBy');
  @override
  late final GeneratedColumn<String> declaredBy = GeneratedColumn<String>(
      'declared_by', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _declaredAtMeta =
      const VerificationMeta('declaredAt');
  @override
  late final GeneratedColumn<DateTime> declaredAt = GeneratedColumn<DateTime>(
      'declared_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING_SYNC'));
  static const VerificationMeta _remarksMeta =
      const VerificationMeta('remarks');
  @override
  late final GeneratedColumn<String> remarks = GeneratedColumn<String>(
      'remarks', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        eventId,
        position,
        registrationId,
        teamId,
        declaredBy,
        declaredAt,
        syncStatus,
        remarks
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'winners_table';
  @override
  VerificationContext validateIntegrity(Insertable<WinnersTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta,
          eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('registration_id')) {
      context.handle(
          _registrationIdMeta,
          registrationId.isAcceptableOrUnknown(
              data['registration_id']!, _registrationIdMeta));
    } else if (isInserting) {
      context.missing(_registrationIdMeta);
    }
    if (data.containsKey('team_id')) {
      context.handle(_teamIdMeta,
          teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta));
    }
    if (data.containsKey('declared_by')) {
      context.handle(
          _declaredByMeta,
          declaredBy.isAcceptableOrUnknown(
              data['declared_by']!, _declaredByMeta));
    } else if (isInserting) {
      context.missing(_declaredByMeta);
    }
    if (data.containsKey('declared_at')) {
      context.handle(
          _declaredAtMeta,
          declaredAt.isAcceptableOrUnknown(
              data['declared_at']!, _declaredAtMeta));
    } else if (isInserting) {
      context.missing(_declaredAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('remarks')) {
      context.handle(_remarksMeta,
          remarks.isAcceptableOrUnknown(data['remarks']!, _remarksMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, position, registrationId};
  @override
  WinnersTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WinnersTableData(
      eventId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      registrationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}registration_id'])!,
      teamId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}team_id']),
      declaredBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}declared_by'])!,
      declaredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}declared_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      remarks: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remarks']),
    );
  }

  @override
  $WinnersTableTable createAlias(String alias) {
    return $WinnersTableTable(attachedDatabase, alias);
  }
}

class WinnersTableData extends DataClass
    implements Insertable<WinnersTableData> {
  final String eventId;
  final int position;
  final String registrationId;
  final String? teamId;
  final String declaredBy;
  final DateTime declaredAt;
  final String syncStatus;
  final String? remarks;
  const WinnersTableData(
      {required this.eventId,
      required this.position,
      required this.registrationId,
      this.teamId,
      required this.declaredBy,
      required this.declaredAt,
      required this.syncStatus,
      this.remarks});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['position'] = Variable<int>(position);
    map['registration_id'] = Variable<String>(registrationId);
    if (!nullToAbsent || teamId != null) {
      map['team_id'] = Variable<String>(teamId);
    }
    map['declared_by'] = Variable<String>(declaredBy);
    map['declared_at'] = Variable<DateTime>(declaredAt);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || remarks != null) {
      map['remarks'] = Variable<String>(remarks);
    }
    return map;
  }

  WinnersTableCompanion toCompanion(bool nullToAbsent) {
    return WinnersTableCompanion(
      eventId: Value(eventId),
      position: Value(position),
      registrationId: Value(registrationId),
      teamId:
          teamId == null && nullToAbsent ? const Value.absent() : Value(teamId),
      declaredBy: Value(declaredBy),
      declaredAt: Value(declaredAt),
      syncStatus: Value(syncStatus),
      remarks: remarks == null && nullToAbsent
          ? const Value.absent()
          : Value(remarks),
    );
  }

  factory WinnersTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WinnersTableData(
      eventId: serializer.fromJson<String>(json['eventId']),
      position: serializer.fromJson<int>(json['position']),
      registrationId: serializer.fromJson<String>(json['registrationId']),
      teamId: serializer.fromJson<String?>(json['teamId']),
      declaredBy: serializer.fromJson<String>(json['declaredBy']),
      declaredAt: serializer.fromJson<DateTime>(json['declaredAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      remarks: serializer.fromJson<String?>(json['remarks']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'position': serializer.toJson<int>(position),
      'registrationId': serializer.toJson<String>(registrationId),
      'teamId': serializer.toJson<String?>(teamId),
      'declaredBy': serializer.toJson<String>(declaredBy),
      'declaredAt': serializer.toJson<DateTime>(declaredAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'remarks': serializer.toJson<String?>(remarks),
    };
  }

  WinnersTableData copyWith(
          {String? eventId,
          int? position,
          String? registrationId,
          Value<String?> teamId = const Value.absent(),
          String? declaredBy,
          DateTime? declaredAt,
          String? syncStatus,
          Value<String?> remarks = const Value.absent()}) =>
      WinnersTableData(
        eventId: eventId ?? this.eventId,
        position: position ?? this.position,
        registrationId: registrationId ?? this.registrationId,
        teamId: teamId.present ? teamId.value : this.teamId,
        declaredBy: declaredBy ?? this.declaredBy,
        declaredAt: declaredAt ?? this.declaredAt,
        syncStatus: syncStatus ?? this.syncStatus,
        remarks: remarks.present ? remarks.value : this.remarks,
      );
  WinnersTableData copyWithCompanion(WinnersTableCompanion data) {
    return WinnersTableData(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      position: data.position.present ? data.position.value : this.position,
      registrationId: data.registrationId.present
          ? data.registrationId.value
          : this.registrationId,
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      declaredBy:
          data.declaredBy.present ? data.declaredBy.value : this.declaredBy,
      declaredAt:
          data.declaredAt.present ? data.declaredAt.value : this.declaredAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      remarks: data.remarks.present ? data.remarks.value : this.remarks,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WinnersTableData(')
          ..write('eventId: $eventId, ')
          ..write('position: $position, ')
          ..write('registrationId: $registrationId, ')
          ..write('teamId: $teamId, ')
          ..write('declaredBy: $declaredBy, ')
          ..write('declaredAt: $declaredAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('remarks: $remarks')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, position, registrationId, teamId,
      declaredBy, declaredAt, syncStatus, remarks);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WinnersTableData &&
          other.eventId == this.eventId &&
          other.position == this.position &&
          other.registrationId == this.registrationId &&
          other.teamId == this.teamId &&
          other.declaredBy == this.declaredBy &&
          other.declaredAt == this.declaredAt &&
          other.syncStatus == this.syncStatus &&
          other.remarks == this.remarks);
}

class WinnersTableCompanion extends UpdateCompanion<WinnersTableData> {
  final Value<String> eventId;
  final Value<int> position;
  final Value<String> registrationId;
  final Value<String?> teamId;
  final Value<String> declaredBy;
  final Value<DateTime> declaredAt;
  final Value<String> syncStatus;
  final Value<String?> remarks;
  final Value<int> rowid;
  const WinnersTableCompanion({
    this.eventId = const Value.absent(),
    this.position = const Value.absent(),
    this.registrationId = const Value.absent(),
    this.teamId = const Value.absent(),
    this.declaredBy = const Value.absent(),
    this.declaredAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.remarks = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WinnersTableCompanion.insert({
    required String eventId,
    required int position,
    required String registrationId,
    this.teamId = const Value.absent(),
    required String declaredBy,
    required DateTime declaredAt,
    this.syncStatus = const Value.absent(),
    this.remarks = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : eventId = Value(eventId),
        position = Value(position),
        registrationId = Value(registrationId),
        declaredBy = Value(declaredBy),
        declaredAt = Value(declaredAt);
  static Insertable<WinnersTableData> custom({
    Expression<String>? eventId,
    Expression<int>? position,
    Expression<String>? registrationId,
    Expression<String>? teamId,
    Expression<String>? declaredBy,
    Expression<DateTime>? declaredAt,
    Expression<String>? syncStatus,
    Expression<String>? remarks,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (position != null) 'position': position,
      if (registrationId != null) 'registration_id': registrationId,
      if (teamId != null) 'team_id': teamId,
      if (declaredBy != null) 'declared_by': declaredBy,
      if (declaredAt != null) 'declared_at': declaredAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (remarks != null) 'remarks': remarks,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WinnersTableCompanion copyWith(
      {Value<String>? eventId,
      Value<int>? position,
      Value<String>? registrationId,
      Value<String?>? teamId,
      Value<String>? declaredBy,
      Value<DateTime>? declaredAt,
      Value<String>? syncStatus,
      Value<String?>? remarks,
      Value<int>? rowid}) {
    return WinnersTableCompanion(
      eventId: eventId ?? this.eventId,
      position: position ?? this.position,
      registrationId: registrationId ?? this.registrationId,
      teamId: teamId ?? this.teamId,
      declaredBy: declaredBy ?? this.declaredBy,
      declaredAt: declaredAt ?? this.declaredAt,
      syncStatus: syncStatus ?? this.syncStatus,
      remarks: remarks ?? this.remarks,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (registrationId.present) {
      map['registration_id'] = Variable<String>(registrationId.value);
    }
    if (teamId.present) {
      map['team_id'] = Variable<String>(teamId.value);
    }
    if (declaredBy.present) {
      map['declared_by'] = Variable<String>(declaredBy.value);
    }
    if (declaredAt.present) {
      map['declared_at'] = Variable<DateTime>(declaredAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (remarks.present) {
      map['remarks'] = Variable<String>(remarks.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WinnersTableCompanion(')
          ..write('eventId: $eventId, ')
          ..write('position: $position, ')
          ..write('registrationId: $registrationId, ')
          ..write('teamId: $teamId, ')
          ..write('declaredBy: $declaredBy, ')
          ..write('declaredAt: $declaredAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('remarks: $remarks, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTableTable extends NotificationsTable
    with TableInfo<$NotificationsTableTable, NotificationsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageMeta =
      const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
      'message', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
      'priority', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Normal'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
      'expires_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, message, priority, createdAt, expiresAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<NotificationsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta,
          message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      message: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}priority'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at']),
    );
  }

  @override
  $NotificationsTableTable createAlias(String alias) {
    return $NotificationsTableTable(attachedDatabase, alias);
  }
}

class NotificationsTableData extends DataClass
    implements Insertable<NotificationsTableData> {
  final String id;
  final String title;
  final String message;
  final String priority;
  final DateTime createdAt;
  final DateTime? expiresAt;
  const NotificationsTableData(
      {required this.id,
      required this.title,
      required this.message,
      required this.priority,
      required this.createdAt,
      this.expiresAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['priority'] = Variable<String>(priority);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    return map;
  }

  NotificationsTableCompanion toCompanion(bool nullToAbsent) {
    return NotificationsTableCompanion(
      id: Value(id),
      title: Value(title),
      message: Value(message),
      priority: Value(priority),
      createdAt: Value(createdAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
    );
  }

  factory NotificationsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationsTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      priority: serializer.fromJson<String>(json['priority']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'priority': serializer.toJson<String>(priority),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
    };
  }

  NotificationsTableData copyWith(
          {String? id,
          String? title,
          String? message,
          String? priority,
          DateTime? createdAt,
          Value<DateTime?> expiresAt = const Value.absent()}) =>
      NotificationsTableData(
        id: id ?? this.id,
        title: title ?? this.title,
        message: message ?? this.message,
        priority: priority ?? this.priority,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
      );
  NotificationsTableData copyWithCompanion(NotificationsTableCompanion data) {
    return NotificationsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      priority: data.priority.present ? data.priority.value : this.priority,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, message, priority, createdAt, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.message == this.message &&
          other.priority == this.priority &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt);
}

class NotificationsTableCompanion
    extends UpdateCompanion<NotificationsTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> message;
  final Value<String> priority;
  final Value<DateTime> createdAt;
  final Value<DateTime?> expiresAt;
  final Value<int> rowid;
  const NotificationsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.priority = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsTableCompanion.insert({
    required String id,
    required String title,
    required String message,
    this.priority = const Value.absent(),
    required DateTime createdAt,
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        message = Value(message),
        createdAt = Value(createdAt);
  static Insertable<NotificationsTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? message,
    Expression<String>? priority,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (priority != null) 'priority': priority,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? message,
      Value<String>? priority,
      Value<DateTime>? createdAt,
      Value<DateTime?>? expiresAt,
      Value<int>? rowid}) {
    return NotificationsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactsTableTable extends ContactsTable
    with TableInfo<$ContactsTableTable, ContactsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _designationMeta =
      const VerificationMeta('designation');
  @override
  late final GeneratedColumn<String> designation = GeneratedColumn<String>(
      'designation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
      'priority', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, phone, designation, priority];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts_table';
  @override
  VerificationContext validateIntegrity(Insertable<ContactsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('designation')) {
      context.handle(
          _designationMeta,
          designation.isAcceptableOrUnknown(
              data['designation']!, _designationMeta));
    } else if (isInserting) {
      context.missing(_designationMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone'])!,
      designation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}designation'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}priority'])!,
    );
  }

  @override
  $ContactsTableTable createAlias(String alias) {
    return $ContactsTableTable(attachedDatabase, alias);
  }
}

class ContactsTableData extends DataClass
    implements Insertable<ContactsTableData> {
  final String id;
  final String name;
  final String phone;
  final String designation;
  final int priority;
  const ContactsTableData(
      {required this.id,
      required this.name,
      required this.phone,
      required this.designation,
      required this.priority});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['designation'] = Variable<String>(designation);
    map['priority'] = Variable<int>(priority);
    return map;
  }

  ContactsTableCompanion toCompanion(bool nullToAbsent) {
    return ContactsTableCompanion(
      id: Value(id),
      name: Value(name),
      phone: Value(phone),
      designation: Value(designation),
      priority: Value(priority),
    );
  }

  factory ContactsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactsTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      designation: serializer.fromJson<String>(json['designation']),
      priority: serializer.fromJson<int>(json['priority']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'designation': serializer.toJson<String>(designation),
      'priority': serializer.toJson<int>(priority),
    };
  }

  ContactsTableData copyWith(
          {String? id,
          String? name,
          String? phone,
          String? designation,
          int? priority}) =>
      ContactsTableData(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        designation: designation ?? this.designation,
        priority: priority ?? this.priority,
      );
  ContactsTableData copyWithCompanion(ContactsTableCompanion data) {
    return ContactsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      designation:
          data.designation.present ? data.designation.value : this.designation,
      priority: data.priority.present ? data.priority.value : this.priority,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('designation: $designation, ')
          ..write('priority: $priority')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phone, designation, priority);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.designation == this.designation &&
          other.priority == this.priority);
}

class ContactsTableCompanion extends UpdateCompanion<ContactsTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> designation;
  final Value<int> priority;
  final Value<int> rowid;
  const ContactsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.designation = const Value.absent(),
    this.priority = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactsTableCompanion.insert({
    required String id,
    required String name,
    required String phone,
    required String designation,
    this.priority = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        phone = Value(phone),
        designation = Value(designation);
  static Insertable<ContactsTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? designation,
    Expression<int>? priority,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (designation != null) 'designation': designation,
      if (priority != null) 'priority': priority,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? phone,
      Value<String>? designation,
      Value<int>? priority,
      Value<int>? rowid}) {
    return ContactsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      designation: designation ?? this.designation,
      priority: priority ?? this.priority,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (designation.present) {
      map['designation'] = Variable<String>(designation.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('designation: $designation, ')
          ..write('priority: $priority, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTableTable extends SyncQueueTable
    with TableInfo<$SyncQueueTableTable, SyncQueueTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _queueUuidMeta =
      const VerificationMeta('queueUuid');
  @override
  late final GeneratedColumn<String> queueUuid = GeneratedColumn<String>(
      'queue_uuid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionTypeMeta =
      const VerificationMeta('actionType');
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
      'action_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('QUEUED'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, queueUuid, actionType, payloadJson, createdAt, retryCount, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue_table';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('queue_uuid')) {
      context.handle(_queueUuidMeta,
          queueUuid.isAcceptableOrUnknown(data['queue_uuid']!, _queueUuidMeta));
    } else if (isInserting) {
      context.missing(_queueUuidMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
          _actionTypeMeta,
          actionType.isAcceptableOrUnknown(
              data['action_type']!, _actionTypeMeta));
    } else if (isInserting) {
      context.missing(_actionTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      queueUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}queue_uuid'])!,
      actionType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_type'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
    );
  }

  @override
  $SyncQueueTableTable createAlias(String alias) {
    return $SyncQueueTableTable(attachedDatabase, alias);
  }
}

class SyncQueueTableData extends DataClass
    implements Insertable<SyncQueueTableData> {
  final int id;
  final String queueUuid;
  final String actionType;
  final String payloadJson;
  final DateTime createdAt;
  final int retryCount;
  final String status;
  const SyncQueueTableData(
      {required this.id,
      required this.queueUuid,
      required this.actionType,
      required this.payloadJson,
      required this.createdAt,
      required this.retryCount,
      required this.status});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['queue_uuid'] = Variable<String>(queueUuid);
    map['action_type'] = Variable<String>(actionType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    map['status'] = Variable<String>(status);
    return map;
  }

  SyncQueueTableCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueTableCompanion(
      id: Value(id),
      queueUuid: Value(queueUuid),
      actionType: Value(actionType),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
      status: Value(status),
    );
  }

  factory SyncQueueTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueTableData(
      id: serializer.fromJson<int>(json['id']),
      queueUuid: serializer.fromJson<String>(json['queueUuid']),
      actionType: serializer.fromJson<String>(json['actionType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'queueUuid': serializer.toJson<String>(queueUuid),
      'actionType': serializer.toJson<String>(actionType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
      'status': serializer.toJson<String>(status),
    };
  }

  SyncQueueTableData copyWith(
          {int? id,
          String? queueUuid,
          String? actionType,
          String? payloadJson,
          DateTime? createdAt,
          int? retryCount,
          String? status}) =>
      SyncQueueTableData(
        id: id ?? this.id,
        queueUuid: queueUuid ?? this.queueUuid,
        actionType: actionType ?? this.actionType,
        payloadJson: payloadJson ?? this.payloadJson,
        createdAt: createdAt ?? this.createdAt,
        retryCount: retryCount ?? this.retryCount,
        status: status ?? this.status,
      );
  SyncQueueTableData copyWithCompanion(SyncQueueTableCompanion data) {
    return SyncQueueTableData(
      id: data.id.present ? data.id.value : this.id,
      queueUuid: data.queueUuid.present ? data.queueUuid.value : this.queueUuid,
      actionType:
          data.actionType.present ? data.actionType.value : this.actionType,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueTableData(')
          ..write('id: $id, ')
          ..write('queueUuid: $queueUuid, ')
          ..write('actionType: $actionType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, queueUuid, actionType, payloadJson, createdAt, retryCount, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueTableData &&
          other.id == this.id &&
          other.queueUuid == this.queueUuid &&
          other.actionType == this.actionType &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount &&
          other.status == this.status);
}

class SyncQueueTableCompanion extends UpdateCompanion<SyncQueueTableData> {
  final Value<int> id;
  final Value<String> queueUuid;
  final Value<String> actionType;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> retryCount;
  final Value<String> status;
  const SyncQueueTableCompanion({
    this.id = const Value.absent(),
    this.queueUuid = const Value.absent(),
    this.actionType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.status = const Value.absent(),
  });
  SyncQueueTableCompanion.insert({
    this.id = const Value.absent(),
    required String queueUuid,
    required String actionType,
    required String payloadJson,
    required DateTime createdAt,
    this.retryCount = const Value.absent(),
    this.status = const Value.absent(),
  })  : queueUuid = Value(queueUuid),
        actionType = Value(actionType),
        payloadJson = Value(payloadJson),
        createdAt = Value(createdAt);
  static Insertable<SyncQueueTableData> custom({
    Expression<int>? id,
    Expression<String>? queueUuid,
    Expression<String>? actionType,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<int>? retryCount,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (queueUuid != null) 'queue_uuid': queueUuid,
      if (actionType != null) 'action_type': actionType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (status != null) 'status': status,
    });
  }

  SyncQueueTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? queueUuid,
      Value<String>? actionType,
      Value<String>? payloadJson,
      Value<DateTime>? createdAt,
      Value<int>? retryCount,
      Value<String>? status}) {
    return SyncQueueTableCompanion(
      id: id ?? this.id,
      queueUuid: queueUuid ?? this.queueUuid,
      actionType: actionType ?? this.actionType,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (queueUuid.present) {
      map['queue_uuid'] = Variable<String>(queueUuid.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueTableCompanion(')
          ..write('id: $id, ')
          ..write('queueUuid: $queueUuid, ')
          ..write('actionType: $actionType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $DiagnosticsLogsTableTable extends DiagnosticsLogsTable
    with TableInfo<$DiagnosticsLogsTableTable, DiagnosticsLogsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiagnosticsLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
      'level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageMeta =
      const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
      'message', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detailsMeta =
      const VerificationMeta('details');
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
      'details', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, timestamp, level, category, message, details];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diagnostics_logs_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<DiagnosticsLogsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta,
          message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('details')) {
      context.handle(_detailsMeta,
          details.isAcceptableOrUnknown(data['details']!, _detailsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiagnosticsLogsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiagnosticsLogsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      level: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}level'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      message: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message'])!,
      details: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}details']),
    );
  }

  @override
  $DiagnosticsLogsTableTable createAlias(String alias) {
    return $DiagnosticsLogsTableTable(attachedDatabase, alias);
  }
}

class DiagnosticsLogsTableData extends DataClass
    implements Insertable<DiagnosticsLogsTableData> {
  final int id;
  final DateTime timestamp;
  final String level;
  final String category;
  final String message;
  final String? details;
  const DiagnosticsLogsTableData(
      {required this.id,
      required this.timestamp,
      required this.level,
      required this.category,
      required this.message,
      this.details});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['level'] = Variable<String>(level);
    map['category'] = Variable<String>(category);
    map['message'] = Variable<String>(message);
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    return map;
  }

  DiagnosticsLogsTableCompanion toCompanion(bool nullToAbsent) {
    return DiagnosticsLogsTableCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      level: Value(level),
      category: Value(category),
      message: Value(message),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
    );
  }

  factory DiagnosticsLogsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiagnosticsLogsTableData(
      id: serializer.fromJson<int>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      level: serializer.fromJson<String>(json['level']),
      category: serializer.fromJson<String>(json['category']),
      message: serializer.fromJson<String>(json['message']),
      details: serializer.fromJson<String?>(json['details']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'level': serializer.toJson<String>(level),
      'category': serializer.toJson<String>(category),
      'message': serializer.toJson<String>(message),
      'details': serializer.toJson<String?>(details),
    };
  }

  DiagnosticsLogsTableData copyWith(
          {int? id,
          DateTime? timestamp,
          String? level,
          String? category,
          String? message,
          Value<String?> details = const Value.absent()}) =>
      DiagnosticsLogsTableData(
        id: id ?? this.id,
        timestamp: timestamp ?? this.timestamp,
        level: level ?? this.level,
        category: category ?? this.category,
        message: message ?? this.message,
        details: details.present ? details.value : this.details,
      );
  DiagnosticsLogsTableData copyWithCompanion(
      DiagnosticsLogsTableCompanion data) {
    return DiagnosticsLogsTableData(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      level: data.level.present ? data.level.value : this.level,
      category: data.category.present ? data.category.value : this.category,
      message: data.message.present ? data.message.value : this.message,
      details: data.details.present ? data.details.value : this.details,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticsLogsTableData(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('level: $level, ')
          ..write('category: $category, ')
          ..write('message: $message, ')
          ..write('details: $details')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, timestamp, level, category, message, details);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiagnosticsLogsTableData &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.level == this.level &&
          other.category == this.category &&
          other.message == this.message &&
          other.details == this.details);
}

class DiagnosticsLogsTableCompanion
    extends UpdateCompanion<DiagnosticsLogsTableData> {
  final Value<int> id;
  final Value<DateTime> timestamp;
  final Value<String> level;
  final Value<String> category;
  final Value<String> message;
  final Value<String?> details;
  const DiagnosticsLogsTableCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.level = const Value.absent(),
    this.category = const Value.absent(),
    this.message = const Value.absent(),
    this.details = const Value.absent(),
  });
  DiagnosticsLogsTableCompanion.insert({
    this.id = const Value.absent(),
    required DateTime timestamp,
    required String level,
    required String category,
    required String message,
    this.details = const Value.absent(),
  })  : timestamp = Value(timestamp),
        level = Value(level),
        category = Value(category),
        message = Value(message);
  static Insertable<DiagnosticsLogsTableData> custom({
    Expression<int>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? level,
    Expression<String>? category,
    Expression<String>? message,
    Expression<String>? details,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (level != null) 'level': level,
      if (category != null) 'category': category,
      if (message != null) 'message': message,
      if (details != null) 'details': details,
    });
  }

  DiagnosticsLogsTableCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? timestamp,
      Value<String>? level,
      Value<String>? category,
      Value<String>? message,
      Value<String?>? details}) {
    return DiagnosticsLogsTableCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      level: level ?? this.level,
      category: category ?? this.category,
      message: message ?? this.message,
      details: details ?? this.details,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticsLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('level: $level, ')
          ..write('category: $category, ')
          ..write('message: $message, ')
          ..write('details: $details')
          ..write(')'))
        .toString();
  }
}

class $ScannerMetricsTableTable extends ScannerMetricsTable
    with TableInfo<$ScannerMetricsTableTable, ScannerMetricsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScannerMetricsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _registrationIdMeta =
      const VerificationMeta('registrationId');
  @override
  late final GeneratedColumn<String> registrationId = GeneratedColumn<String>(
      'registration_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _latencyMsMeta =
      const VerificationMeta('latencyMs');
  @override
  late final GeneratedColumn<int> latencyMs = GeneratedColumn<int>(
      'latency_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _scanStatusMeta =
      const VerificationMeta('scanStatus');
  @override
  late final GeneratedColumn<String> scanStatus = GeneratedColumn<String>(
      'scan_status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, timestamp, registrationId, latencyMs, scanStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanner_metrics_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<ScannerMetricsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('registration_id')) {
      context.handle(
          _registrationIdMeta,
          registrationId.isAcceptableOrUnknown(
              data['registration_id']!, _registrationIdMeta));
    } else if (isInserting) {
      context.missing(_registrationIdMeta);
    }
    if (data.containsKey('latency_ms')) {
      context.handle(_latencyMsMeta,
          latencyMs.isAcceptableOrUnknown(data['latency_ms']!, _latencyMsMeta));
    } else if (isInserting) {
      context.missing(_latencyMsMeta);
    }
    if (data.containsKey('scan_status')) {
      context.handle(
          _scanStatusMeta,
          scanStatus.isAcceptableOrUnknown(
              data['scan_status']!, _scanStatusMeta));
    } else if (isInserting) {
      context.missing(_scanStatusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScannerMetricsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannerMetricsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      registrationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}registration_id'])!,
      latencyMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}latency_ms'])!,
      scanStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scan_status'])!,
    );
  }

  @override
  $ScannerMetricsTableTable createAlias(String alias) {
    return $ScannerMetricsTableTable(attachedDatabase, alias);
  }
}

class ScannerMetricsTableData extends DataClass
    implements Insertable<ScannerMetricsTableData> {
  final int id;
  final DateTime timestamp;
  final String registrationId;
  final int latencyMs;
  final String scanStatus;
  const ScannerMetricsTableData(
      {required this.id,
      required this.timestamp,
      required this.registrationId,
      required this.latencyMs,
      required this.scanStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['registration_id'] = Variable<String>(registrationId);
    map['latency_ms'] = Variable<int>(latencyMs);
    map['scan_status'] = Variable<String>(scanStatus);
    return map;
  }

  ScannerMetricsTableCompanion toCompanion(bool nullToAbsent) {
    return ScannerMetricsTableCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      registrationId: Value(registrationId),
      latencyMs: Value(latencyMs),
      scanStatus: Value(scanStatus),
    );
  }

  factory ScannerMetricsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannerMetricsTableData(
      id: serializer.fromJson<int>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      registrationId: serializer.fromJson<String>(json['registrationId']),
      latencyMs: serializer.fromJson<int>(json['latencyMs']),
      scanStatus: serializer.fromJson<String>(json['scanStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'registrationId': serializer.toJson<String>(registrationId),
      'latencyMs': serializer.toJson<int>(latencyMs),
      'scanStatus': serializer.toJson<String>(scanStatus),
    };
  }

  ScannerMetricsTableData copyWith(
          {int? id,
          DateTime? timestamp,
          String? registrationId,
          int? latencyMs,
          String? scanStatus}) =>
      ScannerMetricsTableData(
        id: id ?? this.id,
        timestamp: timestamp ?? this.timestamp,
        registrationId: registrationId ?? this.registrationId,
        latencyMs: latencyMs ?? this.latencyMs,
        scanStatus: scanStatus ?? this.scanStatus,
      );
  ScannerMetricsTableData copyWithCompanion(ScannerMetricsTableCompanion data) {
    return ScannerMetricsTableData(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      registrationId: data.registrationId.present
          ? data.registrationId.value
          : this.registrationId,
      latencyMs: data.latencyMs.present ? data.latencyMs.value : this.latencyMs,
      scanStatus:
          data.scanStatus.present ? data.scanStatus.value : this.scanStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannerMetricsTableData(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('registrationId: $registrationId, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('scanStatus: $scanStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, timestamp, registrationId, latencyMs, scanStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannerMetricsTableData &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.registrationId == this.registrationId &&
          other.latencyMs == this.latencyMs &&
          other.scanStatus == this.scanStatus);
}

class ScannerMetricsTableCompanion
    extends UpdateCompanion<ScannerMetricsTableData> {
  final Value<int> id;
  final Value<DateTime> timestamp;
  final Value<String> registrationId;
  final Value<int> latencyMs;
  final Value<String> scanStatus;
  const ScannerMetricsTableCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.registrationId = const Value.absent(),
    this.latencyMs = const Value.absent(),
    this.scanStatus = const Value.absent(),
  });
  ScannerMetricsTableCompanion.insert({
    this.id = const Value.absent(),
    required DateTime timestamp,
    required String registrationId,
    required int latencyMs,
    required String scanStatus,
  })  : timestamp = Value(timestamp),
        registrationId = Value(registrationId),
        latencyMs = Value(latencyMs),
        scanStatus = Value(scanStatus);
  static Insertable<ScannerMetricsTableData> custom({
    Expression<int>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? registrationId,
    Expression<int>? latencyMs,
    Expression<String>? scanStatus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (registrationId != null) 'registration_id': registrationId,
      if (latencyMs != null) 'latency_ms': latencyMs,
      if (scanStatus != null) 'scan_status': scanStatus,
    });
  }

  ScannerMetricsTableCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? timestamp,
      Value<String>? registrationId,
      Value<int>? latencyMs,
      Value<String>? scanStatus}) {
    return ScannerMetricsTableCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      registrationId: registrationId ?? this.registrationId,
      latencyMs: latencyMs ?? this.latencyMs,
      scanStatus: scanStatus ?? this.scanStatus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (registrationId.present) {
      map['registration_id'] = Variable<String>(registrationId.value);
    }
    if (latencyMs.present) {
      map['latency_ms'] = Variable<int>(latencyMs.value);
    }
    if (scanStatus.present) {
      map['scan_status'] = Variable<String>(scanStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannerMetricsTableCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('registrationId: $registrationId, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('scanStatus: $scanStatus')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VolunteersTableTable volunteersTable =
      $VolunteersTableTable(this);
  late final $AssignedEventsTableTable assignedEventsTable =
      $AssignedEventsTableTable(this);
  late final $ParticipantsTableTable participantsTable =
      $ParticipantsTableTable(this);
  late final $AttendanceTableTable attendanceTable =
      $AttendanceTableTable(this);
  late final $WinnersTableTable winnersTable = $WinnersTableTable(this);
  late final $NotificationsTableTable notificationsTable =
      $NotificationsTableTable(this);
  late final $ContactsTableTable contactsTable = $ContactsTableTable(this);
  late final $SyncQueueTableTable syncQueueTable = $SyncQueueTableTable(this);
  late final $DiagnosticsLogsTableTable diagnosticsLogsTable =
      $DiagnosticsLogsTableTable(this);
  late final $ScannerMetricsTableTable scannerMetricsTable =
      $ScannerMetricsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        volunteersTable,
        assignedEventsTable,
        participantsTable,
        attendanceTable,
        winnersTable,
        notificationsTable,
        contactsTable,
        syncQueueTable,
        diagnosticsLogsTable,
        scannerMetricsTable
      ];
}

typedef $$VolunteersTableTableCreateCompanionBuilder = VolunteersTableCompanion
    Function({
  required String volunteerId,
  required String name,
  required String assignedEventId,
  Value<String?> activeDeviceId,
  Value<String?> token,
  Value<int> rowid,
});
typedef $$VolunteersTableTableUpdateCompanionBuilder = VolunteersTableCompanion
    Function({
  Value<String> volunteerId,
  Value<String> name,
  Value<String> assignedEventId,
  Value<String?> activeDeviceId,
  Value<String?> token,
  Value<int> rowid,
});

class $$VolunteersTableTableFilterComposer
    extends Composer<_$AppDatabase, $VolunteersTableTable> {
  $$VolunteersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get volunteerId => $composableBuilder(
      column: $table.volunteerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assignedEventId => $composableBuilder(
      column: $table.assignedEventId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get activeDeviceId => $composableBuilder(
      column: $table.activeDeviceId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get token => $composableBuilder(
      column: $table.token, builder: (column) => ColumnFilters(column));
}

class $$VolunteersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $VolunteersTableTable> {
  $$VolunteersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get volunteerId => $composableBuilder(
      column: $table.volunteerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assignedEventId => $composableBuilder(
      column: $table.assignedEventId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get activeDeviceId => $composableBuilder(
      column: $table.activeDeviceId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get token => $composableBuilder(
      column: $table.token, builder: (column) => ColumnOrderings(column));
}

class $$VolunteersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $VolunteersTableTable> {
  $$VolunteersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get volunteerId => $composableBuilder(
      column: $table.volunteerId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get assignedEventId => $composableBuilder(
      column: $table.assignedEventId, builder: (column) => column);

  GeneratedColumn<String> get activeDeviceId => $composableBuilder(
      column: $table.activeDeviceId, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);
}

class $$VolunteersTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VolunteersTableTable,
    VolunteersTableData,
    $$VolunteersTableTableFilterComposer,
    $$VolunteersTableTableOrderingComposer,
    $$VolunteersTableTableAnnotationComposer,
    $$VolunteersTableTableCreateCompanionBuilder,
    $$VolunteersTableTableUpdateCompanionBuilder,
    (
      VolunteersTableData,
      BaseReferences<_$AppDatabase, $VolunteersTableTable, VolunteersTableData>
    ),
    VolunteersTableData,
    PrefetchHooks Function()> {
  $$VolunteersTableTableTableManager(
      _$AppDatabase db, $VolunteersTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VolunteersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VolunteersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VolunteersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> volunteerId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> assignedEventId = const Value.absent(),
            Value<String?> activeDeviceId = const Value.absent(),
            Value<String?> token = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VolunteersTableCompanion(
            volunteerId: volunteerId,
            name: name,
            assignedEventId: assignedEventId,
            activeDeviceId: activeDeviceId,
            token: token,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String volunteerId,
            required String name,
            required String assignedEventId,
            Value<String?> activeDeviceId = const Value.absent(),
            Value<String?> token = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VolunteersTableCompanion.insert(
            volunteerId: volunteerId,
            name: name,
            assignedEventId: assignedEventId,
            activeDeviceId: activeDeviceId,
            token: token,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$VolunteersTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VolunteersTableTable,
    VolunteersTableData,
    $$VolunteersTableTableFilterComposer,
    $$VolunteersTableTableOrderingComposer,
    $$VolunteersTableTableAnnotationComposer,
    $$VolunteersTableTableCreateCompanionBuilder,
    $$VolunteersTableTableUpdateCompanionBuilder,
    (
      VolunteersTableData,
      BaseReferences<_$AppDatabase, $VolunteersTableTable, VolunteersTableData>
    ),
    VolunteersTableData,
    PrefetchHooks Function()>;
typedef $$AssignedEventsTableTableCreateCompanionBuilder
    = AssignedEventsTableCompanion Function({
  required String eventId,
  required String name,
  required String category,
  Value<String> eventType,
  Value<String> lifecycleState,
  Value<int> maxActiveDevices,
  Value<String?> venue,
  Value<String?> day,
  Value<String?> startTime,
  Value<String?> endTime,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});
typedef $$AssignedEventsTableTableUpdateCompanionBuilder
    = AssignedEventsTableCompanion Function({
  Value<String> eventId,
  Value<String> name,
  Value<String> category,
  Value<String> eventType,
  Value<String> lifecycleState,
  Value<int> maxActiveDevices,
  Value<String?> venue,
  Value<String?> day,
  Value<String?> startTime,
  Value<String?> endTime,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});

class $$AssignedEventsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AssignedEventsTableTable> {
  $$AssignedEventsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eventType => $composableBuilder(
      column: $table.eventType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lifecycleState => $composableBuilder(
      column: $table.lifecycleState,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxActiveDevices => $composableBuilder(
      column: $table.maxActiveDevices,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get venue => $composableBuilder(
      column: $table.venue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AssignedEventsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AssignedEventsTableTable> {
  $$AssignedEventsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eventType => $composableBuilder(
      column: $table.eventType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lifecycleState => $composableBuilder(
      column: $table.lifecycleState,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxActiveDevices => $composableBuilder(
      column: $table.maxActiveDevices,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get venue => $composableBuilder(
      column: $table.venue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AssignedEventsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssignedEventsTableTable> {
  $$AssignedEventsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get lifecycleState => $composableBuilder(
      column: $table.lifecycleState, builder: (column) => column);

  GeneratedColumn<int> get maxActiveDevices => $composableBuilder(
      column: $table.maxActiveDevices, builder: (column) => column);

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AssignedEventsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssignedEventsTableTable,
    AssignedEventsTableData,
    $$AssignedEventsTableTableFilterComposer,
    $$AssignedEventsTableTableOrderingComposer,
    $$AssignedEventsTableTableAnnotationComposer,
    $$AssignedEventsTableTableCreateCompanionBuilder,
    $$AssignedEventsTableTableUpdateCompanionBuilder,
    (
      AssignedEventsTableData,
      BaseReferences<_$AppDatabase, $AssignedEventsTableTable,
          AssignedEventsTableData>
    ),
    AssignedEventsTableData,
    PrefetchHooks Function()> {
  $$AssignedEventsTableTableTableManager(
      _$AppDatabase db, $AssignedEventsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssignedEventsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssignedEventsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssignedEventsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> eventId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> eventType = const Value.absent(),
            Value<String> lifecycleState = const Value.absent(),
            Value<int> maxActiveDevices = const Value.absent(),
            Value<String?> venue = const Value.absent(),
            Value<String?> day = const Value.absent(),
            Value<String?> startTime = const Value.absent(),
            Value<String?> endTime = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssignedEventsTableCompanion(
            eventId: eventId,
            name: name,
            category: category,
            eventType: eventType,
            lifecycleState: lifecycleState,
            maxActiveDevices: maxActiveDevices,
            venue: venue,
            day: day,
            startTime: startTime,
            endTime: endTime,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String eventId,
            required String name,
            required String category,
            Value<String> eventType = const Value.absent(),
            Value<String> lifecycleState = const Value.absent(),
            Value<int> maxActiveDevices = const Value.absent(),
            Value<String?> venue = const Value.absent(),
            Value<String?> day = const Value.absent(),
            Value<String?> startTime = const Value.absent(),
            Value<String?> endTime = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssignedEventsTableCompanion.insert(
            eventId: eventId,
            name: name,
            category: category,
            eventType: eventType,
            lifecycleState: lifecycleState,
            maxActiveDevices: maxActiveDevices,
            venue: venue,
            day: day,
            startTime: startTime,
            endTime: endTime,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AssignedEventsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssignedEventsTableTable,
    AssignedEventsTableData,
    $$AssignedEventsTableTableFilterComposer,
    $$AssignedEventsTableTableOrderingComposer,
    $$AssignedEventsTableTableAnnotationComposer,
    $$AssignedEventsTableTableCreateCompanionBuilder,
    $$AssignedEventsTableTableUpdateCompanionBuilder,
    (
      AssignedEventsTableData,
      BaseReferences<_$AppDatabase, $AssignedEventsTableTable,
          AssignedEventsTableData>
    ),
    AssignedEventsTableData,
    PrefetchHooks Function()>;
typedef $$ParticipantsTableTableCreateCompanionBuilder
    = ParticipantsTableCompanion Function({
  required String registrationId,
  required String name,
  required String college,
  Value<String?> email,
  Value<String?> phone,
  Value<String?> gender,
  Value<String?> course,
  Value<String?> semester,
  Value<String?> teamId,
  Value<bool> isVerified,
  Value<int> rowid,
});
typedef $$ParticipantsTableTableUpdateCompanionBuilder
    = ParticipantsTableCompanion Function({
  Value<String> registrationId,
  Value<String> name,
  Value<String> college,
  Value<String?> email,
  Value<String?> phone,
  Value<String?> gender,
  Value<String?> course,
  Value<String?> semester,
  Value<String?> teamId,
  Value<bool> isVerified,
  Value<int> rowid,
});

class $$ParticipantsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ParticipantsTableTable> {
  $$ParticipantsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get college => $composableBuilder(
      column: $table.college, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get course => $composableBuilder(
      column: $table.course, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get semester => $composableBuilder(
      column: $table.semester, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get teamId => $composableBuilder(
      column: $table.teamId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isVerified => $composableBuilder(
      column: $table.isVerified, builder: (column) => ColumnFilters(column));
}

class $$ParticipantsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ParticipantsTableTable> {
  $$ParticipantsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get college => $composableBuilder(
      column: $table.college, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get course => $composableBuilder(
      column: $table.course, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get semester => $composableBuilder(
      column: $table.semester, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get teamId => $composableBuilder(
      column: $table.teamId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isVerified => $composableBuilder(
      column: $table.isVerified, builder: (column) => ColumnOrderings(column));
}

class $$ParticipantsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParticipantsTableTable> {
  $$ParticipantsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get registrationId => $composableBuilder(
      column: $table.registrationId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get college =>
      $composableBuilder(column: $table.college, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get course =>
      $composableBuilder(column: $table.course, builder: (column) => column);

  GeneratedColumn<String> get semester =>
      $composableBuilder(column: $table.semester, builder: (column) => column);

  GeneratedColumn<String> get teamId =>
      $composableBuilder(column: $table.teamId, builder: (column) => column);

  GeneratedColumn<bool> get isVerified => $composableBuilder(
      column: $table.isVerified, builder: (column) => column);
}

class $$ParticipantsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ParticipantsTableTable,
    ParticipantsTableData,
    $$ParticipantsTableTableFilterComposer,
    $$ParticipantsTableTableOrderingComposer,
    $$ParticipantsTableTableAnnotationComposer,
    $$ParticipantsTableTableCreateCompanionBuilder,
    $$ParticipantsTableTableUpdateCompanionBuilder,
    (
      ParticipantsTableData,
      BaseReferences<_$AppDatabase, $ParticipantsTableTable,
          ParticipantsTableData>
    ),
    ParticipantsTableData,
    PrefetchHooks Function()> {
  $$ParticipantsTableTableTableManager(
      _$AppDatabase db, $ParticipantsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParticipantsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParticipantsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParticipantsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> registrationId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> college = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> gender = const Value.absent(),
            Value<String?> course = const Value.absent(),
            Value<String?> semester = const Value.absent(),
            Value<String?> teamId = const Value.absent(),
            Value<bool> isVerified = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ParticipantsTableCompanion(
            registrationId: registrationId,
            name: name,
            college: college,
            email: email,
            phone: phone,
            gender: gender,
            course: course,
            semester: semester,
            teamId: teamId,
            isVerified: isVerified,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String registrationId,
            required String name,
            required String college,
            Value<String?> email = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> gender = const Value.absent(),
            Value<String?> course = const Value.absent(),
            Value<String?> semester = const Value.absent(),
            Value<String?> teamId = const Value.absent(),
            Value<bool> isVerified = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ParticipantsTableCompanion.insert(
            registrationId: registrationId,
            name: name,
            college: college,
            email: email,
            phone: phone,
            gender: gender,
            course: course,
            semester: semester,
            teamId: teamId,
            isVerified: isVerified,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ParticipantsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ParticipantsTableTable,
    ParticipantsTableData,
    $$ParticipantsTableTableFilterComposer,
    $$ParticipantsTableTableOrderingComposer,
    $$ParticipantsTableTableAnnotationComposer,
    $$ParticipantsTableTableCreateCompanionBuilder,
    $$ParticipantsTableTableUpdateCompanionBuilder,
    (
      ParticipantsTableData,
      BaseReferences<_$AppDatabase, $ParticipantsTableTable,
          ParticipantsTableData>
    ),
    ParticipantsTableData,
    PrefetchHooks Function()>;
typedef $$AttendanceTableTableCreateCompanionBuilder = AttendanceTableCompanion
    Function({
  required String id,
  required String eventId,
  required String registrationId,
  Value<String?> teamId,
  required String scannedBy,
  Value<String?> deviceId,
  Value<String> scanMode,
  required DateTime scanTime,
  Value<String> syncStatus,
  Value<bool> present,
  Value<int> rowid,
});
typedef $$AttendanceTableTableUpdateCompanionBuilder = AttendanceTableCompanion
    Function({
  Value<String> id,
  Value<String> eventId,
  Value<String> registrationId,
  Value<String?> teamId,
  Value<String> scannedBy,
  Value<String?> deviceId,
  Value<String> scanMode,
  Value<DateTime> scanTime,
  Value<String> syncStatus,
  Value<bool> present,
  Value<int> rowid,
});

class $$AttendanceTableTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceTableTable> {
  $$AttendanceTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get teamId => $composableBuilder(
      column: $table.teamId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scannedBy => $composableBuilder(
      column: $table.scannedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scanMode => $composableBuilder(
      column: $table.scanMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get scanTime => $composableBuilder(
      column: $table.scanTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get present => $composableBuilder(
      column: $table.present, builder: (column) => ColumnFilters(column));
}

class $$AttendanceTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceTableTable> {
  $$AttendanceTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get teamId => $composableBuilder(
      column: $table.teamId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scannedBy => $composableBuilder(
      column: $table.scannedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scanMode => $composableBuilder(
      column: $table.scanMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get scanTime => $composableBuilder(
      column: $table.scanTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get present => $composableBuilder(
      column: $table.present, builder: (column) => ColumnOrderings(column));
}

class $$AttendanceTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceTableTable> {
  $$AttendanceTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get registrationId => $composableBuilder(
      column: $table.registrationId, builder: (column) => column);

  GeneratedColumn<String> get teamId =>
      $composableBuilder(column: $table.teamId, builder: (column) => column);

  GeneratedColumn<String> get scannedBy =>
      $composableBuilder(column: $table.scannedBy, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get scanMode =>
      $composableBuilder(column: $table.scanMode, builder: (column) => column);

  GeneratedColumn<DateTime> get scanTime =>
      $composableBuilder(column: $table.scanTime, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<bool> get present =>
      $composableBuilder(column: $table.present, builder: (column) => column);
}

class $$AttendanceTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttendanceTableTable,
    AttendanceTableData,
    $$AttendanceTableTableFilterComposer,
    $$AttendanceTableTableOrderingComposer,
    $$AttendanceTableTableAnnotationComposer,
    $$AttendanceTableTableCreateCompanionBuilder,
    $$AttendanceTableTableUpdateCompanionBuilder,
    (
      AttendanceTableData,
      BaseReferences<_$AppDatabase, $AttendanceTableTable, AttendanceTableData>
    ),
    AttendanceTableData,
    PrefetchHooks Function()> {
  $$AttendanceTableTableTableManager(
      _$AppDatabase db, $AttendanceTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> eventId = const Value.absent(),
            Value<String> registrationId = const Value.absent(),
            Value<String?> teamId = const Value.absent(),
            Value<String> scannedBy = const Value.absent(),
            Value<String?> deviceId = const Value.absent(),
            Value<String> scanMode = const Value.absent(),
            Value<DateTime> scanTime = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<bool> present = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceTableCompanion(
            id: id,
            eventId: eventId,
            registrationId: registrationId,
            teamId: teamId,
            scannedBy: scannedBy,
            deviceId: deviceId,
            scanMode: scanMode,
            scanTime: scanTime,
            syncStatus: syncStatus,
            present: present,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String eventId,
            required String registrationId,
            Value<String?> teamId = const Value.absent(),
            required String scannedBy,
            Value<String?> deviceId = const Value.absent(),
            Value<String> scanMode = const Value.absent(),
            required DateTime scanTime,
            Value<String> syncStatus = const Value.absent(),
            Value<bool> present = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceTableCompanion.insert(
            id: id,
            eventId: eventId,
            registrationId: registrationId,
            teamId: teamId,
            scannedBy: scannedBy,
            deviceId: deviceId,
            scanMode: scanMode,
            scanTime: scanTime,
            syncStatus: syncStatus,
            present: present,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AttendanceTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttendanceTableTable,
    AttendanceTableData,
    $$AttendanceTableTableFilterComposer,
    $$AttendanceTableTableOrderingComposer,
    $$AttendanceTableTableAnnotationComposer,
    $$AttendanceTableTableCreateCompanionBuilder,
    $$AttendanceTableTableUpdateCompanionBuilder,
    (
      AttendanceTableData,
      BaseReferences<_$AppDatabase, $AttendanceTableTable, AttendanceTableData>
    ),
    AttendanceTableData,
    PrefetchHooks Function()>;
typedef $$WinnersTableTableCreateCompanionBuilder = WinnersTableCompanion
    Function({
  required String eventId,
  required int position,
  required String registrationId,
  Value<String?> teamId,
  required String declaredBy,
  required DateTime declaredAt,
  Value<String> syncStatus,
  Value<String?> remarks,
  Value<int> rowid,
});
typedef $$WinnersTableTableUpdateCompanionBuilder = WinnersTableCompanion
    Function({
  Value<String> eventId,
  Value<int> position,
  Value<String> registrationId,
  Value<String?> teamId,
  Value<String> declaredBy,
  Value<DateTime> declaredAt,
  Value<String> syncStatus,
  Value<String?> remarks,
  Value<int> rowid,
});

class $$WinnersTableTableFilterComposer
    extends Composer<_$AppDatabase, $WinnersTableTable> {
  $$WinnersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get teamId => $composableBuilder(
      column: $table.teamId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get declaredBy => $composableBuilder(
      column: $table.declaredBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get declaredAt => $composableBuilder(
      column: $table.declaredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remarks => $composableBuilder(
      column: $table.remarks, builder: (column) => ColumnFilters(column));
}

class $$WinnersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WinnersTableTable> {
  $$WinnersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
      column: $table.eventId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get teamId => $composableBuilder(
      column: $table.teamId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get declaredBy => $composableBuilder(
      column: $table.declaredBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get declaredAt => $composableBuilder(
      column: $table.declaredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remarks => $composableBuilder(
      column: $table.remarks, builder: (column) => ColumnOrderings(column));
}

class $$WinnersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WinnersTableTable> {
  $$WinnersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get registrationId => $composableBuilder(
      column: $table.registrationId, builder: (column) => column);

  GeneratedColumn<String> get teamId =>
      $composableBuilder(column: $table.teamId, builder: (column) => column);

  GeneratedColumn<String> get declaredBy => $composableBuilder(
      column: $table.declaredBy, builder: (column) => column);

  GeneratedColumn<DateTime> get declaredAt => $composableBuilder(
      column: $table.declaredAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<String> get remarks =>
      $composableBuilder(column: $table.remarks, builder: (column) => column);
}

class $$WinnersTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WinnersTableTable,
    WinnersTableData,
    $$WinnersTableTableFilterComposer,
    $$WinnersTableTableOrderingComposer,
    $$WinnersTableTableAnnotationComposer,
    $$WinnersTableTableCreateCompanionBuilder,
    $$WinnersTableTableUpdateCompanionBuilder,
    (
      WinnersTableData,
      BaseReferences<_$AppDatabase, $WinnersTableTable, WinnersTableData>
    ),
    WinnersTableData,
    PrefetchHooks Function()> {
  $$WinnersTableTableTableManager(_$AppDatabase db, $WinnersTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WinnersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WinnersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WinnersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> eventId = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> registrationId = const Value.absent(),
            Value<String?> teamId = const Value.absent(),
            Value<String> declaredBy = const Value.absent(),
            Value<DateTime> declaredAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<String?> remarks = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WinnersTableCompanion(
            eventId: eventId,
            position: position,
            registrationId: registrationId,
            teamId: teamId,
            declaredBy: declaredBy,
            declaredAt: declaredAt,
            syncStatus: syncStatus,
            remarks: remarks,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String eventId,
            required int position,
            required String registrationId,
            Value<String?> teamId = const Value.absent(),
            required String declaredBy,
            required DateTime declaredAt,
            Value<String> syncStatus = const Value.absent(),
            Value<String?> remarks = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WinnersTableCompanion.insert(
            eventId: eventId,
            position: position,
            registrationId: registrationId,
            teamId: teamId,
            declaredBy: declaredBy,
            declaredAt: declaredAt,
            syncStatus: syncStatus,
            remarks: remarks,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WinnersTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WinnersTableTable,
    WinnersTableData,
    $$WinnersTableTableFilterComposer,
    $$WinnersTableTableOrderingComposer,
    $$WinnersTableTableAnnotationComposer,
    $$WinnersTableTableCreateCompanionBuilder,
    $$WinnersTableTableUpdateCompanionBuilder,
    (
      WinnersTableData,
      BaseReferences<_$AppDatabase, $WinnersTableTable, WinnersTableData>
    ),
    WinnersTableData,
    PrefetchHooks Function()>;
typedef $$NotificationsTableTableCreateCompanionBuilder
    = NotificationsTableCompanion Function({
  required String id,
  required String title,
  required String message,
  Value<String> priority,
  required DateTime createdAt,
  Value<DateTime?> expiresAt,
  Value<int> rowid,
});
typedef $$NotificationsTableTableUpdateCompanionBuilder
    = NotificationsTableCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> message,
  Value<String> priority,
  Value<DateTime> createdAt,
  Value<DateTime?> expiresAt,
  Value<int> rowid,
});

class $$NotificationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationsTableTable> {
  $$NotificationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnFilters(column));
}

class $$NotificationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationsTableTable> {
  $$NotificationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnOrderings(column));
}

class $$NotificationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationsTableTable> {
  $$NotificationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$NotificationsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationsTableTable,
    NotificationsTableData,
    $$NotificationsTableTableFilterComposer,
    $$NotificationsTableTableOrderingComposer,
    $$NotificationsTableTableAnnotationComposer,
    $$NotificationsTableTableCreateCompanionBuilder,
    $$NotificationsTableTableUpdateCompanionBuilder,
    (
      NotificationsTableData,
      BaseReferences<_$AppDatabase, $NotificationsTableTable,
          NotificationsTableData>
    ),
    NotificationsTableData,
    PrefetchHooks Function()> {
  $$NotificationsTableTableTableManager(
      _$AppDatabase db, $NotificationsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> message = const Value.absent(),
            Value<String> priority = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsTableCompanion(
            id: id,
            title: title,
            message: message,
            priority: priority,
            createdAt: createdAt,
            expiresAt: expiresAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String message,
            Value<String> priority = const Value.absent(),
            required DateTime createdAt,
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsTableCompanion.insert(
            id: id,
            title: title,
            message: message,
            priority: priority,
            createdAt: createdAt,
            expiresAt: expiresAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NotificationsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NotificationsTableTable,
    NotificationsTableData,
    $$NotificationsTableTableFilterComposer,
    $$NotificationsTableTableOrderingComposer,
    $$NotificationsTableTableAnnotationComposer,
    $$NotificationsTableTableCreateCompanionBuilder,
    $$NotificationsTableTableUpdateCompanionBuilder,
    (
      NotificationsTableData,
      BaseReferences<_$AppDatabase, $NotificationsTableTable,
          NotificationsTableData>
    ),
    NotificationsTableData,
    PrefetchHooks Function()>;
typedef $$ContactsTableTableCreateCompanionBuilder = ContactsTableCompanion
    Function({
  required String id,
  required String name,
  required String phone,
  required String designation,
  Value<int> priority,
  Value<int> rowid,
});
typedef $$ContactsTableTableUpdateCompanionBuilder = ContactsTableCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> phone,
  Value<String> designation,
  Value<int> priority,
  Value<int> rowid,
});

class $$ContactsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ContactsTableTable> {
  $$ContactsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get designation => $composableBuilder(
      column: $table.designation, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));
}

class $$ContactsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactsTableTable> {
  $$ContactsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get designation => $composableBuilder(
      column: $table.designation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));
}

class $$ContactsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactsTableTable> {
  $$ContactsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get designation => $composableBuilder(
      column: $table.designation, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);
}

class $$ContactsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ContactsTableTable,
    ContactsTableData,
    $$ContactsTableTableFilterComposer,
    $$ContactsTableTableOrderingComposer,
    $$ContactsTableTableAnnotationComposer,
    $$ContactsTableTableCreateCompanionBuilder,
    $$ContactsTableTableUpdateCompanionBuilder,
    (
      ContactsTableData,
      BaseReferences<_$AppDatabase, $ContactsTableTable, ContactsTableData>
    ),
    ContactsTableData,
    PrefetchHooks Function()> {
  $$ContactsTableTableTableManager(_$AppDatabase db, $ContactsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> phone = const Value.absent(),
            Value<String> designation = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsTableCompanion(
            id: id,
            name: name,
            phone: phone,
            designation: designation,
            priority: priority,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String phone,
            required String designation,
            Value<int> priority = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsTableCompanion.insert(
            id: id,
            name: name,
            phone: phone,
            designation: designation,
            priority: priority,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ContactsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ContactsTableTable,
    ContactsTableData,
    $$ContactsTableTableFilterComposer,
    $$ContactsTableTableOrderingComposer,
    $$ContactsTableTableAnnotationComposer,
    $$ContactsTableTableCreateCompanionBuilder,
    $$ContactsTableTableUpdateCompanionBuilder,
    (
      ContactsTableData,
      BaseReferences<_$AppDatabase, $ContactsTableTable, ContactsTableData>
    ),
    ContactsTableData,
    PrefetchHooks Function()>;
typedef $$SyncQueueTableTableCreateCompanionBuilder = SyncQueueTableCompanion
    Function({
  Value<int> id,
  required String queueUuid,
  required String actionType,
  required String payloadJson,
  required DateTime createdAt,
  Value<int> retryCount,
  Value<String> status,
});
typedef $$SyncQueueTableTableUpdateCompanionBuilder = SyncQueueTableCompanion
    Function({
  Value<int> id,
  Value<String> queueUuid,
  Value<String> actionType,
  Value<String> payloadJson,
  Value<DateTime> createdAt,
  Value<int> retryCount,
  Value<String> status,
});

class $$SyncQueueTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get queueUuid => $composableBuilder(
      column: $table.queueUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));
}

class $$SyncQueueTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get queueUuid => $composableBuilder(
      column: $table.queueUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));
}

class $$SyncQueueTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get queueUuid =>
      $composableBuilder(column: $table.queueUuid, builder: (column) => column);

  GeneratedColumn<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$SyncQueueTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncQueueTableTable,
    SyncQueueTableData,
    $$SyncQueueTableTableFilterComposer,
    $$SyncQueueTableTableOrderingComposer,
    $$SyncQueueTableTableAnnotationComposer,
    $$SyncQueueTableTableCreateCompanionBuilder,
    $$SyncQueueTableTableUpdateCompanionBuilder,
    (
      SyncQueueTableData,
      BaseReferences<_$AppDatabase, $SyncQueueTableTable, SyncQueueTableData>
    ),
    SyncQueueTableData,
    PrefetchHooks Function()> {
  $$SyncQueueTableTableTableManager(
      _$AppDatabase db, $SyncQueueTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> queueUuid = const Value.absent(),
            Value<String> actionType = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String> status = const Value.absent(),
          }) =>
              SyncQueueTableCompanion(
            id: id,
            queueUuid: queueUuid,
            actionType: actionType,
            payloadJson: payloadJson,
            createdAt: createdAt,
            retryCount: retryCount,
            status: status,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String queueUuid,
            required String actionType,
            required String payloadJson,
            required DateTime createdAt,
            Value<int> retryCount = const Value.absent(),
            Value<String> status = const Value.absent(),
          }) =>
              SyncQueueTableCompanion.insert(
            id: id,
            queueUuid: queueUuid,
            actionType: actionType,
            payloadJson: payloadJson,
            createdAt: createdAt,
            retryCount: retryCount,
            status: status,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncQueueTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncQueueTableTable,
    SyncQueueTableData,
    $$SyncQueueTableTableFilterComposer,
    $$SyncQueueTableTableOrderingComposer,
    $$SyncQueueTableTableAnnotationComposer,
    $$SyncQueueTableTableCreateCompanionBuilder,
    $$SyncQueueTableTableUpdateCompanionBuilder,
    (
      SyncQueueTableData,
      BaseReferences<_$AppDatabase, $SyncQueueTableTable, SyncQueueTableData>
    ),
    SyncQueueTableData,
    PrefetchHooks Function()>;
typedef $$DiagnosticsLogsTableTableCreateCompanionBuilder
    = DiagnosticsLogsTableCompanion Function({
  Value<int> id,
  required DateTime timestamp,
  required String level,
  required String category,
  required String message,
  Value<String?> details,
});
typedef $$DiagnosticsLogsTableTableUpdateCompanionBuilder
    = DiagnosticsLogsTableCompanion Function({
  Value<int> id,
  Value<DateTime> timestamp,
  Value<String> level,
  Value<String> category,
  Value<String> message,
  Value<String?> details,
});

class $$DiagnosticsLogsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DiagnosticsLogsTableTable> {
  $$DiagnosticsLogsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get details => $composableBuilder(
      column: $table.details, builder: (column) => ColumnFilters(column));
}

class $$DiagnosticsLogsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DiagnosticsLogsTableTable> {
  $$DiagnosticsLogsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get details => $composableBuilder(
      column: $table.details, builder: (column) => ColumnOrderings(column));
}

class $$DiagnosticsLogsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiagnosticsLogsTableTable> {
  $$DiagnosticsLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);
}

class $$DiagnosticsLogsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DiagnosticsLogsTableTable,
    DiagnosticsLogsTableData,
    $$DiagnosticsLogsTableTableFilterComposer,
    $$DiagnosticsLogsTableTableOrderingComposer,
    $$DiagnosticsLogsTableTableAnnotationComposer,
    $$DiagnosticsLogsTableTableCreateCompanionBuilder,
    $$DiagnosticsLogsTableTableUpdateCompanionBuilder,
    (
      DiagnosticsLogsTableData,
      BaseReferences<_$AppDatabase, $DiagnosticsLogsTableTable,
          DiagnosticsLogsTableData>
    ),
    DiagnosticsLogsTableData,
    PrefetchHooks Function()> {
  $$DiagnosticsLogsTableTableTableManager(
      _$AppDatabase db, $DiagnosticsLogsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiagnosticsLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiagnosticsLogsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiagnosticsLogsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<String> level = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> message = const Value.absent(),
            Value<String?> details = const Value.absent(),
          }) =>
              DiagnosticsLogsTableCompanion(
            id: id,
            timestamp: timestamp,
            level: level,
            category: category,
            message: message,
            details: details,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime timestamp,
            required String level,
            required String category,
            required String message,
            Value<String?> details = const Value.absent(),
          }) =>
              DiagnosticsLogsTableCompanion.insert(
            id: id,
            timestamp: timestamp,
            level: level,
            category: category,
            message: message,
            details: details,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DiagnosticsLogsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $DiagnosticsLogsTableTable,
        DiagnosticsLogsTableData,
        $$DiagnosticsLogsTableTableFilterComposer,
        $$DiagnosticsLogsTableTableOrderingComposer,
        $$DiagnosticsLogsTableTableAnnotationComposer,
        $$DiagnosticsLogsTableTableCreateCompanionBuilder,
        $$DiagnosticsLogsTableTableUpdateCompanionBuilder,
        (
          DiagnosticsLogsTableData,
          BaseReferences<_$AppDatabase, $DiagnosticsLogsTableTable,
              DiagnosticsLogsTableData>
        ),
        DiagnosticsLogsTableData,
        PrefetchHooks Function()>;
typedef $$ScannerMetricsTableTableCreateCompanionBuilder
    = ScannerMetricsTableCompanion Function({
  Value<int> id,
  required DateTime timestamp,
  required String registrationId,
  required int latencyMs,
  required String scanStatus,
});
typedef $$ScannerMetricsTableTableUpdateCompanionBuilder
    = ScannerMetricsTableCompanion Function({
  Value<int> id,
  Value<DateTime> timestamp,
  Value<String> registrationId,
  Value<int> latencyMs,
  Value<String> scanStatus,
});

class $$ScannerMetricsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ScannerMetricsTableTable> {
  $$ScannerMetricsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get latencyMs => $composableBuilder(
      column: $table.latencyMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scanStatus => $composableBuilder(
      column: $table.scanStatus, builder: (column) => ColumnFilters(column));
}

class $$ScannerMetricsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ScannerMetricsTableTable> {
  $$ScannerMetricsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registrationId => $composableBuilder(
      column: $table.registrationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get latencyMs => $composableBuilder(
      column: $table.latencyMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scanStatus => $composableBuilder(
      column: $table.scanStatus, builder: (column) => ColumnOrderings(column));
}

class $$ScannerMetricsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScannerMetricsTableTable> {
  $$ScannerMetricsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get registrationId => $composableBuilder(
      column: $table.registrationId, builder: (column) => column);

  GeneratedColumn<int> get latencyMs =>
      $composableBuilder(column: $table.latencyMs, builder: (column) => column);

  GeneratedColumn<String> get scanStatus => $composableBuilder(
      column: $table.scanStatus, builder: (column) => column);
}

class $$ScannerMetricsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ScannerMetricsTableTable,
    ScannerMetricsTableData,
    $$ScannerMetricsTableTableFilterComposer,
    $$ScannerMetricsTableTableOrderingComposer,
    $$ScannerMetricsTableTableAnnotationComposer,
    $$ScannerMetricsTableTableCreateCompanionBuilder,
    $$ScannerMetricsTableTableUpdateCompanionBuilder,
    (
      ScannerMetricsTableData,
      BaseReferences<_$AppDatabase, $ScannerMetricsTableTable,
          ScannerMetricsTableData>
    ),
    ScannerMetricsTableData,
    PrefetchHooks Function()> {
  $$ScannerMetricsTableTableTableManager(
      _$AppDatabase db, $ScannerMetricsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScannerMetricsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScannerMetricsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScannerMetricsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<String> registrationId = const Value.absent(),
            Value<int> latencyMs = const Value.absent(),
            Value<String> scanStatus = const Value.absent(),
          }) =>
              ScannerMetricsTableCompanion(
            id: id,
            timestamp: timestamp,
            registrationId: registrationId,
            latencyMs: latencyMs,
            scanStatus: scanStatus,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime timestamp,
            required String registrationId,
            required int latencyMs,
            required String scanStatus,
          }) =>
              ScannerMetricsTableCompanion.insert(
            id: id,
            timestamp: timestamp,
            registrationId: registrationId,
            latencyMs: latencyMs,
            scanStatus: scanStatus,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ScannerMetricsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ScannerMetricsTableTable,
    ScannerMetricsTableData,
    $$ScannerMetricsTableTableFilterComposer,
    $$ScannerMetricsTableTableOrderingComposer,
    $$ScannerMetricsTableTableAnnotationComposer,
    $$ScannerMetricsTableTableCreateCompanionBuilder,
    $$ScannerMetricsTableTableUpdateCompanionBuilder,
    (
      ScannerMetricsTableData,
      BaseReferences<_$AppDatabase, $ScannerMetricsTableTable,
          ScannerMetricsTableData>
    ),
    ScannerMetricsTableData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VolunteersTableTableTableManager get volunteersTable =>
      $$VolunteersTableTableTableManager(_db, _db.volunteersTable);
  $$AssignedEventsTableTableTableManager get assignedEventsTable =>
      $$AssignedEventsTableTableTableManager(_db, _db.assignedEventsTable);
  $$ParticipantsTableTableTableManager get participantsTable =>
      $$ParticipantsTableTableTableManager(_db, _db.participantsTable);
  $$AttendanceTableTableTableManager get attendanceTable =>
      $$AttendanceTableTableTableManager(_db, _db.attendanceTable);
  $$WinnersTableTableTableManager get winnersTable =>
      $$WinnersTableTableTableManager(_db, _db.winnersTable);
  $$NotificationsTableTableTableManager get notificationsTable =>
      $$NotificationsTableTableTableManager(_db, _db.notificationsTable);
  $$ContactsTableTableTableManager get contactsTable =>
      $$ContactsTableTableTableManager(_db, _db.contactsTable);
  $$SyncQueueTableTableTableManager get syncQueueTable =>
      $$SyncQueueTableTableTableManager(_db, _db.syncQueueTable);
  $$DiagnosticsLogsTableTableTableManager get diagnosticsLogsTable =>
      $$DiagnosticsLogsTableTableTableManager(_db, _db.diagnosticsLogsTable);
  $$ScannerMetricsTableTableTableManager get scannerMetricsTable =>
      $$ScannerMetricsTableTableTableManager(_db, _db.scannerMetricsTable);
}
