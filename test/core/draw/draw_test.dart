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
}
