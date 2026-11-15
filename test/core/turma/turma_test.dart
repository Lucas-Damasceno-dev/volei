import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/turma/turma.dart';

// Toda quinta 19:30, 4 vagas (para os testes ficarem curtos).
const quinta = Recurrence(
  weekday: DateTime.thursday,
  hour: 19,
  minute: 30,
  capacity: 4,
);

void main() {
  group('datas', () {
    test('próximas quintas a partir de um domingo', () {
      final d = nextOccurrences(quinta, from: DateTime(2026, 11, 15), count: 3);
      expect(d, [
        DateTime(2026, 11, 19, 19, 30),
        DateTime(2026, 11, 26, 19, 30),
        DateTime(2026, 12, 3, 19, 30),
      ]);
    });

    test('mesmo dia: inclui se ainda não passou do horário', () {
      final antes = nextOccurrences(
        quinta,
        from: DateTime(2026, 11, 19, 18),
        count: 1,
      );
      expect(antes.single, DateTime(2026, 11, 19, 19, 30));
      final depois = nextOccurrences(
        quinta,
        from: DateTime(2026, 11, 19, 20),
        count: 1,
      );
      expect(depois.single, DateTime(2026, 11, 26, 19, 30));
    });

    test('pula datas canceladas (compara só o dia)', () {
      final d = nextOccurrences(
        quinta,
        from: DateTime(2026, 11, 15),
        count: 2,
        cancelled: {DateTime(2026, 11, 26)},
      );
      expect(d, [
        DateTime(2026, 11, 19, 19, 30),
        DateTime(2026, 12, 3, 19, 30),
      ]);
    });

    test('abertura da lista e fim da reserva dos fixos', () {
      final jogo = DateTime(2026, 11, 19, 19, 30);
      expect(listOpensAt(quinta, jogo), DateTime(2026, 11, 17, 19, 30));
      expect(fixedReserveEndsAt(quinta, jogo), DateTime(2026, 11, 18, 19, 30));
    });

    test('validações', () {
      expect(
        () => nextOccurrences(quinta, from: DateTime(2026), count: -1),
        throwsArgumentError,
      );
      expect(
        () => nextOccurrences(
          const Recurrence(weekday: 8, hour: 19),
          from: DateTime(2026),
          count: 1,
        ),
        throwsArgumentError,
      );
    });
  });

  group('lista de presença', () {
    test('confirma até encher; depois vai para a espera', () {
      var r = const Roster(capacity: 2);
      for (final id in ['a', 'b', 'c', 'd']) {
        r = confirmPresence(r, id);
      }
      expect(r.confirmed, ['a', 'b']);
      expect(r.waiting, ['c', 'd']);
      expect(r.isFull, isTrue);
    });

    test('confirmar de novo não muda nada', () {
      var r = confirmPresence(const Roster(capacity: 1), 'a');
      r = confirmPresence(r, 'b');
      final again = confirmPresence(confirmPresence(r, 'a'), 'b');
      expect(again.confirmed, ['a']);
      expect(again.waiting, ['b']);
    });

    test('desistência promove o primeiro da espera', () {
      var r = const Roster(
        capacity: 2,
        confirmed: ['a', 'b'],
        waiting: ['c', 'd'],
      );
      final ch = withdraw(r, 'a');
      expect(ch.roster.confirmed, ['b', 'c']);
      expect(ch.roster.waiting, ['d']);
      expect(ch.promoted, ['c']);

      r = ch.roster;
      final sai = withdraw(r, 'd');
      expect(sai.roster.waiting, isEmpty);
      expect(sai.promoted, isEmpty);
    });

    test(
      'vagas dos fixos ficam reservadas enquanto a reserva estiver ativa',
      () {
        // 4 vagas, 2 fixos (F1, F2) ainda não confirmaram → só 2 vagas para avulsos
        var r = const Roster(capacity: 4, fixedMembers: {'F1', 'F2'});
        for (final id in ['x', 'y', 'z']) {
          r = confirmPresence(r, id);
        }
        expect(r.confirmed, ['x', 'y']);
        expect(r.waiting, ['z']);
        expect(r.openSpotsForGuests, 0);

        r = confirmPresence(r, 'F1'); // fixo usa a reserva dele
        expect(r.confirmed, ['x', 'y', 'F1']);
        expect(r.openSpotsForGuests, 0, reason: 'F2 ainda tem vaga reservada');
      },
    );

    test('ao liberar a reserva, a espera sobe para as vagas livres', () {
      var r = const Roster(
        capacity: 4,
        fixedMembers: {'F1', 'F2'},
        confirmed: ['x', 'y', 'F1'],
        waiting: ['z', 'w'],
      );
      final ch = releaseFixedReserve(r);
      expect(ch.roster.reserveActive, isFalse);
      expect(ch.roster.confirmed, ['x', 'y', 'F1', 'z']);
      expect(ch.roster.waiting, ['w']);
      expect(ch.promoted, ['z']);

      // fixo que chega depois da reserva vai para a espera como todo mundo
      r = confirmPresence(ch.roster, 'F2');
      expect(r.waiting, ['w', 'F2']);
    });

    test(
      'desistência com reserva ativa não promove avulso para vaga de fixo',
      () {
        final r = const Roster(
          capacity: 3,
          fixedMembers: {'F1'},
          confirmed: ['x', 'y'],
          waiting: ['z'],
        );
        final ch = withdraw(r, 'x');
        expect(ch.roster.confirmed, ['y', 'z']);
        expect(ch.promoted, ['z']);
        final ch2 = withdraw(ch.roster, 'y');
        expect(ch2.promoted, isEmpty, reason: 'vaga restante é do F1');
        expect(ch2.roster.confirmed, ['z']);
      },
    );

    test('não altera a lista original', () {
      const r = Roster(capacity: 1, confirmed: ['a'], waiting: ['b']);
      withdraw(r, 'a');
      confirmPresence(r, 'c');
      expect(r.confirmed, ['a']);
      expect(r.waiting, ['b']);
    });
  });
}
