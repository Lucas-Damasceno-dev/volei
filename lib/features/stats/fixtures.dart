import 'dart:ui';

import '../../core/rating/rating.dart';
import 'strings.dart';

/// Períodos de análise de estatísticas.
enum StatsPeriod {
  game,
  month,
  season;

  String get label => switch (this) {
    StatsPeriod.game => StatsStrings.periodLastGame,
    StatsPeriod.month => StatsStrings.periodMonth,
    StatsPeriod.season => StatsStrings.periodSeason,
  };
}

/// Dados do jogador exibidos no cabeçalho.
class StatsPlayerProfile {
  const StatsPlayerProfile({
    required this.number,
    required this.name,
    required this.position,
    required this.matchesPlayed,
    required this.winRatePercentage,
    required this.elo,
    required this.eloDelta,
  });

  final int number;
  final String name;
  final String position;
  final int matchesPlayed;
  final int winRatePercentage;
  final int elo;
  final int eloDelta;

  String get subtitle =>
      '$position · $matchesPlayed jogos · $winRatePercentage% vitórias';
}

/// Item de KPI numérico com indicador de tendência.
class KpiData {
  const KpiData({
    required this.label,
    required this.value,
    required this.delta,
    required this.isPositive,
  });

  final String label;
  final String value;
  final String delta;
  final bool isPositive;
}

/// Zona de ataque na quadra adversária com percentual e calor (0..1).
class AttackZoneData {
  const AttackZoneData({
    required this.zone,
    required this.percentage,
    required this.intensity,
  });

  final int zone;
  final int percentage;
  final double intensity;
}

/// Sugestão de treino baseada na defasagem do scout versus nota manual.
class TrainingSuggestion {
  const TrainingSuggestion({
    required this.skill,
    required this.scoutRating,
    required this.manualRating,
    required this.suggestedDrill,
  });

  final Skill skill;
  final double scoutRating;
  final double manualRating;
  final String suggestedDrill;
}

/// Perfil padrão do protótipo (Rafael, camisa 7).
const defaultPlayerProfile = StatsPlayerProfile(
  number: 7,
  name: 'Rafael',
  position: 'Oposto',
  matchesPlayed: 23,
  winRatePercentage: 61,
  elo: 1284,
  eloDelta: 32,
);

/// Notas manuais por fundamento (docs/design/v2/Stats-v2.dc.html).
const defaultManualRatings = <Skill, double>{
  Skill.serve: 3.5,
  Skill.reception: 3.5,
  Skill.set: 2.5,
  Skill.attack: 4.5,
  Skill.block: 4.0,
  Skill.dig: 3.5,
};

/// Notas de scout para o último jogo.
const defaultScoutRatingsGame = <Skill, double>{
  Skill.serve: 3.9,
  Skill.reception: 2.6,
  Skill.set: 2.6,
  Skill.attack: 4.8,
  Skill.block: 3.9,
  Skill.dig: 3.2,
};

/// Notas de scout gerais (mês / temporada).
const defaultScoutRatingsGeneral = <Skill, double>{
  Skill.serve: 3.8,
  Skill.reception: 2.9,
  Skill.set: 2.6,
  Skill.attack: 4.6,
  Skill.block: 3.7,
  Skill.dig: 3.4,
};

/// KPIs por período segundo o protótipo.
const defaultKpisByPeriod = <StatsPeriod, List<KpiData>>{
  StatsPeriod.game: [
    KpiData(
      label: StatsStrings.kpiAttack,
      value: '45%',
      delta: '11/20',
      isPositive: true,
    ),
    KpiData(
      label: StatsStrings.kpiPoints,
      value: '12',
      delta: 'MVP',
      isPositive: true,
    ),
    KpiData(
      label: StatsStrings.kpiReceptionPlus,
      value: '40%',
      delta: '4/10',
      isPositive: false,
    ),
    KpiData(
      label: StatsStrings.kpiServeError,
      value: '1',
      delta: 'de 9',
      isPositive: true,
    ),
  ],
  StatsPeriod.month: [
    KpiData(
      label: StatsStrings.kpiAttack,
      value: '41%',
      delta: '+3',
      isPositive: true,
    ),
    KpiData(
      label: StatsStrings.kpiPointsPerSet,
      value: '4,6',
      delta: '+0,4',
      isPositive: true,
    ),
    KpiData(
      label: StatsStrings.kpiReceptionPlus,
      value: '42%',
      delta: '−2',
      isPositive: false,
    ),
    KpiData(
      label: StatsStrings.kpiServeError,
      value: '8%',
      delta: '−1',
      isPositive: true,
    ),
  ],
  StatsPeriod.season: [
    KpiData(
      label: StatsStrings.kpiAttack,
      value: '38%',
      delta: '+6',
      isPositive: true,
    ),
    KpiData(
      label: StatsStrings.kpiPointsPerSet,
      value: '4,2',
      delta: '+0,5',
      isPositive: true,
    ),
    KpiData(
      label: StatsStrings.kpiReceptionPlus,
      value: '44%',
      delta: '−3',
      isPositive: false,
    ),
    KpiData(
      label: StatsStrings.kpiServeError,
      value: '9%',
      delta: '−2',
      isPositive: true,
    ),
  ],
};

/// Distribuição de ataques nas 6 zonas da quadra adversária.
/// Linha 1 (frente): 4, 3, 2. Linha 2 (fundo): 5, 6, 1.
const defaultAttackZones = <AttackZoneData>[
  AttackZoneData(zone: 4, percentage: 8, intensity: 0.25),
  AttackZoneData(zone: 3, percentage: 6, intensity: 0.20),
  AttackZoneData(zone: 2, percentage: 14, intensity: 0.45),
  AttackZoneData(zone: 5, percentage: 34, intensity: 1.00),
  AttackZoneData(zone: 6, percentage: 22, intensity: 0.70),
  AttackZoneData(zone: 1, percentage: 16, intensity: 0.50),
];

/// Pontos da curva de evolução da eficiência de ataque nos últimos 8 jogos.
/// Coordenadas no espaço viewBox 334 × 70 do SVG do protótipo.
const defaultEfficiencyPoints = <Offset>[
  Offset(8, 56),
  Offset(52, 49),
  Offset(96, 52),
  Offset(140, 40),
  Offset(184, 37),
  Offset(228, 30),
  Offset(272, 25),
  Offset(318, 16),
];

/// Sugestão de treino padrão.
const defaultTrainingSuggestion = TrainingSuggestion(
  skill: Skill.reception,
  scoutRating: 2.9,
  manualRating: 3.5,
  suggestedDrill: 'Manchete em W',
);
