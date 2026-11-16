import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';

/// Ponto 2D no espaço da quadra do editor (358 × 430 px).
@immutable
class DrillPoint {
  const DrillPoint(this.x, this.y);

  final double x;
  final double y;

  factory DrillPoint.fromJson(Map<String, dynamic> json) =>
      DrillPoint((json['x'] as num).toDouble(), (json['y'] as num).toDouble());

  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrillPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'DrillPoint($x, $y)';
}

/// Movimento realizado por um item em um determinado passo.
@immutable
class DrillMove {
  const DrillMove({required this.itemId, required this.kind, required this.to});

  /// ID do item no exercício (ex.: 'ball', 'lev', 'atk').
  final String itemId;

  /// Tipo de movimento: 'run' (corrida reta) ou 'ball' (bola em arco).
  final String kind;

  /// Destino final do movimento.
  final DrillPoint to;

  factory DrillMove.fromJson(Map<String, dynamic> json) => DrillMove(
    itemId: json['itemId'] as String,
    kind: json['kind'] as String,
    to: DrillPoint.fromJson(json['to'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'kind': kind,
    'to': to.toJson(),
  };

  DrillMove copyWith({String? itemId, String? kind, DrillPoint? to}) =>
      DrillMove(
        itemId: itemId ?? this.itemId,
        kind: kind ?? this.kind,
        to: to ?? this.to,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrillMove &&
          other.itemId == itemId &&
          other.kind == kind &&
          other.to == to;

  @override
  int get hashCode => Object.hash(itemId, kind, to);
}

/// Passo ou fase de execução do exercício com movimentos associados.
@immutable
class DrillStep {
  const DrillStep({required this.name, this.note = '', this.moves = const []});

  /// Nome do passo (ex.: 'Início', 'Saque', 'Recepção').
  final String name;

  /// Instrução / nota do técnico para este passo.
  final String note;

  /// Movimentos executados neste passo.
  final List<DrillMove> moves;

  factory DrillStep.fromJson(Map<String, dynamic> json) => DrillStep(
    name: json['name'] as String,
    note: (json['note'] as String?) ?? '',
    moves:
        (json['moves'] as List<dynamic>?)
            ?.map((m) => DrillMove.fromJson(m as Map<String, dynamic>))
            .toList() ??
        const [],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'note': note,
    'moves': moves.map((m) => m.toJson()).toList(),
  };

  DrillStep copyWith({String? name, String? note, List<DrillMove>? moves}) =>
      DrillStep(
        name: name ?? this.name,
        note: note ?? this.note,
        moves: moves ?? this.moves,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrillStep &&
          other.name == name &&
          other.note == note &&
          listEquals(other.moves, moves);

  @override
  int get hashCode => Object.hash(name, note, Object.hashAll(moves));
}

/// Item presente na quadra (atleta, técnico, bola, cone, etc.).
@immutable
class DrillItem {
  const DrillItem({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    this.txt,
  });

  /// Identificador único do item no exercício.
  final String id;

  /// Tipo do item ('cone', 'hurdle', 'ladder', 'hoop', 'ball', 'cart', 'pa', 'pb', 'coach').
  final String type;

  /// Posição inicial no eixo X (em px da quadra de 358 px).
  final double x;

  /// Posição inicial no eixo Y (em px da quadra de 430 px).
  final double y;

  /// Letra ou rótulo textual de identificação (ex.: 'A', 'B', 'T', 'R', 'L').
  final String? txt;

  factory DrillItem.fromJson(Map<String, dynamic> json) => DrillItem(
    id: json['id'] as String,
    type: json['type'] as String,
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    txt: json['txt'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'x': x,
    'y': y,
    if (txt != null) 'txt': txt,
  };

  DrillItem copyWith({
    String? id,
    String? type,
    double? x,
    double? y,
    String? txt,
  }) => DrillItem(
    id: id ?? this.id,
    type: type ?? this.type,
    x: x ?? this.x,
    y: y ?? this.y,
    txt: txt ?? this.txt,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrillItem &&
          other.id == id &&
          other.type == type &&
          other.x == x &&
          other.y == y &&
          other.txt == txt;

  @override
  int get hashCode => Object.hash(id, type, x, y, txt);
}

/// Modelo completo e serializável do exercício tático.
@immutable
class Drill {
  const Drill({
    this.id = '',
    required this.title,
    this.duration = '8 min',
    this.reps = '3 × 10 rep.',
    this.level = 'Intermediario',
    this.focus = 'Recepcao · Ataque',
    this.items = const [],
    this.steps = const [],
  });

  final String id;
  final String title;
  final String duration;
  final String reps;
  final String level;
  final String focus;
  final List<DrillItem> items;
  final List<DrillStep> steps;

  String localizedLevel(AppLocalizations l10n) =>
      level.isEmpty || level.toLowerCase().startsWith('inter')
      ? l10n.drillEditorLevel
      : level;

  String localizedFocus(AppLocalizations l10n) =>
      focus.isEmpty || focus.toLowerCase().contains('recep')
      ? l10n.drillEditorFocus
      : focus;

  factory Drill.fromJson(Map<String, dynamic> json) => Drill(
    id: (json['id'] as String?) ?? '',
    title: json['title'] as String,
    duration: (json['duration'] as String?) ?? '8 min',
    reps: (json['reps'] as String?) ?? '3 × 10 rep.',
    level: (json['level'] as String?) ?? 'Intermediario',
    focus: (json['focus'] as String?) ?? 'Recepcao · Ataque',
    items:
        (json['items'] as List<dynamic>?)
            ?.map((i) => DrillItem.fromJson(i as Map<String, dynamic>))
            .toList() ??
        const [],
    steps:
        (json['steps'] as List<dynamic>?)
            ?.map((s) => DrillStep.fromJson(s as Map<String, dynamic>))
            .toList() ??
        const [],
  );

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'title': title,
    'duration': duration,
    'reps': reps,
    'level': level,
    'focus': focus,
    'items': items.map((i) => i.toJson()).toList(),
    'steps': steps.map((s) => s.toJson()).toList(),
  };

  Drill copyWith({
    String? id,
    String? title,
    String? duration,
    String? reps,
    String? level,
    String? focus,
    List<DrillItem>? items,
    List<DrillStep>? steps,
  }) => Drill(
    id: id ?? this.id,
    title: title ?? this.title,
    duration: duration ?? this.duration,
    reps: reps ?? this.reps,
    level: level ?? this.level,
    focus: focus ?? this.focus,
    items: items ?? this.items,
    steps: steps ?? this.steps,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Drill &&
          other.id == id &&
          other.title == title &&
          other.duration == duration &&
          other.reps == reps &&
          other.level == level &&
          other.focus == focus &&
          listEquals(other.items, items) &&
          listEquals(other.steps, steps);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    duration,
    reps,
    level,
    focus,
    Object.hashAll(items),
    Object.hashAll(steps),
  );
}

/// Metadados e tipos de itens disponíveis na paleta do editor.
enum DrillItemType {
  cone(
    id: 'cone',
    label: 'Cone',
    assetPath: 'assets/icons/editor/cone.svg',
    defaultTxt: null,
  ),
  hurdle(
    id: 'hurdle',
    label: 'Barreira',
    assetPath: 'assets/icons/editor/hurdle.svg',
    defaultTxt: null,
  ),
  ladder(
    id: 'ladder',
    label: 'Escada',
    assetPath: 'assets/icons/editor/ladder.svg',
    defaultTxt: null,
  ),
  hoop(
    id: 'hoop',
    label: 'Alvo',
    assetPath: 'assets/icons/editor/target.svg',
    defaultTxt: null,
  ),
  ball(
    id: 'ball',
    label: 'Bola',
    assetPath: 'assets/icons/editor/ball.svg',
    defaultTxt: null,
  ),
  cart(
    id: 'cart',
    label: 'Carrinho',
    assetPath: 'assets/icons/editor/ball_cart.svg',
    defaultTxt: null,
  ),
  pa(
    id: 'pa',
    label: 'Atleta A',
    assetPath: 'assets/icons/editor/athlete_a.svg',
    defaultTxt: 'A',
  ),
  pb(
    id: 'pb',
    label: 'Atleta B',
    assetPath: 'assets/icons/editor/athlete_b.svg',
    defaultTxt: 'B',
  ),
  coach(
    id: 'coach',
    label: 'Tecnico',
    assetPath: 'assets/icons/editor/coach.svg',
    defaultTxt: 'T',
  );

  const DrillItemType({
    required this.id,
    required this.label,
    required this.assetPath,
    required this.defaultTxt,
  });

  final String id;
  final String label;
  final String assetPath;
  final String? defaultTxt;

  String localizedLabel(AppLocalizations l10n) => switch (this) {
    DrillItemType.cone => l10n.drillEditorItemTypeCone,
    DrillItemType.hurdle => l10n.drillEditorItemTypeBarrier,
    DrillItemType.ladder => l10n.drillEditorItemTypeLadder,
    DrillItemType.hoop => l10n.drillEditorItemTypeTarget,
    DrillItemType.ball => l10n.drillEditorItemTypeBall,
    DrillItemType.cart => l10n.drillEditorItemTypeCart,
    DrillItemType.pa => l10n.drillEditorItemTypeAthleteA,
    DrillItemType.pb => l10n.drillEditorItemTypeAthleteB,
    DrillItemType.coach => l10n.drillEditorItemTypeCoach,
  };

  static DrillItemType fromId(String id) => DrillItemType.values.firstWhere(
    (e) => e.id == id,
    orElse: () => DrillItemType.cone,
  );
}

/// Ferramentas do editor de exercícios.
enum EditorTool {
  add('add', 'Item'),
  move('move', 'Mover'),
  run('run', 'Corrida'),
  ball('ball', 'Bola'),
  erase('erase', 'Apagar');

  const EditorTool(this.id, this.label);
  final String id;
  final String label;
}
