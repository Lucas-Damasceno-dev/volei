import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Configuração visual de um time para a fila da pelada.
class QueueTeam {
  const QueueTeam({
    required this.id,
    required this.name,
    required this.colorSelector,
    this.playerIds = const [],
  });

  final String id;
  final String name;
  final Color Function(VoleiColors colors) colorSelector;
  final List<String> playerIds;
}

/// Cores por índice: teamA, teamB, success, purple, depois cicla.
Color Function(VoleiColors colors) teamColorSelector(int index) {
  switch (index % 4) {
    case 0:
      return (c) => c.teamA;
    case 1:
      return (c) => c.teamB;
    case 2:
      return (c) => c.success;
    case 3:
      return (c) => c.purple;
    default:
      return (c) => c.teamA;
  }
}
