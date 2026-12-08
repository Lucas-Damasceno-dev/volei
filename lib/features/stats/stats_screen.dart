import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/rating/rating.dart';
import '../../data/database/app_database.dart';
import '../../data/session.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'stats_painters.dart';
import 'stats_provider.dart';
import '../../l10n/l10n.dart';

/// Tela pública de estatísticas e desempenho do jogador.
///
/// Reproduz fielmente o protótipo `docs/design/v2/Stats-v2.dc.html`:
/// - Cabeçalho com camisa, nome, jogos/vitórias e ELO dinâmico
/// - Atalho para histórico de confrontos
/// - Seletor de período (Último jogo, Mês, Temporada) com alvos ≥ 44 px
/// - KPIs analíticos de ataque, pontos, recepção e erros de saque
/// - Perfil técnico em gráfico de radar (scout × manual) via [CustomPainter]
/// - Mapa de zonas de ataque na quadra adversária com calor dinâmico
/// - Curva de evolução de eficiência de ataque nos últimos 8 jogos
/// - Card de recomendação de treino técnico com foco na menor nota de scout
class StatsScreen extends ConsumerWidget {
  const StatsScreen({
    super.key,
    this.onTapConfrontos,
    this.onTapTreinos,
    this.onTapSeason,
  });

  /// Callback opcional ao tocar no banner de confrontos.
  final VoidCallback? onTapConfrontos;

  /// Callback opcional ao tocar no banner da temporada (ranking/conquistas).
  final VoidCallback? onTapSeason;

  /// Callback opcional ao tocar na sugestão de treino.
  final VoidCallback? onTapTreinos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(allMatchesStreamProvider);
    if (matchesAsync.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final endedMatches = ref.watch(endedMatchesProvider);
    if (endedMatches.isEmpty) {
      return Scaffold(
        backgroundColor: context.colors.bg,
        body: UnderConstruction(
          kicker: context.l10n.navStats,
          title: context.l10n.statsEmptyTitle,
          message: context.l10n.statsEmptyMessage,
          illustration: 'assets/illustrations/empty_stats.svg',
          links: [(context.l10n.statsEmptyAction, AppRoutes.game)],
        ),
      );
    }

    final state = ref.watch(statsProvider);
    final notifier = ref.read(statsProvider.notifier);
    final players = ref.watch(playersProvider).value ?? const <PlayerEntry>[];
    final colors = context.colors;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _Header(profile: state.playerProfile),
          if (players.length > 1) ...[
            const SizedBox(height: 10),
            _PlayerSelectorRow(
              players: players,
              selectedId: state.selectedPlayerId,
              onSelect: notifier.selectPlayer,
            ),
          ],
          const SizedBox(height: 10),
          _NavBanner(
            label: context.l10n.statsConfrontosBanner,
            icon: Icons.compare_arrows_rounded,
            accentColor: colors.teamA,
            onTap: onTapConfrontos,
          ),
          const SizedBox(height: 8),
          _NavBanner(
            label: context.l10n.statsSeasonBanner,
            icon: Icons.emoji_events_outlined,
            accentColor: colors.warning,
            onTap: onTapSeason,
          ),
          const SizedBox(height: 10),
          _PeriodSelector(
            selectedPeriod: state.selectedPeriod,
            onChanged: notifier.selectPeriod,
          ),
          const SizedBox(height: 10),
          _KpisRow(kpis: state.kpis),
          const SizedBox(height: 10),
          _MiddleSection(
            manualRatings: state.manualRatings,
            scoutRatings: state.scoutRatings,
            attackZones: state.attackZones,
          ),
          const SizedBox(height: 10),
          _AttackEfficiencyCard(
            efficiencyPoints: state.efficiencyPoints,
            latestPercentage: state.latestEfficiencyPercentage,
          ),
          const SizedBox(height: 10),
          _TrainingSuggestionBanner(
            suggestion: state.trainingSuggestion,
            onTap: onTapTreinos,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.profile});

  final StatsPlayerProfile profile;

