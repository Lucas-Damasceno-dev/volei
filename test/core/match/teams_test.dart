import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/teams.dart';

void main() {
  group('MatchTeams', () {
    test('criação com valores padrão resulta em nomes e listas vazios', () {
      const teams = MatchTeams();
      expect(teams.homeName, isEmpty);
      expect(teams.awayName, isEmpty);
      expect(teams.homePlayerIds, isEmpty);
      expect(teams.awayPlayerIds, isEmpty);
    });

    test('criação com parâmetros nomeados', () {
      const named = MatchTeams(
        homeName: 'Laranja',
        awayName: 'Azul',
        homePlayerIds: ['p1', 'p2'],
        awayPlayerIds: ['p3', 'p4'],
      );
      expect(named.homeName, 'Laranja');
      expect(named.awayName, 'Azul');
      expect(named.homePlayerIds, ['p1', 'p2']);
      expect(named.awayPlayerIds, ['p3', 'p4']);
    });

    test(
      'toJson serializa para chaves home, away, homePlayers, awayPlayers',
      () {
        const teams = MatchTeams(
          homeName: 'Time A',
          awayName: 'Time B',
          homePlayerIds: ['a1', 'a2'],
          awayPlayerIds: ['b1', 'b2'],
        );

        final json = teams.toJson();
        expect(json, {
          'home': 'Time A',
          'away': 'Time B',
          'homePlayers': ['a1', 'a2'],
          'awayPlayers': ['b1', 'b2'],
        });
      },
    );

    test('ida e volta (round-trip) JSON preserva todos os campos', () {
      const original = MatchTeams(
        homeName: 'Os Incríveis',
        awayName: 'Os Lendários',
        homePlayerIds: ['id1', 'id2', 'id3'],
        awayPlayerIds: ['id4', 'id5'],
      );

      final serialized = original.toJson();
      final reconstructed = MatchTeams.fromJson(serialized);

      expect(reconstructed, equals(original));
      expect(reconstructed.homeName, original.homeName);
      expect(reconstructed.awayName, original.awayName);
      expect(reconstructed.homePlayerIds, original.homePlayerIds);
      expect(reconstructed.awayPlayerIds, original.awayPlayerIds);
    });

    test('fromJson tolera formato antigo (só home e away, listas vazias)', () {
      final oldJson = <String, dynamic>{
        'home': 'Time Antigo 1',
        'away': 'Time Antigo 2',
      };

      final teams = MatchTeams.fromJson(oldJson);
      expect(teams.homeName, 'Time Antigo 1');
      expect(teams.awayName, 'Time Antigo 2');
      expect(teams.homePlayerIds, isEmpty);
      expect(teams.awayPlayerIds, isEmpty);
    });

    test('fromJson tolera JSON vazio usando padrões', () {
      final teams = MatchTeams.fromJson(const {});
      expect(teams.homeName, isEmpty);
      expect(teams.awayName, isEmpty);
      expect(teams.homePlayerIds, isEmpty);
      expect(teams.awayPlayerIds, isEmpty);
    });

    test('tryParse com string válida completa', () {
      final raw = jsonEncode({
        'home': 'Time Laranja',
        'away': 'Time Azul',
        'homePlayers': ['p1', 'p2'],
        'awayPlayers': ['p3', 'p4'],
      });

      final teams = MatchTeams.tryParse(raw);
      expect(teams.homeName, 'Time Laranja');
      expect(teams.awayName, 'Time Azul');
      expect(teams.homePlayerIds, ['p1', 'p2']);
      expect(teams.awayPlayerIds, ['p3', 'p4']);
    });

    test('tryParse com formato antigo (apenas home e away)', () {
      final raw = jsonEncode({'home': 'Laranja', 'away': 'Azul'});

      final teams = MatchTeams.tryParse(raw);
      expect(teams.homeName, 'Laranja');
      expect(teams.awayName, 'Azul');
      expect(teams.homePlayerIds, isEmpty);
      expect(teams.awayPlayerIds, isEmpty);
    });

    test(
      'tryParse com string vazia ou apenas espaços retorna MatchTeams vazio',
      () {
        expect(MatchTeams.tryParse(''), equals(const MatchTeams()));
        expect(MatchTeams.tryParse('   '), equals(const MatchTeams()));
        expect(MatchTeams.tryParse(null), equals(const MatchTeams()));
      },
    );

    test('tryParse com JSON inválido ou formato inesperado devolve MatchTeams vazio', () {
      expect(MatchTeams.tryParse('not-json'), equals(const MatchTeams()));
      expect(
        MatchTeams.tryParse('{invalid: json}'),
        equals(const MatchTeams()),
      );
      expect(MatchTeams.tryParse('123'), equals(const MatchTeams()));
      expect(
        MatchTeams.tryParse('["array", "não", "map"]'),
        equals(const MatchTeams()),
      );
      expect(MatchTeams.tryParse('"string"'), equals(const MatchTeams()));
    });

    test('copyWith atualiza apenas os campos especificados', () {
      const initial = MatchTeams(
        homeName: 'A',
        awayName: 'B',
        homePlayerIds: ['1'],
        awayPlayerIds: ['2'],
      );

      final updated = initial.copyWith(
        homeName: 'Novo A',
        homePlayerIds: ['1', '3'],
      );
      expect(updated.homeName, 'Novo A');
      expect(updated.awayName, 'B');
      expect(updated.homePlayerIds, ['1', '3']);
      expect(updated.awayPlayerIds, ['2']);
    });

    test('homeTeamId e awayTeamId: ida e volta JSON e serialização', () {
      const teams = MatchTeams(
        homeName: 'Time 1',
        awayName: 'Time 2',
        homePlayerIds: ['p1'],
        awayPlayerIds: ['p2'],
        homeTeamId: 't-home',
        awayTeamId: 't-away',
      );

      final json = teams.toJson();
      expect(json['homeTeamId'], equals('t-home'));
      expect(json['awayTeamId'], equals('t-away'));

      final reconstructed = MatchTeams.fromJson(json);
      expect(reconstructed, equals(teams));
      expect(reconstructed.homeTeamId, equals('t-home'));
      expect(reconstructed.awayTeamId, equals('t-away'));
    });

    test('homeTeamId e awayTeamId: ausência no JSON é tolerada e omitida no toJson', () {
      const withoutIds = MatchTeams(homeName: 'Time 1', awayName: 'Time 2');

      final json = withoutIds.toJson();
      expect(json.containsKey('homeTeamId'), isFalse);
      expect(json.containsKey('awayTeamId'), isFalse);

      final parsed = MatchTeams.fromJson({'home': 'Time 1', 'away': 'Time 2'});
      expect(parsed.homeTeamId, isNull);
      expect(parsed.awayTeamId, isNull);
      expect(parsed, equals(withoutIds));
    });
  });
}
