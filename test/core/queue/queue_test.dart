import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/queue/queue.dart';

void main() {
  group('startQueue', () {
    test('dois primeiros jogam, resto aguarda', () {
      final s = startQueue(['A', 'B', 'C', 'D']);
      expect(s.playing, ['A', 'B']);
      expect(s.waiting, ['C', 'D']);
      expect(s.resting, isNull);
      expect(s.streakOf('A'), 0);
      expect(s.winsToRest, 2);
    });

    test('rejeita menos de 2 times, repetidos e winsToRest negativo', () {
      expect(() => startQueue(['A']), throwsArgumentError);
      expect(() => startQueue(['A', 'A', 'B']), throwsArgumentError);
      expect(() => startQueue(['A', 'B'], winsToRest: -1), throwsArgumentError);
    });
  });

  group('quem ganha fica', () {
    test('vencedor fica, perdedor vai pro fim, entra o primeiro da fila', () {
      final s = recordWin(startQueue(['A', 'B', 'C', 'D']), 'A');
      expect(s.playing, ['A', 'C']);
      expect(s.waiting, ['D', 'B']);
      expect(s.streakOf('A'), 1);
      expect(s.streakOf('B'), 0);
    });

    test('vitória de quem entrou zera a sequência do outro', () {
      var s = recordWin(startQueue(['A', 'B', 'C', 'D']), 'A'); // A=1
      s = recordWin(s, 'C'); // C derruba A
      expect(s.playing, ['C', 'D']);
      expect(s.waiting, ['B', 'A']);
      expect(s.streakOf('C'), 1);
      expect(s.streakOf('A'), 0);
    });

    test('não altera o estado original', () {
      final s0 = startQueue(['A', 'B', 'C']);
      recordWin(s0, 'B');
      expect(s0.playing, ['A', 'B']);
      expect(s0.waiting, ['C']);
    });

    test('vencedor precisa estar em quadra', () {
      final s = startQueue(['A', 'B', 'C']);
      expect(() => recordWin(s, 'C'), throwsArgumentError);
      expect(() => recordWin(s, 'Z'), throwsArgumentError);
    });
  });

  group('regra das 2 vitórias (exemplo do dono do produto)', () {
    test(
      'campeão descansa, os 2 da fila jogam, vencedor enfrenta o campeão',
      () {
        var s = startQueue(['A', 'B', 'C', 'D']);
        s = recordWin(s, 'A'); // A×B → A (A=1)  fila: C D B
        expect(s.playing, ['A', 'C']);
        s = recordWin(s, 'A'); // A×C → A (A=2) ★ A descansa, C → fila
        expect(s.resting, 'A');
        expect(s.playing, ['D', 'B']);
        expect(s.waiting, ['C']);
        expect(s.streakOf('A'), 0, reason: 'sequência zera ao descansar');

        s = recordWin(s, 'D'); // D×B → D (D=1); D enfrenta A
        expect(s.resting, isNull);
        expect(s.playing, ['A', 'D']);
        expect(s.waiting, ['C', 'B']);
        expect(s.streakOf('D'), 1);

        s = recordWin(s, 'A'); // A vence e volta a contar do zero (A=1)
        expect(s.streakOf('A'), 1);
        expect(s.playing, ['A', 'C']);
        expect(s.waiting, ['B', 'D']);
      },
    );

    test('desafiante que vence o campeão e chega a 2 também descansa', () {
      var s = startQueue(['A', 'B', 'C', 'D']);
      s = recordWin(s, 'A');
      s = recordWin(s, 'A'); // A descansa; D×B
      s = recordWin(s, 'D'); // D=1; A×D
      s = recordWin(s, 'D'); // D=2 ★ D descansa; A (perdedor) vai pro fim
      expect(s.resting, 'D');
      expect(s.playing, ['C', 'B']);
      expect(s.waiting, ['A']);
      expect(s.streakOf('D'), 0);
      expect(s.streakOf('A'), 0);
    });

    test('com menos de 2 na fila vale só "quem ganha fica"', () {
      var s = startQueue(['A', 'B', 'C']);
      s = recordWin(s, 'A'); // fila: C B → A×C
      s = recordWin(s, 'A'); // A=2, mas só B na fila antes do perdedor entrar
      expect(s.resting, isNull);
      expect(s.playing, ['A', 'B']);
      expect(s.waiting, ['C']);
      expect(s.streakOf('A'), 2);
    });

    test('winsToRest configurável (3) e desligado (0)', () {
      var s = startQueue(['A', 'B', 'C', 'D', 'E'], winsToRest: 3);
      s = recordWin(s, 'A');
      s = recordWin(s, 'A');
      expect(s.resting, isNull);
      s = recordWin(s, 'A');
      expect(s.resting, 'A');

      var off = startQueue(['A', 'B', 'C', 'D'], winsToRest: 0);
      for (var i = 0; i < 5; i++) {
        off = recordWin(off, 'A');
      }
      expect(off.resting, isNull);
      expect(off.playing.first, 'A');
      expect(off.streakOf('A'), 5);
    });
  });

  group('QueueState JSON serialization', () {
    test('ida e volta com resting null', () {
      const state = QueueState(
        playing: ['A', 'B'],
        waiting: ['C', 'D'],
        resting: null,
        streak: {'A': 1, 'B': 0},
        winsToRest: 2,
      );

      final json = state.toJson();
      expect(json['resting'], isNull);
      expect(json['playing'], ['A', 'B']);
      expect(json['waiting'], ['C', 'D']);
      expect(json['streak'], {'A': 1, 'B': 0});
      expect(json['winsToRest'], 2);

      final parsed = QueueState.fromJson(json);
      expect(parsed, equals(state));
      expect(parsed.resting, isNull);
      expect(parsed.playing, ['A', 'B']);
      expect(parsed.waiting, ['C', 'D']);
      expect(parsed.streak, {'A': 1, 'B': 0});
      expect(parsed.winsToRest, 2);
    });

    test('ida e volta com resting não-null', () {
      const state = QueueState(
        playing: ['C', 'D'],
        waiting: ['B'],
        resting: 'A',
        streak: {'A': 0, 'B': 0, 'C': 1},
        winsToRest: 3,
      );

      final json = state.toJson();
      expect(json['resting'], equals('A'));
      expect(json['winsToRest'], 3);

      final parsed = QueueState.fromJson(json);
      expect(parsed, equals(state));
      expect(parsed.resting, equals('A'));
      expect(parsed.playing, ['C', 'D']);
      expect(parsed.waiting, ['B']);
      expect(parsed.streakOf('C'), 1);
      expect(parsed.winsToRest, 3);
    });

    test('fromJson com valores ausentes usa defaults seguros', () {
      final parsed = QueueState.fromJson(const {});
      expect(parsed.playing, isEmpty);
      expect(parsed.waiting, isEmpty);
      expect(parsed.resting, isNull);
      expect(parsed.streak, isEmpty);
      expect(parsed.winsToRest, 2);
    });
  });
}
