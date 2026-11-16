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

/// Estado imutável da tela de sorteio/escolha de times.
class DrawState {
  const DrawState({
    required this.mode,
    required this.seed,
    required this.allPlayers,
    required this.isDrawing,
    required this.drawnCount,
    required this.settersAsCaptains,
    required this.draftTurn,
    required this.draftSecondsLeft,
    required this.draftTeamAPlayerIds,
    required this.draftTeamBPlayerIds,
    required this.liveDrawResult,
    required this.liveDrawSequence,
  });

  /// Cria o estado inicial a partir dos jogadores e seed.
  factory DrawState.initial({
    DrawMode initialMode = DrawMode.liveDraw,
    int seed = defaultDrawSeed,
    List<DrawPlayerInfo> players = const [],
  }) {
    if (players.isEmpty) {
      return DrawState(
        mode: initialMode,
        seed: seed,
        allPlayers: const [],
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

    final drawRes = drawTeams(
      players.map((p) => p.toDrawPlayer()).toList(),
      seed: seed,
      teamCount: 2,
    );
    final sequence = _buildSequence(drawRes);

    final setters = players.where((p) => p.isSetter).toList();
    final capA = setters.isNotEmpty ? setters[0].id : players[0].id;
    final capB = setters.length > 1
        ? setters[1].id
        : (players.length > 1 ? players[1].id : capA);

    return DrawState(
      mode: initialMode,
      seed: seed,
      allPlayers: List.unmodifiable(players),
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
  final bool isDrawing;
  final int drawnCount;
  final bool settersAsCaptains;
  final int draftTurn;
  final int draftSecondsLeft;
  final List<String> draftTeamAPlayerIds;
  final List<String> draftTeamBPlayerIds;
  final DrawResult liveDrawResult;
  final List<(String team, String playerId)> liveDrawSequence;

  static List<(String team, String playerId)> _buildSequence(DrawResult res) {
    final seq = <(String team, String playerId)>[];
    final team0 = res.teams.isNotEmpty ? res.teams[0] : <String>[];
    final team1 = res.teams.length > 1 ? res.teams[1] : <String>[];
    final maxLen = math.max(team0.length, team1.length);
    for (var i = 0; i < maxLen; i++) {
      if (i < team0.length) seq.add(('A', team0[i]));
      if (i < team1.length) seq.add(('B', team1[i]));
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

  /// Jogadores revelados do time A.
  List<DrawPlayerInfo> get teamAPlayers {
    if (mode == DrawMode.liveDraw) {
      final ids = liveDrawSequence
          .take(drawnCount)
          .where((item) => item.$1 == 'A')
          .map((item) => item.$2);
      return ids
          .map((id) => playerById(id))
          .whereType<DrawPlayerInfo>()
          .toList();
    }
    return draftTeamAPlayerIds
        .map((id) => playerById(id))
        .whereType<DrawPlayerInfo>()
        .toList();
  }

  /// Jogadores revelados do time B.
  List<DrawPlayerInfo> get teamBPlayers {
    if (mode == DrawMode.liveDraw) {
      final ids = liveDrawSequence
          .take(drawnCount)
          .where((item) => item.$1 == 'B')
          .map((item) => item.$2);
      return ids
          .map((id) => playerById(id))
          .whereType<DrawPlayerInfo>()
          .toList();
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

  /// Percentual previsto de equilíbrio (50% base, logístico).
  int get balanceA {
    if (teamAPlayers.isEmpty || teamBPlayers.isEmpty) return 50;
    final diff = strengthB - strengthA;
    final pa = (100.0 / (1.0 + math.pow(10.0, diff * 0.9))).round();
    return pa.clamp(1, 99);
  }

  int get balanceB => 100 - balanceA;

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
    bool? isDrawing,
    int? drawnCount,
    bool? settersAsCaptains,
    int? draftTurn,
    int? draftSecondsLeft,
    List<String>? draftTeamAPlayerIds,
    List<String>? draftTeamBPlayerIds,
    DrawResult? liveDrawResult,
    List<(String team, String playerId)>? liveDrawSequence,
  }) => DrawState(
    mode: mode ?? this.mode,
    seed: seed ?? this.seed,
    allPlayers: allPlayers ?? this.allPlayers,
    isDrawing: isDrawing ?? this.isDrawing,
    drawnCount: drawnCount ?? this.drawnCount,
    settersAsCaptains: settersAsCaptains ?? this.settersAsCaptains,
    draftTurn: draftTurn ?? this.draftTurn,
    draftSecondsLeft: draftSecondsLeft ?? this.draftSecondsLeft,
    draftTeamAPlayerIds: draftTeamAPlayerIds ?? this.draftTeamAPlayerIds,
    draftTeamBPlayerIds: draftTeamBPlayerIds ?? this.draftTeamBPlayerIds,
    liveDrawResult: liveDrawResult ?? this.liveDrawResult,
    liveDrawSequence: liveDrawSequence ?? this.liveDrawSequence,
  );
}
