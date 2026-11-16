import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/data.dart';

import 'screen.dart';

class _PlayerCount extends ConsumerWidget {
  const _PlayerCount();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playersProvider);
    return Text(
      players.when(
        data: (p) => 'jogadores: ${p.length}',
        loading: () => 'carregando',
        error: (e, _) => 'erro',
      ),
    );
  }
}

void main() {
  testScreen('pumpScreen: banco vazio mostra 0 jogadores', (tester) async {
    await pumpScreen(tester, const _PlayerCount());
    expect(find.text('jogadores: 0'), findsOneWidget);
  });

  testScreen('pumpScreen: seed aparece e gravação reaparece na tela', (
    tester,
  ) async {
    final db = await pumpScreen(
      tester,
      const _PlayerCount(),
      seed: (db) => PlayerRepository(db).createPlayer(
        PlayersCompanion.insert(
          id: 'p1',
          nome: 'Ana',
          posicao: 'P',
          mao: 'D',
          apelido: const Value('A'),
        ),
      ),
    );
    expect(find.text('jogadores: 1'), findsOneWidget);

    await tester.runAsync(
      () => PlayerRepository(db).createPlayer(
        PlayersCompanion.insert(id: 'p2', nome: 'Bia', posicao: 'L', mao: 'E'),
      ),
    );
    await settle(tester);
    expect(find.text('jogadores: 2'), findsOneWidget);
  });
}
