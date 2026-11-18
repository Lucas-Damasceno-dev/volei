import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../../ui/share.dart';
import 'drill_court_painter.dart';
import 'drill_editor_controller.dart';
import 'drill_editor_state.dart';
import 'drill_model.dart';
import 'drill_png_exporter.dart';

/// Tela pública do editor de exercícios táticos de vôlei.
///
/// Reproduz fielmente o protótipo `docs/design/v2/Editor-v2.dc.html`:
/// - Prancheta com quadra de vôlei, zona livre, lado adversário e antenas.
/// - Zoom e pan via [InteractiveViewer] e toques precisos via [GestureDetector].
/// - Ferramentas Item, Mover, Corrida, Bola e Apagar com ímã (grade 0,5 m).
/// - Suporte aos modos Night e Sol através de `context.colors`.
/// - Alvos de toque com altura/largura ≥ 44 px.
class DrillEditorScreen extends ConsumerStatefulWidget {
  const DrillEditorScreen({super.key, this.drillId, this.onBack, this.onSave});

  /// Identificador opcional do exercício para carregar do banco drift.
  final String? drillId;
  final VoidCallback? onBack;
  final VoidCallback? onSave;

  @override
  ConsumerState<DrillEditorScreen> createState() => _DrillEditorScreenState();
}

