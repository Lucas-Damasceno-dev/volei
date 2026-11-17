import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/queue/pelada_team.dart';

void main() {
  group('PeladaTeam', () {
    test('criação com parâmetros padrão e nomeados', () {
      const team = PeladaTeam(
        id: 'team-1',
        name: 'Time Laranja',
        playerIds: ['p1', 'p2', 'p3'],
      );

      expect(team.id, 'team-1');
      expect(team.name, 'Time Laranja');
      expect(team.playerIds, ['p1', 'p2', 'p3']);
    });

    test('criação sem playerIds inicializa com lista vazia', () {
      const team = PeladaTeam(id: 'team-empty', name: 'Vazio');
      expect(team.playerIds, isEmpty);
    });

    test('ida e volta (round-trip) JSON preserva todos os campos', () {
      const original = PeladaTeam(
        id: 't-42',
        name: 'Time Verde',
        playerIds: ['u1', 'u2', 'u3'],
      );

      final json = original.toJson();
      expect(json, {
        'id': 't-42',
        'name': 'Time Verde',
        'playerIds': ['u1', 'u2', 'u3'],
      });

      final reconstructed = PeladaTeam.fromJson(json);
      expect(reconstructed, equals(original));
      expect(reconstructed.id, original.id);
      expect(reconstructed.name, original.name);
      expect(reconstructed.playerIds, original.playerIds);
    });

    test('fromJson tolera ausência de campos com defaults seguros', () {
      final team = PeladaTeam.fromJson(const {});
      expect(team.id, isEmpty);
      expect(team.name, isEmpty);
      expect(team.playerIds, isEmpty);
    });

    test('igualdade e hashCode', () {
      const a = PeladaTeam(id: '1', name: 'A', playerIds: ['p1', 'p2']);
      const b = PeladaTeam(id: '1', name: 'A', playerIds: ['p1', 'p2']);
      const c = PeladaTeam(id: '1', name: 'A', playerIds: ['p1', 'p3']);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('copyWith altera apenas os campos informados', () {
      const initial = PeladaTeam(id: '1', name: 'Original', playerIds: ['p1']);
      final updated = initial.copyWith(name: 'Novo Nome');

      expect(updated.id, '1');
      expect(updated.name, 'Novo Nome');
      expect(updated.playerIds, ['p1']);
    });
  });
}
