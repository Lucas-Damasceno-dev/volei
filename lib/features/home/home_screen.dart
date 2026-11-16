import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/data.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';

/// Tela inicial (Início / '/') do app.
///
/// Reproduz fielmente docs/design/v2/Estados-v2.dc.html:
/// - Sem turma: Estado vazio com ilustração, Criar turma, Entrar com convite e atalho de scout.
/// - Com turma: Checklist de boas-vindas com botão "Montar times e começar".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    this.onCreateTurma,
    this.onSoloScout,
    this.onStartFirstGame,
  });

  final VoidCallback? onCreateTurma;
  final VoidCallback? onSoloScout;
  final VoidCallback? onStartFirstGame;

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
    final theme = Theme.of(context);

    final turmaAsync = ref.watch(currentTurmaProvider);
    final playersAsync = ref.watch(playersProvider);

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          children: [
            // Cabeçalho da aba Início
            Text(
              l10n.homeKicker,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontFamily: displayFont,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: c.text,
              ),
            ),
            const SizedBox(height: 16),

            // Conteúdo baseado no estado do banco de dados
            turmaAsync.when(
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
              data: (turma) {
                if (turma == null) {
                  return _buildEmptyState(context, l10n);
                }
                final players = playersAsync.asData?.value ?? const [];
                return _buildTurmaChecklist(context, l10n, turma, players);
              },
            ),

            const SizedBox(height: 28),

            // Atalhos rápidos para manter navegação das telas da aba Início
            SectionLabel(l10n.homeQuickLinksTitle),
            const SizedBox(height: 10),
            for (final (label, route) in [
              (l10n.homeLinkSettings, '/config'),
              (l10n.homeLinkProfile, '/perfil'),
              (l10n.homeLinkNotifications, '/notificacoes'),
              (l10n.homeLinkFeedback, '/feedback'),
              (l10n.homeLinkOnboarding, '/onboarding'),
            ]) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VCard(
                  onTap: () => context.go(route),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(label, style: theme.textTheme.titleMedium),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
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
              context.go(AppRoutes.turmaSetup);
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
              context.go('/jogo/scout');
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

  Widget _buildTurmaChecklist(
    BuildContext context,
    AppLocalizations l10n,
    TurmaEntry turma,
    List<PlayerEntry> players,
  ) {
    final c = context.colors;
    final theme = Theme.of(context);

    return VCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  turma.nome.toUpperCase(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontFamily: displayFont,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (turma.local != null && turma.local!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.line, width: c.borderWidth),
                  ),
                  child: Text(
                    turma.local!,
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.homeChecklistTitle,
            style: TextStyle(
              fontFamily: displayFont,
              fontWeight: FontWeight.w800,
              fontSize: 18,
              letterSpacing: 0.5,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.homeChecklistDesc,
            style: TextStyle(fontSize: 13, color: c.muted, height: 1.45),
          ),
          const SizedBox(height: 16),

          // Itens do checklist
          _buildCheckItem(
            context: context,
            done: true,
            label: l10n.homeChecklistTurmaCreated,
          ),
          const SizedBox(height: 8),
          _buildCheckItem(
            context: context,
            done: true,
            label: l10n.homeChecklistPlayersCount(players.length),
          ),
          const SizedBox(height: 8),
          _buildCheckItem(
            context: context,
            done: false,
            label: l10n.homeChecklistFirstGame,
          ),
          const SizedBox(height: 20),

          // Botão Montar times e começar
          _buildActionButton(
            context: context,
            label: l10n.homeBtnStartFirstGame,
            backgroundColor: c.teamA,
            textColor: Colors.black,
            onTap: () {
              if (onStartFirstGame != null) {
                onStartFirstGame!();
              } else {
                context.go(AppRoutes.turma);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem({
    required BuildContext context,
    required bool done,
    required String label,
  }) {
    final c = context.colors;
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? c.success.withValues(alpha: 0.15) : c.surface,
            border: Border.all(
              color: done ? c.success : c.line,
              width: c.borderWidth,
            ),
          ),
          child: Text(
            done ? '✓' : '○',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: done ? c.success : c.muted,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: done ? c.text : c.muted,
            ),
          ),
        ),
      ],
    );
  }
}
