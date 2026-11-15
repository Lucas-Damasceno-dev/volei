import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/rating/rating.dart';

void main() {
  group('scoutRating', () {
    test('eficiência vira nota 1..5', () {
      expect(scoutRating(const QualityCounts()), isNull);
      expect(scoutRating(const QualityCounts(perfect: 10)), 5);
      expect(scoutRating(const QualityCounts(error: 10)), 1);
      expect(scoutRating(const QualityCounts(fair: 10)), 3);
      // (4 + 2 − 1 − 1) / 10 = 0,4 → 3 + 0,8 = 3,8
      expect(
        scoutRating(
          const QualityCounts(perfect: 4, good: 2, fair: 2, poor: 1, error: 1),
        ),
        closeTo(3.8, 1e-9),
      );
    });
  });

  group('blendRating', () {
    test('sem scout fica a manual', () {
      expect(blendRating(manual: 3.5, scout: null, actions: 0, k: 40), 3.5);
      expect(blendRating(manual: 3.5, scout: 4.5, actions: 0, k: 40), 3.5);
    });

    test('peso do scout cresce com as ações: w = n/(n+k)', () {
      // n = k → w = 0,5
      expect(
        blendRating(manual: 3, scout: 5, actions: 40, k: 40),
        closeTo(4, 1e-9),
      );
      // n = 3k → w = 0,75
      expect(
        blendRating(manual: 3, scout: 5, actions: 120, k: 40),
        closeTo(4.5, 1e-9),
      );
    });

    test('bloqueio (k=15) confia no scout mais cedo que recepção (k=60)', () {
      final bloq = blendRating(
        manual: 3,
        scout: 5,
        actions: 15,
        k: kBySkill[Skill.block]!,
      );
      final rec = blendRating(
        manual: 3,
        scout: 5,
        actions: 15,
        k: kBySkill[Skill.reception]!,
      );
      expect(bloq, greaterThan(rec));
    });

    test('limita a 1..5 e valida parâmetros', () {
      expect(blendRating(manual: 6, scout: null, actions: 0, k: 40), 5);
      expect(blendRating(manual: 0, scout: null, actions: 0, k: 40), 1);
      expect(
        () => blendRating(manual: 3, scout: 4, actions: -1, k: 40),
        throwsArgumentError,
      );
      expect(
        () => blendRating(manual: 3, scout: 4, actions: 1, k: 0),
        throwsArgumentError,
      );
    });
  });

  group('Elo', () {
    test('expectativa simétrica e 50% entre iguais', () {
      expect(expectedScore(1200, 1200), 0.5);
      expect(expectedScore(1400, 1200), closeTo(0.7597, 1e-4));
      expect(
        expectedScore(1400, 1200) + expectedScore(1200, 1400),
        closeTo(1, 1e-12),
      );
    });

    test('chance de vitória usa a média dos times (protótipo: 58%)', () {
      const laranja = <double>[1284.0, 1340, 1210, 1190, 1150, 1226];
      const azul = <double>[1172.0, 1220, 1230, 1180, 1150, 1112];
      expect(winProbability(laranja, azul), closeTo(0.58, 0.01));
      expect(() => winProbability([], azul), throwsArgumentError);
    });

    test('K maior para quem tem poucos jogos', () {
      expect(kFactor(0), 40);
      expect(kFactor(9), 40);
      expect(kFactor(10), 24);
    });

    test('vitória do favorito rende pouco; zebra rende muito', () {
      final fav = updateElo(
        a: [1400, 1400],
        b: [1200, 1200],
        aWon: true,
        gamesA: [20, 20],
        gamesB: [20, 20],
      );
      final zebra = updateElo(
        a: [1400, 1400],
        b: [1200, 1200],
        aWon: false,
        gamesA: [20, 20],
        gamesB: [20, 20],
      );
      final ganhoFav = fav.a.first - 1400;
      final ganhoZebra = zebra.b.first - 1200;
      expect(ganhoFav, closeTo(24 * (1 - 0.7597), 0.01));
      expect(ganhoZebra, greaterThan(ganhoFav * 3));
    });

    test('com K iguais a soma dos Elos se conserva', () {
      final r = updateElo(
        a: [1250, 1300, 1180],
        b: [1220, 1210, 1290],
        aWon: false,
        gamesA: [30, 30, 30],
        gamesB: [30, 30, 30],
      );
      final antes = 1250 + 1300 + 1180 + 1220 + 1210 + 1290;
      final depois = [...r.a, ...r.b].reduce((x, y) => x + y);
      expect(depois, closeTo(antes, 1e-9));
    });

    test('jogador novo (K 40) se move mais que veterano (K 24)', () {
      final r = updateElo(
        a: [1200, 1200],
        b: [1200, 1200],
        aWon: true,
        gamesA: [2, 50],
        gamesB: [50, 50],
      );
      expect(r.a[0] - 1200, closeTo(20, 1e-9));
      expect(r.a[1] - 1200, closeTo(12, 1e-9));
    });

    test('valida tamanhos', () {
      expect(
        () => updateElo(
          a: [1200],
          b: [1200],
          aWon: true,
          gamesA: [1, 2],
          gamesB: [1],
        ),
        throwsArgumentError,
      );
    });
  });
}
