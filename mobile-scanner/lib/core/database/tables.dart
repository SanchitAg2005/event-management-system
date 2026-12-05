import 'package:drift/drift.dart';

class VolunteersTable extends Table {
  TextColumn get volunteerId => text()();
  TextColumn get name => text()();
  TextColumn get assignedEventId => text()();
  TextColumn get activeDeviceId => text().nullable()();
  TextColumn get token => text().nullable()();

  @override
  Set<Column> get primaryKey => {volunteerId};
}

class AssignedEventsTable extends Table {
  TextColumn get eventId => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get eventType => text().withDefault(const Constant('COMPETITION'))(); // SYSTEM or COMPETITION
  TextColumn get lifecycleState => text().withDefault(const Constant('SCANNING_OPEN'))();
  IntColumn get maxActiveDevices => integer().withDefault(const Constant(1))();
  TextColumn get venue => text().nullable()();
  TextColumn get day => text().nullable()();
  TextColumn get startTime => text().nullable()();
  TextColumn get endTime => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {eventId};
}

class ParticipantsTable extends Table {
  TextColumn get registrationId => text()();
  TextColumn get name => text()();
  TextColumn get college => text()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get gender => text().nullable()();
  TextColumn get course => text().nullable()();
  TextColumn get semester => text().nullable()();
  TextColumn get teamId => text().nullable()();
  BoolColumn get isVerified => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {registrationId};
}

class AttendanceTable extends Table {
  TextColumn get id => text()(); // offlineSyncId (UUID)
  TextColumn get eventId => text()();
  TextColumn get registrationId => text()();
  TextColumn get teamId => text().nullable()();
  TextColumn get scannedBy => text()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get scanMode => text().withDefault(const Constant('ONLINE'))(); // ONLINE or OFFLINE
  DateTimeColumn get scanTime => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING_SYNC'))(); // PENDING_SYNC or SYNCED
  BoolColumn get present => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class WinnersTable extends Table {
  TextColumn get eventId => text()();
  IntColumn get position => integer()(); // 1 = Winner, 2 = Runner-up
  TextColumn get registrationId => text()();
  TextColumn get teamId => text().nullable()();
  TextColumn get declaredBy => text()();
  DateTimeColumn get declaredAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING_SYNC'))();
  TextColumn get remarks => text().nullable()();

  @override
  Set<Column> get primaryKey => {eventId, position, registrationId};
}

class NotificationsTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get message => text()();
  TextColumn get priority => text().withDefault(const Constant('Normal'))(); // Normal, Important, Emergency
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ContactsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text()();
  TextColumn get designation => text()();
  IntColumn get priority => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncQueueTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get queueUuid => text()(); // Safe UUID
  TextColumn get actionType => text()(); // ATTENDANCE or WINNER
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('QUEUED'))(); // QUEUED, UPLOADING, SYNCED, FAILED
}

class DiagnosticsLogsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get level => text()(); // DEBUG, INFO, WARNING, ERROR
  TextColumn get category => text()(); // AUTH, SCANNER, SYNC, API, LIFECYCLE
  TextColumn get message => text()();
  TextColumn get details => text().nullable()();
}

class ScannerMetricsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get registrationId => text()();
  IntColumn get latencyMs => integer()();
  TextColumn get scanStatus => text()(); // SUCCESS, DUPLICATE, INVALID
}
