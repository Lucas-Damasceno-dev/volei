import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('PlayerEntry')
class Players extends Table {
  @override
  String get tableName => 'players';

  TextColumn get id => text()();
  TextColumn get nome => text()();
  TextColumn get apelido => text().withDefault(const Constant(''))();
  TextColumn get posicao => text()();
  TextColumn get mao => text()();
  BoolColumn get convidado => boolean().withDefault(const Constant(false))();
  TextColumn get notas => text().withDefault(const Constant('{}'))();
  RealColumn get elo => real().withDefault(const Constant(1200.0))();
  IntColumn get jogos => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TurmaEntry')
class Turmas extends Table {
  @override
  String get tableName => 'turmas';

  TextColumn get id => text()();
  TextColumn get nome => text()();
  TextColumn get local => text().nullable()();
  IntColumn get weekday => integer()();
  IntColumn get hour => integer()();
  IntColumn get minute => integer().withDefault(const Constant(0))();
  IntColumn get capacity => integer().withDefault(const Constant(18))();
  IntColumn get openHoursBefore => integer().withDefault(const Constant(48))();
  IntColumn get fixedPriorityHours =>
      integer().withDefault(const Constant(24))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OccurrenceEntry')
class Occurrences extends Table {
  @override
  String get tableName => 'occurrences';

  TextColumn get id => text()();
  TextColumn get turmaId => text().references(Turmas, #id)();
  DateTimeColumn get data => dateTime()();
  BoolColumn get cancelada => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AttendanceEntry')
class Attendance extends Table {
  @override
  String get tableName => 'attendance';

  TextColumn get id => text()();
  TextColumn get occurrenceId => text().references(Occurrences, #id)();
  TextColumn get playerId => text().references(Players, #id)();
  TextColumn get status => text()();
  IntColumn get ordem => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {occurrenceId, playerId},
  ];
}

@DataClassName('MatchEntry')
class Matches extends Table {
  @override
  String get tableName => 'matches';

  TextColumn get id => text()();
  TextColumn get regras => text()();
  TextColumn get times => text()();
  TextColumn get status => text()();
  TextColumn get sessionId => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MatchEventEntry')
class MatchEvents extends Table {
  @override
  String get tableName => 'match_events';

  TextColumn get matchId => text().references(Matches, #id)();
  IntColumn get seq => integer()();
  TextColumn get tipo => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {matchId, seq};
}

@DataClassName('DrillEntry')
class Drills extends Table {
  @override
  String get tableName => 'drills';

  TextColumn get id => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get data => text()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FeedbackEntry')
class Feedbacks extends Table {
  @override
  String get tableName => 'feedback';

  TextColumn get id => text()();
  TextColumn get tipo => text()();
  TextColumn get texto => text()();
  TextColumn get anexos => text().withDefault(const Constant('[]'))();
  TextColumn get status => text()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

typedef FeedbackCompanion = FeedbacksCompanion;

@DataClassName('PeladaSessionEntry')
class PeladaSessions extends Table {
  @override
  String get tableName => 'pelada_sessions';

  TextColumn get id => text()();
  TextColumn get occurrenceId => text().nullable()();
  TextColumn get teams => text()();
  TextColumn get bench => text().withDefault(const Constant('[]'))();
  TextColumn get queue => text()();
  IntColumn get gameNumber => integer().withDefault(const Constant(1))();
  TextColumn get status => text()();
  TextColumn get regras => text().withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

typedef PeladaSessionCompanion = PeladaSessionsCompanion;

/// Notificações do app (feed local). Título/corpo saem do `kind` + `payload`
/// (JSON) via l10n; `createdAt` no futuro = lembrete agendado, ainda oculto.
@DataClassName('AppNotificationEntry')
class AppNotifications extends Table {
  @override
  String get tableName => 'app_notifications';

  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get payload => text().withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get read => boolean().withDefault(const Constant(false))();
  BoolColumn get actionDone => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Preferências locais do app (chave/valor em texto).
@DataClassName('AppPreferenceEntry')
class AppPreferences extends Table {
  @override
  String get tableName => 'app_preferences';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Players,
    Turmas,
    Occurrences,
    Attendance,
    Matches,
    MatchEvents,
    Drills,
    Feedbacks,
    PeladaSessions,
    AppNotifications,
    AppPreferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'volei'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(peladaSessions);
      }
      if (from < 3) {
        await m.addColumn(matches, matches.sessionId);
      }
      if (from < 4) {
        await m.createTable(appNotifications);
      }
      if (from < 5) {
        await m.createTable(appPreferences);
      }
    },
  );
}
