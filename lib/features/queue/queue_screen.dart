import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'queue_provider.dart';
import '../../l10n/l10n.dart';

/// Tela pública de fila da pelada ("quem ganha fica" + descanso do campeão).
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(queueProvider);
    final queueState = state.queueState;
    final leftTeam = getQueueTeam(queueState.playing[0]);
    final rightTeam = getQueueTeam(queueState.playing[1]);
    final restingTeam = queueState.resting != null
        ? getQueueTeam(queueState.resting!)
        : null;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildHeader(context, ref),
          const SizedBox(height: 12),
          _buildRuleChips(context),
          const SizedBox(height: 12),
          _buildMatchCard(
            context,
            ref,
            state: state,
            leftTeam: leftTeam,
            rightTeam: rightTeam,
            isChallenger: restingTeam != null,
          ),
          if (restingTeam != null) ...[
            const SizedBox(height: 12),
            _buildRestingCard(context, restingTeam),
          ],
          const SizedBox(height: 12),
          _buildQueueSection(context, queueState.waiting),
          const SizedBox(height: 12),
          _buildHistorySection(context, state.history),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: context.l10n.queueBack,
          button: true,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 28,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SectionLabel(context.l10n.queueKicker),
              Text(
                context.l10n.queueTitle,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  height: 1.05,
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: c.line, width: c.borderWidth),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => ref.read(queueProvider.notifier).reset(),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text(
                context.l10n.queueReset,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRuleChips(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.line, width: c.borderWidth),
          ),
          child: Text(
            context.l10n.queueRuleWinnerStays,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: c.warning.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: c.warning.withValues(alpha: 0.3),
              width: c.borderWidth,
            ),
          ),
          child: Text(
            context.l10n.queueRuleTwoWinsRest,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: c.warning,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.line, width: c.borderWidth),
          ),
          child: Text(
            context.l10n.queueRuleGameTo15,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMatchCard(
    BuildContext context,
    WidgetRef ref, {
    required QueueFeatureState state,
    required QueueTeam leftTeam,
    required QueueTeam rightTeam,
    required bool isChallenger,
  }) {
    final c = context.colors;
    final leftStreak = state.queueState.streakOf(leftTeam.id);
    final rightStreak = state.queueState.streakOf(rightTeam.id);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.queueInCourtGame(state.gameNumber),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isChallenger
                      ? c.warning.withValues(alpha: 0.16)
                      : c.surface2,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isChallenger
                        ? c.warning.withValues(alpha: 0.3)
                        : c.line,
                    width: c.borderWidth,
                  ),
                ),
                child: Text(
                  isChallenger
                      ? context.l10n.queueChallengerTitle
                      : context.l10n.queueRuleWinnerStays,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isChallenger ? c.warning : c.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildTeamColumn(context, leftTeam, leftStreak)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  context.l10n.queueVs,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: c.muted,
                  ),
                ),
              ),
              Expanded(
                child: _buildTeamColumn(context, rightTeam, rightStreak),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildWinButton(
                  context,
                  team: leftTeam,
                  onPressed: () => ref
                      .read(queueProvider.notifier)
                      .recordMatchWin(leftTeam.id),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildWinButton(
                  context,
                  team: rightTeam,
                  onPressed: () => ref
                      .read(queueProvider.notifier)
                      .recordMatchWin(rightTeam.id),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamColumn(BuildContext context, QueueTeam team, int streak) {
    final c = context.colors;
    final streakText = streak == 0
        ? context.l10n.queueNoStreak
        : (streak == 1
              ? context.l10n.queueOneWinStreak
              : context.l10n.queueNWinsStreak(streak));
    final hasStreak = streak >= 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBadge(team: team, size: 56, colors: c),
        const SizedBox(height: 6),
        Text(
          team.name,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: hasStreak ? c.warning.withValues(alpha: 0.16) : c.surface2,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: hasStreak ? c.warning.withValues(alpha: 0.3) : c.line,
              width: c.borderWidth,
            ),
          ),
          child: Text(
            streakText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: hasStreak ? c.warning : c.muted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWinButton(
    BuildContext context, {
    required QueueTeam team,
    required VoidCallback onPressed,
  }) {
    final c = context.colors;
    final teamColor = team.colorSelector(c);

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: teamColor, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            context.l10n.queueTeamWon(team.name),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _buildRestingCard(BuildContext context, QueueTeam restingTeam) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: c.warning.withValues(alpha: 0.45),
          width: c.borderWidth,
        ),
      ),
      child: Row(
        children: [
          _buildBadge(team: restingTeam, size: 44, colors: c),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.queueRestingHeader,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: c.warning,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.queueRestingSubtitle(restingTeam.name),
                  style: TextStyle(fontSize: 13, color: c.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueSection(BuildContext context, List<String> waitingTeamIds) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(context.l10n.queueSection),
        const SizedBox(height: 6),
        for (int i = 0; i < waitingTeamIds.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          _buildQueueItem(
            context,
            position: i + 1,
            team: getQueueTeam(waitingTeamIds[i]),
            note: i == 0 ? context.l10n.queueNextInQueue : null,
          ),
        ],
      ],
    );
  }

  Widget _buildQueueItem(
    BuildContext context, {
    required int position,
    required QueueTeam team,
    String? note,
  }) {
    final c = context.colors;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$position',
              style: TextStyle(
                fontFamily: displayFont,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: c.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildBadge(team: team, size: 32, colors: c),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              team.name,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          if (note != null)
            Text(note, style: TextStyle(fontSize: 12, color: c.muted)),
        ],
      ),
    );
  }

  Widget _buildHistorySection(
    BuildContext context,
    List<QueueLogEntry> history,
  ) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(context.l10n.queueHistorySection),
          const SizedBox(height: 8),
          if (history.isEmpty)
            Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    context.l10n.queueEmptyHistoryPlaceholder,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontWeight: FontWeight.w800,
                      color: c.muted,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.queueEmptyHistoryMessage,
                    style: TextStyle(fontSize: 13, color: c.muted),
                  ),
                ),
              ],
            )
          else
            for (int i = 0; i < history.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${history[i].gameNumber}',
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontWeight: FontWeight.w800,
                        color: c.muted,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      history[i].localizedText(context.l10n),
                      style: TextStyle(fontSize: 13, color: c.text),
                    ),
                  ),
                  if (history[i].star) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.warning.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: c.warning.withValues(alpha: 0.3),
                          width: c.borderWidth,
                        ),
                      ),
                      child: Text(
                        context.l10n.queueRestTag,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: c.warning,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildBadge({
    required QueueTeam team,
    required double size,
    required VoleiColors colors,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: team.colorSelector(colors),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      alignment: Alignment.center,
      child: Text(
        team.id,
        style: TextStyle(
          fontFamily: displayFont,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.55,
          color: colors.onTeam,
          height: 1.0,
        ),
      ),
    );
  }
}
