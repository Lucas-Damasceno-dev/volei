import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/share/share_text.dart';

void main() {
  group('attendanceText', () {
    test('exemplo exato do brief com confirmados, espera e capacidade', () {
      final text = attendanceText(
        turmaName: 'Pelada de Quinta',
        date: DateTime(2026, 11, 20),
        confirmed: ['Ana', 'Bruno', 'Caio'],
        waitlist: ['Duda'],
        capacity: 12,
      );

      const expected =
          '🏐 *Pelada de Quinta* — 20/11\n'
          '✅ Confirmados (3/12)\n'
          '1. Ana\n'
          '2. Bruno\n'
          '3. Caio\n\n'
          '⏳ Espera (1)\n'
          '1. Duda';

      expect(text, expected);
    });

    test('sem capacidade omite /capacidade', () {
      final text = attendanceText(
        turmaName: 'Pelada de Terça',
        date: DateTime(2026, 3, 5),
        confirmed: ['Ana', 'Bruno', 'Caio'],
        waitlist: [],
      );

      const expected =
          '🏐 *Pelada de Terça* — 05/03\n'
          '✅ Confirmados (3)\n'
          '1. Ana\n'
          '2. Bruno\n'
          '3. Caio';

      expect(text, expected);
    });

    test('espera vazia omite seção de espera', () {
      final text = attendanceText(
        turmaName: 'Vôlei Fim de Semana',
        date: DateTime(2026, 12, 1),
        confirmed: ['Lucas'],
        waitlist: [],
        capacity: 18,
      );

      const expected =
          '🏐 *Vôlei Fim de Semana* — 01/12\n'
          '✅ Confirmados (1/18)\n'
          '1. Lucas';

      expect(text, expected);
    });

    test('ninguém confirmado exibe aviso em itálico', () {
      final text = attendanceText(
        turmaName: 'Pelada de Domingo',
        date: DateTime(2026, 11, 22),
        confirmed: [],
        waitlist: ['Duda'],
        capacity: 12,
      );

      const expected =
          '🏐 *Pelada de Domingo* — 22/11\n'
          '✅ Confirmados (0/12)\n'
          '_Ninguém confirmado ainda_\n\n'
          '⏳ Espera (1)\n'
          '1. Duda';

      expect(text, expected);
    });

    test('ninguém confirmado e sem espera', () {
      final text = attendanceText(
        turmaName: 'Pelada Vazia',
        date: DateTime(2026, 1, 9),
        confirmed: [],
        waitlist: [],
      );

      const expected =
          '🏐 *Pelada Vazia* — 09/01\n'
          '✅ Confirmados (0)\n'
          '_Ninguém confirmado ainda_';

      expect(text, expected);
    });
  });

  group('teamsText', () {
    test('exemplo com times sorteados e banco de reservas', () {
      final text = teamsText(
        teams: [
          (name: 'Time A', players: ['Ana', 'Bruno']),
          (name: 'Time B', players: ['Caio']),
        ],
        bench: ['Duda', 'Edu'],
      );

      const expected =
          '🏐 *Times sorteados*\n\n'
          '*Time A* (2)\n'
          '• Ana\n'
          '• Bruno\n\n'
          '*Time B* (1)\n'
          '• Caio\n\n'
          '🪑 Banco: Duda, Edu';

      expect(text, expected);
    });

    test('time com 6 jogadores reflete contagem 6', () {
      final text = teamsText(
        teams: [
          (
            name: 'Time A',
            players: ['Ana', 'Bruno', 'Caio', 'Daniel', 'Edu', 'Fabio'],
          ),
        ],
      );

      const expected =
          '🏐 *Times sorteados*\n\n'
          '*Time A* (6)\n'
          '• Ana\n'
          '• Bruno\n'
          '• Caio\n'
          '• Daniel\n'
          '• Edu\n'
          '• Fabio';

      expect(text, expected);
    });

    test('banco vazio omite linha do banco', () {
      final text = teamsText(
        teams: [
          (name: 'Time A', players: ['Ana']),
        ],
        bench: [],
      );

      const expected =
          '🏐 *Times sorteados*\n\n'
          '*Time A* (1)\n'
          '• Ana';

      expect(text, expected);
    });

    test('lista de times vazia e banco vazio', () {
      final text = teamsText(teams: []);
      expect(text, '🏐 *Times sorteados*');
    });

    test('time sem jogadores', () {
      final text = teamsText(teams: [(name: 'Time A', players: [])]);
      expect(text, '🏐 *Times sorteados*\n\n*Time A* (0)');
    });
  });

  group('queueText', () {
    test('exemplo com time na fila', () {
      final text = queueText(
        queue: [
          (name: 'Time C', players: ['Ana', 'Bruno']),
        ],
      );

      const expected =
          '🔁 *Fila*\n'
          '1º Time C — Ana, Bruno';

      expect(text, expected);
    });

    test('múltiplos times na fila mantêm ordem ordinal', () {
      final text = queueText(
        queue: [
          (name: 'Time C', players: ['Ana', 'Bruno']),
          (name: 'Time D', players: ['Carla', 'Diego']),
        ],
      );

      const expected =
          '🔁 *Fila*\n'
          '1º Time C — Ana, Bruno\n'
          '2º Time D — Carla, Diego';

      expect(text, expected);
    });

    test('fila vazia exibe aviso em itálico', () {
      final text = queueText(queue: []);
      expect(text, '🔁 *Fila*\n_Fila vazia_');
    });

    test('time na fila sem jogadores exibe apenas o nome', () {
      final text = queueText(queue: [(name: 'Time C', players: [])]);
      expect(text, '🔁 *Fila*\n1º Time C');
    });
  });

  group('matchResultText', () {
    test('exemplo exato do brief com vitória do mandante', () {
      final text = matchResultText(
        homeName: 'Time A',
        awayName: 'Time B',
        sets: [(25, 20), (18, 25), (15, 12)],
      );

      const expected =
          '🏆 *Time A 2 × 1 Time B*\n'
          'Sets: 25-20 · 18-25 · 15-12';

      expect(text, expected);
    });

    test('vitória do visitante', () {
      final text = matchResultText(
        homeName: 'Time A',
        awayName: 'Time B',
        sets: [(20, 25), (19, 25)],
      );

      const expected =
          '🏆 *Time A 0 × 2 Time B*\n'
          'Sets: 20-25 · 19-25';

      expect(text, expected);
    });

    test('empate em sets usa aperto de mãos', () {
      final text = matchResultText(
        homeName: 'Time A',
        awayName: 'Time B',
        sets: [(25, 20), (18, 25)],
      );

      const expected =
          '🤝 *Time A 1 × 1 Time B*\n'
          'Sets: 25-20 · 18-25';

      expect(text, expected);
    });

    test('sem sets exibe apenas o título com 0 × 0 e aperto de mãos', () {
      final text = matchResultText(
        homeName: 'Time A',
        awayName: 'Time B',
        sets: [],
      );

      const expected = '🤝 *Time A 0 × 0 Time B*';

      expect(text, expected);
    });
  });

  group('regras gerais de formatação', () {
    test('nenhum texto termina com newline ou espaços residuais', () {
      final outputs = [
        attendanceText(
          turmaName: 'Vôlei',
          date: DateTime(2026, 1, 1),
          confirmed: ['A'],
          waitlist: ['B'],
          capacity: 10,
        ),
        attendanceText(
          turmaName: 'Vôlei',
          date: DateTime(2026, 1, 1),
          confirmed: [],
          waitlist: [],
        ),
        teamsText(
          teams: [
            (name: 'A', players: ['P1']),
          ],
          bench: ['P2'],
        ),
        teamsText(teams: []),
        queueText(
          queue: [
            (name: 'A', players: ['P1']),
          ],
        ),
        queueText(queue: []),
        matchResultText(homeName: 'A', awayName: 'B', sets: [(25, 20)]),
        matchResultText(homeName: 'A', awayName: 'B', sets: []),
      ];

      for (final out in outputs) {
        expect(out.endsWith('\n'), isFalse);
        for (final line in out.split('\n')) {
          expect(line, equals(line.trimRight()));
        }
      }
    });
  });
}
