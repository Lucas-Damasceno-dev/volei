import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Configuração visual de um time para a fila da pelada.
class QueueTeam {
  const QueueTeam({
    required this.id,
    required this.name,
    required this.colorSelector,
    this.letter = '',
    this.playerIds = const [],
  });

  final String id;
  final String name;
  final Color Function(VoleiColors colors) colorSelector;
  final String letter;
  final List<String> playerIds;
}

/// Cores por índice (mesma ordem do sorteio): teamA, teamB, success, purple,
/// warning, danger; depois cicla.
Color Function(VoleiColors colors) teamColorSelector(int index) {
  switch (index % 6) {
    case 0:
      return (c) => c.teamA;
    case 1:
      return (c) => c.teamB;
    case 2:
      return (c) => c.success;
    case 3:
      return (c) => c.purple;
    case 4:
      return (c) => c.warning;
    case 5:
      return (c) => c.danger;
    default:
      return (c) => c.teamA;
  }
}
