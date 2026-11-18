import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/season/season.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import 'season_provider.dart';

enum _SeasonTab { ranking, achievements }

/// Temporada: ranking por Elo (com vitórias e MVPs) e galeria de conquistas.
///
/// Sem prancheta v2: segue tokens de `docs/design/README.md` e o padrão da
/// `ConfrontosScreen` (cabeçalho com kicker + título, abas segmentadas).
class SeasonScreen extends ConsumerStatefulWidget {
  const SeasonScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  ConsumerState<SeasonScreen> createState() => _SeasonScreenState();
}

class _SeasonScreenState extends ConsumerState<SeasonScreen> {
  _SeasonTab _tab = _SeasonTab.ranking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(seasonProvider);
    final data = async.asData?.value;
    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (data.ranking.isEmpty) {
      return UnderConstruction(
        kicker: l10n.seasonKicker(data.year),
        title: l10n.seasonEmptyTitle,
        message: l10n.seasonEmptyMessage,
        illustration: 'assets/illustrations/empty_stats.svg',
        links: [(l10n.seasonEmptyAction, AppRoutes.game)],
      );
    }

    final selectedId =
        ref.watch(seasonSelectedPlayerProvider) ?? data.ranking.first.playerId;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _Header(year: data.year, onBack: widget.onBack),
          const SizedBox(height: 10),
          Semantics(
            label: l10n.seasonTabGroupLabel,
            child: VSegmented<_SeasonTab>(
              options: [
                (_SeasonTab.ranking, l10n.seasonTabRanking),
                (_SeasonTab.achievements, l10n.seasonTabAchievements),
              ],
              value: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
          ),
          const SizedBox(height: 10),
          if (_tab == _SeasonTab.ranking)
            for (var i = 0; i < data.ranking.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _RankingRow(position: i + 1, row: data.ranking[i]),
            ]
          else ...[
            _PlayerChips(
              rows: data.ranking,
              selectedId: selectedId,
              onSelect: ref.read(seasonSelectedPlayerProvider.notifier).select,
            ),
            const SizedBox(height: 10),
            _AchievementsGrid(achievements: data.achievementsOf(selectedId)),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.year, this.onBack});

  final int year;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        Semantics(
          label: l10n.seasonBack,
          button: true,
          child: InkWell(
            onTap:
                onBack ??
                () {
                  if (Navigator.canPop(context)) Navigator.pop(context);
                },
            borderRadius: BorderRadius.circular(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: c.text,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.seasonKicker(year),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.muted,
                ),
              ),
              Text(
                l10n.seasonTitle,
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
      ],
    );
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({required this.position, required this.row});

  final int position;
  final SeasonRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final podium = position <= 3;
    return VCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderColor: position == 1 ? c.warning.withValues(alpha: 0.5) : null,
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$position',
              style: TextStyle(
                fontFamily: displayFont,
                fontWeight: FontWeight.w800,
                fontSize: 24,
                color: podium ? c.warning : c.muted,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    l10n.seasonRowRecord(row.wins, row.games, row.winRate),
                    if (row.mvps > 0) l10n.seasonRowMvps(row.mvps),
                  ].join(' · '),
                  style: TextStyle(fontSize: 12, color: c.muted),
                ),
              ],
            ),
          ),
          if (row.mvps > 0) ...[
            SvgPicture.asset('assets/badges/mvp.svg', width: 28, height: 28),
            const SizedBox(width: 8),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                row.elo.round().toString(),
                style: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  height: 1.0,
                  color: c.text,
                ),
              ),
              Text(
                l10n.seasonEloLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: c.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlayerChips extends StatelessWidget {
  const _PlayerChips({
    required this.rows,
    required this.selectedId,
    required this.onSelect,
  });

  final List<SeasonRow> rows;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final r = rows[i];
          final active = r.playerId == selectedId;
          return Semantics(
            label: '${context.l10n.seasonSelectPlayerLabel} ${r.name}',
            button: true,
            selected: active,
            child: InkWell(
              onTap: () => onSelect(r.playerId),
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
                ),
                child: Text(
                  r.name,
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

class _AchievementsGrid extends StatelessWidget {
  const _AchievementsGrid({required this.achievements});

  final List<Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final unlocked = achievements.where((a) => a.unlocked).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.seasonUnlockedCount(unlocked, achievements.length)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.95,
          children: [
            for (final a in achievements)
              VCard(
                padding: const EdgeInsets.all(12),
                borderColor: a.unlocked
                    ? c.warning.withValues(alpha: 0.5)
                    : null,
                child: Column(
                  children: [
                    SvgPicture.asset(
                      'assets/badges/${a.unlocked ? a.id.asset : 'locked'}.svg',
                      width: 56,
                      height: 56,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.seasonAchievementTitle(a.id.asset),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: a.unlocked ? c.text : c.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Expanded(
                      child: Text(
                        l10n.seasonAchievementGoal(a.id.asset),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: c.muted),
                      ),
                    ),
                    Text(
                      l10n.seasonAchievementProgress(
                        a.progress.clamp(0, a.id.target),
                        a.id.target,
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: a.unlocked ? c.success : c.muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
