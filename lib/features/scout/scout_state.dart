import 'package:flutter/widgets.dart';

import '../../core/match/match.dart';
import '../../core/mvp/mvp.dart';
import '../../l10n/l10n.dart';
import 'fixtures.dart';

/// Extensão em [MatchScore] para checagem direta de fim de partida.
extension ScoutMatchScoreX on MatchScore {
  bool get isMatchOver => finished;
}

/// Modos de operação do scout.
enum ScoutMode {
  /// Modo simplificado: seleciona o jogador e toca no desfecho.
  quick,

  /// Modo rali completo: registra cada toque jogador → qualidade.
  full;

  String label([AppLocalizations? l10n]) {
    final loc = l10n ?? lookupAppLocalizations(const Locale('pt'));
    return switch (this) {
      ScoutMode.quick => loc.scoutModeQuick,
      ScoutMode.full => loc.scoutModeFull,
    };
  }
}

/// Fundamentos do vôlei acompanhados no modo de rali completo.
enum ScoutSkill {
  saque('Saque', 'Saq'),
  recepcao('Recepcao', 'Rec'),
  levantamento('Levant.', 'Lev'),
  ataque('Ataque', 'Ata'),
  bloqueio('Bloqueio', 'Blo'),
  defesa('Defesa', 'Def');

  const ScoutSkill(this.label, this.shortCode);
  final String label;
  final String shortCode;

  /// Próximo fundamento sugerido na sequência de rali.
  ScoutSkill get next {
    switch (this) {
      case ScoutSkill.saque:
        return ScoutSkill.defesa;
      case ScoutSkill.recepcao:
        return ScoutSkill.levantamento;
      case ScoutSkill.levantamento:
        return ScoutSkill.ataque;
      case ScoutSkill.ataque:
        return ScoutSkill.defesa;
      case ScoutSkill.bloqueio:
        return ScoutSkill.defesa;
      case ScoutSkill.defesa:
        return ScoutSkill.levantamento;
    }
  }

  /// Indica se um ponto direto com este fundamento encerra o rali com ponto nosso.
  bool get canKillDirectly =>
      this == ScoutSkill.saque ||
      this == ScoutSkill.ataque ||
      this == ScoutSkill.bloqueio;
}

/// Avaliação de qualidade do toque.
enum ScoutQuality {
  point('#', 'ponto/perf.'),
  good('+', 'bom'),
  regular('!', 'regular'),
  bad('-', 'ruim'),
  error('=', 'erro');

  const ScoutQuality(this.symbol, this.label);
  final String symbol;
  final String label;

  String localizedLabel(AppLocalizations l10n) => switch (this) {
    ScoutQuality.point => l10n.scoutQualityPoint,
    ScoutQuality.good => l10n.scoutQualityGood,
    ScoutQuality.regular => l10n.scoutQualityRegular,
    ScoutQuality.bad => l10n.scoutQualityBad,
    ScoutQuality.error => l10n.scoutQualityError,
  };

  String ariaLabel([AppLocalizations? l10n]) => l10n != null
      ? l10n.scoutQualityAria(localizedLabel(l10n))
      : 'Registrar $label';

  bool get isError => this == ScoutQuality.error;
  bool get isPoint => this == ScoutQuality.point;
}

/// Registro de um toque individual dentro do rali atual.
@immutable
class ScoutTouch {
  const ScoutTouch({
    this.playerId = '',
    required this.skill,
    required this.quality,
    required this.playerName,
    required this.short,
  });

  final String playerId;
  final ScoutSkill skill;
  final ScoutQuality quality;
  final String playerName;
  final String short;
}

/// Entrada no histórico visual de ralis encerrados.
@immutable
class ScoutRallyLogEntry {
  const ScoutRallyLogEntry({
    required this.winner,
    required this.text,
    required this.score,
  });

  /// 'A' para time A (Laranja) ou 'B' para time B (Azul).
  final String winner;
  final String text;
  final String score;
}

/// Snapshot imutável para restaurar o estado visual via Desfazer.
@immutable
class ScoutUiSnapshot {
  const ScoutUiSnapshot({
    required this.matchEventsCount,
    required this.selectedPlayerIndex,
    required this.selectedSkill,
    required this.rallyTouches,
    required this.momentum,
    required this.rallyLog,
  });

  final int matchEventsCount;
  final int selectedPlayerIndex;
  final ScoutSkill selectedSkill;
  final List<ScoutTouch> rallyTouches;
  final List<String> momentum;
  final List<ScoutRallyLogEntry> rallyLog;
}

/// Estado imutável da tela de Scout.
@immutable
class ScoutState {
  const ScoutState({
    required this.mode,
    required this.roster,
    required this.selectedPlayerIndex,
    required this.selectedSkill,
    required this.rallyTouches,
    required this.momentum,
    required this.rallyLog,
    required this.matchEvents,
    required this.matchScore,
    required this.errorMenuOpen,
    required this.history,
    this.matchId,
    this.teamAName = '',
    this.teamBName = '',
    this.homePlayerIds = const [],
    this.awayPlayerIds = const [],
    this.endedStatus,
  });

