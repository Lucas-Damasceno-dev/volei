import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../drill_editor/drill_model.dart';

/// Bloco cronometrado de uma sessão de treino.
@immutable
class TrainingBlock {
  const TrainingBlock({
    required this.name,
    required this.items,
    required this.min,
    required this.colorSelector,
  });

  final String name;
  final String items;
  final int min;
  final Color Function(VoleiColors colors) colorSelector;

  TrainingBlock copyWith({
    String? name,
    String? items,
    int? min,
    Color Function(VoleiColors colors)? colorSelector,
  }) {
    return TrainingBlock(
      name: name ?? this.name,
      items: items ?? this.items,
      min: min ?? this.min,
      colorSelector: colorSelector ?? this.colorSelector,
    );
  }
}

/// Marcação visual sobre o campo em miniatura de um exercício.
sealed class DrillMark {
  const DrillMark();
}

/// Ponto (jogador ou alvo) na quadra.
class DrillDotMark extends DrillMark {
  const DrillDotMark(this.x, this.y, this.colorSelector);

  final double x;
  final double y;
  final Color Function(VoleiColors colors) colorSelector;
}

/// Cone laranja marcador de posicionamento/circuito.
class DrillConeMark extends DrillMark {
  const DrillConeMark(this.x, this.y);

  final double x;
  final double y;
}

/// Trajetória ou linha de deslocamento/passe.
class DrillLineMark extends DrillMark {
  const DrillLineMark(
    this.x,
    this.y,
    this.length,
    this.angleDegrees, {
    this.dashed = false,
  });

  final double x;
  final double y;
  final double length;
  final double angleDegrees;
  final bool dashed;
}

/// Exercício da biblioteca de treinos.
@immutable
class DrillFixture {
  const DrillFixture({
    this.id,
    required this.name,
    required this.min,
    required this.tag,
    required this.tagColorSelector,
    required this.marks,
  });

  final String? id;
  final String name;
  final int min;
  final String tag;
  final Color Function(VoleiColors colors) tagColorSelector;
  final List<DrillMark> marks;
}

/// Jogador com frequência na lista de presença.
@immutable
class AttendancePerson {
  const AttendancePerson({
    this.id,
    required this.name,
    required this.frequency,
    required this.isPresent,
  });

  final String? id;
  final String name;
  final int frequency;
  final bool isPresent;

  AttendancePerson copyWith({
    String? id,
    String? name,
    int? frequency,
    bool? isPresent,
  }) {
    return AttendancePerson(
      id: id ?? this.id,
      name: name ?? this.name,
      frequency: frequency ?? this.frequency,
      isPresent: isPresent ?? this.isPresent,
    );
  }
}

/// Converte um [Drill] salvo em banco para [DrillFixture] para renderização no card.
DrillFixture drillToFixture(Drill drill) {
  final numMatch = RegExp(r'\d+').firstMatch(drill.duration);
  final min = numMatch != null ? int.tryParse(numMatch.group(0)!) ?? 8 : 8;
  final tag = drill.focus.split(RegExp(r'[\s·,]+')).firstOrNull ?? 'Treino';

  final marks = <DrillMark>[];
  for (final it in drill.items) {
    final mx = (it.x / 358.0) * 140.0 + 10;
    final my = (it.y / 430.0) * 75.0 + 10;
    if (it.type == 'cone') {
      marks.add(DrillConeMark(mx, my));
    } else {
      marks.add(
        DrillDotMark(mx, my, (c) => it.type == 'pb' ? c.teamB : c.teamA),
      );
    }
  }

  return DrillFixture(
    id: drill.id,
    name: drill.title,
    min: min,
    tag: tag,
    tagColorSelector: (c) => c.teamA,
    marks: marks,
  );
}

// Helpers de cor para selectors
Color _teamAColor(VoleiColors c) => c.teamA;
Color _teamBColor(VoleiColors c) => c.teamB;
Color _warningColor(VoleiColors c) => c.warning;
Color _successColor(VoleiColors c) => c.success;
Color _textColor(VoleiColors c) => c.text;

