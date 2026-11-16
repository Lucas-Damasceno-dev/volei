import 'package:flutter/foundation.dart';

import 'drill_model.dart';
import 'fixtures.dart';
import '../../l10n/l10n.dart';

/// Estado imutável da tela e prancheta do editor de exercícios.
@immutable
class DrillEditorState {
  const DrillEditorState({
    required this.drill,
    required this.currentStep,
    required this.tool,
    required this.addType,
    required this.selectedItemId,
    required this.snap,
    required this.nextSeq,
    required this.isPlaying,
  });

  /// Estado inicial correspondente ao protótipo Editor-v2.dc.html.
  factory DrillEditorState.initial({Drill? initialDrill}) {
    final d = initialDrill ?? defaultDrill;
    return DrillEditorState(
      drill: d,
      currentStep: 3, // protótipo inicia no passo 3 ("Levant.")
      tool: EditorTool.run, // protótipo inicia com ferramenta 'run'
      addType: DrillItemType.cone,
      selectedItemId: 'atk', // protótipo inicia com atacante selecionado
      snap: true,
      nextSeq: 1,
      isPlaying: false,
    );
  }

  final Drill drill;
  final int currentStep;
  final EditorTool tool;
  final DrillItemType addType;
  final String? selectedItemId;
  final bool snap;
  final int nextSeq;
  final bool isPlaying;

  /// Retorna o item selecionado no momento, se houver.
  DrillItem? get selectedItem {
    if (selectedItemId == null) return null;
    for (final it in drill.items) {
      if (it.id == selectedItemId) return it;
    }
    return null;
  }

  /// Retorna verdadeiro se o item for um atleta ou técnico.
  static bool isAthleteItem(DrillItem? item) {
    if (item == null) return false;
    return item.type == 'pa' || item.type == 'pb' || item.type == 'coach';
  }

  /// Posição de um item em determinado passo considerando a cadeia de movimentos anteriores.
  DrillPoint posAt(String id, int stepIndex) {
    DrillItem? item;
    for (final it in drill.items) {
      if (it.id == id) {
        item = it;
        break;
      }
    }
    if (item == null) return const DrillPoint(0, 0);

    var p = DrillPoint(item.x, item.y);
    final maxStep = stepIndex.clamp(0, drill.steps.length - 1);
    for (var s = 1; s <= maxStep; s++) {
      final step = drill.steps[s];
      for (final m in step.moves) {
        if (m.itemId == id) {
          p = m.to;
        }
      }
    }
    return p;
  }

  /// Nome formatado para exibição do item selecionado (ex.: "Atleta A A", "Cone").
  String get selectedItemDisplayName {
    final it = selectedItem;
    if (it == null) return '';
    final typeInfo = DrillItemType.fromId(it.type);
    if (it.txt != null && it.txt!.isNotEmpty) {
      return '${typeInfo.label} ${it.txt}';
    }
    return typeInfo.label;
  }

  /// Texto explicativo / dica exibida abaixo da quadra de acordo com a ferramenta ativa.
  String get currentHint {
    switch (tool) {
      case EditorTool.add:
        return 'Toque na quadra para colocar: ${addType.label}';
      case EditorTool.move:
        final it = selectedItem;
        if (it != null) {
          return 'Toque na quadra para mover $selectedItemDisplayName (posição inicial)';
        }
        return 'Toque num item para selecionar';
      case EditorTool.run:
        final it = selectedItem;
        if (it != null && isAthleteItem(it)) {
          final stepNum = currentStep == 0 ? 1 : currentStep;
          return 'Passo $stepNum: toque no destino da corrida de $selectedItemDisplayName';
        }
        return 'Toque num atleta para definir a corrida';
      case EditorTool.ball:
        final stepNum = currentStep == 0 ? 1 : currentStep;
        return 'Passo $stepNum: toque onde a bola deve chegar';
      case EditorTool.erase:
        return 'Toque num item para apagar (e seus movimentos)';
    }
  }

  String localizedHint(AppLocalizations l10n) {
    switch (tool) {
      case EditorTool.add:
        return l10n.drillEditorHintAdd(addType.label);
      case EditorTool.move:
        final it = selectedItem;
        if (it != null) {
          return l10n.drillEditorHintMoveSelected(selectedItemDisplayName);
        }
        return l10n.drillEditorHintMoveNone;
      case EditorTool.run:
        final it = selectedItem;
        if (it != null && isAthleteItem(it)) {
          final stepNum = currentStep == 0 ? 1 : currentStep;
          return l10n.drillEditorHintRunSelected(
            stepNum,
            selectedItemDisplayName,
          );
        }
        return l10n.drillEditorHintRunNone;
      case EditorTool.ball:
        final stepNum = currentStep == 0 ? 1 : currentStep;
        return l10n.drillEditorHintBall(stepNum);
      case EditorTool.erase:
        return l10n.drillEditorHintErase;
    }
  }

  /// Retorna o passo atual da drill.
  DrillStep? get currentStepData {
    if (currentStep < 0 || currentStep >= drill.steps.length) return null;
    return drill.steps[currentStep];
  }

  /// Rótulo do passo atual.
  String get currentStepLabel => currentStepData?.name ?? 'Passo $currentStep';

  /// Nota instrucional do passo atual.
  String get currentStepNote {
    final note = currentStepData?.note;
    if (note != null && note.isNotEmpty) return note;
    return 'Toque na quadra para definir movimentos deste passo.';
  }

  String localizedStepNote(AppLocalizations l10n) {
    final note = currentStepData?.note;
    if (note != null && note.isNotEmpty) return note;
    return l10n.drillEditorDefaultStepNote;
  }

  DrillEditorState copyWith({
    Drill? drill,
    int? currentStep,
    EditorTool? tool,
    DrillItemType? addType,
    Object? selectedItemId = _sentinel,
    bool? snap,
    int? nextSeq,
    bool? isPlaying,
  }) => DrillEditorState(
    drill: drill ?? this.drill,
    currentStep: currentStep ?? this.currentStep,
    tool: tool ?? this.tool,
    addType: addType ?? this.addType,
    selectedItemId: identical(selectedItemId, _sentinel)
        ? this.selectedItemId
        : (selectedItemId as String?),
    snap: snap ?? this.snap,
    nextSeq: nextSeq ?? this.nextSeq,
    isPlaying: isPlaying ?? this.isPlaying,
  );
}

const _sentinel = Object();
