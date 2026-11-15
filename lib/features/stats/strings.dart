import '../../core/rating/rating.dart';

/// Textos e rótulos da tela de estatísticas (pt-BR).
abstract final class StatsStrings {
  static const confrontosBanner =
      'Confrontos · com e contra quem você joga melhor';

  // Períodos
  static const periodGroupLabel = 'Período';
  static const periodLastGame = 'Último jogo';
  static const periodMonth = 'Mês';
  static const periodSeason = 'Temporada';

  // KPIs
  static const kpiAttack = 'ATAQUE';
  static const kpiPoints = 'PONTOS';
  static const kpiPointsPerSet = 'PTS/SET';
  static const kpiReceptionPlus = 'RECEP. +';
  static const kpiServeError = 'ERRO SAQ.';

  // Seções
  static const technicalProfile = 'PERFIL TÉCNICO';
  static const whereAttacks = 'ONDE ATACA';
  static const attackEfficiency8Games = 'EFICIÊNCIA DE ATAQUE · 8 JOGOS';
  static const scoutLegend = 'scout';
  static const manualLegend = 'manual';

  // Subtítulo do mapa de ataque
  static const attackZoneInsight =
      'Diagonal (z5) é a bola que mais pontua: 52% de acerto.';

  // Sugestão de treino
  static const trainingSuggestedPrefix = 'treino sugerido';

  // Rótulos abreviados dos fundamentos (radar)
  static String skillShort(Skill skill) => switch (skill) {
    Skill.serve => 'Saque',
    Skill.reception => 'Recep.',
    Skill.set => 'Levant.',
    Skill.attack => 'Ataque',
    Skill.block => 'Bloq.',
    Skill.dig => 'Defesa',
  };

  // Nomes completos dos fundamentos
  static String skillFull(Skill skill) => switch (skill) {
    Skill.serve => 'Saque',
    Skill.reception => 'Recepção',
    Skill.set => 'Levantamento',
    Skill.attack => 'Ataque',
    Skill.block => 'Bloqueio',
    Skill.dig => 'Defesa',
  };

  // Semantics
  static const radarSemantics =
      'Radar de fundamentos: ataque e bloqueio fortes, recepção abaixo da nota manual';
  static const attackMapSemantics =
      'Mapa de ataques por zona da quadra adversária';
  static const attackEfficiencySemantics =
      'Eficiência de ataque subiu de 24% para 38% nos últimos 8 jogos';
}