/// Blocos padrão da próxima sessão do protótipo.
const defaultTrainingBlocks = [
  TrainingBlock(
    name: 'Aquecimento',
    items: 'Escada de agilidade · barreiras · mobilidade de ombro',
    min: 15,
    colorSelector: _warningColor,
  ),
  TrainingBlock(
    name: 'Fundamentos',
    items: 'Passada de ataque · Recepção + ataque de entrada · Manchete em W',
    min: 35,
    colorSelector: _teamAColor,
  ),
  TrainingBlock(
    name: 'Coletivo 6x6',
    items: 'Começa na R4 · placar corrido até 25',
    min: 30,
    colorSelector: _teamBColor,
  ),
  TrainingBlock(
    name: 'Alongamento',
    items: 'Posterior · quadríceps · ombros',
    min: 10,
    colorSelector: _successColor,
  ),
];

/// Bloco sugerido pelo scout.
const scoutSuggestedBlock = TrainingBlock(
  name: 'Recepção em 3 na R4',
  items: 'Passe duplo de ponta + líbero cobrindo paralela',
  min: 15,
  colorSelector: _teamBColor,
);

/// Filtros disponíveis na biblioteca de treinos.
const trainingFilters = [
  'Todos',
  'Recepção',
  'Ataque',
  'Bloqueio',
  'Saque',
  'Físico',
];

/// Exercícios da biblioteca de acordo com o protótipo.
const defaultDrills = [
  DrillFixture(
    name: 'Recepção + ataque de entrada',
    min: 8,
    tag: 'Recepção',
    tagColorSelector: _teamAColor,
    marks: [
      DrillDotMark(36, 70, _teamAColor),
      DrillDotMark(120, 72, _teamAColor),
      DrillDotMark(20, 56, _teamAColor),
      DrillConeMark(26, 46),
      DrillLineMark(40, 74, 80, -14, dashed: true),
      DrillLineMark(112, 44, 90, 160, dashed: true),
      DrillLineMark(24, 60, 22, -60, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Manchete em W',
    min: 8,
    tag: 'Recepção',
    tagColorSelector: _teamAColor,
    marks: [
      DrillDotMark(30, 76, _teamAColor),
      DrillDotMark(68, 60, _teamAColor),
      DrillDotMark(110, 76, _teamAColor),
      DrillDotMark(90, 20, _textColor),
      DrillLineMark(92, 26, 50, 120, dashed: true),
    ],
  ),
  DrillFixture(
    name: 'Passada de ataque 3 passos',
    min: 6,
    tag: 'Ataque',
    tagColorSelector: _warningColor,
    marks: [
      DrillConeMark(24, 70),
      DrillConeMark(44, 58),
      DrillConeMark(64, 46),
      DrillDotMark(20, 82, _teamAColor),
      DrillLineMark(28, 84, 60, -40, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Bloqueio duplo na entrada',
    min: 10,
    tag: 'Bloqueio',
    tagColorSelector: _teamBColor,
    marks: [
      DrillDotMark(28, 20, _teamBColor),
      DrillDotMark(44, 20, _teamBColor),
      DrillDotMark(110, 70, _teamAColor),
      DrillLineMark(110, 26, 70, 180, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Circuito de agilidade',
    min: 12,
    tag: 'Físico',
    tagColorSelector: _successColor,
    marks: [
      DrillConeMark(20, 50),
      DrillConeMark(60, 70),
      DrillConeMark(100, 50),
      DrillConeMark(140, 70),
      DrillDotMark(14, 76, _teamAColor),
    ],
  ),
  DrillFixture(
    name: 'Saque flutuante no alvo',
    min: 10,
    tag: 'Saque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(120, 82, _teamAColor),
      DrillLineMark(120, 84, 90, -150, dashed: true),
    ],
  ),
];