  static String _formatElo(int elo) {
    return elo.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        // Número da camisa
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colors.teamA,
            borderRadius: BorderRadius.circular(18),
            boxShadow: colors.isDark
                ? [
                    BoxShadow(
                      color: colors.teamA.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '${profile.number}',
            style: kineticDisplay(
              colors,
              32,
              color: colors.onTeam,
              italic: false,
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Kicker, nome e resumo de jogos
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(
                context.l10n.navStats,
                color: colors.isDark ? colors.teamA : colors.muted,
              ),
              const SizedBox(height: 2),
              Text(
                profile.name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: kineticDisplay(colors, 28, italic: true),
              ),
              const SizedBox(height: 3),
              Text(
                profile.localizedSubtitle(context.l10n),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Bloco ELO destacado
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.isDark
                ? Color.alphaBlend(
                    colors.teamA.withValues(alpha: 0.10),
                    colors.surface,
                  )
                : colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colors.isDark
                  ? colors.teamA.withValues(alpha: 0.40)
                  : colors.line,
              width: colors.borderWidth,
            ),
            boxShadow: colors.isDark
                ? [
                    BoxShadow(
                      color: colors.teamA.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ELO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: colors.isDark ? colors.teamA : colors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatElo(profile.elo),
                style: kineticDisplay(
                  colors,
                  30,
                  glowColor: colors.teamA,
                  italic: false,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                profile.eloDelta >= 0
                    ? '▲ ${profile.eloDelta}'
                    : '▼ ${profile.eloDelta.abs()}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: profile.eloDelta >= 0 ? colors.success : colors.danger,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlayerSelectorRow extends StatelessWidget {
  const _PlayerSelectorRow({
    required this.players,
    required this.selectedId,
    required this.onSelect,
  });

  final List<PlayerEntry> players;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: players.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final p = players[index];
          final label = p.apelido.isNotEmpty ? p.apelido : p.nome;
          final active = p.id == selectedId;
          return Semantics(
            label: '${context.l10n.statsSelectPlayerLabel} $label',
            button: true,
            selected: active,
            child: InkWell(
              onTap: () => onSelect(p.id),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: active ? c.teamA : c.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? c.teamA : c.line,
                    width: c.borderWidth,
                  ),
                  boxShadow: active && c.isDark
                      ? [
                          BoxShadow(
                            color: c.teamA.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: active ? c.onTeam : c.text,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavBanner extends StatelessWidget {
  const _NavBanner({
    required this.label,
    required this.icon,
    this.accentColor,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = accentColor ?? colors.teamA;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.line, width: colors.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: colors.isDark ? 0.14 : 0.10),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: accent.withValues(
                      alpha: colors.isDark ? 0.28 : 0.45,
                    ),
                    width: colors.borderWidth,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.isDark ? accent : colors.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({
    required this.selectedPeriod,
    required this.onChanged,
  });

  final StatsPeriod selectedPeriod;
  final ValueChanged<StatsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.statsPeriodGroupLabel,
      child: VSegmented<StatsPeriod>(
        options: [
          (StatsPeriod.game, l10n.statsPeriodLastGame),
          (StatsPeriod.month, l10n.statsPeriodMonth),
          (StatsPeriod.season, l10n.statsPeriodSeason),
        ],
        value: selectedPeriod,
        onChanged: onChanged,
      ),
    );
  }
}

String _kpiLabel(String label, AppLocalizations l10n) => switch (label) {
  'ATAQUE' => l10n.statsKpiAttack,
  'PONTOS' => l10n.statsKpiPoints,
  'PTS/SET' => l10n.statsKpiPointsPerSet,
  'RECEP. +' => l10n.statsKpiReceptionPlus,
  'ERRO SAQ.' => l10n.statsKpiServeError,
  'VITÓRIAS' => l10n.statsKpiWins,
  _ => label,
};

class _KpisRow extends StatelessWidget {
  const _KpisRow({required this.kpis});

  final List<KpiData> kpis;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        for (var i = 0; i < kpis.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  context,
                  colors,
                  kpis[i],
                  isPrimary: i == 0,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: i + 1 < kpis.length
                    ? _buildKpiCard(context, colors, kpis[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildKpiCard(
    BuildContext context,
    VoleiColors colors,
    KpiData kpi, {
    bool isPrimary = false,
  }) {
    final bgColor = isPrimary && colors.isDark
        ? Color.alphaBlend(colors.teamA.withValues(alpha: 0.06), colors.surface)
        : colors.surface;
    final borderColor = isPrimary && colors.isDark
        ? colors.teamA.withValues(alpha: 0.35)
        : colors.line;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: colors.borderWidth),
        boxShadow: isPrimary && colors.isDark
            ? [
                BoxShadow(
                  color: colors.teamA.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isPrimary) ...[
                Container(
                  width: 3,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.teamA,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  _kpiLabel(kpi.label, context.l10n),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: isPrimary && colors.isDark
                        ? colors.teamA
                        : colors.muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    kpi.value,
                    style: kineticDisplay(
                      colors,
                      30,
                      glowColor: isPrimary ? colors.teamA : null,
                      italic: false,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                kpi.delta,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: kpi.isPositive ? colors.success : colors.danger,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiddleSection extends StatelessWidget {
  const _MiddleSection({
    required this.manualRatings,
    required this.scoutRatings,
    required this.attackZones,
  });

  final Map<Skill, double> manualRatings;
  final Map<Skill, double> scoutRatings;
  final List<AttackZoneData> attackZones;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _TechnicalProfileCard(
            manualRatings: manualRatings,
            scoutRatings: scoutRatings,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: _WhereAttacksCard(attackZones: attackZones)),
      ],
    );
  }
}

class _TechnicalProfileCard extends StatelessWidget {
  const _TechnicalProfileCard({
    required this.manualRatings,
    required this.scoutRatings,
  });

  final Map<Skill, double> manualRatings;
  final Map<Skill, double> scoutRatings;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line, width: colors.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.statsTechnicalProfile,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            label: context.l10n.statsRadarSemantics,
            child: SizedBox(
              height: 150,
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 180,
                  height: 174,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: RadarChartPainter(
                            colors: colors,
                            manualRatings: manualRatings,
                            scoutRatings: scoutRatings,
                          ),
                        ),
                      ),
                      _RadarLabel(skill: Skill.serve, x: 90, y: 10),
                      _RadarLabel(skill: Skill.reception, x: 158, y: 44),
                      _RadarLabel(skill: Skill.set, x: 158, y: 142),
                      _RadarLabel(skill: Skill.attack, x: 90, y: 172),
                      _RadarLabel(skill: Skill.block, x: 22, y: 142),
                      _RadarLabel(skill: Skill.dig, x: 22, y: 44),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Container(width: 10, height: 3, color: colors.teamA),
                const SizedBox(width: 4),
                Text(
                  context.l10n.statsScoutLegend,
                  style: TextStyle(fontSize: 10, color: colors.muted),
                ),
                const SizedBox(width: 10),
                CustomPaint(
                  size: const Size(10, 2),
                  painter: DashedLinePainter(color: colors.muted),
                ),
                const SizedBox(width: 4),
                Text(
                  context.l10n.statsManualLegend,
                  style: TextStyle(fontSize: 10, color: colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarLabel extends StatelessWidget {
  const _RadarLabel({required this.skill, required this.x, required this.y});

  final Skill skill;
  final double x;
  final double y;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: x,
      top: y,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Text(
          context.l10n.statsSkillShort(skill.name),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: context.colors.text.withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

class _WhereAttacksCard extends StatelessWidget {
  const _WhereAttacksCard({required this.attackZones});

  final List<AttackZoneData> attackZones;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (attackZones.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.line, width: colors.borderWidth),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.statsWhereAttacks,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.statsAttackZonesEmpty,
              style: TextStyle(fontSize: 12, color: colors.muted),
            ),
          ],
        ),
      );
    }

    // Separar em duas linhas de 3 zonas: frente (4, 3, 2) e fundo (5, 6, 1)
    final frontRow = attackZones
        .where((z) => [4, 3, 2].contains(z.zone))
        .toList();
    final backRow = attackZones
        .where((z) => [5, 6, 1].contains(z.zone))
        .toList();
    final topZone = attackZones.reduce(
      (a, b) => b.percentage > a.percentage ? b : a,
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line, width: colors.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.statsWhereAttacks,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            label: context.l10n.statsAttackMapSemantics,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: colors.freeZone,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  // Faixa listrada de rede
                  SizedBox(
                    height: 4,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: NetStripPainter(colors: colors),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Linha da frente (zonas 4, 3, 2)
                  Row(
                    children: [
                      for (int i = 0; i < frontRow.length; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Expanded(child: _ZoneTile(zone: frontRow[i])),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Linha do fundo (zonas 5, 6, 1)
                  Row(
                    children: [
                      for (int i = 0; i < backRow.length; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Expanded(child: _ZoneTile(zone: backRow[i])),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.statsAttackZoneTop(topZone.zone, topZone.percentage),
            style: TextStyle(fontSize: 11, color: colors.muted),
          ),
        ],
      ),
    );
  }
}

class _ZoneTile extends StatelessWidget {
  const _ZoneTile({required this.zone});

  final AttackZoneData zone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final alpha = (0.18 + zone.intensity * 0.82).clamp(0.0, 1.0);
    final tileColor = colors.teamA.withValues(alpha: alpha);
    final textColor = zone.intensity > 0.6 ? colors.onTeam : colors.text;

    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${zone.percentage}%',
              style: TextStyle(
                fontFamily: displayFont,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.0,
                color: textColor,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'z${zone.zone}',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttackEfficiencyCard extends StatelessWidget {
  const _AttackEfficiencyCard({
    required this.efficiencyPoints,
    required this.latestPercentage,
  });

  final List<Offset> efficiencyPoints;
  final int latestPercentage;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line, width: colors.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  context.l10n.statsAttackEfficiency8Games,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: colors.muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                efficiencyPoints.isEmpty ? '—' : '$latestPercentage%',
                style: kineticDisplay(
                  colors,
                  24,
                  color: efficiencyPoints.isEmpty ? colors.muted : colors.teamA,
                  glowColor: efficiencyPoints.isEmpty ? null : colors.teamA,
                  italic: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (efficiencyPoints.isEmpty)
            SizedBox(
              height: 70,
              width: double.infinity,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.l10n.statsEfficiencyEmpty,
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ),
            )
          else
            Semantics(
              label: context.l10n.statsAttackEfficiencySemantics,
              child: SizedBox(
                height: 70,
                width: double.infinity,
                child: CustomPaint(
                  painter: AttackEfficiencyPainter(
                    colors: colors,
                    points: efficiencyPoints,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TrainingSuggestionBanner extends StatelessWidget {
  const _TrainingSuggestionBanner({required this.suggestion, this.onTap});

  final TrainingSuggestion suggestion;
  final VoidCallback? onTap;

  static String _formatRating(double r) {
    return r.toStringAsFixed(1).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.isDark
          ? Color.alphaBlend(
              colors.teamB.withValues(alpha: 0.10),
              colors.surface,
            )
          : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colors.isDark
              ? colors.teamB.withValues(alpha: 0.35)
              : colors.line,
          width: colors.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.teamB.withValues(
                    alpha: colors.isDark ? 0.16 : 0.10,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.teamB.withValues(
                      alpha: colors.isDark ? 0.35 : 0.45,
                    ),
                    width: colors.borderWidth,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.fitness_center_rounded,
                  size: 18,
                  color: colors.teamB,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.text.withValues(alpha: 0.9),
                      fontFamily: bodyFont,
                    ),
                    children: [
                      TextSpan(
                        text:
                            '${context.l10n.statsSkillFull(suggestion.skill.name)} ${_formatRating(suggestion.scoutRating)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                      TextSpan(
                        text:
                            ' (manual ${_formatRating(suggestion.manualRating)}) → ${context.l10n.statsTrainingSuggestedPrefix} ',
                      ),
                      TextSpan(
                        text: suggestion.suggestedDrill,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colors.isDark ? colors.teamB : colors.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
