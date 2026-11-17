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
  const PeladaController(this.ref);

  final Ref ref;

  Future<bool> _hasActiveMatch() async {
    final matchRepo = ref.read(matchRepositoryProvider);
    final allMatches = await matchRepo.getAllMatches();
    return allMatches.any((m) {
      final s = m.status.toLowerCase();
      return s == 'em_andamento' || s == 'pausada';
    });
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
  }) async {
    if (await _hasActiveMatch()) {
      return false;
    }

    final sessionRepo = ref.read(peladaSessionRepositoryProvider);
    await sessionRepo.startSession(
      teams: teams,
      bench: bench,
      regras: jsonEncode(rules.toJson()),
    );

    await startNextMatch();
    return true;
  }

  /// Cria a próxima partida com base no topo da fila (playing[0] x playing[1]).
  /// Se não houver sessão ativa ou se houver partida ativa, retorna null.
  /// Caso algum time esteja incompleto (< rules.playersPerSide), completa
  /// emprestando jogadores do último time de waiting (o perdedor anterior).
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

    final donorTeamId = queue.waiting.isNotEmpty ? queue.waiting.last : null;
    final donorTeam = donorTeamId != null ? teamMap[donorTeamId] : null;
    final donorPlayerIds = donorTeam?.playerIds ?? const <String>[];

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

    final matchId = DateTime.now().microsecondsSinceEpoch.toString();
    final matchRepo = ref.read(matchRepositoryProvider);
    await matchRepo.createMatch(
      MatchesCompanion.insert(
        id: matchId,
        regras: activeSession.regras.isNotEmpty
            ? activeSession.regras
            : jsonEncode(rules.toJson()),
        times: jsonEncode(matchTeams.toJson()),
        status: 'em_andamento',
        createdAt: Value(DateTime.now()),
      ),
    );

    return matchId;
  }

  /// Registra a vitória do time vencedor na fila da sessão ativa.
  /// Caso a partida não tenha identificadores de time da sessão, ou se não
  /// corresponder ao jogo atual em quadra, não faz nada.
  Future<void> recordResult(MatchEntry match, Side winner) async {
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
    if (homeTeamId == null || awayTeamId == null) {
      return;
    }

    final sessionRepo = ref.read(peladaSessionRepositoryProvider);
    final activeSession = await sessionRepo.getActiveSession();
    if (activeSession == null) return;

    final queue = PeladaSessionRepository.decodeQueue(activeSession.queue);
    final playing = queue.playing;
    final hasBoth =
        playing.contains(homeTeamId) && playing.contains(awayTeamId);
    if (!hasBoth) return;

    final winnerTeamId = winner == Side.home ? homeTeamId : awayTeamId;
    await sessionRepo.recordWin(activeSession.id, winnerTeamId);
  }
}
