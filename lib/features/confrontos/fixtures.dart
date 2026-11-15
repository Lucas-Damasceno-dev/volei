import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Abas de visualização da tela de confrontos.
enum ConfrontosTab { teams, players }

/// Vencedor de um set ou partida de exemplo.
enum MatchWinner { teamA, teamB }

/// Registro de placar recente com indicação de time vencedor.
@immutable
class RecentSetResult {
  const RecentSetResult({required this.score, required this.winner});

  final String score;
  final MatchWinner winner;
}

/// Confronto em destaque (topo da aba Times).
@immutable
class FeaturedTeamMatchup {
  const FeaturedTeamMatchup({
    required this.teamAName,
    required this.teamBName,
    required this.winsA,
    required this.winsB,
    required this.totalGames,
    required this.setsScore,
    required this.pointsPerSet,
    required this.longestStreak,
    required this.recentSets,
  });

  final String teamAName;
  final String teamBName;
  final int winsA;
  final int winsB;
  final int totalGames;
  final String setsScore;
  final String pointsPerSet;
  final int longestStreak;
  final List<RecentSetResult> recentSets;
}

/// Linha da lista de confrontos diretos entre dois times.
@immutable
class TeamMatchup {
  const TeamMatchup({
    required this.teamAName,
    required this.teamBName,
    required this.winsA,
    required this.winsB,
    required this.teamAColor,
    required this.teamBColor,
  });

  final String teamAName;
  final String teamBName;
  final int winsA;
  final int winsB;
  final Color Function(VoleiColors colors) teamAColor;
  final Color Function(VoleiColors colors) teamBColor;

  String get scoreText => '$winsA–$winsB';
}

/// Item de parceiro ou rival de um jogador.
@immutable
class PlayerHeadToHeadItem {
  const PlayerHeadToHeadItem({
    required this.name,
    required this.winPercentage,
    required this.gamesCount,
  });

  final String name;
  final int winPercentage;
  final int gamesCount;
}

/// Perfil de química e histórico individual de um jogador.
@immutable
class PlayerChemistryProfile {
  const PlayerChemistryProfile({
    required this.name,
    required this.curiosityFact,
    required this.partners,
    required this.rivals,
  });

  final String name;
  final String curiosityFact;
  final List<PlayerHeadToHeadItem> partners;
  final List<PlayerHeadToHeadItem> rivals;
}

// Fixtures fiéis ao protótipo `Confrontos-v2.dc.html`:

const defaultFeaturedMatchup = FeaturedTeamMatchup(
  teamAName: 'LARANJA',
  teamBName: 'AZUL',
  winsA: 7,
  winsB: 4,
  totalGames: 11,
  setsScore: '16–10',
  pointsPerSet: '+2,8',
  longestStreak: 4,
  recentSets: [
    RecentSetResult(score: '25–21', winner: MatchWinner.teamA),
    RecentSetResult(score: '19–25', winner: MatchWinner.teamB),
    RecentSetResult(score: '15–12', winner: MatchWinner.teamA),
    RecentSetResult(score: '25–23', winner: MatchWinner.teamA),
    RecentSetResult(score: '22–25', winner: MatchWinner.teamB),
  ],
);

Color _teamAColor(VoleiColors c) => c.teamA;
Color _teamBColor(VoleiColors c) => c.teamB;
Color _teamCColor(VoleiColors c) => c.success;
Color _teamDColor(VoleiColors c) => c.purple;

const defaultMatchups = [
  TeamMatchup(
    teamAName: 'Laranja',
    teamBName: 'Azul',
    winsA: 7,
    winsB: 4,
    teamAColor: _teamAColor,
    teamBColor: _teamBColor,
  ),
  TeamMatchup(
    teamAName: 'Laranja',
    teamBName: 'Verde',
    winsA: 3,
    winsB: 3,
    teamAColor: _teamAColor,
    teamBColor: _teamCColor,
  ),
  TeamMatchup(
    teamAName: 'Azul',
    teamBName: 'Roxo',
    winsA: 2,
    winsB: 5,
    teamAColor: _teamBColor,
    teamBColor: _teamDColor,
  ),
  TeamMatchup(
    teamAName: 'Verde',
    teamBName: 'Roxo',
    winsA: 4,
    winsB: 1,
    teamAColor: _teamCColor,
    teamBColor: _teamDColor,
  ),
];

