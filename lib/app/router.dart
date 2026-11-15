import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/queue/queue_screen.dart';
import '../l10n/app_localizations.dart';
import '../ui/widgets.dart';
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
        _branch('/', (l) => l.navHome, 'onboarding_hero'),
        _branch(
          '/turma',
          (l) => l.navGroup,
          'waitlist',
          links: const [('Fila da pelada', '/turma/fila')],
          routes: [
            GoRoute(
              path: 'fila',
              builder: (_, _) =>
                  const Scaffold(body: SafeArea(child: QueueScreen())),
            ),
          ],
        ),
        _branch('/jogo', (l) => l.navGame, 'team_draw'),
        _branch('/treinos', (l) => l.navTraining, 'empty_court'),
        _branch('/stats', (l) => l.navStats, 'empty_stats'),
      ],
    ),
  ],
);

StatefulShellBranch _branch(
  String path,
  String Function(AppLocalizations) title,
  String illustration, {
  List<(String, String)> links = const [],
  List<RouteBase> routes = const [],
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      routes: routes,
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        return Scaffold(
          body: UnderConstruction(
            kicker: l10n.appTitle,
            title: title(l10n),
            message: l10n.underConstructionBody,
            illustration: 'assets/illustrations/$illustration.svg',
            links: links,
          ),
        );
      },
    ),
  ],
);
