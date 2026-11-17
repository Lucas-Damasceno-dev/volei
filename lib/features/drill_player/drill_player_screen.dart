import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../../ui/keep_screen_on.dart';
import '../drill_editor/drill_model.dart';
import 'drill_court_view.dart';
import 'drill_player_controller.dart';
import 'drill_player_state.dart';

/// Tela de execução e visualização animada de exercícios táticos de vôlei.
///
/// Reproduz fielmente o protótipo `docs/design/v2/Execucao-v2.dc.html`:
/// - Cabeçalho com progresso em blocos do treino
/// - Quadra esportiva animada com posições de atletas, bola e trajetórias
/// - Legenda do passo atual
/// - Cronômetro digital, contador de séries e repetições
/// - Controles de execução (Play/Pause, +1 Repetição, Próximo exercício)
/// - Card do próximo exercício ("A SEGUIR")
class DrillPlayerScreen extends ConsumerStatefulWidget {
  const DrillPlayerScreen({
    super.key,
    this.drillId,
    this.drill,
    this.onClose,
    this.onNextDrill,
  });

  /// Identificador opcional do exercício para carregar do banco drift.
  final String? drillId;

  /// Objeto de exercício pré-carregado opcional.
  final Drill? drill;

  /// Callback acionado ao tocar no botão de encerrar treino (X).
  final VoidCallback? onClose;

  /// Callback acionado ao tocar no botão de próximo exercício.
  final VoidCallback? onNextDrill;

  @override
  ConsumerState<DrillPlayerScreen> createState() => _DrillPlayerScreenState();
}

class _DrillPlayerScreenState extends ConsumerState<DrillPlayerScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.drill != null) {
      Future.microtask(() {
        if (mounted) {
          ref
              .read(drillPlayerControllerProvider.notifier)
              .setDrill(widget.drill!);
        }
      });
    } else if (widget.drillId != null) {
      Future.microtask(() {
        if (mounted) {
          ref
              .read(drillPlayerControllerProvider.notifier)
              .loadDrill(widget.drillId!);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant DrillPlayerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.drill != null && widget.drill != oldWidget.drill) {
      Future.microtask(() {
        if (mounted) {
          ref
              .read(drillPlayerControllerProvider.notifier)
              .setDrill(widget.drill!);
        }
      });
    } else if (widget.drillId != null && widget.drillId != oldWidget.drillId) {
      Future.microtask(() {
        if (mounted) {
          ref
              .read(drillPlayerControllerProvider.notifier)
              .loadDrill(widget.drillId!);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(drillPlayerControllerProvider);
    final notifier = ref.read(drillPlayerControllerProvider.notifier);
    final colors = context.colors;

    return KeepScreenOn(
      child: Container(
        color: colors.bg,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Cabeçalho de progresso do treino
                    _buildHeader(context, state, colors),
                    const SizedBox(height: 10),

                    // 2. Título do exercício
                    _buildDrillTitle(state, colors),
                    const SizedBox(height: 10),

                    // 3. Quadra animada com atletas, bola e trajetórias
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DrillCourtView(state: state),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 4. Seção do cronômetro, séries e botões de controle
                    _buildControlsRow(context, state, notifier, colors),
                    const SizedBox(height: 12),

                    // 5. Card do próximo exercício ("A SEGUIR")
                    _buildNextDrillCard(context, state, colors),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    DrillPlayerState state,
    VoleiColors colors,
  ) {
    final l10n = context.l10n;

    return Row(
      children: [
        // Botão Fechar com alvo de toque garantido ≥ 44 px
        Semantics(
          label: l10n.drillPlayerCloseTraining,
          button: true,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap:
                  widget.onClose ??
                  () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Icon(Icons.close, size: 22, color: colors.text),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Bloco e barra de progresso segmentada
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.blockKicker,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: colors.muted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 6,
                child: Row(
                  children: [
                    // Bloco 1 (Aquecimento): flex 15 (amarelo warning)
                    Expanded(
                      flex: 15,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.warning,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),

                    // Bloco 2 (Fundamentos - ativo): flex 35 (45% teamA / 55% surface2)
                    Expanded(
                      flex: 35,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 45,
                              child: Container(color: colors.teamA),
                            ),
                            Expanded(
                              flex: 55,
                              child: Container(
                                color: colors.borderWidth > 1
                                    ? colors.line
                                    : colors.surface2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),

                    // Bloco 3: flex 30
                    Expanded(
                      flex: 30,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.borderWidth > 1
                              ? colors.line
                              : colors.surface2,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),

                    // Bloco 4: flex 10
                    Expanded(
                      flex: 10,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.borderWidth > 1
                              ? colors.line
                              : colors.surface2,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDrillTitle(DrillPlayerState state, VoleiColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          state.exerciseKicker,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: colors.teamA,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          state.drill.title.toUpperCase(),
          style: TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w800,
            fontSize: 26,
            height: 1.05,
            color: colors.text,
          ),
        ),
      ],
    );
  }

  Widget _buildControlsRow(
    BuildContext context,
    DrillPlayerState state,
    DrillPlayerNotifier notifier,
    VoleiColors colors,
  ) {
    final l10n = context.l10n;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Cronômetro grande e séries/repetições
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.formattedClock,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontSize: 50,
                  fontWeight: FontWeight.w800,
                  height: 0.95,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.drillPlayerSetAndRep(
                  state.set,
                  state.maxSets,
                  state.rep,
                  state.maxReps,
                ),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.muted,
                ),
              ),
            ],
          ),
        ),

        // Botão +1 Repetição (56 × 56 px)
        Semantics(
          label: l10n.drillPlayerCountRepSemantics,
          button: true,
          container: true,
          child: Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.line, width: colors.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: notifier.addRep,
              child: SizedBox(
                width: 56,
                height: 56,
                child: Center(
                  child: ExcludeSemantics(
                    child: Text(
                      l10n.drillPlayerCountRepButton,
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: colors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Botão central Play / Pause (64 × 64 px)
        Semantics(
          label: state.running
              ? l10n.drillPlayerPause
              : l10n.drillPlayerContinuePlay,
          button: true,
          child: Material(
            color: colors.teamA,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: notifier.togglePlayPause,
              child: SizedBox(
                width: 64,
                height: 64,
                child: Center(
                  child: Icon(
                    state.running ? Icons.pause : Icons.play_arrow,
                    size: 28,
                    color: colors.onTeam,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Botão Próximo exercício (56 × 56 px)
        Semantics(
          label: l10n.drillPlayerNextExerciseSemantics,
          button: true,
          child: Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.line, width: colors.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onNextDrill ?? notifier.stepAnimation,
              child: SizedBox(
                width: 56,
                height: 56,
                child: Center(
                  child: Icon(Icons.skip_next, size: 24, color: colors.text),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNextDrillCard(
    BuildContext context,
    DrillPlayerState state,
    VoleiColors colors,
  ) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line, width: colors.borderWidth),
      ),
      child: Row(
        children: [
          Text(
            l10n.drillPlayerNextUpLabel,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: colors.muted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              state.nextExerciseTitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            state.nextExerciseDuration,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
