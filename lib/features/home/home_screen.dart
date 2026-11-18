import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/data.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import '../turma/turma_provider.dart';
import '../turma/turma_state.dart';
import 'home_provider.dart';

/// Tela inicial (Início / '/') do app.
///
/// - Sem turma: Estado vazio (`Estados-v2.dc.html`) com Criar turma, convite e scout avulso.
/// - Com turma: Painel `Inicio-v2.dc.html` alimentado pelo banco Drift.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    this.onCreateTurma,
    this.onSoloScout,
    this.onStartFirstGame,
    this.now,
  });

  static const shortcutsMenuButtonKey = Key('home_shortcuts_menu_button');

  final VoidCallback? onCreateTurma;
  final VoidCallback? onSoloScout;
  final VoidCallback? onStartFirstGame;
  final DateTime? now;

  Widget _buildActionButton({
    required BuildContext context,
    required String label,
    required Color backgroundColor,
    required Color textColor,
    VoidCallback? onTap,
    Color? borderColor,
  }) {
    final c = context.colors;
    return SizedBox(
      height: 52,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: borderColor ?? Colors.transparent,
            width: c.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final turmaStateAsync = ref.watch(turmaProvider);

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: turmaStateAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.homeErrorLoadingData(err.toString()),
                style: TextStyle(color: c.danger),
              ),
            ),
          ),
          data: (state) {
            if (state == null) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _buildEmptyHeader(context, l10n),
                  const SizedBox(height: 16),
                  _buildEmptyState(context, l10n),
                ],
              );
            }
            return _buildTurmaHome(context, ref, l10n, state);
          },
        ),
      ),
    );
  }

  Widget _buildEmptyHeader(BuildContext context, AppLocalizations l10n) {
    final c = context.colors;
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            l10n.homeKicker,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontFamily: displayFont,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: c.text,
            ),
          ),
        ),
        _buildHeaderIconButton(
          key: shortcutsMenuButtonKey,
          context: context,
          tooltip: l10n.homeV2MenuTooltip,
          onTap: () => _showShortcutsSheet(context, l10n),
          child: Icon(Icons.menu_rounded, size: 20, color: c.text),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final c = context.colors;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 16 / 9,
          child: SvgPicture.asset(
            'assets/illustrations/empty_court.svg',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.homeEmptyTitle.toUpperCase(),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontFamily: displayFont,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.homeEmptyMessage,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: c.muted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),

        // Botão Criar turma
        _buildActionButton(
          context: context,
          label: l10n.homeBtnCreateTurma,
          backgroundColor: c.teamA,
          textColor: Colors.black,
          onTap: () {
            if (onCreateTurma != null) {
              onCreateTurma!();
            } else {
              GoRouter.maybeOf(context)?.go(AppRoutes.turmaSetup);
            }
          },
        ),
        const SizedBox(height: 10),

        // Botão Entrar com convite
        _buildActionButton(
          context: context,
          label: l10n.homeBtnJoinWithInvite,
          backgroundColor: c.surface,
          textColor: c.text,
          borderColor: c.line,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.homeJoinUnavailableSoon)),
            );
          },
        ),
        const SizedBox(height: 10),

        // Botão Só marcar um placar agora
        TextButton(
          onPressed: () {
            if (onSoloScout != null) {
              onSoloScout!();
            } else {
              GoRouter.maybeOf(context)?.go('/jogo/scout');
            }
          },
          child: Text(
            l10n.homeBtnSoloScout,
            style: TextStyle(
              color: c.muted,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTurmaHome(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    TurmaState state,
  ) {
    final currentNow = now ?? DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final activeSession = ref.watch(homeActiveSessionProvider).asData?.value;
    final hegemony = ref.watch(homeHegemonyProvider);
    final lastMatch = ref.watch(homeLastFinishedMatchProvider);
    final attackEfficiency = ref.watch(homeAttackEfficiencyProvider);
    final workoutsCount = ref.watch(homeWorkoutsCountProvider).asData?.value;
    final format = resolvePeladaFormat(state.turma, activeSession);
    final currentPlayer = state.playerMap[state.currentUserId];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        _buildV2Header(context, l10n, currentNow, locale, currentPlayer),
        const SizedBox(height: 14),
        _buildNextPeladaCard(
          context: context,
          ref: ref,
          l10n: l10n,
          state: state,
          format: format,
          currentNow: currentNow,
          locale: locale,
        ),
        const SizedBox(height: 14),
        _buildWeekStrip(context, state, currentNow, locale),
        if (hegemony != null) ...[
          const SizedBox(height: 14),
          _buildHegemonyAlert(context, l10n, hegemony),
        ],
        const SizedBox(height: 14),
        _buildMetricsRow(
          context: context,
          l10n: l10n,
          locale: locale,
          currentPlayer: currentPlayer,
          attackValue: attackEfficiency,
          workoutsCount: workoutsCount,
        ),
        if (lastMatch != null) ...[
          const SizedBox(height: 14),
          _buildLastMatchCard(context, l10n, locale, lastMatch),
        ],
      ],
    );
  }

  Widget _buildV2Header(
    BuildContext context,
    AppLocalizations l10n,
    DateTime currentNow,
    String locale,
    PlayerEntry? currentPlayer,
  ) {
    final c = context.colors;
    final initials = currentPlayer != null
        ? _playerInitials(currentPlayer)
        : null;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatTodayHeader(currentNow, locale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
              ),
              Text(
                l10n.homeV2Title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 34,
                  height: 1.05,
                  color: c.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeaderIconButton(
              context: context,
              tooltip: l10n.homeV2RulesTooltip,
              onTap: () => GoRouter.maybeOf(context)?.go('/treinos/regras'),
              child: Icon(Icons.menu_book_outlined, size: 20, color: c.text),
            ),
            const SizedBox(width: 8),
            _buildHeaderIconButton(
              context: context,
              tooltip: l10n.homeLinkNotifications,
              onTap: () => GoRouter.maybeOf(context)?.go('/notificacoes'),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 20,
                color: c.text,
              ),
            ),
            const SizedBox(width: 8),
            _buildHeaderIconButton(
              key: shortcutsMenuButtonKey,
              context: context,
              tooltip: l10n.homeV2MenuTooltip,
              backgroundColor: c.teamA,
              borderColor: Colors.transparent,
              onTap: () => _showShortcutsSheet(context, l10n),
              child: initials != null
                  ? Text(
                      initials,
                      style: TextStyle(
                        color: c.onTeam,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    )
                  : Icon(Icons.menu_rounded, size: 20, color: c.onTeam),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderIconButton({
    Key? key,
    required BuildContext context,
    required String tooltip,
    required VoidCallback onTap,
    required Widget child,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    final c = context.colors;
    return Semantics(
      label: tooltip,
      button: true,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          key: key,
          width: 44,
          height: 44,
          child: Material(
            color: backgroundColor ?? c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: borderColor ?? c.line,
                width: c.borderWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextPeladaCard({
    required BuildContext context,
    required WidgetRef ref,
    required AppLocalizations l10n,
    required TurmaState state,
    required String format,
    required DateTime currentNow,
    required String locale,
  }) {
    final c = context.colors;
    final isDark = c.bg.computeLuminance() < 0.5;
    final onCard = isDark ? const Color(0xFF0B0D10) : c.onTeam;
    final venueColor = isDark ? const Color(0xFF3A1B08) : c.onTeam;
    final venue =
        (state.turma.local != null && state.turma.local!.trim().isNotEmpty)
        ? state.turma.local!.trim()
        : state.turma.nome;

    final (countdownMain, countdownLabel) = _formatCountdown(
      state.occurrenceDate,
      currentNow,
      l10n,
    );

    final confirmedIds = state.roster.confirmed;
    final faceLabels = <String>[
      for (final id in confirmedIds.take(5))
        _initialsFromName(state.playerName(id)),
      if (confirmedIds.length > 5) '+${confirmedIds.length - 5}',
    ];
    const faceTints = <Color>[
      Color(0xFF0B0D10),
      Color(0xFF3A1B08),
      Color(0xFF1D2128),
      Color(0xFF5A2A0C),
      Color(0xFF0B0D10),
      Color(0xFF2A2F38),
    ];

    final going = state.isMeConfirmed;
    final goBg = going ? c.success : const Color(0xFF0B0D10);
    final goFg = going ? const Color(0xFF0B0D10) : const Color(0xFFF3F2EF);
    final goLabel = going
        ? l10n.homeV2BtnPresenceConfirmed
        : l10n.homeV2BtnConfirmPresence;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.teamA,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -30,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: 18 * math.pi / 180,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: onCard.withValues(alpha: 0.14),
                      width: 3,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -40,
            top: 40,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: 18 * math.pi / 180,
                child: Container(
                  width: 230,
                  height: 3,
                  color: onCard.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.homeV2NextPeladaKicker(format),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                              color: onCard,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatOccurrenceDayTime(
                              state.occurrenceDate,
                              locale,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: displayFont,
                              fontSize: 44,
                              fontWeight: FontWeight.w800,
                              height: 0.95,
                              color: onCard,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            venue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: venueColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B0D10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            countdownMain,
                            style: const TextStyle(
                              fontFamily: displayFont,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                              color: Color(0xFFF3F2EF),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            countdownLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              color: Color(0xFFA1A7B3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (faceLabels.isNotEmpty) ...[
                      SizedBox(
                        width: 30 + (faceLabels.length - 1) * 22.0,
                        height: 30,
                        child: Stack(
                          children: [
                            for (var i = 0; i < faceLabels.length; i++)
                              Positioned(
                                left: i * 22.0,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: faceTints[i % faceTints.length],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: c.teamA,
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    faceLabels[i],
                                    style: const TextStyle(
                                      color: Color(0xFFF3F2EF),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        l10n.homeV2ConfirmedCount(state.count, state.capacity),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: onCard,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: Material(
                          color: goBg,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () =>
                                ref.read(turmaControllerProvider).toggleMe(),
                            child: Center(
                              child: Text(
                                goLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: goFg,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 48,
                      child: Material(
                        color: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: onCard, width: 2),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () =>
                              GoRouter.maybeOf(context)
                                  ?.go('/turma/montar-times'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Center(
                              child: Text(
                                l10n.homeV2BtnDraw,
                                style: TextStyle(
                                  color: onCard,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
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
          ),
        ],
      ),
    );
  }

  Widget _buildWeekStrip(
    BuildContext context,
    TurmaState state,
    DateTime currentNow,
    String locale,
  ) {
    final c = context.colors;
    final start = DateTime(currentNow.year, currentNow.month, currentNow.day);

    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Builder(
              builder: (context) {
                final day = start.add(Duration(days: i));
                final isToday = i == 0;
                final isGameDay = _isTurmaGameDay(day, state);
                final bg = isToday ? c.text : c.surface;
                final fg = isToday ? c.bg : c.text;
                final border = isToday ? c.text : c.line;
                final weekdayLabel = _stripDotsUpper(
                  DateFormat.E(locale).format(day),
                );

                return Container(
                  height: 64,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border, width: c.borderWidth),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        weekdayLabel,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: fg.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isGameDay ? c.teamA : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHegemonyAlert(
    BuildContext context,
    AppLocalizations l10n,
    HomeHegemonyAlert alert,
  ) {
    final c = context.colors;
    final barCount = math.min(alert.streak, 6);

    return VCard(
      onTap: () => GoRouter.maybeOf(context)?.go('/turma/fila'),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeV2HegemonyKicker,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: c.warning,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.homeV2HegemonyTitle(alert.teamName, alert.streak),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.homeV2HegemonySubtitle,
                  style: TextStyle(fontSize: 13, color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < barCount; i++) ...[
                if (i > 0) const SizedBox(width: 3),
                Container(
                  width: 8,
                  height: 22,
                  decoration: BoxDecoration(
                    color: c.teamA,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow({
    required BuildContext context,
    required AppLocalizations l10n,
    required String locale,
    required PlayerEntry? currentPlayer,
    String? attackValue,
    int? workoutsCount,
  }) {
    final c = context.colors;
    final eloText = currentPlayer != null
        ? NumberFormat.decimalPattern(locale).format(currentPlayer.elo.round())
        : l10n.homeV2MetricNoData;
    final workoutsText = (workoutsCount != null && workoutsCount > 0)
        ? '$workoutsCount'
        : l10n.homeV2MetricNoData;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 13,
          child: VCard(
            onTap: () => GoRouter.maybeOf(context)?.go(AppRoutes.stats),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeV2MetricElo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: c.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  eloText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 18,
                  width: double.infinity,
                  child: currentPlayer != null
                      ? CustomPaint(
                          painter: _EloSparklinePainter(color: c.success),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 10,
          child: _buildSimpleMetricCard(
            context: context,
            label: l10n.homeV2MetricAttack,
            value: attackValue ?? l10n.homeV2MetricNoData,
            onTap: () => GoRouter.maybeOf(context)?.go(AppRoutes.stats),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 10,
          child: _buildSimpleMetricCard(
            context: context,
            label: l10n.homeV2MetricWorkouts,
            value: workoutsText,
            onTap: () => GoRouter.maybeOf(context)?.go(AppRoutes.training),
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleMetricCard({
    required BuildContext context,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    return VCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: displayFont,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.0,
              color: c.text,
            ),
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  Widget _buildLastMatchCard(
    BuildContext context,
    AppLocalizations l10n,
    String locale,
    HomeLastMatchSummary summary,
  ) {
    final c = context.colors;
    final isDark = c.bg.computeLuminance() < 0.5;
    final createdAt = summary.match.createdAt;
    final kicker = createdAt != null
        ? l10n.homeV2LastMatchWithDate(_formatShortDate(createdAt, locale))
        : l10n.homeV2LastMatchKicker;

    final homeLabel =
        (summary.homeName.isNotEmpty
                ? summary.homeName
                : l10n.teamColorName('orange'))
            .toUpperCase();
    final awayLabel =
        (summary.awayName.isNotEmpty
                ? summary.awayName
                : l10n.teamColorName('blue'))
            .toUpperCase();

    final sets = summary.score.sets;
    final mainScore = sets.isNotEmpty
        ? '${summary.score.setsHome} – ${summary.score.setsAway}'
        : '${summary.score.home} – ${summary.score.away}';

    return VCard(
      onTap: () => GoRouter.maybeOf(context)?.go(AppRoutes.game),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            kicker,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  homeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: c.teamA,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  mainScore,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: c.text,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  awayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: c.teamB,
                  ),
                ),
              ),
            ],
          ),
          if (sets.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < sets.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final s = sets[i];
                        final homeWon = s.home >= s.away;
                        final bg = homeWon
                            ? c.teamA.withValues(alpha: 0.14)
                            : c.teamB.withValues(alpha: 0.16);
                        final fg = isDark
                            ? (homeWon
                                  ? const Color(0xFFFFB089)
                                  : const Color(0xFFA9C6FF))
                            : (homeWon ? c.teamA : c.teamB);
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${s.home}–${s.away}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: fg,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (summary.mvp case final mvp?) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.emoji_events_rounded, size: 16, color: c.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.homeV2LastMatchMvp(
                      mvp.playerName.isNotEmpty ? mvp.playerName : '—',
                      mvp.points,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showShortcutsSheet(BuildContext outerContext, AppLocalizations l10n) {
    final c = outerContext.colors;
    final links = <(IconData, String, String)>[
      (Icons.settings_outlined, l10n.homeLinkSettings, '/config'),
      (Icons.person_outline, l10n.homeLinkProfile, '/perfil'),
      (
        Icons.notifications_outlined,
        l10n.homeLinkNotifications,
        '/notificacoes',
      ),
      (Icons.chat_bubble_outline, l10n.homeLinkFeedback, '/feedback'),
      (Icons.flag_outlined, l10n.homeLinkOnboarding, '/onboarding'),
    ];

    showModalBottomSheet<void>(
      context: outerContext,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: c.line, width: c.borderWidth),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionLabel(l10n.homeQuickLinksTitle),
                  const SizedBox(height: 12),
                  for (final (icon, label, route) in links)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: VCard(
                        color: c.surface2,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          GoRouter.maybeOf(outerContext)?.go(route);
                        },
                        child: Row(
                          children: [
                            Icon(icon, size: 20, color: c.muted),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                label,
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .titleMedium,
                              ),
                            ),
                            Icon(Icons.chevron_right, color: c.muted),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EloSparklinePainter extends CustomPainter {
  const _EloSparklinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const pts = <Offset>[
      Offset(0.02, 0.83),
      Offset(0.15, 0.75),
      Offset(0.28, 0.79),
      Offset(0.41, 0.58),
      Offset(0.54, 0.62),
      Offset(0.67, 0.42),
      Offset(0.80, 0.33),
      Offset(0.98, 0.12),
    ];
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = pts[i].dx * size.width;
      final y = pts[i].dy * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_EloSparklinePainter oldDelegate) =>
      oldDelegate.color != color;
}

String _stripDotsUpper(String input) =>
    input.replaceAll('.', '').trim().toUpperCase();

String _pad(int n) => n.toString().padLeft(2, '0');

String _formatTodayHeader(DateTime date, String locale) {
  final w = _stripDotsUpper(DateFormat.E(locale).format(date));
  final m = _stripDotsUpper(DateFormat.MMM(locale).format(date));
  return '$w · ${date.day} $m';
}

String _formatShortDate(DateTime date, String locale) {
  final w = _stripDotsUpper(DateFormat.E(locale).format(date));
  final m = _stripDotsUpper(DateFormat.MMM(locale).format(date));
  return '$w ${date.day} $m';
}

String _formatOccurrenceDayTime(DateTime date, String locale) {
  final w = _stripDotsUpper(DateFormat.E(locale).format(date));
  return '$w ${_pad(date.hour)}:${_pad(date.minute)}';
}

(String, String) _formatCountdown(
  DateTime target,
  DateTime now,
  AppLocalizations l10n,
) {
  final diff = target.difference(now);
  if (diff <= Duration.zero) {
    return ('0h', l10n.homeV2CountdownNow);
  }
  final days = diff.inDays;
  final hours = diff.inHours.remainder(24);
  if (days > 0) {
    return ('${days}d ${_pad(hours)}h', l10n.homeV2CountdownRemaining);
  }
  if (diff.inHours > 0) {
    final mins = diff.inMinutes.remainder(60);
    return ('${diff.inHours}h ${_pad(mins)}m', l10n.homeV2CountdownRemaining);
  }
  return ('${math.max(1, diff.inMinutes)}m', l10n.homeV2CountdownRemaining);
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool _isTurmaGameDay(DateTime day, TurmaState state) {
  if (state.isDateCancelled(day)) return false;
  if (!state.occurrence.cancelada && _sameDay(day, state.occurrenceDate)) {
    return true;
  }
  return state.upcomingDates.any((d) => _sameDay(day, d));
}

String? _playerInitials(PlayerEntry player) {
  final preferred =
      (player.nome.toLowerCase().startsWith('voc') &&
          player.apelido.trim().isNotEmpty)
      ? player.apelido.trim()
      : (player.nome.trim().isNotEmpty
            ? player.nome.trim()
            : player.apelido.trim());
  if (preferred.isEmpty) return null;
  return _initialsFromName(preferred);
}

String _initialsFromName(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '?';
  final parts = trimmed
      .split(RegExp(r'\s+'))
      .where(
        (w) =>
            w.isNotEmpty &&
            !const {
              'de',
              'da',
              'do',
              'das',
              'dos',
              'e',
            }.contains(w.toLowerCase()),
      )
      .toList();
  if (parts.length >= 2) {
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
  final word = parts.isNotEmpty ? parts.first : trimmed;
  return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
}
