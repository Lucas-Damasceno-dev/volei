import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';
import 'package:volei/features/turma/turma.dart';
import 'package:volei/ui/share.dart';

import '../../helpers/screen.dart';

class FakeTextSharer implements TextSharer {
  String? lastSharedText;
  int callCount = 0;

  @override
  Future<void> share(String text) async {
    lastSharedText = text;
    callCount++;
  }
}

void main() {
  testScreen(
    'Turma com 2 confirmados semeados: tocar em compartilhar -> texto contém ✅ Confirmados (2 e os 2 nomes',
    (tester) async {
      final fakeSharer = FakeTextSharer();

      await pumpScreen(
        tester,
        const TurmaScreen(),
        overrides: [textSharerProvider.overrideWithValue(fakeSharer)],
        seed: (db) async {
          final turmaRepo = TurmaRepository(db);
          final playerRepo = PlayerRepository(db);
          final attRepo = AttendanceRepository(db);

          await turmaRepo.createTurma(
            TurmasCompanion.insert(
              id: 't1',
              nome: 'Vôlei de Quinta',
              local: const Value('Ginásio'),
              weekday: 4,
              hour: 19,
              minute: const Value(30),
              capacity: const Value(18),
            ),
          );

          await playerRepo.createPlayer(
            PlayersCompanion.insert(
              id: 'p1',
              nome: 'Carlos',
              posicao: 'outside',
              mao: 'destro',
            ),
          );
          await playerRepo.createPlayer(
            PlayersCompanion.insert(
              id: 'p2',
              nome: 'Mariana',
              posicao: 'setter',
              mao: 'destro',
            ),
          );

          final occDate = DateTime(2026, 11, 19, 19, 30);
          await turmaRepo.createOccurrence(
            OccurrencesCompanion.insert(
              id: 'occ1',
              turmaId: 't1',
              data: occDate,
              cancelada: const Value(false),
            ),
          );

          await attRepo.setAttendance(
            AttendanceCompanion.insert(
              id: 'att1',
              occurrenceId: 'occ1',
              playerId: 'p1',
              status: 'confirmed',
              ordem: 1,
            ),
          );
          await attRepo.setAttendance(
            AttendanceCompanion.insert(
              id: 'att2',
              occurrenceId: 'occ1',
              playerId: 'p2',
              status: 'confirmed',
              ordem: 2,
            ),
          );
        },
      );

      final shareFinder = find.byIcon(Icons.share);
      expect(shareFinder, findsOneWidget);
      await tester.tap(shareFinder);
      await settle(tester);

      expect(fakeSharer.callCount, 1);
      final text = fakeSharer.lastSharedText!;
      expect(text, contains('✅ Confirmados (2'));
      expect(text, contains('Carlos'));
      expect(text, contains('Mariana'));
    },
  );
}
