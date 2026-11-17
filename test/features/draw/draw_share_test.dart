import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/attendance_repository.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/repositories/turma_repository.dart';
import 'package:volei/features/draw/draw.dart';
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

Future<void> _seed12ConfirmedPlayers(AppDatabase db) async {
  final playerRepo = PlayerRepository(db);
  final turmaRepo = TurmaRepository(db);
  final attRepo = AttendanceRepository(db);

  final playersData = [
    ('Bruno', 'Bruno', 'setter', 4.1),
    ('Gui', 'Gui', 'setter', 3.7),
    ('Rafael', 'Rafael', 'opposite', 4.3),
    ('Hugo', 'Hugo', 'opposite', 3.9),
    ('Caio', 'Caio', 'middle', 3.8),
    ('Ícaro', 'Ícaro', 'middle', 4.0),
    ('Diego', 'Diego', 'outside', 3.6),
    ('João', 'João', 'outside', 3.8),
    ('Edu', 'Edu', 'outside', 3.4),
    ('Kauã', 'Kauã', 'outside', 3.5),
    ('Fábio', 'Fábio', 'libero', 3.9),
    ('Léo', 'Léo', 'libero', 3.7),
  ];

  await turmaRepo.createTurma(
    TurmasCompanion.insert(
      id: 't1',
      nome: 'Vôlei de Quinta',
      weekday: 4,
      hour: 19,
    ),
  );

  final occDate = DateTime.now();
  await turmaRepo.createOccurrence(
    OccurrencesCompanion.insert(id: 'occ1', turmaId: 't1', data: occDate),
  );

  for (var i = 0; i < playersData.length; i++) {
    final (id, name, pos, rating) = playersData[i];
    final notasJson = jsonEncode({'set': (rating * 10).round()});
    await playerRepo.createPlayer(
      PlayersCompanion.insert(
        id: id,
        nome: name,
        posicao: pos,
        mao: 'destro',
        elo: Value(rating * 400),
        notas: Value(notasJson),
      ),
    );

    await attRepo.setAttendance(
      AttendanceCompanion.insert(
        id: 'att_$id',
        occurrenceId: 'occ1',
        playerId: id,
        status: 'confirmed',
        ordem: i + 1,
      ),
    );
  }
}

void main() {
  testScreen(
    'Sorteio com 12 confirmados semeados: tocar em compartilhar -> texto começa com 🏐 *Times sorteados* e contém *Time A* e *Time B*',
    (tester) async {
      final fakeSharer = FakeTextSharer();

      await pumpScreen(
        tester,
        const DrawScreen(),
        overrides: [
          textSharerProvider.overrideWithValue(fakeSharer),
          drawAutoTimersProvider.overrideWithValue(false),
        ],
        seed: _seed12ConfirmedPlayers,
      );

      final shareFinder = find.byIcon(Icons.share);
      expect(shareFinder, findsOneWidget);
      await tester.tap(shareFinder);
      await settle(tester);

      expect(fakeSharer.callCount, 1);
      final text = fakeSharer.lastSharedText!;
      expect(text.startsWith('🏐 *Times sorteados*'), isTrue);
      expect(text, contains('*Time A*'));
      expect(text, contains('*Time B*'));
    },
  );
}
