import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'solo_controller.dart';
import 'solo_state.dart';

/// Tela pública de treino sozinho (Solo).
///
/// Reproduz o protótipo `docs/design/v2/Solo-v2.dc.html`:
/// - Filtro por local (onde), equipamento disponível, objetivo e tempo
/// - Modo apartamento (sem impactos nem saltos)
/// - Sessão dinâmica calculada com os exercícios adequados
/// - Recorde de toques na parede
class SoloScreen extends ConsumerWidget {
  const SoloScreen({super.key, this.onBack, this.onStartSession});

  final VoidCallback? onBack;
  final VoidCallback? onStartSession;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(soloControllerProvider);
    final notifier = ref.read(soloControllerProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            _buildWhereSection(context, state, notifier),
            const SizedBox(height: 12),
            _buildGearSection(context, state, notifier),
            const SizedBox(height: 12),
            _buildGoalSection(context, state, notifier),
            const SizedBox(height: 12),
            _buildTimeAndQuietRow(context, state, notifier),
            if (state.quiet) ...[
              const SizedBox(height: 6),
              _buildQuietDescription(context),
            ],
            const SizedBox(height: 12),
            _buildSessionCard(context, state),
            const SizedBox(height: 12),
            _buildRecordCard(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final c = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: context.l10n.soloBack,
          button: true,
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.line, width: c.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                if (onBack != null) {
                  onBack!();
                } else if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 26,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.soloKicker,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.isDark ? c.teamA : c.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.soloTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: kineticDisplay(c, 28, italic: true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWhereSection(
    BuildContext context,
    SoloState state,
    SoloNotifier notifier,
  ) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.soloSectionWhere,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < defaultSoloPlaces.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                _buildPlaceChip(context, defaultSoloPlaces[i], state, notifier),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceChip(
    BuildContext context,
    SoloPlace place,
    SoloState state,
    SoloNotifier notifier,
  ) {
    final c = context.colors;
    final isSelected = state.place == place.id;

    return Semantics(
      label: _placeLabel(context.l10n, place.id),
      button: true,
      selected: isSelected,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: isSelected && c.isDark
              ? [
                  BoxShadow(
                    color: c.teamA.withValues(alpha: 0.2),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Material(
          color: isSelected
              ? c.teamA.withValues(alpha: c.isDark ? 0.16 : 0.12)
              : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: isSelected ? c.teamA : c.line,
              width: c.borderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => notifier.setPlace(place.id),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text(
                _placeLabel(context.l10n, place.id),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? c.teamA : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGearSection(
    BuildContext context,
    SoloState state,
    SoloNotifier notifier,
  ) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.soloSectionGear,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final gear in defaultSoloGear)
              _buildGearChip(context, gear, state, notifier),
          ],
        ),
      ],
    );
  }

  Widget _buildGearChip(
    BuildContext context,
    SoloGearItem gear,
    SoloState state,
    SoloNotifier notifier,
  ) {
    final c = context.colors;
    final isSelected = state.isGearActive(gear.id);

    return Semantics(
      label: _gearLabel(context.l10n, gear.id),
      button: true,
      selected: isSelected,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected && c.isDark
              ? [
                  BoxShadow(
                    color: c.teamA.withValues(alpha: 0.18),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Material(
          color: isSelected
              ? c.teamA.withValues(alpha: c.isDark ? 0.16 : 0.12)
              : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: isSelected ? c.teamA : c.line,
              width: c.borderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => notifier.toggleGear(gear.id),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              child: Text(
                '${isSelected ? "✓ " : ""}${_gearLabel(context.l10n, gear.id)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? c.teamA : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalSection(
    BuildContext context,
    SoloState state,
    SoloNotifier notifier,
  ) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.soloSectionGoal,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildGoalCard(
                context,
                defaultSoloGoals[0],
                state,
                notifier,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildGoalCard(
                context,
                defaultSoloGoals[1],
                state,
                notifier,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildGoalCard(
                context,
                defaultSoloGoals[2],
                state,
                notifier,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildGoalCard(
                context,
                defaultSoloGoals[3],
                state,
                notifier,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGoalCard(
    BuildContext context,
    SoloGoalItem goal,
    SoloState state,
    SoloNotifier notifier,
  ) {
    final c = context.colors;
    final isSelected = state.goal == goal.id;

    return Semantics(
      label: _goalLabel(context.l10n, goal.id),
      button: true,
      selected: isSelected,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected && c.isDark
              ? [
                  BoxShadow(
                    color: c.teamA.withValues(alpha: 0.2),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Material(
          color: isSelected
              ? c.teamA.withValues(alpha: c.isDark ? 0.16 : 0.12)
              : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected ? c.teamA : c.line,
              width: c.borderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => notifier.setGoal(goal.id),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              alignment: Alignment.center,
              child: Text(
                goal.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? c.teamA : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeAndQuietRow(
    BuildContext context,
    SoloState state,
    SoloNotifier notifier,
  ) {
    final c = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.line, width: c.borderWidth),
            ),
            child: Row(
              children: [
                for (final t in defaultSoloTimes)
                  Expanded(
                    child: Semantics(
                      label: '$t ${context.l10n.soloTimeUnit}',
                      button: true,
                      selected: state.time == t,
                      child: Material(
                        color: state.time == t
                            ? c.text
                            : c.surface.withValues(alpha: 0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => notifier.setTime(t),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$t ${context.l10n.soloTimeUnit}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: state.time == t ? c.bg : c.muted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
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
        const SizedBox(width: 8),
        Semantics(
          label: context.l10n.soloApartmentMode.replaceAll('\n', ' '),
          button: true,
          selected: state.quiet,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: state.quiet && c.isDark
                  ? [
                      BoxShadow(
                        color: c.teamA.withValues(alpha: 0.2),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: state.quiet
                  ? c.teamA.withValues(alpha: c.isDark ? 0.16 : 0.12)
                  : c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: state.quiet ? c.teamA : c.line,
                  width: c.borderWidth,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: notifier.toggleQuiet,
                child: Container(
                  width: 112,
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  child: Text(
                    context.l10n.soloApartmentMode,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: state.quiet ? c.teamA : c.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuietDescription(BuildContext context) {
    final c = context.colors;

    return Text(
      context.l10n.soloApartmentModeDesc,
      style: TextStyle(fontSize: 12, height: 1.3, color: c.teamA),
    );
  }

  Widget _buildSessionCard(BuildContext context, SoloState state) {
    final c = context.colors;
    final plan = state.plan;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: c.isDark ? c.teamA.withValues(alpha: 0.25) : c.line,
          width: c.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22 - c.borderWidth),
        child: Stack(
          children: [
            const Positioned.fill(child: CourtLinesBackdrop()),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.soloSectionSession,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                                color: c.teamA,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.localizedSessionTitle(context.l10n),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: kineticDisplay(c, 26, italic: true),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${state.totalMinutes}'",
                        style: kineticDisplay(
                          c,
                          28,
                          color: c.teamA,
                          glowColor: c.teamA,
                          italic: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  for (final drill in plan) ...[
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.surface2,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: drill.goal == state.goal && c.isDark
                              ? c.teamA.withValues(alpha: 0.35)
                              : c.line,
                          width: c.borderWidth,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: drill.goal == state.goal
                                  ? c.teamA.withValues(
                                      alpha: c.isDark ? 0.18 : 0.12,
                                    )
                                  : c.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: drill.goal == state.goal
                                    ? c.teamA.withValues(
                                        alpha: c.isDark ? 0.45 : 0.65,
                                      )
                                    : c.line,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              "${drill.minutes}'",
                              style: kineticDisplay(
                                c,
                                18,
                                color: drill.goal == state.goal
                                    ? c.teamA
                                    : c.text,
                                italic: false,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  drill.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: c.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  drill.how,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 96),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: c.isDark
                                      ? c.line
                                      : c.line.withValues(alpha: 0.45),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _drillNeedsLabel(context.l10n, drill.needs),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: c.muted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Semantics(
                    label: context.l10n.soloStartSession,
                    button: true,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: c.isDark
                            ? [
                                BoxShadow(
                                  color: c.teamA.withValues(alpha: 0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Material(
                        color: c.teamA,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onStartSession,
                          child: Container(
                            height: 52,
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_arrow_rounded,
                                  size: 20,
                                  color: c.onTeam,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    context.l10n.soloStartSession,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: c.onTeam,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, SoloState state) {
    final c = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: c.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: c.success.withValues(alpha: c.isDark ? 0.35 : 0.65),
          width: c.borderWidth,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Text(
            state.reps.toString(),
            style: kineticDisplay(
              c,
              32,
              color: c.success,
              glowColor: c.success,
              italic: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.soloRecordDesc,
              style: TextStyle(fontSize: 13, height: 1.3, color: c.text),
            ),
          ),
        ],
      ),
    );
  }

  String _placeLabel(AppLocalizations l10n, String id) => switch (id) {
    'casa' => l10n.soloPlaceHome,
    'parede' => l10n.soloPlaceWall,
    'praca' => l10n.soloPlaceSquare,
    'quadra' => l10n.soloPlaceCourt,
    _ => id,
  };

  String _gearLabel(AppLocalizations l10n, String id) => switch (id) {
    'bola' => l10n.soloGearBall,
    'parede' => l10n.soloGearWall,
    'elastico' => l10n.soloGearElastic,
    'corda' => l10n.soloGearRope,
    'cadeira' => l10n.soloGearChair,
    'nada' => l10n.soloGearNone,
    _ => id,
  };

  String _goalLabel(AppLocalizations l10n, String id) => switch (id) {
    'fund' => l10n.soloGoalFundamentals,
    'salto' => l10n.soloGoalJump,
    'fis' => l10n.soloGoalPhysical,
    'prev' => l10n.soloGoalPrevention,
    _ => id,
  };

  String _drillNeedsLabel(AppLocalizations l10n, String? needs) =>
      switch (needs) {
        'bola' => l10n.soloNeedsBall,
        'bola+parede' => l10n.soloNeedsBallWall,
        'corda' => l10n.soloNeedsRope,
        'elastico' => l10n.soloNeedsElastic,
        'cadeira' => l10n.soloNeedsChair,
        _ => l10n.soloNeedsNone,
      };
}
