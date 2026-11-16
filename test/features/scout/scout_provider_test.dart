import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/match_event_repository.dart';
import 'package:volei/data/repositories/match_repository.dart';
import 'package:volei/features/scout/scout.dart';

import '../../helpers/db.dart';

void main() {
  group('ScoutNotifier', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = memoryDb();
      container = ProviderContainer(overrides: [dbOverride(db)]);
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('estado inicial quando banco está vazio (placar 0-0, set 1, sem eventos fake)', () {
      final state = container.read(scoutProvider);

      expect(state.currentSetNumber, 1);
      expect(state.setsHome, 0);
      expect(state.setsAway, 0);
      expect(state.rotationHome, 1);
      expect(state.homeScore, 0);
      expect(state.awayScore, 0);
      expect(state.serveA, isTrue);

      expect(state.mode, ScoutMode.full);
      expect(state.selectedSkill, ScoutSkill.saque);
      expect(state.rallyTouches, isEmpty);
      expect(state.momentum, isEmpty);
      expect(state.rallyLog, isEmpty);
      expect(state.matchEvents, isEmpty);
      expect(state.errorMenuOpen, isFalse);
    });

    test('alterna entre modo Rápido e Rali completo', () {
      final notifier = container.read(scoutProvider.notifier);

      notifier.setMode(ScoutMode.quick);
      expect(container.read(scoutProvider).isQuickMode, isTrue);

      notifier.setMode(ScoutMode.full);
      expect(container.read(scoutProvider).isFullMode, isTrue);
    });

    test('seleciona jogador e fundamento manualmente', () {
      final notifier = container.read(scoutProvider.notifier);

      notifier.selectPlayer(0);
      expect(
        container.read(scoutProvider).selectedPlayer.displayName(),
        'Jogador 1',
      );

      notifier.selectSkill(ScoutSkill.ataque);
      expect(container.read(scoutProvider).selectedSkill, ScoutSkill.ataque);
    });

    test('toque regular continua o rali e direciona para o levantador', () {
      final notifier = container.read(scoutProvider.notifier);

      notifier.selectSkill(ScoutSkill.recepcao);
      notifier.selectPlayer(4); // Jogador 5 (Pt)
      expect(
        container.read(scoutProvider).selectedPlayer.displayName(),
        'Jogador 5',
      );
      expect(container.read(scoutProvider).selectedSkill, ScoutSkill.recepcao);

      // Registra recepção positiva (+)
      notifier.recordTouch(ScoutQuality.good);

      final state = container.read(scoutProvider);
      expect(state.rallyTouches.length, 1);
      expect(state.rallyTouches.first.short, 'Rec + Jogador 5');
      expect(state.selectedSkill, ScoutSkill.levantamento);
      // Deve ter selecionado o levantador automaticamente
      expect(state.selectedPlayer.displayName(), 'Jogador 1');
      expect(state.selectedPlayer.isSetter, isTrue);
    });

    test('ponto direto (#) em ataque encerra o rali com vitória do Time A e grava no banco Drift', () async {
      final notifier = container.read(scoutProvider.notifier);

      // Simula: Recepção Jogador 5 -> Levantamento Jogador 1 -> Ataque Jogador 4 com ponto (#)
      notifier.selectSkill(ScoutSkill.recepcao);
      notifier.selectPlayer(4); // Jogador 5
      notifier.recordTouch(ScoutQuality.good); // Rec + Jogador 5
      notifier.recordTouch(
        ScoutQuality.point,
      ); // Lev # Jogador 1 -> vai pra Ataque
      notifier.selectPlayer(3); // Jogador 4
      notifier.recordTouch(ScoutQuality.point); // Ata # Jogador 4

      // Aguarda persistência assíncrona
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(scoutProvider);
      expect(state.homeScore, 1);
      expect(state.awayScore, 0);
      expect(state.serveA, isTrue);
      expect(state.selectedSkill, ScoutSkill.saque);
      expect(state.rallyTouches, isEmpty);
      expect(state.rallyLog.first.winner, 'A');
      expect(
        state.rallyLog.first.text,
        contains('Rec + Jogador 5 → Lev # Jogador 1 → Ata # Jogador 4 · ponto'),
      );
      expect(state.momentum.last, 'A');

      // Verifica criação no Drift
      final match = await db.select(db.matches).getSingleOrNull();
      expect(match, isNotNull);
      expect(match!.status, equals('em_andamento'));

      final events = await db.select(db.matchEvents).get();
      expect(events.length, 1);
      expect(events.first.tipo, 'rally_won');
    });

    test(
      'toque de erro (=) encerra o rali com ponto do adversário (B)',
      () async {
        final notifier = container.read(scoutProvider.notifier);

        notifier.selectSkill(ScoutSkill.recepcao);
        notifier.selectPlayer(4);
        notifier.recordTouch(ScoutQuality.error); // Rec = Jogador 5

        await Future<void>.delayed(const Duration(milliseconds: 50));

        final state = container.read(scoutProvider);
        expect(state.homeScore, 0);
        expect(state.awayScore, 1);
        expect(state.serveA, isFalse);
        expect(state.rallyTouches, isEmpty);
        expect(state.rallyLog.first.winner, 'B');
        expect(state.rallyLog.first.text, 'Rec = Jogador 5 · erro');
        expect(state.momentum.last, 'B');
      },
    );

    test(
      'botões diretos de encerramento de rali gravam e atualizam placar',
      () async {
        final notifier = container.read(scoutProvider.notifier);

        // PONTO NOSSO
        notifier.recordOurPoint();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        var state = container.read(scoutProvider);
        expect(state.homeScore, 1);
        expect(state.awayScore, 0);
        expect(state.serveA, isTrue);

        // PONTO DELES
        notifier.recordOppPoint();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        state = container.read(scoutProvider);
        expect(state.homeScore, 1);
        expect(state.awayScore, 1);
        expect(state.serveA, isFalse);

        // ERRO DELES
        notifier.recordOppError();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        state = container.read(scoutProvider);
        expect(state.homeScore, 2);
        expect(state.awayScore, 1);
        expect(state.rallyLog.first.text, 'erro do Azul');

        // ERRO NOSSO com tipo
        notifier.toggleErrorMenu();
        expect(container.read(scoutProvider).errorMenuOpen, isTrue);

        notifier.selectPlayer(4);
        notifier.recordOurError('Rede');
        await Future<void>.delayed(const Duration(milliseconds: 30));
        state = container.read(scoutProvider);
        expect(state.errorMenuOpen, isFalse);
        expect(state.homeScore, 2);
        expect(state.awayScore, 2);
        expect(state.rallyLog.first.text, 'erro nosso: rede (Jogador 5)');
      },
    );

    test('desfazer (UndoLast) reverte o placar e grava evento de desfazer no banco', () async {
      final notifier = container.read(scoutProvider.notifier);

      notifier.recordOurPoint();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(container.read(scoutProvider).homeScore, 1);

      await notifier.undo();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final revertedState = container.read(scoutProvider);
      expect(revertedState.homeScore, 0);
      expect(revertedState.awayScore, 0);

      final events = await db.select(db.matchEvents).get();
      expect(events.length, 2);
      expect(events.last.tipo, 'undo_last');
    });

    test(
      'carrega partida em andamento e eventos pré-existentes do banco Drift',
      () async {
        final matchRepo = MatchRepository(db);
        final eventRepo = MatchEventRepository(db);

        await matchRepo.createMatch(
          MatchesCompanion.insert(
            id: 'pre-match',
            regras: '{}',
            times: '{"home": "Time 1", "away": "Time 2"}',
            status: 'em_andamento',
          ),
        );

        await eventRepo.appendEvents(
          matchId: 'pre-match',
          events: const [
            RallyWon(1, Side.home),
            RallyWon(2, Side.home),
            RallyWon(3, Side.away),
          ],
        );

        final newContainer = ProviderContainer(overrides: [dbOverride(db)]);
        addTearDown(newContainer.dispose);

        final sub1 = newContainer.listen(activeMatchProvider, (_, _) {});
        addTearDown(sub1.close);
        final sub2 = newContainer.listen(
          matchEventsStreamProvider('pre-match'),
          (_, _) {},
        );
        addTearDown(sub2.close);
        final sub3 = newContainer.listen(scoutProvider, (_, _) {});
        addTearDown(sub3.close);

        await newContainer.read(activeMatchProvider.future);
        await newContainer.read(matchEventsStreamProvider('pre-match').future);

        final state = newContainer.read(scoutProvider);
        expect(state.homeScore, 2);
        expect(state.awayScore, 1);
        expect(state.matchEvents.length, 3);
        expect(state.teamAName, 'Time 1');
        expect(state.teamBName, 'Time 2');
      },
    );
  });
}
