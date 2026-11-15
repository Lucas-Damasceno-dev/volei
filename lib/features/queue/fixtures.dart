import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Configuração visual de um time para a fila da pelada.
class QueueTeam {
  const QueueTeam({
    required this.id,
    required this.name,
    required this.colorSelector,
  });

  final String id;
  final String name;
  final Color Function(VoleiColors colors) colorSelector;
}

/// Times de exemplo do protótipo (Fila-v2.dc.html).
const defaultQueueTeams = [
  QueueTeam(id: 'A', name: 'Laranja', colorSelector: _teamAColor),
  QueueTeam(id: 'B', name: 'Azul', colorSelector: _teamBColor),
  QueueTeam(id: 'C', name: 'Verde', colorSelector: _teamCColor),
  QueueTeam(id: 'D', name: 'Roxo', colorSelector: _teamDColor),
];

Color _teamAColor(VoleiColors c) => c.teamA;
Color _teamBColor(VoleiColors c) => c.teamB;
Color _teamCColor(VoleiColors c) => c.success;
Color _teamDColor(VoleiColors c) => c.purple;

final defaultQueueTeamMap = {for (final t in defaultQueueTeams) t.id: t};

QueueTeam getQueueTeam(String id) =>
    defaultQueueTeamMap[id] ??
    QueueTeam(id: id, name: id, colorSelector: (c) => c.text);
