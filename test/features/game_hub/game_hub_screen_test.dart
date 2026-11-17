import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/game_hub/game_hub_screen.dart';

import '../../helpers/l10n.dart';
import '../../helpers/screen.dart';

void main() {
  group('GameHubScreen', () {
    testScreen('sem partida ativa exibe Marcar placar e atalhos', (
      tester,
    ) async {
      await pumpScreen(tester, const GameHubScreen());

      expect(find.text(ptL10n.gameHubKicker), findsOneWidget);
      expect(find.text(ptL10n.gameHubMarkScore), findsOneWidget);
      expect(find.text(ptL10n.gameHubManageMatch), findsOneWidget);
      expect(find.text(ptL10n.gameHubQueue), findsOneWidget);
      expect(find.text(ptL10n.gameHubRotation), findsOneWidget);
      expect(find.text(ptL10n.gameHubContinue), findsNothing);
    });

    testScreen('com partida em andamento exibe Continuar e placar', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const GameHubScreen(),
        seed: (db) async {
          final matchRepo = MatchRepository(db);
          final eventRepo = MatchEventRepository(db);

          await matchRepo.createMatch(
            MatchesCompanion.insert(
              id: 'match-live',
              regras: '{}',
              times: '{"home": "Time A", "away": "Time B"}',
              status: 'em_andamento',
            ),
          );

          await eventRepo.appendEvent(
            matchId: 'match-live',
            event: const RallyWon(1, Side.home),
          );
        },
      );

      expect(find.text(ptL10n.gameHubContinue), findsOneWidget);
      expect(
        find.text(ptL10n.gameHubActiveMatch.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text('1 - 0'), findsOneWidget);
      expect(find.text('Time A'), findsOneWidget);
      expect(find.text('Time B'), findsOneWidget);
      expect(find.text(ptL10n.gameHubMarkScore), findsNothing);
    });

    testScreen('tocar em Marcar placar chama callback onScout', (tester) async {
      var scoutCalled = false;
      await pumpScreen(
        tester,
        GameHubScreen(onScout: () => scoutCalled = true),
      );

      await tester.tap(find.text(ptL10n.gameHubMarkScore));
      await settle(tester);

      expect(scoutCalled, isTrue);
    });

    testScreen('tocar em Continuar chama callback onScout', (tester) async {
      var scoutCalled = false;
      await pumpScreen(
        tester,
        GameHubScreen(onScout: () => scoutCalled = true),
        seed: (db) async {
          await MatchRepository(db).createMatch(
            MatchesCompanion.insert(
              id: 'm1',
              regras: '{}',
              times: '{"home": "LARANJA", "away": "AZUL"}',
              status: 'em_andamento',
            ),
          );
        },
      );

      await tester.tap(find.text(ptL10n.gameHubContinue));
      await settle(tester);

      expect(scoutCalled, isTrue);
    });

    testScreen('tocar nos atalhos dispara os callbacks respectivos', (
      tester,
    ) async {
      var manageCalled = false;
      var queueCalled = false;
      var rotationCalled = false;

      await pumpScreen(
        tester,
        GameHubScreen(
          onManageMatch: () => manageCalled = true,
          onQueue: () => queueCalled = true,
          onRotation: () => rotationCalled = true,
        ),
      );

      await tester.tap(find.text(ptL10n.gameHubManageMatch));
      await settle(tester);
      expect(manageCalled, isTrue);

      await tester.tap(find.text(ptL10n.gameHubQueue));
      await settle(tester);
      expect(queueCalled, isTrue);

      await tester.tap(find.text(ptL10n.gameHubRotation));
      await settle(tester);
      expect(rotationCalled, isTrue);
    });
  });
}
