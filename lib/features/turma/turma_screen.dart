import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/share/share_text.dart';
import '../../l10n/l10n.dart';
import '../../ui/share.dart';
import '../../ui/widgets.dart';
import 'turma_provider.dart';
import 'turma_state.dart';

String _meButtonLabel(TurmaState state, AppLocalizations l10n) {
  if (state.isMeConfirmed) {
    return l10n.turmaBtnVou;
  } else if (state.isMeWaiting) {
    return l10n.turmaBtnInWait;
  } else if (state.isFull) {
    return l10n.turmaBtnJoinWait;
  } else {
    return l10n.turmaBtnConfirmPresence;
  }
}

String _weekdayLabel(BuildContext context, int weekday) {
  final now = DateTime.now();
  final daysDiff = (weekday - now.weekday) % 7;
  final sampleDate = now.add(Duration(days: daysDiff));
  final locale = Localizations.localeOf(context).toString();
  return DateFormat(
    'EEEE',
    locale,
  ).format(sampleDate).replaceAll('-feira', '').toLowerCase();
}

String _pad(int n) => n.toString().padLeft(2, '0');

String _formatOccurrenceDate(DateTime date) {
  final weekdays = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];
  final months = [
    'JAN',
    'FEV',
    'MAR',
    'ABR',
    'MAI',
    'JUN',
    'JUL',
    'AGO',
    'SET',
    'OUT',
    'NOV',
    'DEZ',
  ];
  final w = weekdays[date.weekday - 1];
  final d = _pad(date.day);
  final m = months[date.month - 1];
  return '$w $d $m';
}

/// Tela pública de Turma ligada ao banco Drift.
class TurmaScreen extends ConsumerWidget {
  const TurmaScreen({
    super.key,
    this.onBuildTeams,
    this.onSettings,
    this.onAddGuest,
    this.onQueue,
  });

  final VoidCallback? onBuildTeams;
  final VoidCallback? onSettings;
  final VoidCallback? onAddGuest;
  final VoidCallback? onQueue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(turmaProvider);