  /// Cria o estado inicial com partida vazia (0–0, set 1).
  factory ScoutState.initial({
    List<ScoutPlayer>? roster,
    ScoutMode initialMode = ScoutMode.full,
    String? matchId,
    String? teamAName,
    String? teamBName,
    List<String> homePlayerIds = const [],
    List<String> awayPlayerIds = const [],
    String? endedStatus,
  }) {
    final effectiveRoster = roster ?? createGenericScoutRoster();
    final score = projectMatch(const []);
    final setterIdx = effectiveRoster.indexWhere((p) => p.isSetter);

    return ScoutState(
      mode: initialMode,
      roster: List.unmodifiable(effectiveRoster),
      selectedPlayerIndex: setterIdx != -1 ? setterIdx : 0,
      selectedSkill: ScoutSkill.saque,
      rallyTouches: const [],
      momentum: const [],
      rallyLog: const [],
      matchEvents: const [],
      matchScore: score,
      errorMenuOpen: false,
      history: const [],
      matchId: matchId,
      teamAName: teamAName ?? '',
      teamBName: teamBName ?? '',
      homePlayerIds: List.unmodifiable(homePlayerIds),
      awayPlayerIds: List.unmodifiable(awayPlayerIds),
      endedStatus: endedStatus,
    );
  }

  final ScoutMode mode;
  final List<ScoutPlayer> roster;
  final int selectedPlayerIndex;
  final ScoutSkill selectedSkill;
  final List<ScoutTouch> rallyTouches;
  final List<String> momentum;
  final List<ScoutRallyLogEntry> rallyLog;
  final List<MatchEvent> matchEvents;
  final MatchScore matchScore;
  final bool errorMenuOpen;
  final List<ScoutUiSnapshot> history;
  final String? matchId;
  final String teamAName;
  final String teamBName;
  final List<String> homePlayerIds;
  final List<String> awayPlayerIds;
  final String? endedStatus;

  bool get isFullMode => mode == ScoutMode.full;
  bool get isQuickMode => mode == ScoutMode.quick;
  bool get isMatchOver => matchScore.isMatchOver;

  /// Eleição dinâmica de MVP a partir dos eventos da partida.
  MvpResult? get mvp {
    if (matchEvents.isEmpty) return null;
    final winner = matchScore.winner;
    final winnerIds = switch (winner) {
      Side.home =>
        homePlayerIds.isNotEmpty
            ? homePlayerIds.toSet()
            : roster.map((p) => p.id).where((id) => id.isNotEmpty).toSet(),
      Side.away => awayPlayerIds.toSet(),
      null => const <String>{},
    };
    return electMvp(matchEvents, winnerIds: winnerIds);
  }

  /// Formatação do placar final para o card de encerramento.
  String get matchOverScoreText {
    if (matchScore.sets.isEmpty) {
      return '${matchScore.home}–${matchScore.away}';
    }
    if (matchScore.sets.length == 1) {
      return '${matchScore.sets.first.home}–${matchScore.sets.first.away}';
    }
    final setsStr = matchScore.sets
        .map((s) => '${s.home}–${s.away}')
        .join(', ');
    return '${matchScore.setsHome}–${matchScore.setsAway} ($setsStr)';
  }

  ScoutPlayer get selectedPlayer => roster[selectedPlayerIndex];

  int get homeScore => matchScore.home;
  int get awayScore => matchScore.away;
  bool get serveA => matchScore.serving == Side.home;
  bool get serveB => matchScore.serving == Side.away;

  int get currentSetNumber => matchScore.sets.length + 1;
  int get setsHome => matchScore.setsHome;
  int get setsAway => matchScore.setsAway;
  int get rotationHome => matchScore.rotationHome;

  String get nextSkillLabel => selectedSkill.label;

  ScoutUiSnapshot toSnapshot() => ScoutUiSnapshot(
    matchEventsCount: matchEvents.length,
    selectedPlayerIndex: selectedPlayerIndex,
    selectedSkill: selectedSkill,
    rallyTouches: rallyTouches,
    momentum: momentum,
    rallyLog: rallyLog,
  );

  ScoutState copyWith({
    ScoutMode? mode,
    List<ScoutPlayer>? roster,
    int? selectedPlayerIndex,
    ScoutSkill? selectedSkill,
    List<ScoutTouch>? rallyTouches,
    List<String>? momentum,
    List<ScoutRallyLogEntry>? rallyLog,
    List<MatchEvent>? matchEvents,
    MatchScore? matchScore,
    bool? errorMenuOpen,
    List<ScoutUiSnapshot>? history,
    String? matchId,
    bool clearMatchId = false,
    String? teamAName,
    String? teamBName,
    List<String>? homePlayerIds,
    List<String>? awayPlayerIds,
    String? endedStatus,
    bool clearEndedStatus = false,
  }) {
    return ScoutState(
      mode: mode ?? this.mode,
      roster: roster ?? this.roster,
      selectedPlayerIndex: selectedPlayerIndex ?? this.selectedPlayerIndex,
      selectedSkill: selectedSkill ?? this.selectedSkill,
      rallyTouches: rallyTouches ?? this.rallyTouches,
      momentum: momentum ?? this.momentum,
      rallyLog: rallyLog ?? this.rallyLog,
      matchEvents: matchEvents ?? this.matchEvents,
      matchScore: matchScore ?? this.matchScore,
      errorMenuOpen: errorMenuOpen ?? this.errorMenuOpen,
      history: history ?? this.history,
      matchId: clearMatchId ? null : (matchId ?? this.matchId),
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
      homePlayerIds: homePlayerIds ?? this.homePlayerIds,
      awayPlayerIds: awayPlayerIds ?? this.awayPlayerIds,
      endedStatus: clearEndedStatus ? null : (endedStatus ?? this.endedStatus),
    );
  }
}
