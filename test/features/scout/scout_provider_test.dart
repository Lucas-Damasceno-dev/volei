import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/features/scout/scout.dart';

void main() {
  group('ScoutNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'estado inicial corresponde fielmente ao protótipo Scout-v2.dc.html',
      () {
        final state = container.read(scoutProvider);

        expect(state.currentSetNumber, 3);
        expect(state.setsHome, 1);
        expect(state.setsAway, 1);
        expect(state.rotationHome, 3);
        expect(state.homeScore, 11);
        expect(state.awayScore, 9);
        expect(state.serveA, isFalse);
        expect(state.serveB, isTrue);

        expect(state.mode, ScoutMode.full);
        expect(state.selectedPlayerIndex, 4);
        expect(state.selectedPlayer.name, 'Edu');
        expect(state.selectedSkill, ScoutSkill.recepcao);
        expect(state.rallyTouches, isEmpty);
        expect(state.momentum.length, 10);
        expect(state.momentum.last, 'B');
        expect(state.rallyLog.length, 3);
        expect(state.errorMenuOpen, isFalse);
      },
    );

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
      expect(container.read(scoutProvider).selectedPlayer.name, 'Bruno');

      notifier.selectSkill(ScoutSkill.ataque);
      expect(container.read(scoutProvider).selectedSkill, ScoutSkill.ataque);
    });

    test('toque regular continua o rali e direciona para o levantador', () {
      final notifier = container.read(scoutProvider.notifier);

      // Inicia com Edu (Pt) na Recepção
      expect(container.read(scoutProvider).selectedPlayer.name, 'Edu');
      expect(container.read(scoutProvider).selectedSkill, ScoutSkill.recepcao);

      // Registra recepção positiva (+)
      notifier.recordTouch(ScoutQuality.good);

      final state = container.read(scoutProvider);
      expect(state.rallyTouches.length, 1);
      expect(state.rallyTouches.first.short, 'Rec + Edu');
      expect(state.selectedSkill, ScoutSkill.levantamento);
      // Deve ter selecionado o levantador Bruno automaticamente
      expect(state.selectedPlayer.name, 'Bruno');
      expect(state.selectedPlayer.isSetter, isTrue);
    });

    test('ponto direto (#) em ataque encerra o rali com vitória do Time A', () {
      final notifier = container.read(scoutProvider.notifier);

      // Simula: Recepção Edu -> Levantamento Bruno -> Ataque Rafael com ponto (#)
      notifier.recordTouch(ScoutQuality.good); // Rec + Edu
      notifier.recordTouch(ScoutQuality.point); // Lev # Bruno -> vai pra Ataque
      notifier.selectPlayer(3); // Rafael (Oposto)
      notifier.recordTouch(ScoutQuality.point); // Ata # Rafael

      final state = container.read(scoutProvider);
      expect(state.homeScore, 12);
      expect(state.awayScore, 9);
      expect(state.serveA, isTrue);
      expect(state.selectedSkill, ScoutSkill.saque);
      expect(state.rallyTouches, isEmpty);
      expect(state.rallyLog.first.winner, 'A');
      expect(
        state.rallyLog.first.text,
        contains('Rec + Edu → Lev # Bruno → Ata # Rafael · ponto'),
      );
      expect(state.momentum.last, 'A');
    });

    test('toque de erro (=) encerra o rali com ponto do adversário (B)', () {
      final notifier = container.read(scoutProvider.notifier);

      notifier.recordTouch(ScoutQuality.error); // Rec = Edu

      final state = container.read(scoutProvider);
      expect(state.homeScore, 11);
      expect(state.awayScore, 10);
      expect(state.serveA, isFalse);
      expect(state.rallyTouches, isEmpty);
      expect(state.rallyLog.first.winner, 'B');
      expect(state.rallyLog.first.text, 'Rec = Edu · erro');
      expect(state.momentum.last, 'B');
    });

    test('botões diretos de encerramento de rali', () {
      final notifier = container.read(scoutProvider.notifier);

      // PONTO NOSSO
      notifier.recordOurPoint();
      var state = container.read(scoutProvider);
      expect(state.homeScore, 12);
      expect(state.awayScore, 9);
      expect(state.serveA, isTrue);

      // PONTO DELES
      notifier.recordOppPoint();
      state = container.read(scoutProvider);
      expect(state.homeScore, 12);
      expect(state.awayScore, 10);
      expect(state.serveA, isFalse);

      // ERRO DELES
      notifier.recordOppError();
      state = container.read(scoutProvider);
      expect(state.homeScore, 13);
      expect(state.awayScore, 10);
      expect(state.rallyLog.first.text, 'erro do Azul');

      // ERRO NOSSO com tipo
      notifier.toggleErrorMenu();
      expect(container.read(scoutProvider).errorMenuOpen, isTrue);

      notifier.recordOurError('Rede');
      state = container.read(scoutProvider);
      expect(state.errorMenuOpen, isFalse);
      expect(state.homeScore, 13);
      expect(state.awayScore, 11);
      expect(state.rallyLog.first.text, 'erro nosso: rede (Edu)');
    });

    test(
      'desfazer (UndoLast) reverte o placar e restaura o snapshot anterior',
      () {
        final notifier = container.read(scoutProvider.notifier);

        final initialScore = (
          container.read(scoutProvider).homeScore,
          container.read(scoutProvider).awayScore,
        );
        expect(initialScore, (11, 9));

        notifier.recordOurPoint();
        expect(container.read(scoutProvider).homeScore, 12);

        notifier.undo();
        final revertedState = container.read(scoutProvider);
        expect(revertedState.homeScore, 11);
        expect(revertedState.awayScore, 9);
        expect(revertedState.rallyLog, defaultInitialRallyLog);
      },
    );
  });
}