    return asyncState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(
        body: Center(child: Text(context.l10n.turmaErrorLoading(e.toString()))),
      ),
      data: (state) {
        if (state == null) {
          return Scaffold(
            body: UnderConstruction(
              kicker: context.l10n.navGroup,
              title: context.l10n.turmaEmptyTitle,
              message: context.l10n.turmaEmptyMessage,
              illustration: 'assets/illustrations/empty_court.svg',
              links: [
                (context.l10n.turmaEmptyCreateLink, AppRoutes.turmaSetup),
              ],
            ),
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, ref, state),
                const SizedBox(height: 10),
                _buildInfoCard(context, state),
                const SizedBox(height: 10),
                _buildStatusCard(context, ref, state),
                const SizedBox(height: 10),
                _buildConfirmedSection(context, ref, state),
                const SizedBox(height: 10),
                _buildWaitingSection(context, ref, state),
                if (state.note != null) ...[
                  const SizedBox(height: 6),
                  _buildNote(context, state.note!.localized(context.l10n)),
                ],
                const SizedBox(height: 10),
                _buildNextDatesSection(context, ref, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, TurmaState state) {
    final c = context.colors;
    final parts = state.turma.nome
        .split(' ')
        .where(
          (s) =>
              s.isNotEmpty &&
              !['de', 'da', 'do', 'das', 'dos', 'e'].contains(s.toLowerCase()),
        )
        .toList();
    final initials = parts.isNotEmpty
        ? parts.take(2).map((w) => w[0].toUpperCase()).join()
        : (state.turma.nome.isNotEmpty
              ? state.turma.nome[0].toUpperCase()
              : 'VQ');
    final fixosCount = state.roster.fixedMembers.length;
    final totalMembers = state.totalMembros > 0
        ? state.totalMembros
        : state.playerMap.length;

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: c.teamA,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: c.onTeam,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.turma.nome.toUpperCase(),
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 26,
                  height: 1.05,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.turmaHeaderSubtitle(totalMembers, fixosCount),
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
            ],
          ),
        ),
        Semantics(
          label: context.l10n.shareAttendance,
          button: true,
          child: Tooltip(
            message: context.l10n.shareAttendance,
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
                  onTap: () {
                    final text = attendanceText(
                      turmaName: state.turma.nome,
                      date: state.occurrenceDate,
                      confirmed: state.roster.confirmed
                          .map(state.playerName)
                          .toList(),
                      waitlist: state.roster.waiting
                          .map(state.playerName)
                          .toList(),
                      capacity: state.capacity,
                    );
                    ref.read(textSharerProvider).share(text);
                  },
                  child: Icon(Icons.share, size: 20, color: c.text),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: context.l10n.queueTitle,
          button: true,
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
                onTap: onQueue ?? () => context.go('/turma/fila'),
                child: Icon(
                  Icons.format_list_numbered,
                  size: 20,
                  color: c.text,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: context.l10n.turmaSettingsAria,
          button: true,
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
                onTap: onSettings ?? () => context.go('/config'),
                child: Icon(Icons.settings_outlined, size: 20, color: c.text),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, TurmaState state) {
    final c = context.colors;
    final weekdayStr = _weekdayLabel(context, state.turma.weekday);
    final startHour = _pad(state.turma.hour);
    final startMin = _pad(state.turma.minute);
    final endHour = _pad(state.turma.hour + 2);
    final quandoVal = context.l10n.turmaInfoQuandoVal(
      weekdayStr,
      '$startHour:$startMin',
      '$endHour:$startMin',
    );
    final ondeVal = state.turma.local?.isNotEmpty == true
        ? state.turma.local!
        : context.l10n.turmaInfoOndeVal;
    final openVal = context.l10n.turmaInfoListaAbreVal(
      state.turma.openHoursBefore,
      'ter 19:30',
    );
    final vagasVal = context.l10n.turmaInfoVagasVal(state.turma.capacity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  context,
                  context.l10n.turmaInfoQuandoLabel,
                  quandoVal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoItem(
                  context,
                  context.l10n.turmaInfoOndeLabel,
                  ondeVal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  context,
                  context.l10n.turmaInfoListaAbreLabel,
                  openVal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoItem(
                  context,
                  context.l10n.turmaInfoVagasLabel,
                  vagasVal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.turmaInfoFixedPriorityNote(
              state.turma.fixedPriorityHours,
            ),
            style: TextStyle(fontSize: 12, color: c.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: c.muted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    WidgetRef ref,
    TurmaState state,
  ) {
    final c = context.colors;
    final occDateStr = _formatOccurrenceDate(state.occurrenceDate);
    final waitText = context.l10n.turmaWaitingCountText(state.waitCount);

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.turmaStatusOpen,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: c.success,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      occDateStr,
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        color: c.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${state.count}',
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          color: c.text,
                        ),
                      ),
                      Text(
                        '/${state.capacity}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    waitText,
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: state.fillRatio,
                backgroundColor: c.line,
                valueColor: AlwaysStoppedAnimation<Color>(
                  state.isFull ? c.teamA : c.teamA,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () =>
                        ref.read(turmaControllerProvider).toggleMe(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.isMeConfirmed
                          ? c.teamA
                          : c.surface,
                      foregroundColor: state.isMeConfirmed ? c.onTeam : c.text,
                      elevation: 0,
                      side: BorderSide(
                        color: state.isMeConfirmed
                            ? Colors.transparent
                            : c.line,
                        width: c.borderWidth,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _meButtonLabel(state, context.l10n),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed:
                        onBuildTeams ?? () => context.go('/turma/montar-times'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.text,
                      side: BorderSide(color: c.line, width: c.borderWidth),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      context.l10n.turmaBtnBuildTeams,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmedSection(
    BuildContext context,
    WidgetRef ref,
    TurmaState state,
  ) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.turmaSectionConfirmed,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: c.muted,
                ),
              ),
              TextButton(
                onPressed: () {
                  if (onAddGuest != null) {
                    onAddGuest!();
                  } else {
                    ref.read(turmaControllerProvider).addGuest();
                  }
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: c.teamA,
                ),
                child: Text(
                  context.l10n.turmaBtnAddGuest,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final playerId in state.roster.confirmed)
                _buildPlayerChip(
                  context,
                  ref,
                  playerId: playerId,
                  name: state.playerName(playerId),
                  isFixed: state.isPlayerFixed(playerId),
                  isMe: playerId == state.currentUserId,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerChip(
    BuildContext context,
    WidgetRef ref, {
    required String playerId,
    required String name,
    required bool isFixed,
    required bool isMe,
  }) {
    final c = context.colors;

    return Material(
      color: isMe ? c.teamA.withValues(alpha: 0.15) : c.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: isMe ? c.teamA : c.line, width: c.borderWidth),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => ref.read(turmaControllerProvider).dropPlayer(playerId),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                  color: isMe ? c.teamA : c.text,
                ),
              ),
              if (isFixed) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: c.line, width: 1),
                  ),
                  child: Text(
                    'F',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: c.muted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWaitingSection(
    BuildContext context,
    WidgetRef ref,
    TurmaState state,
  ) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.turmaSectionWaiting,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 10),
          if (state.roster.waiting.isEmpty)
            Text(
              context.l10n.turmaEmptyWaiting,
              style: TextStyle(fontSize: 13, color: c.muted),
            )
          else
            for (var i = 0; i < state.roster.waiting.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              _buildWaitingRow(
                context,
                ref,
                index: i + 1,
                playerId: state.roster.waiting[i],
                name: state.playerName(state.roster.waiting[i]),
                isMe: state.roster.waiting[i] == state.currentUserId,
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildWaitingRow(
    BuildContext context,
    WidgetRef ref, {
    required int index,
    required String playerId,
    required String name,
    required bool isMe,
  }) {
    final c = context.colors;
    return InkWell(
      onTap: () => ref.read(turmaControllerProvider).dropPlayer(playerId),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isMe ? c.teamA.withValues(alpha: 0.2) : c.bg,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: Text(
                '$indexº',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isMe ? c.teamA : c.muted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                color: isMe ? c.teamA : c.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNote(BuildContext context, String note) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: c.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              note,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextDatesSection(
    BuildContext context,
    WidgetRef ref,
    TurmaState state,
  ) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.turmaSectionNextDates,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < state.upcomingDates.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _buildDateRow(
              context,
              ref,
              date: state.upcomingDates[i],
              isCancelled: state.isDateCancelled(state.upcomingDates[i]),
              statusLabel: state.isDateCancelled(state.upcomingDates[i])
                  ? context.l10n.turmaStatusCancelled
                  : (i == 0
                        ? context.l10n.turmaStatusOpensTuesday
                        : context.l10n.turmaStatusScheduled),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateRow(
    BuildContext context,
    WidgetRef ref, {
    required DateTime date,
    required bool isCancelled,
    required String statusLabel,
  }) {
    final c = context.colors;
    final dateStr = '${_pad(date.day)}/${_pad(date.month)}';
    final statusColor = isCancelled ? c.danger : c.muted;

    return InkWell(
      onTap: () =>
          ref.read(turmaControllerProvider).toggleDateCancellation(date),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.line, width: c.borderWidth),
        ),
        child: Row(
          children: [
            Text(
              dateStr,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isCancelled ? c.muted : c.text,
                decoration: isCancelled ? TextDecoration.lineThrough : null,
              ),
            ),
            const Spacer(),
            Text(
              statusLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
