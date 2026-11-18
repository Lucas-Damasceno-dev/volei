import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/season/season.dart';

RallyTouchRecord t(String id, String skill, [String q = '#']) =>
    RallyTouchRecord(playerId: id, playerName: id, skill: skill, quality: q);

SeasonMatch m(
  String id,
  Side? winner, {
  List<String> home = const ['ana', 'bia'],
  List<String> away = const ['caio', 'duda'],
  List<MatchEvent> events = const [],
  int day = 1,
}) => SeasonMatch(
  id: id,
  homeIds: home,
  awayIds: away,
  winner: winner,
  events: events,
  playedAt: DateTime(2026, 11, day),
);

Achievement of(List<Achievement> list, AchievementId id) =>
    list.firstWhere((a) => a.id == id);

void main() {
  group('seasonRanking', () {
    test('ordena por Elo e conta jogos, vitórias e MVPs', () {
      final rows = seasonRanking(
        const [
          SeasonPlayer(id: 'ana', name: 'Ana', elo: 1250),
          SeasonPlayer(id: 'caio', name: 'Caio', elo: 1300),
          SeasonPlayer(id: 'zeca', name: 'Zeca', elo: 1500), // não jogou
        ],
        [
          m(
            'm1',
            Side.home,
            events: [
              RallyWon(1, Side.home, touches: [t('ana', 'attack')]),
            ],
          ),
          m('m2', Side.away),
        ],
      );
      expect(rows.map((r) => r.playerId), ['caio', 'ana']);
      final ana = rows.last;
      expect((ana.games, ana.wins, ana.mvps, ana.winRate), (2, 1, 1, 50));
      expect(rows.first.mvps, 0);
    });

    test('empate de Elo desempata por vitórias', () {
      final rows = seasonRanking(
        const [
          SeasonPlayer(id: 'ana', name: 'Ana'),
          SeasonPlayer(id: 'caio', name: 'Caio'),
        ],
        [m('m1', Side.away)],
      );
      expect(rows.first.playerId, 'caio');
    });
  });

  group('achievementsFor', () {
    test('sem jogos: tudo bloqueado, na ordem do enum', () {
      final list = achievementsFor('ana', const []);
      expect(list.map((a) => a.id), AchievementId.values);
      expect(list.any((a) => a.unlocked), isFalse);
    });

    test('sequência usa ordem cronológica, não a da lista', () {
      final list = achievementsFor('ana', [
        m('a', Side.home, day: 3),
        m('b', Side.away, day: 1),
        m('c', Side.home, day: 2),
        m('d', Side.home, day: 4),
      ]);
      expect(of(list, AchievementId.streak).progress, 3);
      expect(of(list, AchievementId.streak).unlocked, isTrue);
      expect(of(list, AchievementId.firstGame).unlocked, isTrue);
    });

    test('conta aces, bloqueios e defesas perfeitas de ralis efetivos', () {
      final list = achievementsFor('ana', [
        m(
          'm1',
          Side.home,
          events: [
            RallyWon(
              1,
              Side.home,
              touches: [
                for (var i = 0; i < 5; i++) t('ana', 'serve'),
                t('ana', 'block'),
                t('ana', 'dig'),
                t('ana', 'reception'),
                t('ana', 'block', '+'),
                t('bia', 'block'),
              ],
            ),
            RallyWon(2, Side.home, touches: [t('ana', 'block')]),
            const RallyRemoved(3, targetSeq: 2),
          ],
        ),
      ]);
      expect(of(list, AchievementId.ace).progress, 5);
      expect(of(list, AchievementId.ace).unlocked, isTrue);
      expect(of(list, AchievementId.wall).progress, 1);
      expect(of(list, AchievementId.goldenLibero).progress, 2);
      expect(of(list, AchievementId.mvp).unlocked, isTrue);
    });

    test('dupla imbatível: vitórias com o mesmo parceiro', () {
      final list = achievementsFor('ana', [
        for (var i = 1; i <= 5; i++) m('w$i', Side.home, day: i),
        m('x', Side.home, home: ['ana', 'caio'], away: ['bia'], day: 6),
      ]);
      expect(of(list, AchievementId.dreamDuo).progress, 5);
      expect(of(list, AchievementId.dreamDuo).unlocked, isTrue);
    });

    test('presença vem de fora', () {
      final list = achievementsFor('ana', const [], attendances: 10);
      expect(of(list, AchievementId.attendance).unlocked, isTrue);
    });
  });
}