const defaultProfiles = <String, PlayerChemistryProfile>{
  'Rafael': PlayerChemistryProfile(
    name: 'Rafael',
    curiosityFact: 'Rafael e Bruno juntos: 11 vitórias em 14 jogos, a dupla mais vencedora da turma.',
    partners: [
      PlayerHeadToHeadItem(name: 'Bruno', winPercentage: 79, gamesCount: 14),
      PlayerHeadToHeadItem(name: 'Caio', winPercentage: 64, gamesCount: 11),
      PlayerHeadToHeadItem(name: 'Fábio', winPercentage: 58, gamesCount: 12),
    ],
    rivals: [
      PlayerHeadToHeadItem(name: 'Ícaro', winPercentage: 33, gamesCount: 9),
      PlayerHeadToHeadItem(name: 'Gui', winPercentage: 40, gamesCount: 10),
      PlayerHeadToHeadItem(name: 'Hugo', winPercentage: 45, gamesCount: 11),
    ],
  ),
  'Bruno': PlayerChemistryProfile(
    name: 'Bruno',
    curiosityFact: 'Bruno nunca perdeu quando jogou contra o Kauã (6 jogos).',
    partners: [
      PlayerHeadToHeadItem(name: 'Rafael', winPercentage: 79, gamesCount: 14),
      PlayerHeadToHeadItem(name: 'Fábio', winPercentage: 67, gamesCount: 9),
      PlayerHeadToHeadItem(name: 'Edu', winPercentage: 60, gamesCount: 10),
    ],
    rivals: [
      PlayerHeadToHeadItem(name: 'Ícaro', winPercentage: 38, gamesCount: 8),
      PlayerHeadToHeadItem(name: 'Hugo', winPercentage: 44, gamesCount: 9),
      PlayerHeadToHeadItem(name: 'João', winPercentage: 50, gamesCount: 8),
    ],
  ),
  'Caio': PlayerChemistryProfile(
    name: 'Caio',
    curiosityFact:
        'Caio vence 2 de cada 3 jogos quando o levantador é o Bruno.',
    partners: [
      PlayerHeadToHeadItem(name: 'Bruno', winPercentage: 66, gamesCount: 12),
      PlayerHeadToHeadItem(name: 'Rafael', winPercentage: 64, gamesCount: 11),
      PlayerHeadToHeadItem(name: 'Léo', winPercentage: 55, gamesCount: 9),
    ],
    rivals: [
      PlayerHeadToHeadItem(name: 'Gui', winPercentage: 36, gamesCount: 11),
      PlayerHeadToHeadItem(name: 'Ícaro', winPercentage: 42, gamesCount: 12),
      PlayerHeadToHeadItem(name: 'Diego', winPercentage: 47, gamesCount: 15),
    ],
  ),
  'Gui': PlayerChemistryProfile(
    name: 'Gui',
    curiosityFact:
        'Gui é o rival mais duro do Caio: venceu 7 dos 11 confrontos.',
    partners: [
      PlayerHeadToHeadItem(name: 'Ícaro', winPercentage: 71, gamesCount: 14),
      PlayerHeadToHeadItem(name: 'Hugo', winPercentage: 62, gamesCount: 13),
      PlayerHeadToHeadItem(name: 'Léo', winPercentage: 57, gamesCount: 7),
    ],
    rivals: [
      PlayerHeadToHeadItem(name: 'Rafael', winPercentage: 41, gamesCount: 10),
      PlayerHeadToHeadItem(name: 'Bruno', winPercentage: 45, gamesCount: 11),
      PlayerHeadToHeadItem(name: 'Fábio', winPercentage: 50, gamesCount: 8),
    ],
  ),
  'Edu': PlayerChemistryProfile(
    name: 'Edu',
    curiosityFact:
        'Edu tem 9 jogos seguidos sem faltar: maior sequência de presença.',
    partners: [
      PlayerHeadToHeadItem(name: 'Bruno', winPercentage: 60, gamesCount: 10),
      PlayerHeadToHeadItem(name: 'Kauã', winPercentage: 56, gamesCount: 9),
      PlayerHeadToHeadItem(name: 'João', winPercentage: 52, gamesCount: 12),
    ],
    rivals: [
      PlayerHeadToHeadItem(name: 'Rafael', winPercentage: 30, gamesCount: 10),
      PlayerHeadToHeadItem(name: 'Ícaro', winPercentage: 38, gamesCount: 8),
      PlayerHeadToHeadItem(name: 'Hugo', winPercentage: 43, gamesCount: 7),
    ],
  ),
  'Fábio': PlayerChemistryProfile(
    name: 'Fábio',
    curiosityFact:
        'Com o Fábio de líbero, o time recebe 12 pts melhor na recepção.',
    partners: [
      PlayerHeadToHeadItem(name: 'Bruno', winPercentage: 67, gamesCount: 9),
      PlayerHeadToHeadItem(name: 'Rafael', winPercentage: 58, gamesCount: 12),
      PlayerHeadToHeadItem(name: 'Caio', winPercentage: 55, gamesCount: 11),
    ],
    rivals: [
      PlayerHeadToHeadItem(name: 'Gui', winPercentage: 44, gamesCount: 9),
      PlayerHeadToHeadItem(name: 'Léo', winPercentage: 48, gamesCount: 10),
      PlayerHeadToHeadItem(name: 'Ícaro', winPercentage: 50, gamesCount: 6),
    ],
  ),
};
