import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/match/match.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/providers.dart';
import 'package:volei/data/repositories/player_repository.dart';
import 'package:volei/data/session.dart';
import 'package:volei/features/drill_player/drill_player.dart';
import 'package:volei/features/scout/scout.dart';
import 'package:volei/features/settings/settings.dart';
import 'package:volei/ui/court_cues.dart';

import '../helpers/db.dart';

class FakeCourtCues implements CourtCues {
  int points = 0;
  int sideOuts = 0;
  int matchWins = 0;
  int timerDones = 0;
  int setAdvances = 0;

  @override
  Future<void> playPoint() async => points++;

  @override
  Future<void> playSideOut() async => sideOuts++;

  @override
  Future<void> playMatchWon() async => matchWins++;

  @override
  Future<void> playTimerDone() async => timerDones++;

  @override
  Future<void> playSetAdvance() async => setAdvances++;
}

void main() {
  group('CourtCues & Scout touches integration', () {
    late AppDatabase db;
    late FakeCourtCues cues;
    late ProviderContainer container;

    setUp(() {
      db = memoryDb();
      cues = FakeCourtCues();
      container = ProviderContainer(
        overrides: [
          dbOverride(db),
          courtCuesProvider.overrideWithValue(cues),
          drillPlayerAutoTimersProvider.overrideWithValue(false),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('Scout dispara point/sideOut/matchWon, persiste touches e respeita settings', () async {
      await PlayerRepository(db).createPlayer(
        PlayersCompanion.insert(
          id: 'p-raf',
          nome: 'Rafael',
          apelido: const Value('Raf'),
          posicao: 'opposite',
          mao: 'right',
        ),
      );

      // Cria partida rápida de 2 pontos para testar ponto, side-out e vitória
      await container
          .read(matchRepositoryProvider)
          .createMatch(
            MatchesCompanion.insert(
              id: 'm-cues',
              regras: '{"setsToWin":1,"pointsPerSet":2,"tieBreakPoints":2,"minLead":1,"playersPerSide":6}',
              times: '{"home":"Laranja","away":"Azul","homePlayers":["p-raf"],"awayPlayers":[]}',
              status: MatchStatus.inProgress,
            ),
          );

      // Mantém providers vivos durante o teste e aguarda streams iniciais
      final matchSub = container.listen(activeMatchProvider, (_, _) {});
      final playersSub = container.listen(playersProvider, (_, _) {});
      final scoutSub = container.listen(scoutProvider, (_, _) {});
      addTearDown(matchSub.close);
      addTearDown(playersSub.close);
      addTearDown(scoutSub.close);

      await container.read(activeMatchProvider.future);
      await container.read(playersProvider.future);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final scout = container.read(scoutProvider.notifier);
      // Garante seleção de Raf (índice 0 porque preferredIds tem p-raf)
      expect(container.read(scoutProvider).roster.first.id, 'p-raf');
      scout.selectPlayer(0);
      scout.selectSkill(ScoutSkill.recepcao);
      scout.recordTouch(ScoutQuality.good);
      scout.selectSkill(ScoutSkill.ataque);
      scout.recordTouch(ScoutQuality.point);

      // Aguarda gravação assíncrona no banco
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Home já estava sacando -> ponto normal (1–0)
      expect(cues.points, 1);
      expect(cues.sideOuts, 0);

      // Verifica se os 2 touches foram persistidos no RallyWon
      final events = await container
          .read(matchEventRepositoryProvider)
          .getEvents('m-cues');
      expect(events, hasLength(1));
      final rw = events.single as RallyWon;
      expect(rw.touches, hasLength(2));
      expect(rw.touches[0].playerId, 'p-raf');
      expect(rw.touches[0].skill, 'reception');
      expect(rw.touches[0].quality, '+');
      expect(rw.touches[1].skill, 'attack');
      expect(rw.touches[1].quality, '#');

      // Desativa sons nas configurações e faz side-out -> não deve tocar
      container.read(settingsProvider.notifier).toggleCourtSounds();
      scout.recordOppPoint();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(cues.sideOuts, 0);

      // Reativa e fecha o jogo (2–1) -> matchWon
      container.read(settingsProvider.notifier).toggleCourtSounds();
      scout.recordOurPoint();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(cues.matchWins, 1);
    });

    test('DrillPlayer dispara playTimerDone e playSetAdvance', () {
      final player = container.read(drillPlayerControllerProvider.notifier);
      // Avança série após atingir maxReps (10)
      for (var i = 0; i < 10; i++) {
        player.addRep();
      }
      expect(cues.setAdvances, 1);

      // Zera o relógio tick a tick
      final initialSec = container
          .read(drillPlayerControllerProvider)
          .secondsLeft;
      for (var i = 0; i < initialSec; i++) {
        player.tickClock();
      }
      expect(cues.timerDones, 1);
    });
  });
}
