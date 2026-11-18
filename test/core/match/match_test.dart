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

  group('presets e regras de partida', () {
    test(
      'lista de presets contém os 6 presets com id e rótulo-chave estáveis',
      () {
        expect(MatchRules.presets.map((p) => p.id), [
          'official6x6',
          'pelada25',
          'pelada21',
          'pelada15',
          'quarteto4x4',
          'dupla2x2',
        ]);
        for (final p in MatchRules.presets) {
          expect(p.labelKey, equals(p.id));
          expect(MatchRules.byId(p.id!), equals(p));
        }
      },
    );

    test('preset official6x6 encerra com 3 sets a favor', () {
      final p = MatchRules.official6x6;
      expect(p.setsToWin, 3);
      expect(p.pointsPerSet, 25);
      expect(p.tieBreakPoints, 15);
      expect(p.playersPerSide, 6);
      expect(p.libero, isTrue);
      expect(p.rotation, isTrue);
      expect(p.capPoints, isNull);

      final pattern = times('H', 25) * 3;
      final m = projectMatch(rallies(pattern), rules: p);
      expect(m.sets.length, 3);
      expect(m.setsHome, 3);
      expect(m.winner, Side.home);
      expect(m.finished, isTrue);
    });

    test(
      'preset pelada25: set único a 25 encerra a partida no primeiro set',
      () {
        final p = MatchRules.pelada25;
        expect(p.setsToWin, 1);
        expect(p.pointsPerSet, 25);
        expect(p.playersPerSide, 6);
        expect(p.libero, isTrue);
        expect(p.rotation, isTrue);

        final events = [...rallies(times('H', 25)), RallyWon(100, Side.away)];
        final m = projectMatch(events, rules: p);
        expect(m.sets, [const SetScore(25, 0)]);
        expect(m.winner, Side.home);
        expect(m.finished, isTrue);
        expect(m.sets.length, 1);
        expect((m.home, m.away), (0, 0));
      },
    );

    test('preset pelada21: set único a 21 encerra a partida', () {
      final p = MatchRules.pelada21;
      expect(p.setsToWin, 1);
      expect(p.pointsPerSet, 21);

      final m = projectMatch(rallies(times('A', 21)), rules: p);
      expect(m.sets, [const SetScore(0, 21)]);
      expect(m.winner, Side.away);
      expect(m.finished, isTrue);
    });

    test('preset pelada15: set único a 15 com cap 17 encerra em 17 mesmo sem 2 de vantagem', () {
      final p = MatchRules.pelada15;
      expect(p.setsToWin, 1);
      expect(p.pointsPerSet, 15);
      expect(p.capPoints, 17);

      final tiePattern = times('HA', 16);
      var m = projectMatch(rallies(tiePattern), rules: p);
      expect((m.home, m.away), (16, 16));
      expect(m.sets, isEmpty);
      expect(m.finished, isFalse);

      m = projectMatch(rallies('${tiePattern}H'), rules: p);
      expect(m.sets, [const SetScore(17, 16)]);
      expect(m.winner, Side.home);
      expect(m.finished, isTrue);
    });

    test('preset pelada15: encerra normalmente em 15 com 2 de vantagem', () {
      final p = MatchRules.pelada15;
      final m = projectMatch(rallies(times('H', 15)), rules: p);
      expect(m.sets, [const SetScore(15, 0)]);
      expect(m.winner, Side.home);
      expect(m.finished, isTrue);
    });

    test('preset quarteto4x4: 4 por lado, sem líbero, set único a 21 e rotação até 4', () {
      final p = MatchRules.quarteto4x4;
      expect(p.setsToWin, 1);
      expect(p.pointsPerSet, 21);
      expect(p.playersPerSide, 4);
      expect(p.libero, isFalse);
      expect(p.rotation, isTrue);

      final mRot = projectMatch(
        rallies(times('HA', 4)),
        rules: p,
        firstServer: Side.away,
      );
      expect(
        mRot.rotationHome,
        1,
        reason: '4 side-outs com 4 jogadores volta para 1',
      );

      final m = projectMatch(rallies(times('H', 21)), rules: p);
      expect(m.sets, [const SetScore(21, 0)]);
      expect(m.winner, Side.home);
      expect(m.finished, isTrue);
    });

    test('preset dupla2x2: sem líbero, sem rotação, melhor de 3 a 21 com tie-break a 15', () {
      final p = MatchRules.dupla2x2;
      expect(p.setsToWin, 2);
      expect(p.pointsPerSet, 21);
      expect(p.tieBreakPoints, 15);
      expect(p.playersPerSide, 2);
      expect(p.libero, isFalse);
      expect(p.rotation, isFalse);

      final mSideOut = projectMatch(rallies('A'), rules: p);
      expect(mSideOut.serving, Side.away);
      expect(mSideOut.rotationAway, 1, reason: 'sem rotação mantém 1');

      final pattern = times('H', 21) + times('A', 21) + times('H', 15);
      final m = projectMatch(rallies(pattern), rules: p);
      expect(m.sets, [
        const SetScore(21, 0),
        const SetScore(0, 21),
        const SetScore(15, 0),
      ]);
      expect(m.winner, Side.home);
      expect(m.finished, isTrue);
    });
  });

  group('serialização JSON de MatchRules', () {
    test('round-trip JSON de todos os presets preserva todos os campos', () {
      for (final preset in MatchRules.presets) {
        final json = preset.toJson();
        final reconstructed = MatchRules.fromJson(json);
        expect(reconstructed, equals(preset));
        expect(reconstructed.id, equals(preset.id));
        expect(reconstructed.labelKey, equals(preset.labelKey));
        expect(reconstructed.playersPerSide, equals(preset.playersPerSide));
        expect(reconstructed.libero, equals(preset.libero));
        expect(reconstructed.rotation, equals(preset.rotation));
        expect(reconstructed.capPoints, equals(preset.capPoints));
        expect(reconstructed.setsToWin, equals(preset.setsToWin));
        expect(reconstructed.pointsPerSet, equals(preset.pointsPerSet));
      }
    });

    test('round-trip de regra customizada', () {
      const custom = MatchRules(
        setsToWin: 2,
        pointsPerSet: 18,
        tieBreakPoints: 12,
        minLead: 1,
        playersPerSide: 3,
        libero: false,
        rotation: true,
        capPoints: 20,
      );
      final json = custom.toJson();
      final reconstructed = MatchRules.fromJson(json);
      expect(reconstructed, equals(custom));
      expect(reconstructed.id, isNull);
    });

    test('fromJson tolera JSON vazio usando valores padrão', () {
      final rules = MatchRules.fromJson(const {});
      expect(rules.id, isNull);
      expect(rules.setsToWin, 3);
      expect(rules.pointsPerSet, 25);
      expect(rules.tieBreakPoints, 15);
      expect(rules.minLead, 2);
      expect(rules.playersPerSide, 6);
      expect(rules.libero, isTrue);
      expect(rules.rotation, isTrue);
      expect(rules.capPoints, isNull);
      expect(rules, equals(const MatchRules()));
    });

    test(
      'fromJson tolera JSON parcial preservando padrões nos campos ausentes',
      () {
        final rules = MatchRules.fromJson(const {
          'pointsPerSet': 21,
          'capPoints': 23,
          'libero': false,
        });
        expect(rules.pointsPerSet, 21);
        expect(rules.capPoints, 23);
        expect(rules.libero, isFalse);
        expect(rules.setsToWin, 3);
        expect(rules.tieBreakPoints, 15);
        expect(rules.minLead, 2);
        expect(rules.playersPerSide, 6);
        expect(rules.rotation, isTrue);
      },
    );
  });

  group('MatchStatus e RallyTouchRecord', () {
    test('MatchStatus centraliza status canônicos e legados', () {
      expect(MatchStatus.isActive(MatchStatus.inProgress), isTrue);
      expect(MatchStatus.isActive(MatchStatus.paused), isTrue);
      expect(MatchStatus.isActive('active'), isTrue);
      expect(MatchStatus.isActive(MatchStatus.finished), isFalse);

      expect(MatchStatus.isFinishedWithResult(MatchStatus.finished), isTrue);
      expect(MatchStatus.isFinishedWithResult('encerrada'), isTrue);
      expect(MatchStatus.isFinishedWithResult(MatchStatus.saved), isFalse);
      expect(MatchStatus.isFinishedWithResult(MatchStatus.cancelled), isFalse);
      expect(MatchStatus.isFinishedWithResult(MatchStatus.paused), isFalse);

      expect(MatchStatus.isEndedOrSaved(MatchStatus.saved), isTrue);
      expect(MatchStatus.isEndedOrSaved(MatchStatus.finished), isTrue);
      expect(MatchStatus.isEndedOrSaved(MatchStatus.cancelled), isFalse);
    });

    test(
      'RallyTouchRecord faz roundtrip JSON e preserva projeção do placar',
      () {
        const touch = RallyTouchRecord(
          playerId: 'p1',
          playerName: 'Rafael',
          skill: 'attack',
          quality: '#',
          zone: 4,
        );
        final restored = RallyTouchRecord.fromJson(touch.toJson());
        expect(restored, equals(touch));

        const event = RallyWon(1, Side.home, touches: [touch]);
        final score = projectMatch(const [event], rules: MatchRules.pelada15);
        expect(score.home, 1);
        expect(score.away, 0);
      },
    );
  });
}
