import '../../core/match/match.dart';
import 'scout_state.dart';

/// Dados de exibição de um jogador para a tela de scout.
class ScoutPlayer {
  const ScoutPlayer({
    required this.number,
    required this.name,
    required this.role,
  });

  final String number;
  final String name;
  final String role; // 'P', 'Pt', 'C', 'O', 'L'

  bool get isSetter => role == 'P';
}

/// Elenco padrão de 6 jogadores do protótipo (Scout-v2.dc.html).
const defaultScoutRoster = [
  ScoutPlayer(number: '10', name: 'Bruno', role: 'P'),
  ScoutPlayer(number: '4', name: 'Diego', role: 'Pt'),
  ScoutPlayer(number: '12', name: 'Caio', role: 'C'),
  ScoutPlayer(number: '7', name: 'Rafael', role: 'O'),
  ScoutPlayer(number: '9', name: 'Edu', role: 'Pt'),
  ScoutPlayer(number: '1', name: 'Fábio', role: 'L'),
];

/// Lista inicial dos últimos ralis (protótipo).
const defaultInitialRallyLog = [
  ScoutRallyLogEntry(
    winner: 'A',
    text: 'Rec + Edu → Lev # Bruno → Ata # Rafael',
    score: '11–9',
  ),
  ScoutRallyLogEntry(
    winner: 'B',
    text: 'Rec = Fábio (ace Azul)',
    score: '10–9',
  ),
  ScoutRallyLogEntry(winner: 'A', text: 'Erro de saque Azul', score: '10–8'),
];

/// Histórico inicial de momento (últimos 10 pontos do protótipo).
const defaultInitialMomentum = [
  'B',
  'A',
  'A',
  'B',
  'A',
  'B',
  'A',
  'A',
  'A',
  'B',
];

/// Constrói a lista inicial de [MatchEvent] que projeta exatamente o estado
/// inicial do protótipo: SET 3, SETS 1–1, R3, placar 11–9, saque com o time B (Azul).
List<MatchEvent> buildInitialMatchEvents() {
  final events = <MatchEvent>[];
  var seq = 1;

  // Set 1: Time A vence 25-0
  for (var i = 0; i < 25; i++) {
    events.add(RallyWon(seq++, Side.home));
  }

  // Set 2: Time B vence 0-25
  for (var i = 0; i < 25; i++) {
    events.add(RallyWon(seq++, Side.away));
  }

  // Set 3: 10 pontos preparatórios gerando R3
  // Padrão AHAHAHAHAH: 5 vitórias do time B (away) e 5 do time A (home)
  const prefix = 'AHAHAHAHAH';
  for (var i = 0; i < prefix.length; i++) {
    final side = prefix[i] == 'H' ? Side.home : Side.away;
    events.add(RallyWon(seq++, side));
  }

  // Set 3: 10 últimos pontos refletindo o histórico de momento
  // 'B' = away, 'A' = home
  for (final m in defaultInitialMomentum) {
    final side = m == 'A' ? Side.home : Side.away;
    events.add(RallyWon(seq++, side));
  }

  return events;
}
