import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/rating/rating.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/player_repository.dart';

void main() {
  late AppDatabase db;
  late PlayerRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = PlayerRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('PlayerRepository', () {
    test('CRUD de jogador', () async {
      final ratings = {Skill.serve: 4, Skill.reception: 3, Skill.attack: 5};
      final notasJson = PlayerRepository.encodeRatings(ratings);

      // Create
      await repo.createPlayer(
        PlayersCompanion.insert(
          id: 'p-1',
          nome: 'Lucas Silva',
          apelido: const Value('Lucão'),
          posicao: 'middleBlocker',
          mao: 'right',
          convidado: const Value(false),
          notas: Value(notasJson),
          elo: const Value(1350.0),
          jogos: const Value(15),
        ),
      );

      // Read
      final player = await repo.getPlayer('p-1');
      expect(player, isNotNull);
      expect(player!.nome, equals('Lucas Silva'));
      expect(player.apelido, equals('Lucão'));
      expect(player.posicao, equals('middleBlocker'));
      expect(player.mao, equals('right'));
      expect(player.convidado, isFalse);
      expect(player.elo, equals(1350.0));
      expect(player.jogos, equals(15));

      final parsed = PlayerRepository.parseRatings(player.notas);
      expect(parsed[Skill.serve], equals(4));
      expect(parsed[Skill.reception], equals(3));
      expect(parsed[Skill.attack], equals(5));

      // Update
      await repo.updateEloAndGames(id: 'p-1', newElo: 1375.5, gamesPlayed: 16);
      final updated = await repo.getPlayer('p-1');
      expect(updated!.elo, equals(1375.5));
      expect(updated.jogos, equals(16));

      // List
      final list = await repo.getAllPlayers();
      expect(list.length, equals(1));
      expect(list.first.id, equals('p-1'));

      // Delete
      await repo.deletePlayer('p-1');
      final deleted = await repo.getPlayer('p-1');
      expect(deleted, isNull);
    });

    test('parseRatings lida com json vazio ou corrompido de forma segura', () {
      expect(PlayerRepository.parseRatings(''), isEmpty);
      expect(PlayerRepository.parseRatings('{invalid}'), isEmpty);
      expect(PlayerRepository.parseRatings('{}'), isEmpty);
    });

    test(
      'deletePlayer remove presenças vinculadas em transação sem erro de FK',
      () async {
        await db
            .into(db.turmas)
            .insert(
              TurmasCompanion.insert(
                id: 't-fk',
                nome: 'Quinta',
                weekday: 4,
                hour: 19,
              ),
            );
        await db
            .into(db.occurrences)
            .insert(
              OccurrencesCompanion.insert(
                id: 'occ-fk',
                turmaId: 't-fk',
                data: DateTime(2026, 11, 19),
              ),
            );
        await repo.createPlayer(
          PlayersCompanion.insert(
            id: 'p-fk',
            nome: 'Vinicius',
            posicao: 'setter',
            mao: 'right',
          ),
        );
        await db
            .into(db.attendance)
            .insert(
              AttendanceCompanion.insert(
                id: 'att-fk',
                occurrenceId: 'occ-fk',
                playerId: 'p-fk',
                status: 'confirmed',
                ordem: 1,
              ),
            );

        await repo.deletePlayer('p-fk');
        expect(await repo.getPlayer('p-fk'), isNull);
        final remainingAtt = await db.select(db.attendance).get();
        expect(remainingAtt, isEmpty);
      },
    );
  });
}
