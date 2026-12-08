import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/rating/rating.dart';
import '../../data/session.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'player_controller.dart';
import 'player_roster_sheet.dart';
import 'player_state.dart';

/// Tela pública de perfil e avaliação técnica do jogador.
///
/// Reproduz o protótipo `docs/design/v2/Jogador-v2.dc.html`:
/// - Dados cadastrais: nome, apelido, tipo (membro com app ou convidado)
/// - Posição preferida e mão dominante
/// - Avaliação manual 1–5 por fundamento ao lado do scout consolidado
/// - Aviso de privacidade de notas e botão de salvar com confirmação
class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({
    super.key,
    this.playerId,
    this.onBack,
    this.onSave,
    this.onInviteToApp,
    this.onPrivacyTap,
    this.onChangePhoto,
  });

  /// ID opcional do jogador a carregar. Se omitido, usa o primeiro cadastrado.
  final String? playerId;

  /// Callback acionado ao tocar no botão de voltar.
  final VoidCallback? onBack;

  /// Callback opcional acionado quando o perfil for salvo.
  final VoidCallback? onSave;

  /// Callback acionado quando o usuário toca para convidar convidado para o app.
  final VoidCallback? onInviteToApp;

  /// Callback acionado ao tocar no card de regras de privacidade.
  final VoidCallback? onPrivacyTap;

  /// Callback acionado ao tocar no botão de alterar foto do jogador.
  final VoidCallback? onChangePhoto;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _nicknameController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(playerControllerProvider);
    _nameController = TextEditingController(text: initial.name);
    _nicknameController = TextEditingController(text: initial.nickname);
    if (widget.playerId != null) {
      Future.microtask(() {
        if (mounted) {
          ref.read(activePlayerIdProvider.notifier).set(widget.playerId);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant PlayerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playerId != oldWidget.playerId) {
      ref.read(activePlayerIdProvider.notifier).set(widget.playerId);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PlayerState>(playerControllerProvider, (prev, next) {
      if (_nameController.text != next.name) {
        _nameController.value = _nameController.value.copyWith(
          text: next.name,
          selection: TextSelection.collapsed(offset: next.name.length),
        );
      }
      if (_nicknameController.text != next.nickname) {
        _nicknameController.value = _nicknameController.value.copyWith(
          text: next.nickname,
          selection: TextSelection.collapsed(offset: next.nickname.length),
        );
      }
    });

    final effectivePlayerId =
        widget.playerId ?? ref.watch(activePlayerIdProvider);
    final playerAsync = ref.watch(
      activePlayerStreamProvider(effectivePlayerId),
    );
    final rosterCount = ref.watch(playersProvider).value?.length ?? 0;

    return playerAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text(context.l10n.playerErrorLoading(err.toString())),
        ),
      ),
      data: (entry) {
        if (entry == null) {
          return Scaffold(
            floatingActionButton: FloatingActionButton.extended(
              key: const Key('player_empty_create_btn'),
              onPressed: () => _openRosterSheet(context, initialAddOpen: true),
              backgroundColor: context.colors.teamA,
              foregroundColor: context.colors.onTeam,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(context.l10n.playerAddToggle),
            ),
            body: UnderConstruction(
              kicker: context.l10n.playerKickerGuest,
              title: context.l10n.playerEmptyTitle,
              message: context.l10n.playerEmptyMessage,
              illustration: 'assets/illustrations/waitlist.svg',
              links: [(context.l10n.playerEmptyAction, AppRoutes.turmaSetup)],
            ),
          );
        }

        final state = ref.watch(playerControllerProvider);
        final notifier = ref.read(playerControllerProvider.notifier);

        return SafeArea(
          child: Column(
            children: [
              _buildHeader(context, state, rosterCount),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildIdentityRow(context, state, notifier),
                      const SizedBox(height: 14),
                      _buildTypeSection(context, state, notifier),
                      const SizedBox(height: 14),
                      _buildPositionAndHandSection(context, state, notifier),
                      const SizedBox(height: 14),
                      _buildSkillsSection(context, state, notifier),
                      const SizedBox(height: 14),
                      _buildPrivacyCard(context),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(context, state, notifier),
            ],
          ),
        );
      },
    );
  }

  void _openRosterSheet(BuildContext context, {bool initialAddOpen = false}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PlayerRosterSheet(initialAddOpen: initialAddOpen),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    PlayerState state,
    int rosterCount,
  ) {
    final l10n = context.l10n;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            label: l10n.playerBack,
            button: true,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: c.surface,
                shape: CircleBorder(
                  side: BorderSide(color: c.line, width: c.borderWidth),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap:
                      widget.onBack ??
                      () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 26,
                    color: c.text,
                  ),
                ),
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
                  state.isGuest
                      ? l10n.playerKickerGuest
                      : l10n.playerKickerMember,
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
                  state.heading.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kineticDisplay(c, 28, italic: true),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            key: const Key('player_open_roster_btn'),
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.line, width: c.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openRosterSheet(context),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.people_outline_rounded, size: 18, color: c.text),
                    const SizedBox(width: 6),
                    Text(
                      l10n.playerRosterButton(rosterCount),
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
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityRow(
    BuildContext context,
    PlayerState state,
    PlayerNotifier notifier,
  ) {
    final l10n = context.l10n;
    final c = context.colors;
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: c.teamA,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: c.isDark
                                    ? c.text.withValues(alpha: 0.25)
                                    : c.line,
                                width: c.borderWidth,
                              ),
                              boxShadow: c.isDark
                                  ? [
                                      BoxShadow(
                                        color: c.teamA.withValues(alpha: 0.35),
                                        blurRadius: 18,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              state.initials,
                              style: kineticDisplay(
                                c,
                                40,
                                color: c.onTeam,
                                italic: false,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -6,
                            bottom: -6,
                            child: Semantics(
                              label: l10n.playerChangePhoto,
                              button: true,
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Center(
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: c.text,
                                      border: Border.all(
                                        color: c.surface,
                                        width: 3,
                                      ),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: widget.onChangePhoto,
                                        child: Icon(
                                          Icons.camera_alt_rounded,
                                          size: 16,
                                          color: c.bg,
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
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildTextInput(
                              context: context,
                              label: l10n.playerNameLabel,
                              controller: _nameController,
                              onChanged: notifier.setName,
                            ),
                            const SizedBox(height: 8),
                            _buildTextInput(
                              context: context,
                              label: l10n.playerNicknameLabel,
                              controller: _nicknameController,
                              onChanged: notifier.setNickname,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildHeroStatTile(
                          context: context,
                          label: l10n.seasonEloLabel,
                          value: '${state.elo.round()}',
                          valueColor: c.teamA,
                          glowColor: c.teamA,
                          italic: true,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildHeroStatTile(
                          context: context,
                          label: l10n.notificationsFilterJogos.toUpperCase(),
                          value: '${state.jogos}',
                          valueColor: c.text,
                          italic: false,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildHeroStatTile(
                          context: context,
                          label: l10n.turmaSetupPlayerPosLabel.toUpperCase(),
                          value: state.position.code.toUpperCase(),
                          valueColor: c.teamB,
                          glowColor: c.teamB,
                          italic: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroStatTile({
    required BuildContext context,
    required String label,
    required String value,
    required Color valueColor,
    Color? glowColor,
    required bool italic,
  }) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.isDark ? c.bg.withValues(alpha: 0.45) : c.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: kineticDisplay(
              c,
              24,
              color: valueColor,
              glowColor: glowColor,
              italic: italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextInput({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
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
        const SizedBox(height: 4),
        SizedBox(
          height: 44,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: TextStyle(
              fontFamily: bodyFont,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              filled: true,
              fillColor: c.isDark ? c.bg.withValues(alpha: 0.55) : c.surface2,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.line, width: c.borderWidth),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: c.teamA, width: c.borderWidth),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSection(
    BuildContext context,
    PlayerState state,
    PlayerNotifier notifier,
  ) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.playerTypeSection, color: c.muted),
        const SizedBox(height: 8),
        VSegmented<PlayerType>(
          options: [
            (PlayerType.app, l10n.playerTypeApp),
            (PlayerType.guest, l10n.playerTypeGuest),
          ],
          value: state.type,
          onChanged: notifier.setType,
        ),
        if (state.isGuest) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.teamB.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: c.teamB.withValues(alpha: 0.35),
                width: c.borderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.playerGuestNotice,
                  style: TextStyle(fontSize: 13, height: 1.4, color: c.text),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: widget.onInviteToApp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.teamB,
                      foregroundColor: c.onTeam,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: bodyFont,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(l10n.playerInviteToApp),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPositionAndHandSection(
    BuildContext context,
    PlayerState state,
    PlayerNotifier notifier,
  ) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.playerPreferredPositionSection, color: c.muted),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            mainAxisExtent: 44,
          ),
          itemCount: PlayerPosition.values.length,
          itemBuilder: (context, index) {
            final pos = PlayerPosition.values[index];
            final isSelected = pos == state.position;
            return _buildChip(
              context: context,
              label: _positionLabel(l10n, pos),
              isSelected: isSelected,
              onTap: () => notifier.setPosition(pos),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final hand in DominantHand.values)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: hand == DominantHand.right ? 3.0 : 0.0,
                    left: hand == DominantHand.left ? 3.0 : 0.0,
                  ),
                  child: _buildChip(
                    context: context,
                    label: _handLabel(l10n, hand),
                    isSelected: hand == state.dominantHand,
                    onTap: () => notifier.setDominantHand(hand),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? c.teamA.withValues(alpha: 0.16) : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? c.teamA : c.line,
            width: c.borderWidth,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            height: 44,
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? c.teamA : c.text,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkillsSection(
    BuildContext context,
    PlayerState state,
    PlayerNotifier notifier,
  ) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: SectionLabel(l10n.playerSkillsSection, color: c.muted),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.playerScoutHint,
              style: TextStyle(fontSize: 11, color: c.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final meta in defaultSkillsList) ...[
          _buildSkillRow(
            context: context,
            meta: meta,
            currentRating: state.ratings[meta.skill] ?? meta.defaultRating,
            onRatingSelected: (rating) =>
                notifier.setSkillRating(meta.skill, rating),
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 2),
        Text(
          l10n.playerSkillsFootnote,
          style: TextStyle(fontSize: 11, color: c.muted, height: 1.3),
        ),
      ],
    );
  }

  Widget _buildSkillRow({
    required BuildContext context,
    required SkillMeta meta,
    required int currentRating,
    required ValueChanged<int> onRatingSelected,
  }) {
    final l10n = context.l10n;
    final c = context.colors;
    final skillLabel = _skillLabel(l10n, meta.skill);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 78,
          child: Text(
            skillLabel,
            style: TextStyle(
              fontFamily: bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              for (int n = 1; n <= 5; n++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _buildSkillDot(
                      context: context,
                      key: ValueKey('skill_${meta.skill.name}_$n'),
                      n: n,
                      isSelected: n <= currentRating,
                      skillLabel: skillLabel,
                      onTap: () => onRatingSelected(n),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            meta.scoutDisplay,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: bodyFont,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: c.muted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkillDot({
    Key? key,
    required BuildContext context,
    required int n,
    required bool isSelected,
    required String skillLabel,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    return Semantics(
      key: key,
      label: context.l10n.playerSkillDotAria(skillLabel, n),
      selected: isSelected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            height: 44, // Garante alvo de toque de 44px
            alignment: Alignment.center,
            child: Container(
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? c.teamA : c.surface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$n',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? c.onTeam : c.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyCard(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line, width: c.borderWidth),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onPrivacyTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded, size: 20, color: c.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.playerPrivacyTitle,
                      style: TextStyle(
                        fontFamily: bodyFont,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.playerPrivacySubtitle,
                      style: TextStyle(
                        fontFamily: bodyFont,
                        fontSize: 11,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.playerPrivacyAction,
                style: TextStyle(
                  fontFamily: bodyFont,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: c.teamA,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    PlayerState state,
    PlayerNotifier notifier,
  ) {
    final l10n = context.l10n;
    final c = context.colors;
    final isSaved = state.isSaved;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(
          top: BorderSide(color: c.line, width: c.borderWidth),
        ),
      ),
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: c.isDark
              ? [
                  BoxShadow(
                    color: (isSaved ? c.success : c.teamA).withValues(
                      alpha: 0.25,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          onPressed: () {
            notifier.save();
            widget.onSave?.call();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isSaved ? c.success : c.teamA,
            foregroundColor: c.onTeam,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontFamily: bodyFont,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          child: Text(isSaved ? l10n.playerSaved : l10n.playerSave),
        ),
      ),
    );
  }

  String _positionLabel(AppLocalizations l10n, PlayerPosition pos) =>
      switch (pos) {
        PlayerPosition.setter => l10n.playerPositionSetter,
        PlayerPosition.opposite => l10n.playerPositionOpposite,
        PlayerPosition.middleBlocker => l10n.playerPositionMiddle,
        PlayerPosition.outsideHitter => l10n.playerPositionOutside,
        PlayerPosition.libero => l10n.playerPositionLibero,
        PlayerPosition.any => l10n.playerPositionAny,
      };

  String _handLabel(AppLocalizations l10n, DominantHand hand) => switch (hand) {
    DominantHand.right => l10n.playerHandRight,
    DominantHand.left => l10n.playerHandLeft,
  };

  String _skillLabel(AppLocalizations l10n, Skill skill) => switch (skill) {
    Skill.serve => l10n.playerSkillServe,
    Skill.reception => l10n.playerSkillReception,
    Skill.set => l10n.playerSkillSet,
    Skill.attack => l10n.playerSkillAttack,
    Skill.block => l10n.playerSkillBlock,
    Skill.dig => l10n.playerSkillDig,
  };
}
