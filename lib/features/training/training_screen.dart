import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/session.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'training_controller.dart';
import 'training_state.dart';

/// Tela pública de treinos do app de vôlei.
///
/// Reproduz o protótipo `docs/design/v2/Treinos-v2.dc.html`:
/// - Abas de Sessões (com blocos cronometrados e sugestão do scout)
/// - Biblioteca de exercícios filtrável por categoria com miniaturas da quadra
/// - Lista de chamada de presença interativa com histórico de frequência
/// - Suporte total a temas Night e Modo Sol com alvos de toque >= 44 px.
class TrainingScreen extends ConsumerWidget {
  const TrainingScreen({
    super.key,
    this.onSolo,
    this.onNewDrill,
    this.onStart,
    this.onDrillTap,
    this.onAddScoutSuggestion,
  });

  /// Callback ao tocar no card "Treino sozinho".
  final VoidCallback? onSolo;

  /// Callback ao tocar no botão "+ Exercício".
  final VoidCallback? onNewDrill;

  /// Callback ao tocar em "INICIAR TREINO".
  final VoidCallback? onStart;

  /// Callback ao tocar em um exercício da biblioteca.
  final ValueChanged<DrillFixture>? onDrillTap;

  /// Callback ao adicionar a sugestão do scout.
  final VoidCallback? onAddScoutSuggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainingControllerProvider);
    final notifier = ref.read(trainingControllerProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            _buildSoloCard(context),
            const SizedBox(height: 12),
            _buildTabs(context, state, notifier),
            const SizedBox(height: 12),
            switch (state.currentTab) {
              TrainingTab.session => _buildSessionTab(context, state, notifier),
              TrainingTab.library => _buildLibraryTab(
                context,
                ref,
                state,
                notifier,
              ),
              TrainingTab.attendance => _buildAttendanceTab(
                context,
                ref,
                state,
                notifier,
              ),
            },
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final c = context.colors;
    final t = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionLabel(context.l10n.trainingKicker),
            Text(
              context.l10n.trainingTitle,
              style: t.displaySmall?.copyWith(
                fontFamily: displayFont,
                fontWeight: FontWeight.w800,
                height: 1.05,
              ),
            ),
          ],
        ),
        Semantics(
          label: context.l10n.trainingNewDrill,
          button: true,
          child: Material(
            color: c.teamA,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onNewDrill,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18, color: c.onTeam),
                    const SizedBox(width: 6),
                    Text(
                      context.l10n.trainingNewDrill,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: c.onTeam,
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

  Widget _buildSoloCard(BuildContext context) {
    final c = context.colors;

    return Semantics(
      label: context.l10n.trainingSoloTitle,
      button: true,
      child: Material(
        color: c.teamB.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: c.teamB.withValues(alpha: 0.35),
            width: c.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onSolo,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.teamB,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(Icons.home_outlined, size: 20, color: c.onTeam),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          context.l10n.trainingSoloTitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                          ),
                        ),
                        Text(
                          context.l10n.trainingSoloSubtitle,
                          style: TextStyle(fontSize: 12, color: c.teamB),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: c.teamB),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(
    BuildContext context,
    TrainingState state,
    TrainingNotifier notifier,
  ) {
    return VSegmented<TrainingTab>(
      options: [
        (TrainingTab.session, context.l10n.trainingTabSessions),
        (TrainingTab.library, context.l10n.trainingTabLibrary),
        (TrainingTab.attendance, context.l10n.trainingTabAttendance),
      ],
      value: state.currentTab,
      onChanged: notifier.selectTab,
    );
  }

  Widget _buildSessionTab(
    BuildContext context,
    TrainingState state,
    TrainingNotifier notifier,
  ) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Card da próxima sessão
        Container(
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(
                        context.l10n.trainingNextSessionKicker,
                        color: c.teamB,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.trainingNextSessionTitle,
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.l10n.trainingNextSessionSubtitle,
                        style: TextStyle(fontSize: 12, color: c.muted),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.success.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      context.l10n.trainingConfirmedBadge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: c.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Barra de tempo segmentada
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  height: 10,
                  child: Row(
                    children: [
                      for (int i = 0; i < state.blocks.length; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Expanded(
                          flex: state.blocks[i].min,
                          child: Container(
                            decoration: BoxDecoration(
                              color: state.blocks[i].colorSelector(c),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Lista de blocos
              for (final block in state.blocks) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: c.line, width: c.borderWidth),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: block.colorSelector(c),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              block.name,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: c.text,
                              ),
                            ),
                            Text(
                              block.items,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${block.min}'",
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: c.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              // Botão Iniciar Treino
              Semantics(
                label: context.l10n.trainingStartTraining,
                button: true,
                child: Material(
                  color: c.text,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onStart,
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow, size: 16, color: c.bg),
                          const SizedBox(width: 8),
                          Text(
                            context.l10n.trainingStartTraining,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: c.bg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Card de sugestão do scout
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: c.teamB.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: c.teamB.withValues(alpha: 0.35),
              width: c.borderWidth,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(
                      context.l10n.trainingScoutKicker,
                      color: c.teamB,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.l10n.trainingScoutSuggestion,
                      style: TextStyle(fontSize: 13, color: c.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                label: state.suggestionAdded
                    ? context.l10n.trainingAdded
                    : context.l10n.trainingAdd,
                button: true,
                child: Material(
                  color: c.teamB,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: state.suggestionAdded
                        ? null
                        : () {
                            notifier.addScoutSuggestion();
                            onAddScoutSuggestion?.call();
                          },
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      child: Text(
                        state.suggestionAdded
                            ? context.l10n.trainingAdded
                            : context.l10n.trainingAdd,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: c.onTeam,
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
    );
  }

  Widget _buildLibraryTab(
    BuildContext context,
    WidgetRef ref,
    TrainingState state,
    TrainingNotifier notifier,
  ) {
    final c = context.colors;
    final myDrillsAsync = ref.watch(myDrillsProvider);
    final catalogDrills = state.filteredDrills;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Filtros em carrossel horizontal
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (int i = 0; i < trainingFilters.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                _buildFilterChip(
                  context,
                  label: trainingFilters[i],
                  isSelected: state.activeFilter == trainingFilters[i],
                  onTap: () => notifier.setFilter(trainingFilters[i]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Seção Meus Exercícios
        SectionLabel(context.l10n.trainingMyDrillsSection),
        const SizedBox(height: 8),
        myDrillsAsync.when(
          data: (myDrills) {
            final filteredMyDrills = state.activeFilter == 'Todos'
                ? myDrills
                : myDrills
                      .where((d) => d.focus.contains(state.activeFilter))
                      .toList();

            if (myDrills.isEmpty) {
              return _buildMyDrillsEmptyState(context);
            }

            if (filteredMyDrills.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  context.l10n.trainingFilterEmpty,
                  style: TextStyle(fontSize: 13, color: c.muted),
                ),
              );
            }

            final fixtures = filteredMyDrills.map(drillToFixture).toList();
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: fixtures.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, index) {
                final drill = fixtures[index];
                return _buildDrillCard(context, drill);
              },
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(8),
            child: Text(err.toString(), style: TextStyle(color: c.warning)),
          ),
        ),

        const SizedBox(height: 20),

        // Seção Catálogo
        SectionLabel(context.l10n.trainingCatalogSection),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: catalogDrills.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final drill = catalogDrills[index];
            return _buildDrillCard(context, drill);
          },
        ),
      ],
    );
  }

  Widget _buildMyDrillsEmptyState(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.sports_volleyball, size: 22, color: c.teamA),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.trainingMyDrillsEmptyTitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.trainingMyDrillsEmptyMessage,
            style: TextStyle(fontSize: 13, color: c.muted, height: 1.35),
          ),
          const SizedBox(height: 12),
          Material(
            color: c.teamA.withValues(alpha: 0.15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: c.teamA.withValues(alpha: 0.4),
                width: c.borderWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onNewDrill ?? () => context.go('/treinos/editor'),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18, color: c.teamA),
                    const SizedBox(width: 6),
                    Text(
                      context.l10n.trainingMyDrillsEmptyAction,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: c.teamA,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final c = context.colors;

    return Semantics(
      label: label,
      selected: isSelected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? c.text : c.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected ? c.text : c.line,
                width: c.borderWidth,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? c.bg : c.text,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrillCard(BuildContext context, DrillFixture drill) {
    final c = context.colors;

    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.line, width: c.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onDrillTap?.call(drill),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Miniatura da quadra
              Container(
                height: 96,
                decoration: BoxDecoration(
                  color: c.freeZone,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: CustomPaint(
                  size: const Size(double.infinity, 96),
                  painter: CourtDrillPainter(marks: drill.marks, colors: c),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  drill.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: c.text,
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface2,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      context.l10n.trainingDrillMinutes(drill.min),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: c.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.text.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      drill.tag,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: drill.tagColorSelector(c),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceTab(
    BuildContext context,
    WidgetRef ref,
    TrainingState state,
    TrainingNotifier notifier,
  ) {
    final c = context.colors;
    final turmaAsync = ref.watch(currentTurmaProvider);
    final occurrence = ref.watch(trainingLatestOccurrenceProvider).value;
    final occDate = occurrence?.data ?? DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final attendanceDateStr = _formatAttendanceDate(occDate, locale);

    return turmaAsync.when(
      data: (turma) {
        if (turma == null) {
          return _buildNoTurmaNotice(context);
        }

        final playersAsync = ref.watch(playersProvider);
        final attendanceAsync = ref.watch(trainingAttendanceProvider);

        final players = playersAsync.value ?? [];
        final attendance = attendanceAsync.value ?? [];

        if (players.isEmpty && state.people.isNotEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  context.l10n.trainingAttendanceKicker(attendanceDateStr),
                  style: TextStyle(fontSize: 12, color: c.muted),
                ),
              ),
              for (int i = 0; i < state.people.length; i++) ...[
                if (i > 0) const SizedBox(height: 6),
                _buildAttendanceRow(
                  context,
                  person: state.people[i],
                  onToggle: () => notifier.toggleAttendance(i),
                ),
              ],
            ],
          );
        }

        if (players.isEmpty) {
          return _buildNoPlayersNotice(context);
        }

        final people = players.map((p) {
          final isPresent = attendance.any(
            (a) =>
                a.playerId == p.id &&
                (a.status.toLowerCase() == 'confirmed' ||
                    a.status.toLowerCase() == 'confirmado'),
          );
          final freq = p.jogos > 0 ? (p.jogos * 10).clamp(0, 100) : 100;
          final displayName = p.apelido.isNotEmpty ? p.apelido : p.nome;
          return (
            person: AttendancePerson(
              id: p.id,
              name: displayName,
              frequency: freq,
              isPresent: isPresent,
            ),
            playerId: p.id,
            isPresent: isPresent,
          );
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                context.l10n.trainingAttendanceKicker(attendanceDateStr),
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
            ),
            for (int i = 0; i < people.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              _buildAttendanceRow(
                context,
                person: people[i].person,
                onToggle: () => notifier.togglePlayerAttendance(
                  turmaId: turma.id,
                  playerId: people[i].playerId,
                  isPresent: people[i].isPresent,
                ),
              ),
            ],
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(8),
        child: Text(err.toString(), style: TextStyle(color: c.warning)),
      ),
    );
  }

  Widget _buildNoTurmaNotice(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.group_off_outlined, size: 24, color: c.teamB),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.trainingNoTurmaNoticeTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.trainingNoTurmaNoticeMessage,
            style: TextStyle(fontSize: 13, color: c.muted, height: 1.4),
          ),
          const SizedBox(height: 14),
          Material(
            color: c.teamA,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.go(AppRoutes.turmaSetup),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18, color: c.onTeam),
                    const SizedBox(width: 6),
                    Text(
                      context.l10n.trainingNoTurmaNoticeAction,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: c.onTeam,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoPlayersNotice(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.trainingNoPlayersNoticeTitle,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.trainingNoPlayersNoticeMessage,
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
        ],
      ),
    );
  }

  String _formatAttendanceDate(DateTime dt, String locale) {
    var formatted = DateFormat('EEEE d', locale).format(dt);
    if (locale.startsWith('pt')) {
      formatted = formatted.replaceAll('-feira', '');
    }
    return formatted;
  }

  Widget _buildAttendanceRow(
    BuildContext context, {
    required AttendancePerson person,
    required VoidCallback onToggle,
  }) {
    final c = context.colors;
    final semanticsLabel = person.isPresent
        ? context.l10n.trainingAttendanceSemanticsPresent(person.name)
        : context.l10n.trainingAttendanceSemanticsAbsent(person.name);

    return Semantics(
      label: semanticsLabel,
      checked: person.isPresent,
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.line, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: person.isPresent ? c.success : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: person.isPresent ? c.success : c.muted,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: person.isPresent
                        ? Text(
                            '✓',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: c.onTeam,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      person.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                  Container(
                    width: 70,
                    height: 5,
                    decoration: BoxDecoration(
                      color: c.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: person.frequency / 100.0,
                      child: Container(
                        color: _attendanceColor(person.frequency, c),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '${person.frequency}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.muted,
                      ),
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

  Color _attendanceColor(int freq, VoleiColors c) {
    if (freq >= 80) return c.success;
    if (freq >= 70) return c.warning;
    return c.danger;
  }
}

/// Desenha o thumbnail do exercício sobre a quadra de vôlei.
class CourtDrillPainter extends CustomPainter {
  const CourtDrillPainter({required this.marks, required this.colors});

  final List<DrillMark> marks;
  final VoleiColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Área da meia quadra de vôlei (cor de quadra com borda)
    final courtRect = Rect.fromLTRB(10, 14, size.width - 10, size.height - 6);
    final courtPaint = Paint()
      ..color = colors.court
      ..style = PaintingStyle.fill;
    canvas.drawRect(courtRect, courtPaint);

    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Linhas laterais e de fundo da quadra (a rede fica no topo)
    final courtBorder = Path()
      ..moveTo(courtRect.left, courtRect.top)
      ..lineTo(courtRect.left, courtRect.bottom)
      ..lineTo(courtRect.right, courtRect.bottom)
      ..lineTo(courtRect.right, courtRect.top);
    canvas.drawPath(courtBorder, linePaint);

    // Linha de 3 metros (ataque)
    canvas.drawLine(
      Offset(courtRect.left, 40),
      Offset(courtRect.right, 40),
      linePaint,
    );

    // Rede no topo
    final netPaint = Paint()
      ..color = colors.text
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(4, 10), Offset(size.width - 4, 10), netPaint);

    // 2. Desenhar as marcações do exercício
    for (final mark in marks) {
      switch (mark) {
        case DrillDotMark(:final x, :final y, :final colorSelector):
          final center = Offset(x + 5, y + 5);
          final dotFill = Paint()
            ..color = colorSelector(colors)
            ..style = PaintingStyle.fill;
          final dotStroke = Paint()
            ..color = colors.bg
            ..strokeWidth = 1.5
            ..style = PaintingStyle.stroke;

          canvas.drawCircle(center, 5, dotFill);
          canvas.drawCircle(center, 5, dotStroke);

        case DrillConeMark(:final x, :final y):
          final conePath = Path()
            ..moveTo(x + 5, y)
            ..lineTo(x + 10, y + 9)
            ..lineTo(x, y + 9)
            ..close();
          final conePaint = Paint()
            ..color = colors.teamA
            ..style = PaintingStyle.fill;
          canvas.drawPath(conePath, conePaint);

        case DrillLineMark(
          :final x,
          :final y,
          :final length,
          :final angleDegrees,
          :final dashed,
        ):
          final rad = angleDegrees * math.pi / 180.0;
          final endX = x + math.cos(rad) * length;
          final endY = y + math.sin(rad) * length;

          if (dashed) {
            _drawDashedLine(
              canvas,
              Offset(x, y),
              Offset(endX, endY),
              colors.text,
            );
          } else {
            final lineP = Paint()
              ..color = colors.teamA
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round
              ..style = PaintingStyle.stroke;
            canvas.drawLine(Offset(x, y), Offset(endX, endY), lineP);
          }
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist <= 0) return;

    const dashWidth = 4.0;
    const dashSpace = 3.0;
    final unitX = dx / dist;
    final unitY = dy / dist;

    double current = 0;
    while (current < dist) {
      final start = Offset(p1.dx + unitX * current, p1.dy + unitY * current);
      final next = math.min(current + dashWidth, dist);
      final end = Offset(p1.dx + unitX * next, p1.dy + unitY * next);
      canvas.drawLine(start, end, paint);
      current += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CourtDrillPainter oldDelegate) {
    return oldDelegate.marks != marks || oldDelegate.colors != colors;
  }
}
