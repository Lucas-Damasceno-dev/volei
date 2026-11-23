import 'dart:math' as math;

import '../../core/draw/draw.dart';
import '../../l10n/l10n.dart';
import 'fixtures.dart';

/// Modo de formação de times.
enum DrawMode {
  /// Sorteio determinístico animado com código de verificação.
  liveDraw,

  /// Escolha alternada entre capitães (ordem em cobra) com timer.
  captains,
}

/// Objeto sentinela para permitir limpar valores opcionais em copyWith.
const Object _drawStateSentinel = Object();

/// Estado imutável da tela de sorteio/escolha de times.
class DrawState {
  const DrawState({
    required this.mode,
    required this.seed,
    required this.allPlayers,
    this.playersPerSide = 6,
    this.formatMode = '6v6',
    required this.isDrawing,
    required this.drawnCount,
    required this.settersAsCaptains,
    required this.draftTurn,
    required this.draftSecondsLeft,
    required this.draftTeamAPlayerIds,
    required this.draftTeamBPlayerIds,
    required this.liveDrawResult,
    required this.liveDrawSequence,
    this.selectedPlayerAId,
    this.selectedPlayerBId,
    this.manualSwapUsed = false,
    this.hegemonyApplied = false,
  });

  /// Cria o estado inicial a partir dos jogadores e seed.
  factory DrawState.initial({
    DrawMode initialMode = DrawMode.liveDraw,
    int seed = defaultDrawSeed,
    List<DrawPlayerInfo> players = const [],
    int playersPerSide = 6,
    String formatMode = '6v6',
  }) {
    if (players.length < 2) {
      return DrawState(
        mode: initialMode,
        seed: seed,
        allPlayers: List.unmodifiable(players),
        playersPerSide: playersPerSide,
        formatMode: formatMode,
        isDrawing: false,
        drawnCount: 0,
        settersAsCaptains: true,
        draftTurn: 0,
        draftSecondsLeft: 20,
        draftTeamAPlayerIds: const [],
        draftTeamBPlayerIds: const [],
        liveDrawResult: DrawResult(
          seed: seed,
          teams: const [[], []],
          strengths: const [0.0, 0.0],
        ),
        liveDrawSequence: const [],
      );
    }

    final drawRes = drawPeladaTeams(
      players.map((p) => p.toDrawPlayer()).toList(),
      seed: seed,
      playersPerSide: playersPerSide,
    );
    final sequence = buildSequence(drawRes);

    final setters = players.where((p) => p.isSetter).toList();
    final capA = setters.isNotEmpty ? setters[0].id : players[0].id;
    final capB = setters.length > 1
        ? setters[1].id
        : (players.length > 1 ? players[1].id : capA);

    return DrawState(
      mode: initialMode,
      seed: seed,
      allPlayers: List.unmodifiable(players),
      playersPerSide: playersPerSide,
      formatMode: formatMode,
      isDrawing: false,
      drawnCount: 0,
      settersAsCaptains: true,
      draftTurn: 0,
      draftSecondsLeft: 20,
      draftTeamAPlayerIds: List.unmodifiable([capA]),
      draftTeamBPlayerIds: List.unmodifiable([capB]),
      liveDrawResult: drawRes,
      liveDrawSequence: sequence,
    );
  }

  final DrawMode mode;
  final int seed;
  final List<DrawPlayerInfo> allPlayers;
  final int playersPerSide;
  final String formatMode;
  final bool isDrawing;
  final int drawnCount;
  final bool settersAsCaptains;
  final int draftTurn;
  final int draftSecondsLeft;
  final List<String> draftTeamAPlayerIds;
  final List<String> draftTeamBPlayerIds;
  final DrawResult liveDrawResult;
  final List<(String team, String playerId)> liveDrawSequence;
  final String? selectedPlayerAId;
  final String? selectedPlayerBId;
  final bool manualSwapUsed;
  final bool hegemonyApplied;

