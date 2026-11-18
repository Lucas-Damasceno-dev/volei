import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/draw/draw.dart';

// Presentes da pelada do protótipo (docs/design/v2/Escolha-v2).
const turma = [
  DrawPlayer('Bruno', 4.1, isSetter: true),
  DrawPlayer('Gui', 3.7, isSetter: true),
  DrawPlayer('Rafael', 4.3),
  DrawPlayer('Hugo', 3.9),
  DrawPlayer('Caio', 3.8),
  DrawPlayer('Ícaro', 4.0),
  DrawPlayer('Diego', 3.6),
  DrawPlayer('João', 3.8),
  DrawPlayer('Edu', 3.4),
  DrawPlayer('Kauã', 3.5),
  DrawPlayer('Fábio', 3.9),
  DrawPlayer('Léo', 3.7),
];

void main() {
  group('drawTeams', () {
    test('mesmo seed, mesmo resultado (verificável)', () {
      final a = drawTeams(turma, seed: 0x4F2A91C3);
      final b = drawTeams(List.of(turma), seed: 0x4F2A91C3);
      expect(a.teams, b.teams);
      expect(a.seed, 0x4F2A91C3);
    });

    test('seeds diferentes geram sorteios diferentes', () {
      final results = {
        for (var s = 1; s <= 10; s++)
          drawTeams(turma, seed: s).teams.toString(),
      };
      expect(results.length, greaterThan(1));
    });

    test('todos sorteados uma única vez; tamanhos iguais', () {
      for (var s = 1; s <= 20; s++) {
        final r = drawTeams(turma, seed: s);
        final all = r.teams.expand((t) => t).toList()..sort();
        expect(all, (turma.map((p) => p.id).toList()..sort()));
        expect(r.teams.map((t) => t.length), [6, 6]);
      }
    });

    test('cada time tem um levantador', () {
      for (var s = 1; s <= 20; s++) {
        final r = drawTeams(turma, seed: s);
        for (final t in r.teams) {
          expect(t.where((id) => id == 'Bruno' || id == 'Gui').length, 1);
        }
      }
    });

    test('times equilibrados (diferença de força <= 0,3)', () {
      for (var s = 1; s <= 20; s++) {
        final r = drawTeams(turma, seed: s);
        expect(r.strengths.length, 2);
        expect(r.spread, lessThanOrEqualTo(0.3 + 1e-9));
        expect(r.strengths.reduce((a, b) => a + b), closeTo(45.7, 1e-9));
      }
    });

    test(
      '4 times de 6 (pelada grande): tamanhos iguais, levantador espalhado',
      () {
        final grande = [
          for (var i = 0; i < 24; i++)
            DrawPlayer('J$i', 3 + (i % 7) * 0.25, isSetter: i % 6 == 0),
        ];
        final r = drawTeams(grande, seed: 7, teamCount: 4);
        expect(r.teams.map((t) => t.length), [6, 6, 6, 6]);
        for (final t in r.teams) {
          final setters = t.where((id) => int.parse(id.substring(1)) % 6 == 0);
          expect(setters.length, 1);
        }
        expect(r.spread, lessThanOrEqualTo(0.5));
      },
    );

    test('tamanhos diferem em no máximo 1 com sobra', () {
      final r = drawTeams(turma.take(11).toList(), seed: 3);
      final sizes = r.teams.map((t) => t.length).toList()..sort();
      expect(sizes, [5, 6]);
    });

    test('validações', () {
      expect(
        () => drawTeams(turma, seed: 1, teamCount: 1),
        throwsArgumentError,
      );
      expect(
        () => drawTeams(turma.take(1).toList(), seed: 1),
        throwsArgumentError,
      );
      expect(
        () => drawTeams([...turma, const DrawPlayer('Bruno', 3)], seed: 1),
        throwsArgumentError,
      );
      expect(() => drawTeams(turma, seed: -1), throwsArgumentError);
    });
  });

  group('código do sorteio', () {
    test('formata e lê de volta', () {
      expect(seedCode(0x4F2A91C3), '4F2A-91C3');
      expect(seedCode(0), '0000-0000');
      expect(parseSeedCode('4F2A-91C3'), 0x4F2A91C3);
      expect(parseSeedCode('4f2a91c3'), 0x4F2A91C3);
      for (final s in [1, 255, 0xFFFFFFFF, 123456789]) {
        expect(parseSeedCode(seedCode(s)), s);
      }
    });

    test('código inválido', () {
      expect(() => parseSeedCode('XYZ'), throwsFormatException);
      expect(() => parseSeedCode('4F2A-91C'), throwsFormatException);
    });
  });

  group('snakeOrder', () {
    test('ordem em cobra A, B, B, A, A, B…', () {
      expect(snakeOrder(10), [
        'A',
        'B',
        'B',
        'A',
        'A',
        'B',
        'B',
        'A',
        'A',
        'B',
      ]);
      expect(snakeOrder(4, first: 'B'), ['B', 'A', 'A', 'B']);
      expect(snakeOrder(0), isEmpty);
    });

    test('quantidade de escolhas fica equilibrada', () {
      final o = snakeOrder(10);
      expect(o.where((t) => t == 'A').length, 5);
      expect(o.where((t) => t == 'B').length, 5);
    });
  });

  group('drawPeladaTeams', () {
    test('20 jogadores / 6 por lado -> 4 times [6, 6, 6, 2] e incompleto com 2 últimos', () {
      final players20 = [
        for (var i = 0; i < 20; i++)
          DrawPlayer('P$i', 3.0 + (i % 5) * 0.2, isSetter: i % 6 == 0),
      ];

      final result = drawPeladaTeams(players20, seed: 12345, playersPerSide: 6);

      expect(result.teams.length, 4);
      expect(result.teams.map((t) => t.length).toList(), [6, 6, 6, 2]);

      // Time incompleto é o último e contém exatamente os 2 últimos da ordem de chegada
      expect(result.teams.last, ['P18', 'P19']);

      // Strengths tem o mesmo comprimento de teams
      expect(result.strengths.length, 4);
      final expectedLastStrength = players20[18].rating + players20[19].rating;
      expect(result.strengths.last, closeTo(expectedLastStrength, 1e-9));

      // Todos os 20 jogadores foram alocados exatamente uma vez
      final allIds = result.teams.expand((t) => t).toList()..sort();
      final expectedIds = players20.map((p) => p.id).toList()..sort();
      expect(allIds, expectedIds);
    });

    test('18 jogadores / 6 por lado -> 3 x 6 (resto zero)', () {
      final players18 = [
        for (var i = 0; i < 18; i++)
          DrawPlayer('P$i', 3.0 + (i % 5) * 0.2, isSetter: i % 6 == 0),
      ];

      final result = drawPeladaTeams(players18, seed: 42, playersPerSide: 6);

      expect(result.teams.length, 3);
      expect(result.teams.map((t) => t.length).toList(), [6, 6, 6]);
      expect(result.strengths.length, 3);
    });

    test('10 jogadores / 6 por lado -> 2 x 5 (n < 2 * playersPerSide)', () {
      final players10 = [
        for (var i = 0; i < 10; i++)
          DrawPlayer('P$i', 3.0 + (i % 4) * 0.3, isSetter: i == 0 || i == 1),
      ];

      final result = drawPeladaTeams(players10, seed: 99, playersPerSide: 6);

      expect(result.teams.length, 2);
      expect(result.teams.map((t) => t.length).toList(), [5, 5]);
      expect(result.strengths.length, 2);
    });

    test('12 jogadores / 4 por lado -> 3 x 4', () {
      final players12 = [
        for (var i = 0; i < 12; i++)
          DrawPlayer('P$i', 3.5, isSetter: i % 4 == 0),
      ];

      final result = drawPeladaTeams(players12, seed: 777, playersPerSide: 4);

      expect(result.teams.length, 3);
      expect(result.teams.map((t) => t.length).toList(), [4, 4, 4]);
      expect(result.strengths.length, 3);
    });

    test('determinismo: mesmo seed => mesmo resultado', () {
      final players = [
        for (var i = 0; i < 15; i++)
          DrawPlayer('P$i', 3.0 + (i % 3) * 0.5, isSetter: i % 5 == 0),
      ];

      final a = drawPeladaTeams(players, seed: 0xA1B2C3D4, playersPerSide: 6);
      final b = drawPeladaTeams(
        List.of(players),
        seed: 0xA1B2C3D4,
        playersPerSide: 6,
      );

      expect(a.teams, b.teams);
      expect(a.strengths, b.strengths);
      expect(a.seed, b.seed);
    });

    test('validações de erro', () {
      final players = [const DrawPlayer('A', 3.0), const DrawPlayer('B', 3.0)];

      expect(
        () => drawPeladaTeams(players, seed: 1, playersPerSide: 0),
        throwsArgumentError,
      );
      expect(
        () => drawPeladaTeams(players, seed: 1, playersPerSide: -1),
        throwsArgumentError,
      );
      expect(
        () => drawPeladaTeams(
          [const DrawPlayer('A', 3.0)],
          seed: 1,
          playersPerSide: 6,
        ),
        throwsArgumentError,
      );
      expect(
        () => drawPeladaTeams(
          [const DrawPlayer('A', 3.0), const DrawPlayer('A', 3.5)],
          seed: 1,
          playersPerSide: 6,
        ),
        throwsArgumentError,
      );
      expect(
        () => drawPeladaTeams(players, seed: -1, playersPerSide: 6),
        throwsArgumentError,
      );
    });

    test('LCG 32 bits web-safe coincide exatamente com BigInt mod 2^32', () {
      // Seeds críticos que antes excediam 53 bits em `state * 1664525`
      for (final seed in [0xFFFFFFFF, 0xDEADBEEF, 0x80000001, 0x00000000]) {
        final players = [
          const DrawPlayer('P1', 3.0),
          const DrawPlayer('P2', 3.0),
          const DrawPlayer('P3', 3.0),
          const DrawPlayer('P4', 3.0),
          const DrawPlayer('P5', 3.0),
          const DrawPlayer('P6', 3.0),
        ];

        // Simula Fisher-Yates usando aritmética BigInt pura mod 2^32
        var bigState = BigInt.from(seed) & BigInt.from(0xFFFFFFFF);
        final a = BigInt.from(1664525);
        final c = BigInt.from(1013904223);
        final mask = BigInt.from(0xFFFFFFFF);
        final expectedOrder = List<DrawPlayer>.of(players);
        for (var i = expectedOrder.length - 1; i > 0; i--) {
          bigState = (bigState * a + c) & mask;
          final j = (bigState % BigInt.from(i + 1)).toInt();
          final tmp = expectedOrder[i];
          expectedOrder[i] = expectedOrder[j];
          expectedOrder[j] = tmp;
        }
        // Notas iguais => serpentina distribui expectedOrder na mesma ordem
        final result = drawTeams(players, seed: seed, teamCount: 2);
        final gotIds = [
          for (var i = 0; i < 3; i++) result.teams[0][i],
          for (var i = 0; i < 3; i++) result.teams[1][i],
        ];
        final expectedTeam0 = <String>[];
        final expectedTeam1 = <String>[];
        var t = 0;
        var dir = 1;
        for (final p in expectedOrder) {
          (t == 0 ? expectedTeam0 : expectedTeam1).add(p.id);
          if (dir == 1) {
            if (t == 1) {
              dir = -1;
            } else {
              t++;
            }
          } else {
            if (t == 0) {
              dir = 1;
            } else {
              t--;
            }
          }
        }
        expect(gotIds, equals([...expectedTeam0, ...expectedTeam1]));
      }
    });
  });
}
