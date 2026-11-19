import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/preferences_repository.dart';

import '../helpers/db.dart';

void main() {
  group('PreferencesRepository', () {
    late AppDatabase db;
    late PreferencesRepository repo;

    setUp(() {
      db = memoryDb();
      repo = PreferencesRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'CRUD completo: get, set, upsert, loadAll, setMany, remove e clearAll',
      () async {
        expect(await repo.get('missing'), isNull);
        expect(await repo.loadAll(), isEmpty);

        await repo.set('theme_pref', 'sun');
        expect(await repo.get('theme_pref'), equals('sun'));

        // Upsert sobrescreve valor existente sem erro de chave duplicada
        await repo.set('theme_pref', 'night');
        expect(await repo.get('theme_pref'), equals('night'));

        await repo.setMany({
          'settings.language': 'en',
          'settings.points_per_set': '21',
        });
        final all = await repo.loadAll();
        expect(
          all,
          equals({
            'theme_pref': 'night',
            'settings.language': 'en',
            'settings.points_per_set': '21',
          }),
        );

        await repo.remove('settings.language');
        expect(await repo.get('settings.language'), isNull);
        expect((await repo.loadAll()).length, equals(2));

        await repo.clearAll();
        expect(await repo.loadAll(), isEmpty);
      },
    );
  });

  group('Migração v4 -> v5', () {
    test(
      'preserva dados existentes da v4 e cria tabela app_preferences',
      () async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final executor = NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
            CREATE TABLE players (
              id TEXT NOT NULL PRIMARY KEY,
              nome TEXT NOT NULL,
              apelido TEXT NOT NULL DEFAULT '',
              posicao TEXT NOT NULL,
              mao TEXT NOT NULL,
              convidado INTEGER NOT NULL DEFAULT 0,
              notas TEXT NOT NULL DEFAULT '{}',
              elo REAL NOT NULL DEFAULT 1200.0,
              jogos INTEGER NOT NULL DEFAULT 0
            );
          ''');
            rawDb.execute('''
            CREATE TABLE turmas (
              id TEXT NOT NULL PRIMARY KEY,
              nome TEXT NOT NULL,
              local TEXT,
              weekday INTEGER NOT NULL,
              hour INTEGER NOT NULL,
              minute INTEGER NOT NULL DEFAULT 0,
              capacity INTEGER NOT NULL DEFAULT 18,
              open_hours_before INTEGER NOT NULL DEFAULT 48,
              fixed_priority_hours INTEGER NOT NULL DEFAULT 24
            );
          ''');
            rawDb.execute('''
            CREATE TABLE occurrences (
              id TEXT NOT NULL PRIMARY KEY,
              turma_id TEXT NOT NULL REFERENCES turmas(id),
              data INTEGER NOT NULL,
              cancelada INTEGER NOT NULL DEFAULT 0
            );
          ''');
            rawDb.execute('''
            CREATE TABLE attendance (
              id TEXT NOT NULL PRIMARY KEY,
              occurrence_id TEXT NOT NULL REFERENCES occurrences(id),
              player_id TEXT NOT NULL REFERENCES players(id),
              status TEXT NOT NULL,
              ordem INTEGER NOT NULL,
              UNIQUE(occurrence_id, player_id)
            );
          ''');
            rawDb.execute('''
            CREATE TABLE matches (
              id TEXT NOT NULL PRIMARY KEY,
              regras TEXT NOT NULL,
              times TEXT NOT NULL,
              status TEXT NOT NULL,
              session_id TEXT,
              created_at INTEGER
            );
          ''');
            rawDb.execute('''
            CREATE TABLE match_events (
              match_id TEXT NOT NULL REFERENCES matches(id),
              seq INTEGER NOT NULL,
              tipo TEXT NOT NULL,
              payload TEXT NOT NULL,
              created_at INTEGER,
              PRIMARY KEY(match_id, seq)
            );
          ''');
            rawDb.execute('''
            CREATE TABLE drills (
              id TEXT NOT NULL PRIMARY KEY,
              title TEXT NOT NULL DEFAULT '',
              data TEXT NOT NULL,
              updated_at INTEGER
            );
          ''');
            rawDb.execute('''
            CREATE TABLE feedback (
              id TEXT NOT NULL PRIMARY KEY,
              tipo TEXT NOT NULL,
              texto TEXT NOT NULL,
              anexos TEXT NOT NULL DEFAULT '[]',
              status TEXT NOT NULL,
              created_at INTEGER
            );
          ''');
            rawDb.execute('''
            CREATE TABLE pelada_sessions (
              id TEXT NOT NULL PRIMARY KEY,
              occurrence_id TEXT,
              teams TEXT NOT NULL,
              bench TEXT NOT NULL DEFAULT '[]',
              queue TEXT NOT NULL,
              game_number INTEGER NOT NULL DEFAULT 1,
              status TEXT NOT NULL,
              regras TEXT NOT NULL DEFAULT '{}',
              created_at INTEGER NOT NULL
            );
          ''');
            rawDb.execute('''
            CREATE TABLE app_notifications (
              id TEXT NOT NULL PRIMARY KEY,
              kind TEXT NOT NULL,
              payload TEXT NOT NULL DEFAULT '{}',
              created_at INTEGER NOT NULL,
              read INTEGER NOT NULL DEFAULT 0,
              action_done INTEGER NOT NULL DEFAULT 0
            );
          ''');
            rawDb.execute('''
            INSERT INTO players (id, nome, apelido, posicao, mao)
            VALUES ('p-v4', 'Jogador Antigo', 'Antigo', 'setter', 'right');
          ''');
            rawDb.execute('PRAGMA user_version = 4;');
          },
        );

        final db = AppDatabase(executor);
        addTearDown(db.close);

        final existing = await PlayerRepository(db).getPlayer('p-v4');
        expect(existing, isNotNull);
        expect(existing!.nome, equals('Jogador Antigo'));

        final prefs = PreferencesRepository(db);
        await prefs.set('onboarding.completed', 'true');
        expect(await prefs.get('onboarding.completed'), equals('true'));

        final versionRows = await db.customSelect('PRAGMA user_version').get();
        expect(versionRows.first.data.values.first, equals(5));
      },
    );
  });
}
