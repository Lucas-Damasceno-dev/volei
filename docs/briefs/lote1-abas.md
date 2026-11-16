# Abas Turma e Jogo abrem as telas reais (fim do "Em construção")

## Objetivo
Hoje as abas Turma (`/turma`) e Jogo (`/jogo`) do shell renderizam `UnderConstruction` via helper `_branch`
em `lib/app/router.dart`; o usuário precisa tocar em links para chegar às telas. Fazer cada aba abrir a
tela útil direto e remover o helper `_branch` e seus links.

## Contexto
- `lib/app/router.dart` (go_router, `StatefulShellRoute.indexedStack`), `lib/app/routes.dart` (`AppRoutes`).
- Aba Turma: `TurmaScreen` (`lib/features/turma/turma_screen.dart`) tem `onBuildTeams`, `onSettings`,
  `onAddGuest` — ligue `onBuildTeams` → `/turma/montar-times`; a fila (`/turma/fila`) precisa de um acesso
  visível (botão/atalho no topo da TurmaScreen ou em `DrawScreen` após sortear; escolha o mais simples e
  descreva). Sem turma, a TurmaScreen já mostra estado vazio.
- Aba Jogo: crie `lib/features/game_hub/game_hub_screen.dart` (tela simples com `VCard`s de
  `lib/ui/widgets.dart`): "Marcar placar / scout" → `/jogo/scout` (se houver partida em andamento,
  mostre o placar e o texto "Continuar"; use `MatchRepository.watchAllMatches` via provider), "Gerenciar
  partida" → `/jogo/partida`, "Fila" → `/turma/fila`, "Rotação" → `/jogo/rotacao`. Imite o visual de
  `lib/features/home/home_screen.dart`.
- Textos novos no FIM de `lib/l10n/app_pt.arb` + `app_en.arb` (prefixo `gameHub`), depois
  `.toolchain/bin/flutter gen-l10n`. Se chaves `routerLink*` ficarem sem uso, remova-as dos dois ARB.

## Escopo
- Alterar: `lib/app/router.dart`, `lib/features/game_hub/` (novo), `test/features/game_hub/` (novo),
  `lib/features/turma/turma_screen.dart` (só o acesso à fila, se for o caminho escolhido) e seu teste,
  `lib/l10n/`, `test/app_test.dart`.
- NÃO alterar: `lib/core/`, `lib/data/`, `lib/ui/`, `lib/app/routes.dart`, `test/helpers/`, `pubspec.yaml`,
  outras features.

## Testes (obrigatório)
- Use `test/helpers/screen.dart`: `testScreen`, `pumpScreen`, `settle` (NÃO use `pumpAndSettle` com
  stream do drift). Textos via `ptL10n` (`test/helpers/l10n.dart`).
- `test/app_test.dart`: tocar na aba Turma mostra a TurmaScreen (estado vazio) e NÃO mostra "Em construção";
  tocar na aba Jogo mostra o hub; tocar em "Marcar placar" abre o scout.
- Hub: sem partida → "Marcar placar"; com partida em andamento inserida no banco → "Continuar" + placar.

## Critério de pronto
- `just gate-feature game_hub turma` verde e `.toolchain/bin/flutter test --timeout 60s test/app_test.dart` verde.
- `rg -n "UnderConstruction|_branch\(" lib/app/router.dart` sem resultados.
