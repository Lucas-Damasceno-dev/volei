import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'drill_editor_state.dart';
import 'drill_model.dart';
import 'fixtures.dart';

/// Provider que controla se os timers de animação rodam automaticamente.
/// Em testes de widget, pode ser sobreposto para false para controle determinístico.
final drillAutoTimersProvider = Provider<bool>((ref) => true);

/// Notifier que gerencia as interações e manipulações do editor tático.
class DrillEditorNotifier extends Notifier<DrillEditorState> {
  Timer? _playbackTimer;

  @override
  DrillEditorState build() {
    ref.onDispose(_cancelTimer);
    return DrillEditorState.initial();
  }

  void _cancelTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = null;
  }

  /// Salva o exercício atual no banco de dados SQLite drift.
  Future<Drill> saveDrill() async {
    final repo = ref.read(drillRepositoryProvider);
    var d = state.drill;
    if (d.id.trim().isEmpty) {
      d = d.copyWith(id: DateTime.now().microsecondsSinceEpoch.toString());
    }
    await repo.saveDrill(d);
    state = state.copyWith(drill: d);
    return d;
  }

  /// Carrega um exercício do banco de dados pelo seu id.
  Future<void> loadDrill(String drillId) async {
    final repo = ref.read(drillRepositoryProvider);
    final loaded = await repo.getDrill(drillId);
    if (loaded != null) {
      setDrill(loaded);
    }
  }

  /// Define um exercício específico para edição.
  void setDrill(Drill drill) {
    _cancelTimer();
    state = DrillEditorState.initial(initialDrill: drill);
  }

  /// Reinicia o exercício para as fixtures padrão.
  void reset() {
    _cancelTimer();
    state = DrillEditorState.initial(initialDrill: defaultDrill);
  }

  /// Seleciona a ferramenta ativa na barra de ferramentas.
  void selectTool(EditorTool tool) {
    state = state.copyWith(tool: tool);
  }

  /// Seleciona o tipo de item a ser inserido com a ferramenta Item.
  void selectAddType(DrillItemType type) {
    state = state.copyWith(addType: type);
  }

  /// Alterna a grade magnética (ímã) de 0,5 m.
  void toggleSnap() {
    state = state.copyWith(snap: !state.snap);
  }

  /// Seleciona manualmente um item pelo seu ID.
  void selectItem(String? itemId) {
    state = state.copyWith(selectedItemId: itemId);
  }

  /// Seleciona um passo pelo índice, pausando qualquer reprodução em andamento.
  void selectStep(int stepIndex) {
    _cancelTimer();
    final clamped = stepIndex
        .clamp(0, math.max(0, state.drill.steps.length - 1))
        .toInt();
    state = state.copyWith(currentStep: clamped, isPlaying: false);
  }

  /// Adiciona um novo passo ao final do exercício e o seleciona.
  void addStep() {
    _cancelTimer();
    final newSteps = List<DrillStep>.from(state.drill.steps);
    final newIndex = newSteps.length;
    newSteps.add(
      DrillStep(
        name: 'Passo $newIndex',
        note: 'Toque na quadra para definir movimentos deste passo.',
        moves: const [],
      ),
    );
    state = state.copyWith(
      drill: state.drill.copyWith(steps: newSteps),
      currentStep: newIndex,
      isPlaying: false,
    );
  }

  /// Inicia ou pausa a reprodução animada de passos.
  void togglePlay() {
    if (state.isPlaying) {
      _cancelTimer();
      state = state.copyWith(isPlaying: false);
    } else {
      state = state.copyWith(isPlaying: true, currentStep: 0);
      final autoTimers = ref.read(drillAutoTimersProvider);
      if (autoTimers) {
        _startPlaybackTimer();
      }
    }
  }

  void _startPlaybackTimer() {
    _cancelTimer();
    _playbackTimer = Timer.periodic(
      const Duration(milliseconds: 1100),
      (_) => stepPlayback(),
    );
  }

  /// Avança um frame da animação até o último passo.
  void stepPlayback() {
    if (!state.isPlaying) return;
    if (state.currentStep >= state.drill.steps.length - 1) {
      _cancelTimer();
      state = state.copyWith(isPlaying: false);
    } else {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  /// Processa um toque nas coordenadas locais da quadra (358 × 430 px).
  void tapCourt(Offset localPos) {
    double x = localPos.dx;
    double y = localPos.dy;

    // Busca o item mais próximo no passo atual (alcance de 28 px)
    DrillItem? hit;
    double best = 28.0;
    for (final it in state.drill.items) {
      final p = state.posAt(it.id, state.currentStep);
      final dx = p.x - x;
      final dy = p.y - y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d < best) {
        best = d;
        hit = it;
      }
    }

    // Encaixe magnético (ímã) na grade de 0,5 m (g = 50/3 px)
    if (state.snap) {
      const double g = 50.0 / 3.0;
      x = (29.0 + ((x - 29.0) / g).round() * g).roundToDouble();
      y = (64.0 + ((y - 64.0) / g).round() * g).roundToDouble();
    }

    final stepIndex = state.currentStep == 0 ? 1 : state.currentStep;

    switch (state.tool) {
      case EditorTool.add:
        final t = state.addType;
        final id = 'n${state.nextSeq}';
        final txt = t.defaultTxt != null
            ? '${t.defaultTxt}${state.nextSeq}'
            : null;
        final newItem = DrillItem(id: id, type: t.id, x: x, y: y, txt: txt);
        state = state.copyWith(
          drill: state.drill.copyWith(items: [...state.drill.items, newItem]),
          selectedItemId: id,
          nextSeq: state.nextSeq + 1,
        );
        break;

      case EditorTool.erase:
        if (hit != null) {
          final hitId = hit.id;
          final updatedItems = state.drill.items
              .where((i) => i.id != hitId)
              .toList();
          final updatedSteps = state.drill.steps.map((st) {
            final filteredMoves = st.moves
                .where((m) => m.itemId != hitId)
                .toList();
            return st.copyWith(moves: filteredMoves);
          }).toList();
          state = state.copyWith(
            drill: state.drill.copyWith(
              items: updatedItems,
              steps: updatedSteps,
            ),
            selectedItemId: state.selectedItemId == hitId
                ? null
                : state.selectedItemId,
          );
        }
        break;

      case EditorTool.move:
        if (hit != null && hit.id != state.selectedItemId) {
          state = state.copyWith(selectedItemId: hit.id);
        } else if (state.selectedItemId != null) {
          final selId = state.selectedItemId!;
          final updatedItems = state.drill.items.map((it) {
            if (it.id == selId) {
              return it.copyWith(x: x, y: y);
            }
            return it;
          }).toList();
          state = state.copyWith(
            drill: state.drill.copyWith(items: updatedItems),
          );
        }
        break;

      case EditorTool.run:
        if (hit != null &&
            DrillEditorState.isAthleteItem(hit) &&
            hit.id != state.selectedItemId) {
          state = state.copyWith(selectedItemId: hit.id);
        } else if (state.selectedItemId != null) {
          final sel = state.selectedItem;
          if (sel != null && DrillEditorState.isAthleteItem(sel)) {
            _setPath(sel.id, 'run', DrillPoint(x, y), stepIndex);
          }
        }
        break;

      case EditorTool.ball:
        DrillItem? ball;
        for (final it in state.drill.items) {
          if (it.type == 'ball') {
            ball = it;
            break;
          }
        }
        if (ball != null) {
          _setPath(ball.id, 'ball', DrillPoint(x, y), stepIndex);
        }
        break;
    }
  }

  void _setPath(String itemId, String kind, DrillPoint to, int stepIndex) {
    final steps = List<DrillStep>.from(state.drill.steps);
    while (steps.length <= stepIndex) {
      steps.add(
        DrillStep(
          name: 'Passo ${steps.length}',
          note: 'Toque na quadra para definir movimentos deste passo.',
          moves: const [],
        ),
      );
    }

    final targetStep = steps[stepIndex];
    final updatedMoves = targetStep.moves
        .where((m) => m.itemId != itemId)
        .toList();
    updatedMoves.add(DrillMove(itemId: itemId, kind: kind, to: to));

    steps[stepIndex] = targetStep.copyWith(moves: updatedMoves);

    state = state.copyWith(
      drill: state.drill.copyWith(steps: steps),
      currentStep: stepIndex,
    );
  }
}

/// Provider do controller do editor de exercícios.
final drillEditorControllerProvider =
    NotifierProvider<DrillEditorNotifier, DrillEditorState>(
      DrillEditorNotifier.new,
    );
