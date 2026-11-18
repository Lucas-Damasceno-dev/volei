import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../core/rating/rating.dart';
import 'fixtures.dart';

/// Estado imutável da tela de estatísticas.
@immutable
class StatsState {
  const StatsState({
    required this.selectedPeriod,
    required this.playerProfile,
    required this.manualRatings,
    required this.scoutRatings,
    required this.kpis,
    required this.attackZones,
    required this.efficiencyPoints,
    required this.latestEfficiencyPercentage,
    required this.trainingSuggestion,
    this.selectedPlayerId = '',
  });

  /// Período selecionado (Último jogo, Mês, Temporada).
  final StatsPeriod selectedPeriod;

  /// ID do atleta selecionado no banco (vazio se fixture padrão).
  final String selectedPlayerId;

  /// Perfil do jogador (camisa, nome, elo, etc.).
  final StatsPlayerProfile playerProfile;

  /// Notas manuais de fundamento (1..5).
  final Map<Skill, double> manualRatings;

  /// Notas do scout para o período ativo.
  final Map<Skill, double> scoutRatings;

  /// Lista dos 4 KPIs do período ativo.
  final List<KpiData> kpis;

  /// Mapa de calor das zonas de ataque.
  final List<AttackZoneData> attackZones;

  /// Coordenadas de evolução nos últimos jogos.
  final List<Offset> efficiencyPoints;

  /// Valor percentual de destaque na evolução de ataque (ex.: 38).
  final int latestEfficiencyPercentage;

  /// Sugestão de treino baseada na defasagem scout × manual.
  final TrainingSuggestion trainingSuggestion;

  StatsState copyWith({
    StatsPeriod? selectedPeriod,
    String? selectedPlayerId,
    StatsPlayerProfile? playerProfile,
    Map<Skill, double>? manualRatings,
    Map<Skill, double>? scoutRatings,
    List<KpiData>? kpis,
    List<AttackZoneData>? attackZones,
    List<Offset>? efficiencyPoints,
    int? latestEfficiencyPercentage,
    TrainingSuggestion? trainingSuggestion,
  }) {
    return StatsState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      selectedPlayerId: selectedPlayerId ?? this.selectedPlayerId,
      playerProfile: playerProfile ?? this.playerProfile,
      manualRatings: manualRatings ?? this.manualRatings,
      scoutRatings: scoutRatings ?? this.scoutRatings,
      kpis: kpis ?? this.kpis,
      attackZones: attackZones ?? this.attackZones,
      efficiencyPoints: efficiencyPoints ?? this.efficiencyPoints,
      latestEfficiencyPercentage:
          latestEfficiencyPercentage ?? this.latestEfficiencyPercentage,
      trainingSuggestion: trainingSuggestion ?? this.trainingSuggestion,
    );
  }
}
