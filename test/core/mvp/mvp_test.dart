import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/core/mvp/mvp.dart';

RallyTouchRecord t(String id, String skill, String q) => RallyTouchRecord(
  playerId: id,
  playerName: id.toUpperCase(),
  skill: skill,
  quality: q,
);

void main() {
  test('sem toques atribuídos retorna null', () {
    expect(electMvp(const []), isNull);
    expect(
      electMvp([
        const RallyWon(
          1,
          Side.home,
          touches: [RallyTouchRecord(skill: 'attack', quality: '#')],
        ),
      ]),
      isNull,
    );
  });

  test('ataque certeiro supera recepções', () {
    final mvp = electMvp([
      RallyWon(
        1,
        Side.home,
        touches: [t('ana', 'reception', '#'), t('bia', 'attack', '#')],
      ),
      RallyWon(2, Side.home, touches: [t('bia', 'serve', '#')]),
    ]);
    expect(mvp!.playerId, 'bia');
    expect(mvp.playerName, 'BIA');
    expect(mvp.points, 2);
    expect(mvp.score, 6);
  });

  test('erros descontam pontos', () {
    final mvp = electMvp([
      RallyWon(1, Side.home, touches: [t('bia', 'attack', '#')]),
      RallyWon(2, Side.away, touches: [t('bia', 'attack', '=')]),
      RallyWon(3, Side.home, touches: [t('caio', 'block', '#')]),
    ]);
    expect(mvp!.playerId, 'caio');
    expect(mvp.errors, 0);
  });

  test('bônus do time vencedor decide empate de pontuação', () {
    final log = [
      RallyWon(1, Side.home, touches: [t('ana', 'attack', '#')]),
      RallyWon(2, Side.away, touches: [t('zeca', 'attack', '#')]),
    ];
    expect(electMvp(log)!.playerId, 'ana'); // desempate por id
    expect(electMvp(log, winnerIds: {'zeca'})!.playerId, 'zeca');
  });

  test('ignora ralis removidos e desfeitos', () {
    final mvp = electMvp([
      RallyWon(1, Side.home, touches: [t('ana', 'attack', '#')]),
      RallyWon(
        2,
        Side.home,
        touches: [t('bia', 'attack', '#'), t('bia', 'serve', '#')],
      ),
      const RallyRemoved(3, targetSeq: 2),
      RallyWon(
        4,
        Side.home,
        touches: [t('caio', 'attack', '#'), t('caio', 'block', '#')],
      ),
      const UndoLast(5),
    ]);
    expect(mvp!.playerId, 'ana');
  });
}
