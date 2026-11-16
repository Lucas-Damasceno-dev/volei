import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../ui/widgets.dart';
import '../../l10n/l10n.dart';
import 'turma_provider.dart';
import 'turma_state.dart';

/// Tela pública de Turma (pelada recorrente, vagas, lista de espera e confirmação).
///
/// Reproduz fielmente docs/design/v2/Turma-v2.dc.html.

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

class TurmaScreen extends ConsumerWidget {
  const TurmaScreen({
    super.key,
    this.onBuildTeams,
    this.onSettings,
    this.onAddGuest,
  });

  /// Callback opcional ao tocar em 'Montar times'.
  final VoidCallback? onBuildTeams;

  /// Callback opcional ao tocar no ícone de configurações.
  final VoidCallback? onSettings;

  /// Callback opcional ao tocar em '+ convidado'.
  final VoidCallback? onAddGuest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(turmaProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const SizedBox(height: 10),
            _buildInfoCard(context),
            const SizedBox(height: 10),
            _buildStatusCard(context, ref, state),
            const SizedBox(height: 10),
            _buildConfirmedSection(context, ref, state),
            const SizedBox(height: 10),
            _buildWaitingSection(context, ref, state),
            if (state.note != null && state.note!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _buildNote(context, state.note!),
            ],
            const SizedBox(height: 10),
            _buildNextDatesSection(context, ref, state),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        // Avatar VQ
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: c.teamA,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            context.l10n.turmaAvatarInitials,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: c.onTeam,
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Nome e subtítulo
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.turmaName.toUpperCase(),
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
                context.l10n.turmaHeaderSubtitle,
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
            ],
          ),
        ),
        // Botão de configurações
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
                onTap: onSettings,
                child: Icon(Icons.settings_outlined, size: 20, color: c.text),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final c = context.colors;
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
                  context.l10n.turmaInfoQuandoVal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoItem(
                  context,
                  context.l10n.turmaInfoOndeLabel,
                  context.l10n.turmaInfoOndeVal,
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
                  context.l10n.turmaInfoListaAbreVal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoItem(
                  context,
                  context.l10n.turmaInfoVagasLabel,
                  context.l10n.turmaInfoVagasVal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.turmaInfoFixedPriorityNote,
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
                      context.l10n.turmaDefaultDateHeader,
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
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.turmaWaitingCountText(state.waitCount),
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
          // Barra de progresso
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 8,
              color: c.line,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: state.fillRatio,
                child: Container(height: 8, color: c.success),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Botões de ação
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: Material(
                    color: state.isMeConfirmed ? c.success : c.teamA,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => ref.read(turmaProvider.notifier).toggleMe(),
                      child: Center(
                        child: Text(
                          _meButtonLabel(state, context.l10n),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: c.onTeam,
                          ),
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
                  child: Material(
                    color: c.surface2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: c.line, width: c.borderWidth),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: onBuildTeams,
                      child: Center(
                        child: Text(
                          context.l10n.turmaBtnBuildTeams,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                          ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SectionLabel(context.l10n.turmaSectionConfirmed),
            Semantics(
              button: true,
              label: context.l10n.turmaBtnAddGuest,
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Material(
                    color: c.teamB.withValues(alpha: 0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: c.teamB.withValues(alpha: 0.5),
                        width: c.borderWidth,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap:
                          onAddGuest ??
                          () => ref.read(turmaProvider.notifier).addGuest(),
                      child: Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        child: Text(
                          context.l10n.turmaBtnAddGuest,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: c.teamB,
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
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final name in state.roster.confirmed)
              _buildPlayerChip(
                context,
                ref,
                name: name,
                isMe: name == state.currentUserId,
                isFixed: state.roster.fixedMembers.contains(name),
                isPromoted: name == state.promotedPlayer,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayerChip(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    required bool isMe,
    required bool isFixed,
    required bool isPromoted,
  }) {
    final c = context.colors;
    final borderColor = (isMe || isPromoted) ? c.success : c.line;
    final bgColor = isPromoted ? c.success.withValues(alpha: 0.2) : c.surface;

    return Semantics(
      button: true,
      label: isMe
          ? context.l10n.turmaAriaYou
          : context.l10n.turmaAriaDrop(name),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Material(
            color: bgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: borderColor, width: c.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => ref.read(turmaProvider.notifier).dropPlayer(name),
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
              for (int i = 0; i < state.roster.waiting.length; i++)
                _buildWaitingChip(
                  context,
                  ref,
                  name: state.roster.waiting[i],
                  pos: i + 1,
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
    required String name,
    required int pos,
    required bool isMe,
  }) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Center(
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isMe ? c.success : c.muted.withValues(alpha: 0.5),
              width: c.borderWidth,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$posº',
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
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNote(BuildContext context, String note) {
    final c = context.colors;
    return Text(
      note,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: c.success,
      ),
    );
  }

  Widget _buildNextDatesSection(
    BuildContext context,
    WidgetRef ref,
    TurmaState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(context.l10n.turmaSectionNextDates),
        const SizedBox(height: 6),
        Row(
          children: [
            for (int i = 0; i < state.upcomingDates.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _buildDateCard(
                  context,
                  ref,
                  date: state.upcomingDates[i],
                  index: i,
                  isCancelled: state.isDateCancelled(state.upcomingDates[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDateCard(
    BuildContext context,
    WidgetRef ref, {
    required DateTime date,
    required int index,
    required bool isCancelled,
  }) {
    final c = context.colors;
    final dayText =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
    final statusText = isCancelled
        ? context.l10n.turmaStatusCancelled
        : (index == 0
              ? context.l10n.turmaStatusOpensTuesday
              : context.l10n.turmaStatusScheduled);

    final borderColor = isCancelled ? c.danger.withValues(alpha: 0.5) : c.line;
    final bgColor = isCancelled ? c.danger.withValues(alpha: 0.12) : c.surface;
    final textColor = isCancelled ? c.danger : c.text;
    final statusColor = isCancelled ? c.danger : c.muted;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              ref.read(turmaProvider.notifier).toggleDateCancellation(date),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dayText,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: textColor,
                    decoration: isCancelled ? TextDecoration.lineThrough : null,
                    decorationColor: c.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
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