class _DrillEditorScreenState extends ConsumerState<DrillEditorScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.drillId != null) {
      Future.microtask(() {
        if (mounted) {
          try {
            ref
                .read(drillEditorControllerProvider.notifier)
                .loadDrill(widget.drillId!);
          } catch (_) {}
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant DrillEditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.drillId != null && widget.drillId != oldWidget.drillId) {
      Future.microtask(() {
        if (mounted) {
          try {
            ref
                .read(drillEditorControllerProvider.notifier)
                .loadDrill(widget.drillId!);
          } catch (_) {}
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(drillEditorControllerProvider);
    final notifier = ref.read(drillEditorControllerProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              title: state.drill.title,
              onBack:
                  widget.onBack ??
                  () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
              onSave: () async {
                try {
                  await notifier.saveDrill();
                } catch (_) {}
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.l10n.drillEditorSavedSuccess),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
                widget.onSave?.call();
              },
              onExportPng: () async {
                final l10n = context.l10n;
                final colors = context.colors;
                final bytes = await renderDrillStepToPng(
                  state: state,
                  colors: colors,
                  opponentSideText: l10n.drillEditorOpponentSide,
                  freeZoneStationsText: l10n.drillEditorFreeZoneStations,
                );
                await ref
                    .read(fileSharerProvider)
                    .sharePng(
                      bytes,
                      fileName: 'treino.png',
                      text: state.drill.title,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.drillEditorExportSuccess),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 10),
            _CourtViewer(state: state, notifier: notifier),
            const SizedBox(height: 10),
            _HintAndSnapBar(state: state, notifier: notifier),
            const SizedBox(height: 10),
            _Toolbar(state: state, notifier: notifier),
            if (state.tool == EditorTool.add) ...[
              const SizedBox(height: 8),
              _ItemPalette(state: state, notifier: notifier),
            ],
            const SizedBox(height: 10),
            _StepsBar(state: state, notifier: notifier),
            const SizedBox(height: 10),
            _DrillFooterCard(state: state),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    this.onSave,
    this.onExportPng,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onSave;
  final VoidCallback? onExportPng;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      children: [
        Semantics(
          key: const Key('drill_editor_back_button'),
          label: context.l10n.drillEditorBack,
          button: true,
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.chevron_left, size: 26, color: c.text),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.drillEditorScreenKicker,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  height: 1.1,
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: context.l10n.drillEditorExportPng,
          button: true,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: c.line, width: c.borderWidth),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('drill_editor_export_png_btn'),
                onTap: onExportPng,
                child: Icon(Icons.ios_share_rounded, size: 20, color: c.text),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: context.l10n.drillEditorSave,
          button: true,
          child: Material(
            color: c.teamA,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onSave,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Text(
                  context.l10n.drillEditorSave,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: c.onTeam,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CourtViewer extends StatelessWidget {
  const _CourtViewer({required this.state, required this.notifier});

  final DrillEditorState state;
  final DrillEditorNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Center(
      child: InteractiveViewer(
        minScale: 0.8,
        maxScale: 2.5,
        child: SizedBox(
          width: 358,
          height: 430,
          child: Semantics(
            key: const Key('drill_editor_court'),
            label: context.l10n.drillEditorCourtSemantics,
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) => notifier.tapCourt(details.localPosition),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(
                    size: const Size(358, 430),
                    painter: DrillCourtPainter(
                      colors: c,
                      state: state,
                      opponentSideText: context.l10n.drillEditorOpponentSide,
                      freeZoneStationsText:
                          context.l10n.drillEditorFreeZoneStations,
                    ),
                  ),
                  for (final it in state.drill.items)
                    _DrillItemOnCourt(
                      item: it,
                      isSelected: state.selectedItemId == it.id,
                      position: state.posAt(it.id, state.currentStep),
                      isPlaying: state.isPlaying,
                      colors: c,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrillItemOnCourt extends StatelessWidget {
  const _DrillItemOnCourt({
    required this.item,
    required this.isSelected,
    required this.position,
    required this.isPlaying,
    required this.colors,
  });

  final DrillItem item;
  final bool isSelected;
  final DrillPoint position;
  final bool isPlaying;
  final VoleiColors colors;

  @override
  Widget build(BuildContext context) {
    final typeInfo = DrillItemType.fromId(item.type);
    final (width, height) = _itemSize(item.type);

    final left = position.x - width / 2.0;
    final top = position.y - height / 2.0;

    final content = _buildItemVisual(typeInfo, width, height);

    if (isPlaying) {
      return AnimatedPositioned(
        duration: const Duration(milliseconds: 900),
        curve: Curves.fastOutSlowIn,
        left: left,
        top: top,
        child: content,
      );
    }

    return Positioned(left: left, top: top, child: content);
  }

  (double, double) _itemSize(String type) {
    switch (type) {
      case 'cone':
        return (24.0, 24.0);
      case 'hurdle':
        return (30.0, 20.0);
      case 'ladder':
        return (50.0, 20.0);
      case 'hoop':
        return (30.0, 30.0);
      case 'ball':
        return (20.0, 20.0);
      case 'cart':
        return (28.0, 22.0);
      case 'pa':
      case 'pb':
      case 'coach':
      default:
        return (30.0, 30.0);
    }
  }

  Widget _buildItemVisual(DrillItemType typeInfo, double w, double h) {
    Widget visual;

    if (item.type == 'pa' || item.type == 'pb' || item.type == 'coach') {
      Color bg = colors.teamA;
      if (item.type == 'pb') {
        bg = colors.teamB;
      } else if (item.type == 'coach') {
        bg = colors.text;
      }

      final label = item.txt ?? typeInfo.defaultTxt ?? '';

      visual = Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF0B0D10), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0B0D10),
          ),
        ),
      );
    } else {
      visual = SvgPicture.asset(
        typeInfo.assetPath,
        width: w,
        height: h,
        fit: BoxFit.contain,
      );
    }

    if (isSelected) {
      return Container(
        decoration: BoxDecoration(
          shape: item.type == 'ladder' || item.type == 'cart'
              ? BoxShape.rectangle
              : BoxShape.circle,
          borderRadius: item.type == 'ladder' || item.type == 'cart'
              ? BorderRadius.circular(8)
              : null,
          border: Border.all(color: Colors.white, width: 2.0),
        ),
        padding: const EdgeInsets.all(2.0),
        child: visual,
      );
    }

    return visual;
  }
}

class _HintAndSnapBar extends StatelessWidget {
  const _HintAndSnapBar({required this.state, required this.notifier});

  final DrillEditorState state;
  final DrillEditorNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      children: [
        Expanded(
          child: Text(
            state.localizedHint(context.l10n),
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          key: const Key('drill_editor_snap_button'),
          label: context.l10n.drillEditorSnap,
          selected: state.snap,
          button: true,
          child: Material(
            color: state.snap ? c.teamA.withValues(alpha: 0.16) : c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: state.snap ? c.teamA : c.line,
                width: c.borderWidth,
              ),
            ),
            child: InkWell(
              onTap: notifier.toggleSnap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.join_inner,
                      size: 16,
                      color: state.snap ? c.teamA : c.text,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      context.l10n.drillEditorSnap,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: state.snap ? c.teamA : c.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.state, required this.notifier});

  final DrillEditorState state;
  final DrillEditorNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          for (final tool in EditorTool.values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _ToolButton(
                  tool: tool,
                  isSelected: state.tool == tool,
                  onTap: () => notifier.selectTool(tool),
                  colors: c,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.tool,
    required this.isSelected,
    required this.onTap,
    required this.colors,
  });

  final EditorTool tool;
  final bool isSelected;
  final VoidCallback onTap;
  final VoleiColors colors;

  @override
  Widget build(BuildContext context) {
    final iconData = _toolIcon(tool);
    final label = _toolLabel(context.l10n, tool);

    return Semantics(
      label: label,
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected
            ? colors.teamA.withValues(alpha: 0.16)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected ? colors.teamA : colors.line,
            width: colors.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  iconData,
                  size: 20,
                  color: isSelected ? colors.teamA : colors.text,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? colors.teamA : colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _toolIcon(EditorTool tool) {
    switch (tool) {
      case EditorTool.add:
        return Icons.category_outlined;
      case EditorTool.move:
        return Icons.open_with;
      case EditorTool.run:
        return Icons.directions_run;
      case EditorTool.ball:
        return Icons.sports_volleyball;
      case EditorTool.erase:
        return Icons.delete_outline;
    }
  }
}

class _ItemPalette extends StatelessWidget {
  const _ItemPalette({required this.state, required this.notifier});

  final DrillEditorState state;
  final DrillEditorNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final type in DrillItemType.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _PaletteItemButton(
                type: type,
                isSelected: state.addType == type,
                onTap: () => notifier.selectAddType(type),
                colors: c,
              ),
            ),
        ],
      ),
    );
  }
}

class _PaletteItemButton extends StatelessWidget {
  const _PaletteItemButton({
    required this.type,
    required this.isSelected,
    required this.onTap,
    required this.colors,
  });

  final DrillItemType type;
  final bool isSelected;
  final VoidCallback onTap;
  final VoleiColors colors;

  @override
  Widget build(BuildContext context) {
    final localizedTypeName = type.localizedLabel(context.l10n);

    return Semantics(
      label: localizedTypeName,
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected
            ? colors.teamA.withValues(alpha: 0.16)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected ? colors.teamA : colors.line,
            width: colors.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minWidth: 72, minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 24,
                  child: SvgPicture.asset(
                    type.assetPath,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  localizedTypeName,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepsBar extends StatelessWidget {
  const _StepsBar({required this.state, required this.notifier});

  final DrillEditorState state;
  final DrillEditorNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Row(
      children: [
        Semantics(
          key: const Key('drill_editor_play_button'),
          label: state.isPlaying
              ? context.l10n.drillEditorPause
              : context.l10n.drillEditorPlay,
          button: true,
          child: Material(
            color: c.text,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: notifier.togglePlay,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  state.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 22,
                  color: c.bg,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < state.drill.steps.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  _StepChip(
                    index: i,
                    step: state.drill.steps[i],
                    isCurrent: state.currentStep == i,
                    onTap: () => notifier.selectStep(i),
                    colors: c,
                  ),
                ],
                const SizedBox(width: 6),
                Semantics(
                  key: const Key('drill_editor_add_step_button'),
                  label: context.l10n.drillEditorAddStep,
                  button: true,
                  child: Material(
                    color: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: c.line,
                        width: c.borderWidth,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: InkWell(
                      onTap: notifier.addStep,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 44,
                        constraints: const BoxConstraints(minWidth: 44),
                        alignment: Alignment.center,
                        child: Text(
                          '+',
                          style: TextStyle(
                            fontSize: 22,
                            color: c.muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.index,
    required this.step,
    required this.isCurrent,
    required this.onTap,
    required this.colors,
  });

  final int index;
  final DrillStep step;
  final bool isCurrent;
  final VoidCallback onTap;
  final VoleiColors colors;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.drillEditorStepLabel(index, step.name),
      selected: isCurrent,
      button: true,
      child: Material(
        color: isCurrent ? colors.text : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isCurrent ? colors.text : colors.line,
            width: colors.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$index',
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isCurrent ? colors.bg : colors.text,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  step.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isCurrent ? colors.bg : colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrillFooterCard extends StatelessWidget {
  const _DrillFooterCard({required this.state});

  final DrillEditorState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _FooterBadge(
                text: state.drill.duration,
                bg: c.surface2,
                fg: c.text,
              ),
              _FooterBadge(text: state.drill.reps, bg: c.surface2, fg: c.text),
              _FooterBadge(text: state.drill.level, bg: c.surface2, fg: c.text),
              _FooterBadge(
                text: state.drill.focus,
                bg: c.teamA.withValues(alpha: 0.16),
                fg: c.teamA,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 13, color: c.text),
              children: [
                TextSpan(
                  text:
                      'Passo ${state.currentStep} · ${state.currentStepLabel}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: ' — ${state.localizedStepNote(context.l10n)}',
                  style: TextStyle(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterBadge extends StatelessWidget {
  const _FooterBadge({required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

String _toolLabel(AppLocalizations l10n, EditorTool tool) => switch (tool) {
  EditorTool.add => l10n.drillEditorToolItem,
  EditorTool.move => l10n.drillEditorToolMove,
  EditorTool.run => l10n.drillEditorToolRun,
  EditorTool.ball => l10n.drillEditorToolBall,
  EditorTool.erase => l10n.drillEditorToolErase,
};
