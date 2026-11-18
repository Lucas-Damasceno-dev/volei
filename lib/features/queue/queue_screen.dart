import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import '../../features/pelada/pelada_controller.dart';
import '../../core/share/share_text.dart';
import '../../l10n/l10n.dart';
import '../../ui/share.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'queue_provider.dart';

Color _fallbackColor(VoleiColors c) => c.text;

/// Tela de fila da pelada integrada com a sessão ativa no banco SQLite.
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queueAsync = ref.watch(queueProvider);
    final state = queueAsync.value;

    if (state == null) {
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _buildHeader(context, ref),
            const SizedBox(height: 24),
            _buildEmptyState(context),
          ],
        ),
      );
    }

    final queueState = state.queueState;
    final leftTeam = queueState.playing.isNotEmpty
        ? state.getTeam(queueState.playing[0])
        : const QueueTeam(id: '', name: '', colorSelector: _fallbackColor);
    final rightTeam = queueState.playing.length > 1
        ? state.getTeam(queueState.playing[1])
        : const QueueTeam(id: '', name: '', colorSelector: _fallbackColor);
    final restingTeam = queueState.resting != null
        ? state.getTeam(queueState.resting!)
        : null;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildHeader(
            context,
            ref,
            session: state.session,
            onShare: () =>
                ref.read(textSharerProvider).share(_queueShareText(state)),
          ),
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
          _buildQueueSection(context, state, queueState.waiting),
          const SizedBox(height: 12),
          _buildHistorySection(context, state.history),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sports_volleyball, size: 48, color: c.muted),
          const SizedBox(height: 16),
          Text(
            l10n.queueSessionEmptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.queueSessionEmptyMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: c.muted),
          ),
          const SizedBox(height: 20),
          Material(
            color: c.teamA,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                GoRouter.maybeOf(context)?.go('/turma/montar-times');
              },
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                child: Text(
                  l10n.queueSessionDrawTeams,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: c.onTeam,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref, {
    PeladaSessionEntry? session,
    VoidCallback? onShare,
  }) {
    final c = context.colors;
    final l10n = context.l10n;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: l10n.queueBack,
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
              SectionLabel(l10n.queueKicker),
              Text(
                l10n.queueTitle,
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
        if (onShare != null) ...[
          Semantics(
            label: l10n.shareQueue,
            button: true,
            child: Tooltip(
              message: l10n.shareQueue,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Material(
                  color: c.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: c.line, width: c.borderWidth),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onShare,
                    child: Icon(Icons.share, size: 20, color: c.text),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (session != null)
          Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: c.line, width: c.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _confirmEndSession(context, ref, session.id),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Text(
                  l10n.queueSessionEnd,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.danger,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Texto da fila de espera (WhatsApp): times aguardando, em ordem, com jogadores.
  String _queueShareText(QueueFeatureState state) => queueText(
    queue: [
      for (final id in state.queueState.waiting)
        (
          name: state.getTeam(id).name,
          players: [
            for (final p in state.getTeam(id).playerIds)
              state.playerNames[p] ?? p,
          ],
        ),
    ],
  );

  Future<void> _confirmEndSession(
    BuildContext context,
    WidgetRef ref,
    String sessionId,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.queueSessionEndConfirmTitle),
        content: Text(l10n.queueSessionEndConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.queueSessionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.queueSessionEndConfirmAction),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(peladaSessionRepositoryProvider).endSession(sessionId);
    }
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
          _buildMatchAction(context, ref, state),
        ],
      ),
    );
  }

  Widget _buildMatchAction(
    BuildContext context,
    WidgetRef ref,
    QueueFeatureState state,
  ) {
    final c = context.colors;
    final l10n = context.l10n;
    final hasActiveMatch = state.activeMatch != null;

    return Material(
      color: hasActiveMatch ? c.surface2 : c.teamA,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: hasActiveMatch
            ? BorderSide(color: c.line, width: c.borderWidth)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          if (hasActiveMatch) {
            GoRouter.maybeOf(context)?.go('/jogo/scout');
          } else {
            final matchId = await ref
                .read(peladaControllerProvider)
                .startNextMatch();
            if (context.mounted && matchId != null) {
              GoRouter.maybeOf(context)?.go('/jogo/scout');
            }
          }
        },
        child: Container(
          height: 48,
          alignment: Alignment.center,
          child: Text(
            hasActiveMatch
                ? l10n.queueSessionOpenScoreboard
                : l10n.queueSessionStartNextMatch,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: hasActiveMatch ? c.text : c.onTeam,
            ),
          ),
        ),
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

  Widget _buildRestingCard(BuildContext context, QueueTeam team) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: c.warning.withValues(alpha: 0.35),
          width: c.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: c.warning.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  context.l10n.queueRestingHeader,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: c.warning,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildBadge(team: team, size: 22, colors: c),
              const SizedBox(width: 6),
              Text(
                team.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: c.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.queueRestingSubtitle(team.name),
            style: TextStyle(fontSize: 12, color: c.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueSection(
    BuildContext context,
    QueueFeatureState state,
    List<String> waiting,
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
          SectionLabel(context.l10n.queueSection),
          const SizedBox(height: 8),
          for (int i = 0; i < waiting.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _buildQueueRow(
              context,
              position: i + 1,
              team: state.getTeam(waiting[i]),
              note: i == 0 ? context.l10n.queueNextInQueue : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQueueRow(
    BuildContext context, {
    required int position,
    required QueueTeam team,
    String? note,
  }) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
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
    final label = team.id.length > 2
        ? team.id.substring(0, 2).toUpperCase()
        : team.id.toUpperCase();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: team.colorSelector(colors),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontFamily: displayFont,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.5,
          color: colors.onTeam,
          height: 1.0,
        ),
      ),
    );
  }
}