  static List<(String team, String playerId)> buildSequence(DrawResult res) {
    final seq = <(String team, String playerId)>[];
    if (res.teams.isEmpty) return const [];

    var maxLen = 0;
    for (final t in res.teams) {
      if (t.length > maxLen) maxLen = t.length;
    }

    for (var i = 0; i < maxLen; i++) {
      for (var t = 0; t < res.teams.length; t++) {
        if (i < res.teams[t].length) {
          final letter = String.fromCharCode(65 + t);
          seq.add((letter, res.teams[t][i]));
        }
      }
    }
    return List.unmodifiable(seq);
  }

  DrawPlayerInfo? playerById(String id) {
    for (final p in allPlayers) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Quantidade de escolhas no modo capitães.
  int get draftPicksCount => math.max(
    0,
    allPlayers.length -
        draftTeamAPlayerIds.length -
        draftTeamBPlayerIds.length +
        draftTurn,
  );

  /// Ordem das escolhas em cobra.
  List<String> get draftOrder => snakeOrder(draftPicksCount, first: 'A');

  /// Quantidade de times formados.
  int get teamCount {
    if (mode == DrawMode.liveDraw) {
      return math.max(2, liveDrawResult.teams.length);
    }
    return 2;
  }

  /// Jogadores revelados de um time específico (índice 0..teamCount-1).
  List<DrawPlayerInfo> teamPlayers(int teamIndex) {
    if (mode == DrawMode.liveDraw) {
      final letter = String.fromCharCode(65 + teamIndex);
      final ids = liveDrawSequence
          .take(drawnCount)
          .where((item) => item.$1 == letter)
          .map((item) => item.$2);
      return ids
          .map((id) => playerById(id))
          .whereType<DrawPlayerInfo>()
          .toList();
    }
    if (teamIndex == 0) return teamAPlayers;
    if (teamIndex == 1) return teamBPlayers;
    return const [];
  }

  /// Força revelada de um time específico.
  double teamStrength(int teamIndex) {
    return teamPlayers(teamIndex).fold<double>(0.0, (acc, p) => acc + p.rating);
  }

  /// Força formatada de um time específico.
  String teamStrengthFormatted(int teamIndex) {
    return teamStrength(teamIndex).toStringAsFixed(1).replaceAll('.', ',');
  }

  /// Indica se o time no índice fornecido é incompleto.
  bool isTeamIncomplete(int teamIndex) {
    if (mode != DrawMode.liveDraw) return false;
    if (allPlayers.length < 2 * playersPerSide) return false;
    final rest = allPlayers.length % playersPerSide;
    return rest > 0 && teamIndex == liveDrawResult.teams.length - 1;
  }

  /// Quantidade de times completos no sorteio ao vivo.
  int get completeTeamCount {
    if (allPlayers.length < 2 * playersPerSide) {
      return teamCount;
    }
    return allPlayers.length ~/ playersPerSide;
  }

  /// Diferença maior-menor entre os times completos do sorteio.
  double get completeTeamsSpread {
    final count = completeTeamCount;
    if (count <= 1 || liveDrawResult.strengths.isEmpty) return 0.0;
    final limit = math.min(count, liveDrawResult.strengths.length);
    var minS = liveDrawResult.strengths[0];
    var maxS = liveDrawResult.strengths[0];
    for (var i = 1; i < limit; i++) {
      final s = liveDrawResult.strengths[i];
      if (s < minS) minS = s;
      if (s > maxS) maxS = s;
    }
    return maxS - minS;
  }

  String get completeTeamsSpreadFormatted =>
      completeTeamsSpread.toStringAsFixed(1).replaceAll('.', ',');

  /// Jogadores revelados do time A.
  List<DrawPlayerInfo> get teamAPlayers {
    if (mode == DrawMode.liveDraw) {
      return teamPlayers(0);
    }
    return draftTeamAPlayerIds
        .map((id) => playerById(id))
        .whereType<DrawPlayerInfo>()
        .toList();
  }

  /// Jogadores revelados do time B.
  List<DrawPlayerInfo> get teamBPlayers {
    if (mode == DrawMode.liveDraw) {
      return teamPlayers(1);
    }
    return draftTeamBPlayerIds
        .map((id) => playerById(id))
        .whereType<DrawPlayerInfo>()
        .toList();
  }

  /// Jogadores disponíveis no modo capitães.
  List<DrawPlayerInfo> get availablePlayers {
    final allocated = {...draftTeamAPlayerIds, ...draftTeamBPlayerIds};
    return allPlayers.where((p) => !allocated.contains(p.id)).toList();
  }

  /// Soma das notas do time A.
  double get strengthA =>
      teamAPlayers.fold<double>(0.0, (acc, p) => acc + p.rating);

  /// Soma das notas do time B.
  double get strengthB =>
      teamBPlayers.fold<double>(0.0, (acc, p) => acc + p.rating);

  String get strengthAFormatted =>
      strengthA.toStringAsFixed(1).replaceAll('.', ',');

  String get strengthBFormatted =>
      strengthB.toStringAsFixed(1).replaceAll('.', ',');

  /// Elo médio dos jogadores do time A.
  int get avgEloA {
    final ps = teamAPlayers;
    if (ps.isEmpty) return 0;
    final sum = ps.fold<int>(0, (acc, p) => acc + p.playerElo);
    return (sum / ps.length).round();
  }

  /// Elo médio dos jogadores do time B.
  int get avgEloB {
    final ps = teamBPlayers;
    if (ps.isEmpty) return 0;
    final sum = ps.fold<int>(0, (acc, p) => acc + p.playerElo);
    return (sum / ps.length).round();
  }

  /// Probabilidade de vitória do Time A calculada pelo Elo médio (Pelada-v2).
  int get probA {
    if (teamAPlayers.isEmpty || teamBPlayers.isEmpty) return 50;
    final eA = avgEloA.toDouble();
    final eB = avgEloB.toDouble();
    final p = (100.0 / (1.0 + math.pow(10.0, (eB - eA) / 400.0))).round();
    return p.clamp(1, 99);
  }

  /// Probabilidade de vitória do Time B.
  int get probB => 100 - probA;

  /// Cobertura de levantador no time A.
  bool get hasSetterA => teamAPlayers.any((p) => p.isSetter);

  /// Cobertura de levantador no time B.
  bool get hasSetterB => teamBPlayers.any((p) => p.isSetter);

  /// Texto de cobertura posicional para o time A.
  String get coverageTextA =>
      hasSetterA ? '✓ tem levantador' : 'sem levantador';

  /// Texto de cobertura posicional para o time B.
  String get coverageTextB =>
      hasSetterB ? '✓ tem levantador' : 'sem levantador';

  /// Sugestão de troca para anti-hegemonia visando 50% de equilíbrio.
  ({DrawPlayerInfo a, DrawPlayerInfo b, int probAAfter})?
  get antiHegemonySuggestion {
    final tA = teamAPlayers;
    final tB = teamBPlayers;
    if (tA.isEmpty || tB.isEmpty) return null;

    final sumEloA = tA.fold<int>(0, (acc, p) => acc + p.playerElo);
    final sumEloB = tB.fold<int>(0, (acc, p) => acc + p.playerElo);
    final lenA = tA.length;
    final lenB = tB.length;

    ({
      DrawPlayerInfo a,
      DrawPlayerInfo b,
      int probAAfter,
      double diffTo50,
      bool samePos,
    })?
    best;

    for (final pA in tA) {
      for (final pB in tB) {
        final newSumA = sumEloA - pA.playerElo + pB.playerElo;
        final newSumB = sumEloB - pB.playerElo + pA.playerElo;
        final newAvgA = newSumA / lenA;
        final newAvgB = newSumB / lenB;
        final newProbA =
            (100.0 / (1.0 + math.pow(10.0, (newAvgB - newAvgA) / 400.0)))
                .round()
                .clamp(1, 99);
        final diff = (newProbA - 50).abs().toDouble();
        final samePos = pA.position == pB.position;

        if (best == null) {
          best = (
            a: pA,
            b: pB,
            probAAfter: newProbA,
            diffTo50: diff,
            samePos: samePos,
          );
        } else {
          if (samePos && !best.samePos) {
            best = (
              a: pA,
              b: pB,
              probAAfter: newProbA,
              diffTo50: diff,
              samePos: samePos,
            );
          } else if (samePos == best.samePos && diff < best.diffTo50) {
            best = (
              a: pA,
              b: pB,
              probAAfter: newProbA,
              diffTo50: diff,
              samePos: samePos,
            );
          }
        }
      }
    }

    if (best == null) return null;
    return (a: best.a, b: best.b, probAAfter: best.probAAfter);
  }

  /// Percentual previsto de equilíbrio (50% base, logístico).
  int get balanceA => probA;

  int get balanceB => probB;

  /// Indica se a formação dos times terminou.
  bool get isDone {
    if (mode == DrawMode.liveDraw) {
      return drawnCount >= allPlayers.length;
    }
    return draftTurn >= draftOrder.length;
  }

  /// Letra do time da vez no modo capitães ('A' ou 'B').
  String? get currentDraftTeam {
    if (mode != DrawMode.captains || isDone) return null;
    if (draftTurn >= draftOrder.length) return null;
    return draftOrder[draftTurn];
  }

  /// Nome do capitão da vez.
  String? get currentCaptainName {
    final team = currentDraftTeam;
    if (team == 'A') return teamAPlayers.firstOrNull?.name;
    if (team == 'B') return teamBPlayers.firstOrNull?.name;
    return null;
  }

  /// Texto das próximas escolhas ('L · A · A · L').
  String get nextOrderLetters {
    if (draftTurn >= draftOrder.length) return '';
    final upcoming = draftOrder.sublist(
      draftTurn,
      math.min(draftTurn + 5, draftOrder.length),
    );
    return upcoming.map((t) => t == 'A' ? 'L' : 'A').join(' · ');
  }

  /// Código hexadecimal formatado (XXXX-XXXX).
  String get seedFormatted => seedCode(seed);

  /// Texto do botão de ação no sorteio ao vivo.
  String get drawButtonLabel {
    if (isDrawing) return 'SORTEANDO…';
    if (isDone) return 'SORTEAR DE NOVO (MESMO CÓDIGO)';
    return 'SORTEAR AO VIVO';
  }

  String localizedDrawButtonLabel(AppLocalizations l10n) {
    if (isDrawing) return l10n.drawBtnDrawing;
    if (isDone) return l10n.drawBtnDrawAgain;
    return l10n.drawBtnDrawLive;
  }

  DrawState copyWith({
    DrawMode? mode,
    int? seed,
    List<DrawPlayerInfo>? allPlayers,
    int? playersPerSide,
    String? formatMode,
    bool? isDrawing,
    int? drawnCount,
    bool? settersAsCaptains,
    int? draftTurn,
    int? draftSecondsLeft,
    List<String>? draftTeamAPlayerIds,
    List<String>? draftTeamBPlayerIds,
    DrawResult? liveDrawResult,
    List<(String team, String playerId)>? liveDrawSequence,
    Object? selectedPlayerAId = _drawStateSentinel,
    Object? selectedPlayerBId = _drawStateSentinel,
    bool? manualSwapUsed,
    bool? hegemonyApplied,
  }) => DrawState(
    mode: mode ?? this.mode,
    seed: seed ?? this.seed,
    allPlayers: allPlayers ?? this.allPlayers,
    playersPerSide: playersPerSide ?? this.playersPerSide,
    formatMode: formatMode ?? this.formatMode,
    isDrawing: isDrawing ?? this.isDrawing,
    drawnCount: drawnCount ?? this.drawnCount,
    settersAsCaptains: settersAsCaptains ?? this.settersAsCaptains,
    draftTurn: draftTurn ?? this.draftTurn,
    draftSecondsLeft: draftSecondsLeft ?? this.draftSecondsLeft,
    draftTeamAPlayerIds: draftTeamAPlayerIds ?? this.draftTeamAPlayerIds,
    draftTeamBPlayerIds: draftTeamBPlayerIds ?? this.draftTeamBPlayerIds,
    liveDrawResult: liveDrawResult ?? this.liveDrawResult,
    liveDrawSequence: liveDrawSequence ?? this.liveDrawSequence,
    selectedPlayerAId: selectedPlayerAId == _drawStateSentinel
        ? this.selectedPlayerAId
        : (selectedPlayerAId as String?),
    selectedPlayerBId: selectedPlayerBId == _drawStateSentinel
        ? this.selectedPlayerBId
        : (selectedPlayerBId as String?),
    manualSwapUsed: manualSwapUsed ?? this.manualSwapUsed,
    hegemonyApplied: hegemonyApplied ?? this.hegemonyApplied,
  );
}
