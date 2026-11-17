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
  DrillFixture(
    name: 'Manchete em duplas com deslocamento',
    min: 10,
    tag: 'Recepção',
    tagColorSelector: _teamAColor,
    marks: [
      DrillDotMark(45, 65, _teamAColor),
      DrillDotMark(95, 65, _teamAColor),
      DrillLineMark(48, 65, 42, 0, dashed: true),
      DrillLineMark(92, 65, 42, 180, dashed: true),
    ],
  ),
  DrillFixture(
    name: 'Recepção de saque na diagonal',
    min: 12,
    tag: 'Recepção',
    tagColorSelector: _teamAColor,
    marks: [
      DrillDotMark(35, 75, _teamAColor),
      DrillDotMark(75, 25, _teamBColor),
      DrillDotMark(120, 18, _textColor),
      DrillLineMark(120, 18, 90, 145, dashed: true),
      DrillLineMark(37, 73, 60, -45, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Toque na parede e controle de bola',
    min: 6,
    tag: 'Recepção',
    tagColorSelector: _teamAColor,
    marks: [
      DrillDotMark(70, 30, _teamAColor),
      DrillConeMark(65, 38),
      DrillLineMark(70, 28, 16, -90, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Defesa com rolamento e recuperação',
    min: 10,
    tag: 'Recepção',
    tagColorSelector: _teamAColor,
    marks: [
      DrillDotMark(40, 78, _teamAColor),
      DrillConeMark(75, 60),
      DrillConeMark(40, 55),
      DrillLineMark(42, 75, 38, -30, dashed: false),
      DrillDotMark(72, 58, _teamAColor),
    ],
  ),
  DrillFixture(
    name: 'Passe em semicírculo com três passadores',
    min: 15,
    tag: 'Recepção',
    tagColorSelector: _teamAColor,
    marks: [
      DrillDotMark(30, 72, _teamAColor),
      DrillDotMark(75, 78, _teamAColor),
      DrillDotMark(120, 72, _teamAColor),
      DrillDotMark(75, 25, _teamBColor),
      DrillLineMark(75, 75, 48, -90, dashed: true),
    ],
  ),
  DrillFixture(
    name: 'Ataque de ponta na paralela',
    min: 10,
    tag: 'Ataque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(25, 45, _teamAColor),
      DrillDotMark(75, 22, _teamBColor),
      DrillConeMark(25, 18),
      DrillLineMark(73, 22, 50, 155, dashed: true),
      DrillLineMark(25, 40, 25, -90, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Ataque de saída na diagonal longa',
    min: 10,
    tag: 'Ataque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(125, 42, _teamAColor),
      DrillDotMark(75, 22, _teamBColor),
      DrillConeMark(30, 75),
      DrillLineMark(77, 22, 48, 25, dashed: true),
      DrillLineMark(123, 38, 85, 155, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Ataque de bola rápida pelo meio',
    min: 8,
    tag: 'Ataque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(75, 38, _teamAColor),
      DrillDotMark(75, 22, _teamBColor),
      DrillLineMark(75, 35, 12, -90, dashed: false),
      DrillConeMark(50, 16),
      DrillConeMark(100, 16),
    ],
  ),
  DrillFixture(
    name: 'Ataque do fundo na pipe (posição 6)',
    min: 12,
    tag: 'Ataque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(75, 60, _teamAColor),
      DrillDotMark(75, 22, _teamBColor),
      DrillConeMark(55, 40),
      DrillConeMark(95, 40),
      DrillLineMark(75, 56, 18, -90, dashed: false),
      DrillLineMark(75, 35, 22, -90, dashed: true),
    ],
  ),
  DrillFixture(
    name: 'Largada e exploração de bloqueio',
    min: 8,
    tag: 'Ataque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(30, 35, _teamAColor),
      DrillDotMark(30, 18, _teamBColor),
      DrillDotMark(45, 18, _teamBColor),
      DrillConeMark(35, 28),
      DrillLineMark(30, 32, 15, -70, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Transição contra-ataque após defesa',
    min: 15,
    tag: 'Ataque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(40, 75, _teamAColor),
      DrillDotMark(80, 45, _teamBColor),
      DrillDotMark(25, 35, _teamAColor),
      DrillLineMark(42, 72, 45, -35, dashed: true),
      DrillLineMark(78, 45, 50, -165, dashed: true),
      DrillLineMark(25, 33, 18, -90, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Bloqueio simples com leitura de levantador',
    min: 8,
    tag: 'Bloqueio',
    tagColorSelector: _teamBColor,
    marks: [
      DrillDotMark(75, 20, _teamBColor),
      DrillDotMark(75, 38, _textColor),
      DrillLineMark(75, 25, 12, 90, dashed: true),
      DrillConeMark(60, 20),
      DrillConeMark(90, 20),
    ],
  ),
  DrillFixture(
    name: 'Deslocamento lateral em passada cruzada e salto',
    min: 10,
    tag: 'Bloqueio',
    tagColorSelector: _teamBColor,
    marks: [
      DrillConeMark(75, 20),
      DrillConeMark(50, 20),
      DrillDotMark(28, 20, _teamBColor),
      DrillLineMark(72, 20, 42, 180, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Bloqueio triplo no meio',
    min: 12,
    tag: 'Bloqueio',
    tagColorSelector: _teamBColor,
    marks: [
      DrillDotMark(55, 20, _teamBColor),
      DrillDotMark(75, 20, _teamBColor),
      DrillDotMark(95, 20, _teamBColor),
      DrillDotMark(75, 42, _teamAColor),
      DrillLineMark(75, 38, 16, -90, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Cobertura de ataque e rebate de bloqueio',
    min: 10,
    tag: 'Bloqueio',
    tagColorSelector: _teamBColor,
    marks: [
      DrillDotMark(30, 22, _teamAColor),
      DrillDotMark(30, 16, _teamBColor),
      DrillDotMark(32, 45, _teamAColor),
      DrillDotMark(55, 40, _teamAColor),
      DrillLineMark(30, 18, 24, 80, dashed: true),
    ],
  ),
  DrillFixture(
    name: 'Transição bloqueio para ataque de ponta',
    min: 14,
    tag: 'Bloqueio',
    tagColorSelector: _teamBColor,
    marks: [
      DrillDotMark(30, 18, _teamBColor),
      DrillConeMark(18, 45),
      DrillLineMark(28, 22, 26, 120, dashed: false),
      DrillLineMark(18, 45, 28, -60, dashed: false),
      DrillDotMark(25, 24, _teamAColor),
    ],
  ),
  DrillFixture(
    name: 'Invasão por cima e ajuste de mãos no bloqueio',
    min: 8,
    tag: 'Bloqueio',
    tagColorSelector: _teamBColor,
    marks: [
      DrillDotMark(65, 18, _teamBColor),
      DrillDotMark(85, 18, _teamBColor),
      DrillConeMark(65, 12),
      DrillConeMark(85, 12),
      DrillLineMark(65, 22, 10, -90, dashed: false),
      DrillLineMark(85, 22, 10, -90, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Saque viagem potente no fundo',
    min: 12,
    tag: 'Saque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(120, 85, _teamAColor),
      DrillLineMark(120, 85, 18, -90, dashed: false),
      DrillLineMark(120, 68, 80, -145, dashed: true),
      DrillConeMark(30, 25),
      DrillConeMark(45, 25),
    ],
  ),
  DrillFixture(
    name: 'Saque tático direcionado nas zonas 1 e 6',
    min: 10,
    tag: 'Saque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(30, 85, _teamAColor),
      DrillLineMark(32, 83, 75, -55, dashed: true),
      DrillConeMark(75, 30),
      DrillConeMark(120, 30),
    ],
  ),
  DrillFixture(
    name: 'Saque curto na zona 2/4 adversária',
    min: 8,
    tag: 'Saque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(80, 85, _teamAColor),
      DrillLineMark(80, 85, 62, -110, dashed: true),
      DrillConeMark(40, 22),
      DrillConeMark(60, 22),
    ],
  ),
  DrillFixture(
    name: 'Série de precisão sob pressão no saque',
    min: 10,
    tag: 'Saque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(75, 86, _teamAColor),
      DrillConeMark(25, 35),
      DrillConeMark(125, 35),
      DrillLineMark(73, 84, 65, -135, dashed: true),
      DrillLineMark(77, 84, 65, -45, dashed: true),
    ],
  ),
  DrillFixture(
    name: 'Saque flutuante com variação de distância',
    min: 10,
    tag: 'Saque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(75, 88, _teamAColor),
      DrillConeMark(75, 80),
      DrillLineMark(75, 86, 65, -90, dashed: true),
      DrillConeMark(30, 25),
      DrillConeMark(110, 25),
    ],
  ),
  DrillFixture(
    name: 'Saque e posicionamento defensivo imediato',
    min: 12,
    tag: 'Saque',
    tagColorSelector: _warningColor,
    marks: [
      DrillDotMark(125, 86, _teamAColor),
      DrillLineMark(125, 84, 78, -140, dashed: true),
      DrillLineMark(125, 84, 18, -120, dashed: false),
      DrillDotMark(115, 68, _teamAColor),
    ],
  ),
  DrillFixture(
    name: 'Deslocamento lateral e toque no chão',
    min: 8,
    tag: 'Físico',
    tagColorSelector: _successColor,
    marks: [
      DrillConeMark(25, 55),
      DrillConeMark(125, 55),
      DrillDotMark(75, 55, _teamAColor),
      DrillLineMark(70, 55, 45, 180, dashed: false),
      DrillLineMark(80, 55, 45, 0, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Pliometria e salto com bloqueio sequencial',
    min: 10,
    tag: 'Físico',
    tagColorSelector: _successColor,
    marks: [
      DrillConeMark(75, 65),
      DrillConeMark(75, 48),
      DrillConeMark(75, 32),
      DrillDotMark(75, 75, _teamAColor),
      DrillLineMark(75, 73, 50, -90, dashed: false),
      DrillDotMark(75, 20, _teamBColor),
    ],
  ),
  DrillFixture(
    name: 'Core e prancha isométrica com passe',
    min: 8,
    tag: 'Físico',
    tagColorSelector: _successColor,
    marks: [
      DrillDotMark(55, 60, _teamAColor),
      DrillDotMark(95, 60, _teamAColor),
      DrillLineMark(58, 60, 34, 0, dashed: true),
      DrillConeMark(75, 52),
    ],
  ),
  DrillFixture(
    name: 'Suicídio na quadra de vôlei (linhas 3m, meio e fundo)',
    min: 12,
    tag: 'Físico',
    tagColorSelector: _successColor,
    marks: [
      DrillDotMark(75, 82, _teamAColor),
      DrillConeMark(75, 40),
      DrillConeMark(75, 14),
      DrillLineMark(73, 80, 40, -90, dashed: false),
      DrillLineMark(77, 80, 65, -90, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Mobilidade de ombro e potência de membros superiores',
    min: 10,
    tag: 'Físico',
    tagColorSelector: _successColor,
    marks: [
      DrillDotMark(50, 60, _teamAColor),
      DrillDotMark(100, 60, _teamAColor),
      DrillConeMark(75, 70),
      DrillLineMark(55, 60, 40, 0, dashed: false),
    ],
  ),
  DrillFixture(
    name: 'Velocidade de reação com estímulo visual',
    min: 10,
    tag: 'Físico',
    tagColorSelector: _successColor,
    marks: [
      DrillDotMark(75, 55, _teamAColor),
      DrillDotMark(75, 25, _textColor),
      DrillConeMark(35, 45),
      DrillConeMark(115, 45),
      DrillConeMark(75, 75),
      DrillLineMark(75, 30, 20, 90, dashed: true),
    ],
  ),
];
