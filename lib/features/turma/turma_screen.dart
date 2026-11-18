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

String _weekdayLabel(BuildContext context, int weekday) {
  final sampleDate = DateTime.utc(2024, 1, weekday);
  final locale = Localizations.localeOf(context).toString();
  return DateFormat(
    'EEEE',
    locale,
  ).format(sampleDate).replaceAll('-feira', '').toLowerCase();
}

String _shortWeekdayLabel(BuildContext context, int weekday) {
  final lang = Localizations.localeOf(context).languageCode;
  if (lang == 'pt') {
    const ptShort = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];
    return ptShort[(weekday - 1) % 7];
  }
  const enShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return enShort[(weekday - 1) % 7];
}

String _pad(int n) => n.toString().padLeft(2, '0');

String _formatOccurrenceDate(BuildContext context, DateTime date) {
  final lang = Localizations.localeOf(context).languageCode;
  if (lang != 'pt') {
    const weekdaysEn = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const monthsEn = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final w = weekdaysEn[date.weekday - 1];
    final d = _pad(date.day);
    final m = monthsEn[date.month - 1];
    return '$w $m $d';
  }
  const weekdays = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];
  const months = [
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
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
                const SizedBox(height: 12),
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
        const SizedBox(width: 6),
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
        const SizedBox(width: 6),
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
    final endHour = _pad((state.turma.hour + 2) % 24);
    final quandoVal = context.l10n.turmaInfoQuandoVal(
      weekdayStr,
      '$startHour:$startMin',
      '$endHour:$startMin',
    );
    final ondeVal = state.turma.local?.isNotEmpty == true
        ? state.turma.local!
        : context.l10n.turmaInfoOndeVal;
    final openRef = state.listOpensReferenceUtc;
    final openDetail =
        '${_shortWeekdayLabel(context, openRef.weekday)} ${_pad(openRef.hour)}:${_pad(openRef.minute)}';
    final openVal = context.l10n.turmaInfoListaAbreVal(
      state.turma.openHoursBefore,
      openDetail,
    );
    final vagasVal = context.l10n.turmaInfoVagasVal(state.turma.capacity);

    return VCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
    final occDateStr = _formatOccurrenceDate(context, state.occurrenceDate);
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
                    SectionLabel(
                      context.l10n.turmaStatusOpen,
                      color: c.success,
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
                        context.l10n.turmaCapacityText(state.capacity),
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    waitText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: c.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: LinearProgressIndicator(
                key: const Key('turma_fill_bar'),
                value: state.fillRatio,
                minHeight: 8,
                backgroundColor: c.line,
                color: c.success,
                valueColor: AlwaysStoppedAnimation<Color>(c.success),
              ),
            ),
          ),
          const SizedBox(height: 10),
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
                          ? c.success
                          : c.teamA,
                      foregroundColor: c.onTeam,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        state.meLabel(context.l10n),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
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
                      backgroundColor: c.surface2,
                      foregroundColor: c.text,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      side: BorderSide(color: c.line, width: c.borderWidth),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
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
    final isDark = c.bg.computeLuminance() < 0.5;
    final guestBorderColor = isDark ? const Color(0xFF2A4372) : c.teamB;
    final guestTextColor = isDark ? const Color(0xFFA9C6FF) : c.teamB;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: SectionLabel(context.l10n.turmaSectionConfirmed)),
            Material(
              color: c.teamB.withValues(alpha: 0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: guestBorderColor, width: c.borderWidth),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  if (onAddGuest != null) {
                    onAddGuest!();
                  } else {
                    ref.read(turmaControllerProvider).addGuest();
                  }
                },
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  child: Text(
                    context.l10n.turmaBtnAddGuest,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: guestTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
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
                isFixed:
                    playerId != state.currentUserId &&
                    state.isPlayerFixed(playerId),
                isMe: playerId == state.currentUserId,
              ),
          ],
        ),
      ],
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

    return Semantics(
      button: true,
      label: isMe
          ? context.l10n.turmaAriaYou
          : context.l10n.turmaAriaDrop(name),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isMe ? c.success : c.line,
            width: c.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => ref.read(turmaControllerProvider).dropPlayer(playerId),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                if (isFixed) ...[
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.turmaFixedBadge,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: c.warning,
                    ),
                  ),
                ],
              ],
            ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(context.l10n.turmaSectionWaiting),
        const SizedBox(height: 6),
        if (state.roster.waiting.isEmpty)
          Text(
            context.l10n.turmaEmptyWaiting,
            style: TextStyle(fontSize: 12, color: c.muted),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < state.roster.waiting.length; i++)
                _buildWaitingChip(
                  context,
                  ref,
                  index: i + 1,
                  playerId: state.roster.waiting[i],
                  name: state.playerName(state.roster.waiting[i]),
                  isMe: state.roster.waiting[i] == state.currentUserId,
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildWaitingChip(
    BuildContext context,
    WidgetRef ref, {
    required int index,
    required String playerId,
    required String name,
    required bool isMe,
  }) {
    final c = context.colors;
    final isDark = c.bg.computeLuminance() < 0.5;
    final borderColor = isMe
        ? c.success
        : (isDark ? const Color(0xFF4A505B) : c.muted);
    final nameColor = isDark ? const Color(0xFFD5D8DE) : c.text;

    return CustomPaint(
      painter: _DashedRRectPainter(
        color: borderColor,
        strokeWidth: c.borderWidth,
        radius: 10,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => ref.read(turmaControllerProvider).dropPlayer(playerId),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$indexº',
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.muted,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: nameColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNote(BuildContext context, String note) {
    return Text(
      note,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: context.colors.success,
      ),
    );
  }

  Widget _buildNextDatesSection(
    BuildContext context,
    WidgetRef ref,
    TurmaState state,
  ) {
    final openDayShort = _shortWeekdayLabel(
      context,
      state.listOpensReferenceUtc.weekday,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(context.l10n.turmaSectionNextDates),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < state.upcomingDates.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: TurmaDateChip(
                  key: ValueKey(
                    'turma_date_${_pad(state.upcomingDates[i].day)}_${_pad(state.upcomingDates[i].month)}',
                  ),
                  date: state.upcomingDates[i],
                  isCancelled: state.isDateCancelled(state.upcomingDates[i]),
                  statusLabel: state.isDateCancelled(state.upcomingDates[i])
                      ? context.l10n.turmaStatusCancelled
                      : (i == 0
                            ? context.l10n.turmaV2StatusOpensOn(openDayShort)
                            : context.l10n.turmaStatusScheduled),
                  onTap: () => ref
                      .read(turmaControllerProvider)
                      .toggleDateCancellation(state.upcomingDates[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Chip horizontal de próxima ocorrência da turma, com estado cancelado visível.
class TurmaDateChip extends StatelessWidget {
  const TurmaDateChip({
    super.key,
    required this.date,
    required this.isCancelled,
    required this.statusLabel,
    required this.onTap,
  });

  final DateTime date;
  final bool isCancelled;
  final String statusLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = c.bg.computeLuminance() < 0.5;
    final dateStr = '${_pad(date.day)}/${_pad(date.month)}';
    final bgColor = isCancelled
        ? (isDark ? const Color(0xFF1F1214) : c.danger.withValues(alpha: 0.10))
        : c.surface;
    final borderColor = isCancelled
        ? (isDark ? const Color(0xFF5C2326) : c.danger)
        : c.line;
    final fgColor = isCancelled
        ? (isDark ? const Color(0xFFFF8A8E) : c.danger)
        : c.text;

    return Semantics(
      button: true,
      toggled: isCancelled,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      color: fgColor,
                      decoration: isCancelled
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: fgColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: fgColor,
                    ),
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

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
  });

  final Color color;
  final double strokeWidth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(strokeWidth / 2);
    final path = Path()..addRRect(rrect);
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.radius != radius;
}
