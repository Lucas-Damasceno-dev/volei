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

/// Elenco padrão de 6 jogadores como fallback caso não haja atletas cadastrados.
const defaultScoutRoster = [
  ScoutPlayer(number: '10', name: 'Bruno', role: 'P'),
  ScoutPlayer(number: '4', name: 'Diego', role: 'Pt'),
  ScoutPlayer(number: '12', name: 'Caio', role: 'C'),
  ScoutPlayer(number: '7', name: 'Rafael', role: 'O'),
  ScoutPlayer(number: '9', name: 'Edu', role: 'Pt'),
  ScoutPlayer(number: '1', name: 'Fábio', role: 'L'),
];
