# Registrar as rotas das telas da onda 6

## Objetivo
Tornar acessíveis: `ScoutScreen`, `MatchAdminScreen`, `StatsScreen`, `ConfrontosScreen`, `TrainingScreen`, `DrillEditorScreen`, `DrillPlayerScreen`, `SoloScreen` (ver `lib/features/*/`).

## Contexto
- Siga o padrão de `lib/app/router.dart` (`_branch(..., links:, routes:)`, `Scaffold(body: SafeArea(child: X()))`).

## Escopo
- Alterar: `lib/app/router.dart`, `test/app_test.dart`. NÃO alterar `lib/features/`, `lib/core/`, `lib/ui/`.

## Requisitos
1. Rotas: aba Jogo → `/jogo/scout` (tela cheia, fora do shell), `/jogo/partida`; aba Stats → `/stats` passa a mostrar `StatsScreen` e `/stats/confrontos`; aba Treinos → `/treinos` passa a mostrar `TrainingScreen`, `/treinos/editor`, `/treinos/execucao`, `/treinos/solo`.
2. Atalhos: aba Jogo → Scout ao vivo, Gerenciar partida, Rotação; callbacks das telas (onManage, onSolo, onNewDrill, onStart etc.) ligados às rotas.
4. Um teste de navegação por rota nova em `test/app_test.dart`.

## Critério de pronto
- `just gate` passa.
