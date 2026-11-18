import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/match/match.dart';
import '../../core/match/teams.dart';
import '../../core/queue/pelada_team.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../data/repositories/pelada_session_repository.dart';

/// Provider do controller da pelada (gerenciamento de sessão, fila e próximas partidas).
final peladaControllerProvider = Provider<PeladaController>((ref) {
  return PeladaController(ref);
});

/// Controller não-visual para orquestrar a pelada:
/// criação da sessão, avanço da fila e criação das partidas correspondentes.
class PeladaController {
  PeladaController(this.ref);

  final Ref ref;
  final Set<String> _recordedMatchIds = {};

  static int _lastMatchIdMicros = 0;

  static String _nextMatchId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final next = now > _lastMatchIdMicros ? now : _lastMatchIdMicros + 1;
    _lastMatchIdMicros = next;
    return next.toString();
  }

  static bool isActiveMatchStatus(String status) {
    return MatchStatus.isActive(status);
  }

  Future<bool> _hasActiveMatch() async {
    final matchRepo = ref.read(matchRepositoryProvider);
    final allMatches = await matchRepo.getAllMatches();
    return allMatches.any((m) => isActiveMatchStatus(m.status));
  }

  List<String> _collectDonorPlayerIds({
    required Map<String, PeladaTeam> teamMap,
    required List<String> waiting,
    required String? resting,
    required String rawBench,
  }) {
    final donors = <String>[];
    for (final teamId in waiting.reversed) {
      final team = teamMap[teamId];
      if (team != null) {
        donors.addAll(team.playerIds);
      }
    }
    if (resting != null) {
      final restingTeam = teamMap[resting];
      if (restingTeam != null) {
        donors.addAll(restingTeam.playerIds);
      }
    }
    if (rawBench.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBench);
        if (decoded is List) {
          for (final item in decoded) {
            final id = item?.toString().trim() ?? '';
            if (id.isNotEmpty) donors.add(id);
          }
        }
      } catch (_) {}
    }
    return donors;
  }

  List<String> _fillIncompleteTeam({
    required List<String> teamPlayerIds,
    required int neededSize,
    required List<String> donorPlayerIds,
    required Set<String> onCourt,
  }) {
    final result = List<String>.from(teamPlayerIds);
    if (result.length >= neededSize) {
      return result;
    }
    for (final playerId in donorPlayerIds) {
      if (result.length >= neededSize) break;
      if (!onCourt.contains(playerId)) {
        result.add(playerId);
        onCourt.add(playerId);
      }
    }
    return result;
  }

  /// Inicia uma nova sessão de pelada e cria a 1ª partida da fila.
  /// Se houver partida ativa (em_andamento ou pausada), retorna false.
  Future<bool> startPelada({
    required List<PeladaTeam> teams,
    required MatchRules rules,
    List<String> bench = const [],
    int winsToRest = 2,
  }) async {
    if (await _hasActiveMatch()) {
      return false;
    }

    final sessionRepo = ref.read(peladaSessionRepositoryProvider);
    await sessionRepo.startSession(
      teams: teams,
      bench: bench,
      winsToRest: winsToRest,
      regras: jsonEncode(rules.toJson()),
    );

    await startNextMatch();
    return true;
  }

  /// Cria a próxima partida com base no topo da fila (playing[0] x playing[1]).
  /// Se não houver sessão ativa ou se houver partida ativa, retorna null.
  /// Caso algum time esteja incompleto (< rules.playersPerSide), completa
  /// emprestando jogadores do último time de waiting (o perdedor anterior) e,
  /// se necessário, dos demais times fora de quadra ou banco.
  Future<String?> startNextMatch() async {
    final sessionRepo = ref.read(peladaSessionRepositoryProvider);
    final activeSession = await sessionRepo.getActiveSession();
    if (activeSession == null) {
      return null;
    }

    if (await _hasActiveMatch()) {
      return null;
    }

    final teams = PeladaSessionRepository.decodeTeams(activeSession.teams);
    final queue = PeladaSessionRepository.decodeQueue(activeSession.queue);

    if (queue.playing.length < 2) {
      return null;
    }

    final teamMap = {for (final t in teams) t.id: t};
    final homeId = queue.playing[0];
    final awayId = queue.playing[1];

    final homeTeam = teamMap[homeId] ?? PeladaTeam(id: homeId, name: homeId);
    final awayTeam = teamMap[awayId] ?? PeladaTeam(id: awayId, name: awayId);

    MatchRules rules = const MatchRules();
    if (activeSession.regras.isNotEmpty) {
      try {
        final decoded = jsonDecode(activeSession.regras);
        if (decoded is Map<String, dynamic>) {
          rules = MatchRules.fromJson(decoded);
        } else if (decoded is Map) {
          rules = MatchRules.fromJson(decoded.cast<String, dynamic>());
        }
      } catch (_) {}
    }

    final donorPlayerIds = _collectDonorPlayerIds(
      teamMap: teamMap,
      waiting: queue.waiting,
      resting: queue.resting,
      rawBench: activeSession.bench,
    );

    final onCourt = <String>{...homeTeam.playerIds, ...awayTeam.playerIds};

    final homePlayerIds = _fillIncompleteTeam(
      teamPlayerIds: homeTeam.playerIds,
      neededSize: rules.playersPerSide,
      donorPlayerIds: donorPlayerIds,
      onCourt: onCourt,
    );

    final awayPlayerIds = _fillIncompleteTeam(
      teamPlayerIds: awayTeam.playerIds,
      neededSize: rules.playersPerSide,
      donorPlayerIds: donorPlayerIds,
      onCourt: onCourt,
    );

    final matchTeams = MatchTeams(
      homeName: homeTeam.name,
      awayName: awayTeam.name,
      homeTeamId: homeId,
      awayTeamId: awayId,
      homePlayerIds: homePlayerIds,
      awayPlayerIds: awayPlayerIds,
    );

    final matchId = _nextMatchId();
    final matchRepo = ref.read(matchRepositoryProvider);
    await matchRepo.createMatch(
      MatchesCompanion.insert(
        id: matchId,
        regras: activeSession.regras.isNotEmpty
            ? activeSession.regras
            : jsonEncode(rules.toJson()),
        times: jsonEncode(matchTeams.toJson()),
        status: MatchStatus.inProgress,
        sessionId: Value(activeSession.id),
        createdAt: Value(DateTime.now()),
      ),
    );

    return matchId;
  }

  /// Registra a vitória do time vencedor na fila da sessão ativa.
  /// Caso a partida não tenha identificadores de time da sessão, ou se não
  /// corresponder ao jogo atual em quadra, não faz nada.
  Future<void> recordResult(MatchEntry match, Side winner) async {
    if (match.id.isNotEmpty && _recordedMatchIds.contains(match.id)) {
      return;
    }
    if (match.times.trim().isEmpty) return;
    final MatchTeams teams;
    try {
      final decoded = jsonDecode(match.times);
      if (decoded is! Map<String, dynamic>) {
        if (decoded is Map) {
          teams = MatchTeams.fromJson(decoded.cast<String, dynamic>());
        } else {
          return;
        }
      } else {
        teams = MatchTeams.fromJson(decoded);
      }
    } catch (_) {
      return;
    }

    final homeTeamId = teams.homeTeamId;
    final awayTeamId = teams.awayTeamId;
    if (homeTeamId == null || awayTeamId == null || homeTeamId == awayTeamId) {
      return;
    }

    final sessionRepo = ref.read(peladaSessionRepositoryProvider);
    final activeSession = await sessionRepo.getActiveSession();
    if (activeSession == null) return;

    if (match.sessionId != null && match.sessionId != activeSession.id) {
      return;
    }

    final queue = PeladaSessionRepository.decodeQueue(activeSession.queue);
    final playing = queue.playing;
    final hasBoth =
        playing.contains(homeTeamId) && playing.contains(awayTeamId);
    if (!hasBoth) return;

    if (match.id.isNotEmpty) {
      _recordedMatchIds.add(match.id);
    }
    final winnerTeamId = winner == Side.home ? homeTeamId : awayTeamId;
    await sessionRepo.recordWin(activeSession.id, winnerTeamId);
  }
}
