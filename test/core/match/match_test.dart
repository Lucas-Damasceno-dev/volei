import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';

/// Gera ralis a partir de um padrão: 'H' = home vence, 'A' = away vence.
/// `seq` começa em [from].
List<MatchEvent> rallies(String pattern, {int from = 1}) => [
  for (var i = 0; i < pattern.length; i++)
    RallyWon(from + i, pattern[i] == 'H' ? Side.home : Side.away),
];

String times(String s, int n) => List.filled(n, s).join();

void main() {
  group('placar básico', () {
    test('log vazio', () {
      final m = projectMatch([]);
      expect((m.home, m.away), (0, 0));
      expect(m.sets, isEmpty);
      expect(m.serving, Side.home);
      expect((m.rotationHome, m.rotationAway), (1, 1));
      expect(m.finished, isFalse);
    });

    test('quem saca e vence continua sacando, sem girar', () {
      final m = projectMatch(rallies('HHH'));
      expect((m.home, m.away), (3, 0));
      expect(m.serving, Side.home);
      expect(m.rotationHome, 1);
    });

    test('side-out: quem recebe e vence passa a sacar e gira', () {
      var m = projectMatch(rallies('A'));
      expect(m.serving, Side.away);
      expect(m.rotationAway, 2);
      m = projectMatch(rallies('AA'));
      expect(m.rotationAway, 2, reason: 'sacando e vencendo não gira');
      m = projectMatch(rallies('AAH'));
      expect(m.serving, Side.home);
      expect(m.rotationHome, 2);
    });

    test('rotação volta de 6 para 1', () {
      // away sacando primeiro; home faz 6 side-outs alternados
      final m = projectMatch(rallies(times('HA', 6)), firstServer: Side.away);
      expect(m.rotationHome, 1, reason: '6 side-outs = volta completa');
    });
  });

  group('fim de set e partida', () {
    test('25-23 encerra o set; próximo set zera e alterna o saque', () {
      final m = projectMatch(rallies('${times('HA', 23)}HH'));
      expect(m.sets, [const SetScore(25, 23)]);
      expect(m.setsHome, 1);
      expect((m.home, m.away), (0, 0));
      expect(m.serving, Side.away, reason: 'set 2 começa com o outro time');
      expect((m.rotationHome, m.rotationAway), (1, 1));
    });

    test('24-24 exige 2 de vantagem', () {
      var m = projectMatch(rallies('${times('HA', 24)}H'));
      expect((m.home, m.away), (25, 24));
      expect(m.sets, isEmpty);
      m = projectMatch(rallies('${times('HA', 24)}HH'));
      expect(m.sets, [const SetScore(26, 24)]);
    });

    test('tie-break a 15 decide a partida; eventos depois são ignorados', () {
      final pattern = [
        times('H', 25),
        times('A', 25),
        times('H', 25),
        times('A', 25),
        times('HA', 13),
        'HH',
      ].join();
      final m = projectMatch(rallies(pattern));
      expect(m.sets.last, const SetScore(15, 13));
      expect((m.setsHome, m.setsAway), (3, 2));
      expect(m.winner, Side.home);
      expect(m.finished, isTrue);

      final after = projectMatch([
        ...rallies(pattern),
        RallyWon(pattern.length + 1, Side.away),
      ]);
      expect(after.sets.length, 5);
      expect((after.home, after.away), (m.home, m.away));
    });

    test('regras customizadas: melhor de 3, sets de 21, tie-break 15', () {
      const praia = MatchRules(setsToWin: 2, pointsPerSet: 21);
      final pattern = times('H', 21) + times('A', 21) + times('H', 15);
      final m = projectMatch(rallies(pattern), rules: praia);
      expect(m.sets, [
        const SetScore(21, 0),
        const SetScore(0, 21),
        const SetScore(15, 0),
      ]);
      expect(m.winner, Side.home);
    });
  });

  group('correções', () {
    test('desfazer anula o último evento; vários desfazem vários', () {
      var m = projectMatch([...rallies('HHA'), const UndoLast(10)]);
      expect((m.home, m.away), (2, 0));
      expect(m.serving, Side.home);
      m = projectMatch([
        ...rallies('HHA'),
        const UndoLast(10),
        const UndoLast(11),
      ]);
      expect((m.home, m.away), (1, 0));
    });

    test('remover um rali do meio recalcula tudo depois dele', () {
      final m = projectMatch([
        ...rallies('HAH'), // seq 1,2,3
        const RallyRemoved(10, targetSeq: 2),
      ]);
      expect((m.home, m.away), (2, 0));
      expect(m.serving, Side.home);
      expect(m.rotationAway, 1, reason: 'o side-out removido não conta');
    });

    test('corrigir quem venceu um rali', () {
      final m = projectMatch([
        ...rallies('HH'),
        const RallyCorrected(10, targetSeq: 2, winner: Side.away),
      ]);
      expect((m.home, m.away), (1, 1));
      expect(m.serving, Side.away);
      expect(m.rotationAway, 2);
    });

    test('alvo inexistente ou que não é rali é ignorado', () {
      final m = projectMatch([
        ...rallies('H'),
        const ScoreAdjusted(5, side: Side.away, delta: 1),
        const RallyRemoved(10, targetSeq: 99),
        const RallyRemoved(11, targetSeq: 5),
      ]);
      expect((m.home, m.away), (1, 1));
    });

    test(
      'ajuste manual muda pontos, nunca abaixo de 0, sem mexer no saque',
      () {
        final m = projectMatch([
          ...rallies('HH'),
          const ScoreAdjusted(10, side: Side.away, delta: 1),
          const ScoreAdjusted(11, side: Side.away, delta: -5),
        ]);
        expect((m.home, m.away), (2, 0));
        expect(m.serving, Side.home);
        expect(m.rotationAway, 1);
      },
    );

    test('ajuste pode encerrar o set', () {
      final m = projectMatch([
        ...rallies(times('H', 24)),
        const ScoreAdjusted(100, side: Side.home, delta: 1),
      ]);
      expect(m.sets, [const SetScore(25, 0)]);
    });

    test('desfazer também anula ajuste e correção', () {
      final m = projectMatch([
        ...rallies('HH'),
        const RallyCorrected(10, targetSeq: 1, winner: Side.away),
        const ScoreAdjusted(11, side: Side.home, delta: 3),
        const UndoLast(12),
        const UndoLast(13),
      ]);
      expect((m.home, m.away), (2, 0));
    });
  });
}
