import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/rotation/rotation.dart';

void main() {
  group('rotateClockwise', () {
    test('zona 2 vai para a 1, zona 1 vai para a 6', () {
      // índice 0 = zona 1
      const r1 = ['Lev', 'Pt1', 'C1', 'Op', 'Pt2', 'C2'];
      final r2 = rotateClockwise(r1);
      expect(r2, ['Pt1', 'C1', 'Op', 'Pt2', 'C2', 'Lev']);
      expect(r2[5], 'Lev', reason: 'levantador da zona 1 vai para a 6');
      expect(r1.first, 'Lev', reason: 'não altera a entrada');
    });

    test('6 rotações voltam ao início', () {
      var z = [1, 2, 3, 4, 5, 6];
      for (var i = 0; i < 6; i++) {
        z = rotateClockwise(z);
      }
      expect(z, [1, 2, 3, 4, 5, 6]);
    });

    test('exige 6 posições', () {
      expect(() => rotateClockwise([1, 2, 3]), throwsArgumentError);
    });
  });

  group('overlapFaults (FIVB 7.4)', () {
    // Formação-base legal: rede y=1, fundo y=6; x 1 (esq), 4.5 (meio), 8 (dir).
    Map<int, CourtPos> base() => {
      4: const CourtPos(1, 1),
      3: const CourtPos(4.5, 1),
      2: const CourtPos(8, 1),
      5: const CourtPos(1, 6),
      6: const CourtPos(4.5, 6),
      1: const CourtPos(8, 6),
    };

    test('formação-base é legal', () {
      expect(overlapFaults(base()), isEmpty);
    });

    test('recepção em W (levantador infiltrando da 1) é legal', () {
      final w = {
        4: const CourtPos(0.8, 4.5),
        3: const CourtPos(5, 0.6),
        2: const CourtPos(8.6, 0.8),
        5: const CourtPos(1.5, 7),
        6: const CourtPos(5.2, 6.5),
        1: const CourtPos(8.4, 3.5),
      };
      expect(overlapFaults(w), isEmpty);
    });

    test('central da rede atrás do seu par do fundo', () {
      final p = base()..[3] = const CourtPos(4.5, 7);
      expect(overlapFaults(p), [const OverlapFault(3, 6)]);
    });

    test('ponteiro da 4 à direita do central da 3', () {
      final p = base()..[4] = const CourtPos(5, 1);
      expect(overlapFaults(p), [const OverlapFault(4, 3)]);
    });

    test('só pares exigidos: zona 1 à esquerda da 5 não é falta por si', () {
      // 6 fica mais à esquerda que a 5? não: aqui 5 < 6 < 1 é violado só em (5,6).
      final p = base()
        ..[6] =
            const CourtPos(0.5, 6) // 6 à esquerda da 5
        ..[1] = const CourtPos(3, 6); // 1 à direita da 6 → ok
      expect(overlapFaults(p), [const OverlapFault(5, 6)]);
    });

    test('posições iguais contam como falta (desigualdade estrita)', () {
      final p = base()..[2] = const CourtPos(8, 6); // mesma linha do par da 1
      expect(overlapFaults(p), [const OverlapFault(2, 1)]);
    });

    test('várias faltas saem na ordem documentada', () {
      final p = base()
        ..[4] =
            const CourtPos(1, 9) // atrás da 5 → (4,5)
        ..[6] = const CourtPos(9, 6); // à direita da 1 → (6,1)
      expect(overlapFaults(p), [
        const OverlapFault(4, 5),
        const OverlapFault(6, 1),
      ]);
    });

    test('exige as 6 zonas', () {
      final p = base()..remove(6);
      expect(() => overlapFaults(p), throwsArgumentError);
    });
  });

  group('applyLibero', () {
    // R1 5-1: zona1 Lev, 2 Pt1, 3 C1, 4 Op, 5 Pt2, 6 C2
    const r1 = ['Lev', 'Pt1', 'C1', 'Op', 'Pt2', 'C2'];
    const middles = {'C1', 'C2'};

    test('central no fundo (zona 6) sai para o líbero', () {
      final z = applyLibero(
        r1,
        middles: middles,
        libero: 'Lib',
        phase: Phase.receive,
      );
      expect(z, ['Lev', 'Pt1', 'C1', 'Op', 'Pt2', 'Lib']);
    });

    test('central na rede não é substituído', () {
      final z = applyLibero(
        r1,
        middles: middles,
        libero: 'Lib',
        phase: Phase.receive,
      );
      expect(z[2], 'C1');
    });

    test('central na zona 1: líbero entra na recepção, mas não saca', () {
      // C1 na zona 1
      const r = ['C1', 'Op', 'Pt2', 'C2', 'Lev', 'Pt1'];
      final rec = applyLibero(
        r,
        middles: middles,
        libero: 'Lib',
        phase: Phase.receive,
      );
      expect(rec.first, 'Lib');
      final srv = applyLibero(
        r,
        middles: middles,
        libero: 'Lib',
        phase: Phase.serve,
      );
      expect(srv.first, 'C1', reason: 'o central da zona 1 saca');
    });

    test('central na zona 5 sai em qualquer fase', () {
      const r = ['Pt2', 'C2', 'Lev', 'Pt1', 'C1', 'Op'];
      for (final ph in Phase.values) {
        expect(
          applyLibero(r, middles: middles, libero: 'Lib', phase: ph)[4],
          'Lib',
        );
      }
    });

    test('não altera a entrada e exige 6 posições', () {
      final input = List<String>.of(r1);
      applyLibero(input, middles: middles, libero: 'Lib', phase: Phase.receive);
      expect(input, r1);
      expect(
        () => applyLibero(
          ['a'],
          middles: middles,
          libero: 'Lib',
          phase: Phase.serve,
        ),
        throwsArgumentError,
      );
    });
  });
}
