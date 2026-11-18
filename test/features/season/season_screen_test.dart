import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/match/teams.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/season/season_provider.dart';
import 'package:volei/features/season/season_screen.dart';

import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

Future<void> _seed(AppDatabase db) async {
  final players = PlayerRepository(db);
  for (final (id, nome, elo) in [
    ('p-ana', 'Ana', 1320.0),
    ('p-bia', 'Bia', 1250.0),
    ('p-caio', 'Caio', 1180.0),
    ('p-zeca', 'Zeca', 1500.0), // não jogou: fica fora do ranking
  ]) {
    await players.createPlayer(
      PlayersCompanion.insert(
        id: id,
        nome: nome,
        posicao: 'outside',
        mao: 'destro',
        elo: Value(elo),
      ),
    );
  }
  await MatchRepository(db).createMatch(
    MatchesCompanion.insert(
      id: 'm1',
      regras: jsonEncode(MatchRules.pelada15.toJson()),
      times: jsonEncode(
        const MatchTeams(
          homeName: 'Laranja',
          awayName: 'Azul',
          homePlayerIds: ['p-ana', 'p-bia'],
          awayPlayerIds: ['p-caio'],
        ).toJson(),
      ),
      status: MatchStatus.finished,
      createdAt: Value(DateTime(2026, 11, 12)),
    ),
  );
  await MatchEventRepository(db).appendEvents(
    matchId: 'm1',
    events: [
      const RallyWon(
        1,
        Side.home,
        touches: [
          RallyTouchRecord(
            playerId: 'p-bia',
            playerName: 'Bia',
            skill: 'serve',
            quality: '#',
          ),
        ],
      ),
      for (var s = 2; s <= 15; s++) RallyWon(s, Side.home),
    ],
  );
}

void main() {
  final year = seasonYearProvider.overrideWithValue(2026);

  testScreen('sem partidas mostra estado vazio', (tester) async {
    await pumpScreen(tester, const SeasonScreen(), overrides: [year]);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await settle(tester);
    expect(find.text(ptL10n.seasonEmptyTitle.toUpperCase()), findsOneWidget);
  });

  testScreen('ranking por Elo com vitórias e MVP; conquistas por atleta', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const SeasonScreen(),
      seed: _seed,
      overrides: [year],
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await settle(tester);

    expect(find.text(ptL10n.seasonKicker(2026)), findsOneWidget);
    expect(find.text('1320'), findsOneWidget);
    expect(find.text('Zeca'), findsNothing);
    final anaY = tester.getTopLeft(find.text('Ana')).dy;
    final caioY = tester.getTopLeft(find.text('Caio')).dy;
    expect(anaY, lessThan(caioY));
    expect(
      find.text(
        '${ptL10n.seasonRowRecord(1, 1, 100)} · ${ptL10n.seasonRowMvps(1)}',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(ptL10n.seasonTabAchievements));
    await settle(tester);
    // Líder (Ana) por padrão: só a Estreia desbloqueada.
    expect(
      find.text(ptL10n.seasonUnlockedCount(1, 8).toUpperCase()),
      findsOneWidget,
    );

    await tester.tap(find.text('Bia'));
    await settle(tester);
    // Bia: Estreia + MVP.
    expect(
      find.text(ptL10n.seasonUnlockedCount(2, 8).toUpperCase()),
      findsOneWidget,
    );
  });
}
