import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/confrontos/confrontos_screen.dart';
import '../features/draw/draw_screen.dart';
import '../features/drill_editor/drill_editor_screen.dart';
import '../features/drill_player/drill_player_screen.dart';
import '../features/feedback/feedback_screen.dart';
import '../features/home/home_screen.dart';
import '../features/match_admin/match_admin_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/fixtures.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/player/player_screen.dart';
import '../features/queue/queue_screen.dart';
import '../features/rotation/rotation_screen.dart';
import '../features/rules/rules_screen.dart';
import '../features/scout/scout_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/solo/solo_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/training/training_screen.dart';
import '../features/turma/turma_screen.dart';
import '../features/turma_setup/turma_setup_screen.dart';
import '../l10n/app_localizations.dart';
import '../ui/widgets.dart';
import 'routes.dart';
import 'shell.dart';

/// Rotas do app. Cada aba é um ramo com pilha própria (estado preservado).
///
/// Telas da onda 4 entram como sub-rotas dos ramos, ex.:
/// `/turma/montar-times`, `/turma/fila`, `/jogo/rotacao`, `/treinos/editor`.
GoRouter buildRouter() => GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'perfil',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: PlayerScreen(
                        onBack: () =>
                            context.canPop() ? context.pop() : context.go('/'),
                        onPrivacyTap: () => context.go('/config'),
                      ),
                    ),
                  ),
                ),
                GoRoute(
                  path: 'config',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: SettingsScreen(
                        onBack: () =>
                            context.canPop() ? context.pop() : context.go('/'),
                        onProfileTap: () => context.go('/perfil'),
                        onFeedbackTap: () => context.go('/feedback'),
                        onRulesTap: () => context.go('/treinos/regras'),
                        onOnboardingTap: () => context.go('/onboarding'),
                      ),
                    ),
                  ),
                ),
                GoRoute(
                  path: 'feedback',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: FeedbackScreen(
                        onBack: () =>
                            context.canPop() ? context.pop() : context.go('/'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        _branch(
          '/turma',
          (l) => l.navGroup,
          'waitlist',
          links: const [
            ('Turma recorrente', '/turma/turma'),
            ('Montar times', '/turma/montar-times'),
            ('Fila da pelada', '/turma/fila'),
          ],
          routes: [
            GoRoute(
              path: 'turma',
              builder: (context, _) => Scaffold(
                body: SafeArea(
                  child: TurmaScreen(
                    onBuildTeams: () => context.go('/turma/montar-times'),
                    onSettings: () => context.go('/config'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: 'montar-times',
              builder: (_, _) =>
                  const Scaffold(body: SafeArea(child: DrawScreen())),
            ),
            GoRoute(
              path: 'fila',
              builder: (_, _) =>
                  const Scaffold(body: SafeArea(child: QueueScreen())),
            ),
          ],
        ),
        _branch(
          '/jogo',
          (l) => l.navGame,
          'team_draw',
          links: [
            const ('Scout ao vivo', '/jogo/scout'),
            const ('Gerenciar partida', '/jogo/partida'),
            ((AppLocalizations l) => l.rotationNavTitle, '/jogo/rotacao'),
          ],
          routes: [
            GoRoute(
              path: 'rotacao',
              builder: (_, _) =>
                  const Scaffold(body: SafeArea(child: RotationScreen())),
            ),
            GoRoute(
              path: 'partida',
              builder: (context, _) => Scaffold(
                body: SafeArea(
                  child: MatchAdminScreen(
                    onBack: () => context.go('/jogo'),
                    onEndMatch: (_) => context.go('/jogo'),
                  ),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/treinos',
              builder: (context, _) => Scaffold(
                body: SafeArea(
                  child: TrainingScreen(
                    onSolo: () => context.go('/treinos/solo'),
                    onNewDrill: () => context.go('/treinos/editor'),
                    onStart: () => context.go('/treinos/execucao'),
                  ),
                ),
              ),
              routes: [
                GoRoute(
                  path: 'regras',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: RulesScreen(onBack: () => context.go('/treinos')),
                    ),
                  ),
                ),
                GoRoute(
                  path: 'editor',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: DrillEditorScreen(
                        onBack: () => context.go('/treinos'),
                        onSave: () => context.go('/treinos'),
                      ),
                    ),
                  ),
                ),
                GoRoute(
                  path: 'execucao',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: DrillPlayerScreen(
                        onClose: () => context.go('/treinos'),
                      ),
                    ),
                  ),
                ),
                GoRoute(
                  path: 'solo',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: SoloScreen(
                        onBack: () => context.go('/treinos'),
                        onStartSession: () => context.go('/treinos/execucao'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/stats',
              builder: (context, _) => Scaffold(
                body: SafeArea(
                  child: StatsScreen(
                    onTapConfrontos: () => context.go('/stats/confrontos'),
                    onTapTreinos: () => context.go('/treinos'),
                  ),
                ),
              ),
              routes: [
                GoRoute(
                  path: 'confrontos',
                  builder: (context, _) => Scaffold(
                    body: SafeArea(
                      child: ConfrontosScreen(
                        onBack: () => context.go('/stats'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/jogo/scout',
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: ScoutScreen(
            onExit: () => context.go('/jogo'),
            onRotation: () => context.go('/jogo/rotacao'),
            onManage: () => context.go('/jogo/partida'),
          ),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.turmaSetup,
      builder: (context, _) => TurmaSetupScreen(
        onDone: () => context.go(AppRoutes.home),
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.home),
      ),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, _) => OnboardingScreen(
        onDoneWithMode: (mode) {
          if (mode == OnboardingUseMode.create) {
            context.go(AppRoutes.turmaSetup);
          } else {
            context.go(AppRoutes.home);
          }
        },
        onDone: () => context.go(AppRoutes.home),
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.home),
      ),
    ),
    GoRoute(
      path: '/notificacoes',
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: NotificationsScreen(
            onBack: () => context.canPop() ? context.pop() : context.go('/'),
            onOpenSettings: () => context.go('/config'),
          ),
        ),
      ),
    ),
  ],
);

StatefulShellBranch _branch(
  String path,
  String Function(AppLocalizations) title,
  String illustration, {
  List<(Object, String)> links = const [],
  List<RouteBase> routes = const [],
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      routes: routes,
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        final resolvedLinks = links.map((e) {
          final label = e.$1 is String Function(AppLocalizations)
              ? (e.$1 as String Function(AppLocalizations))(l10n)
              : e.$1 as String;
          return (label, e.$2);
        }).toList();
        return Scaffold(
          body: UnderConstruction(
            kicker: l10n.appTitle,
            title: title(l10n),
            message: l10n.underConstructionBody,
            illustration: 'assets/illustrations/$illustration.svg',
            links: resolvedLinks,
          ),
        );
      },
    ),
  ],
);
