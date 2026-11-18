import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/queue/pelada_team.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/queue/queue.dart';
import 'package:volei/ui/share.dart';

import '../../helpers/screen.dart';

class FakeTextSharer implements TextSharer {
  String? lastSharedText;

  @override
  Future<void> share(String text) async => lastSharedText = text;
}

void main() {
  testScreen(
    'Sessão com 3 times: compartilhar → texto da fila com o 3º time e seus jogadores',
    (tester) async {
      final fakeSharer = FakeTextSharer();

      await pumpScreen(
        tester,
        const QueueScreen(),
        overrides: [textSharerProvider.overrideWithValue(fakeSharer)],
        seed: (db) async {
          await PlayerRepository(db).createPlayer(
            PlayersCompanion.insert(
              id: 'p3',
              nome: 'Carlos',
              posicao: 'outside',
              mao: 'destro',
            ),
          );
          await PeladaSessionRepository(db).startSession(
            teams: [
              PeladaTeam(id: 'T1', name: 'Time A', playerIds: ['p1']),
              PeladaTeam(id: 'T2', name: 'Time B', playerIds: ['p2']),
              PeladaTeam(id: 'T3', name: 'Time C', playerIds: ['p3']),
            ],
          );
        },
      );

      await tester.tap(find.byIcon(Icons.share));
      await settle(tester);

      expect(fakeSharer.lastSharedText, contains('🔁 *Fila*'));
      expect(fakeSharer.lastSharedText, contains('1º Time C — Carlos'));
    },
  );
}
