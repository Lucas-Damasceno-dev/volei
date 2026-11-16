import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';

void main() {
  late AppDatabase db;
  late TurmaRepository turmaRepo;
  late PlayerRepository playerRepo;
  late AttendanceRepository attendanceRepo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    turmaRepo = TurmaRepository(db);
    playerRepo = PlayerRepository(db);
    attendanceRepo = AttendanceRepository(db);

    // Setup base turma, ocorrência e jogadores
    await turmaRepo.createTurma(
      TurmasCompanion.insert(id: 't-1', nome: 'Pelada', weekday: 2, hour: 20),
    );

    await turmaRepo.createOccurrence(
      OccurrencesCompanion.insert(
        id: 'occ-1',
        turmaId: 't-1',
        data: DateTime(2026, 11, 17, 20, 0),
      ),
    );

    for (final p in ['p-1', 'p-2', 'p-3']) {
      await playerRepo.createPlayer(
        PlayersCompanion.insert(
          id: p,
          nome: 'Jogador $p',
          posicao: 'any',
          mao: 'right',
        ),
      );
    }
  });

  tearDown(() async {
    await db.close();
  });

  group('AttendanceRepository', () {
    test('registra, lista e remove presenças', () async {
      await attendanceRepo.setAttendance(
        AttendanceCompanion.insert(
          id: 'att-1',
          occurrenceId: 'occ-1',
          playerId: 'p-1',
          status: 'confirmed',
          ordem: 1,
        ),
      );

      await attendanceRepo.setAttendance(
        AttendanceCompanion.insert(
          id: 'att-2',
          occurrenceId: 'occ-1',
          playerId: 'p-2',
          status: 'waiting',
          ordem: 2,
        ),
      );

      final list = await attendanceRepo.getAttendance('occ-1');
      expect(list.length, equals(2));
      expect(list[0].playerId, equals('p-1'));
      expect(list[0].status, equals('confirmed'));
      expect(list[1].playerId, equals('p-2'));
      expect(list[1].status, equals('waiting'));

      await attendanceRepo.removeAttendance(
        occurrenceId: 'occ-1',
        playerId: 'p-1',
      );
      final afterRemove = await attendanceRepo.getAttendance('occ-1');
      expect(afterRemove.length, equals(1));
      expect(afterRemove.first.playerId, equals('p-2'));
    });

    test(
      'buildRoster reconstrói agregado Roster com confirmados e espera',
      () async {
        await attendanceRepo.setAttendance(
          AttendanceCompanion.insert(
            id: 'att-1',
            occurrenceId: 'occ-1',
            playerId: 'p-1',
            status: 'confirmado',
            ordem: 1,
          ),
        );
        await attendanceRepo.setAttendance(
          AttendanceCompanion.insert(
            id: 'att-2',
            occurrenceId: 'occ-1',
            playerId: 'p-2',
            status: 'confirmado',
            ordem: 2,
          ),
        );
        await attendanceRepo.setAttendance(
          AttendanceCompanion.insert(
            id: 'att-3',
            occurrenceId: 'occ-1',
            playerId: 'p-3',
            status: 'espera',
            ordem: 3,
          ),
        );

        final roster = await attendanceRepo.buildRoster(
          occurrenceId: 'occ-1',
          capacity: 2,
          fixedMembers: {'p-1'},
        );

        expect(roster.capacity, equals(2));
        expect(roster.confirmed, equals(['p-1', 'p-2']));
        expect(roster.waiting, equals(['p-3']));
        expect(roster.isFull, isTrue);
        expect(roster.fixedMembers, contains('p-1'));
      },
    );
  });
}
