# Fila e hub de Jogo mostram a sessão real da pelada

## Objetivo
A lógica da pelada está pronta (`lib/features/pelada/pelada_controller.dart`: `startPelada`, `startNextMatch`,
`recordResult`; sessão persistida em `PeladaSessionRepository`). Mas a tela de Fila ainda usa times falsos em
memória (`defaultQueueTeams`, `queueProvider` com botões "X venceu"), e o hub de Jogo não conhece a sessão.
Fazer as duas telas refletirem a sessão ativa do banco e permitir começar o próximo jogo.

## Contexto
- Sessão: `peladaSessionRepositoryProvider.watchActiveSession()` → `PeladaSessionEntry` (`teams` JSON de
  `PeladaTeam(id,name,playerIds)`, `queue` JSON de `QueueState`, `gameNumber`); helpers
  `PeladaSessionRepository.decodeTeams/decodeQueue`. Jogadores: `playerRepositoryProvider.watchAllPlayers()`
  (nome exibido = `apelido` se não vazio, senão `nome`).
- Partidas: a sessão cria partidas com `times` contendo `homeTeamId/awayTeamId` (`lib/core/match/teams.dart`).
  Partida ativa: `activeMatchProvider` (`lib/features/scout/scout_provider.dart`). Histórico: partidas encerradas
  da sessão (status `finalizada`/`FINALIZADA`, case-insensitive) com `homeTeamId` presente, mais recentes primeiro.
- Fila: `lib/features/queue/queue_screen.dart`, `queue_provider.dart`, `fixtures.dart` (cores por time via
  `colorSelector`). Hub: `lib/features/game_hub/game_hub_screen.dart` (`gameHubActiveMatchProvider`, callbacks
  `onScout`, `onQueue`, ...). Texto de compartilhar: `queueText` em `lib/core/share/share_text.dart`;
  compartilhamento via `textSharerProvider` de `lib/ui/share.dart` SE esse arquivo existir na base; se não
  existir, pule o botão de compartilhar (não crie `lib/ui/share.dart`).

## Requisitos
1. `queue_provider.dart`: substitua o estado em memória por um provider derivado da sessão ativa (Stream/
   AsyncValue): times da sessão (nome, cor por índice: teamA, teamB, success, purple, depois cicla), `playing`,
   `waiting`, `resting`, `streak`, `gameNumber`, histórico (até 6) a partir das partidas da sessão.
   Remova `recordMatchWin`/`reset` e o uso de `defaultQueueTeams` (pode apagar o que ficar sem uso em `fixtures.dart`).
2. `queue_screen.dart`:
   - Sem sessão ativa → estado vazio (texto l10n + botão "Sortear times" → `context.go('/turma/montar-times')`).
   - Com sessão: card do jogo atual com os 2 times em quadra e sequência de vitórias; card de descanso; fila;
     histórico. No lugar dos botões "X venceu": se há partida ativa → botão "Abrir placar" (`/jogo/scout`);
     se não há → botão "Começar próximo jogo" → `peladaController.startNextMatch()` e navega para `/jogo/scout`.
   - Botão de compartilhar a fila (se `lib/ui/share.dart` existir) com `queueText`.
   - Botão "Encerrar pelada" com diálogo de confirmação → `endSession`.
   - Navegação com `GoRouter.maybeOf(context)?.go(...)` (a tela é criada sem callbacks pelo router).
3. Hub (`game_hub_screen.dart`): com sessão ativa e sem partida ativa, o card principal mostra
   "Próximo jogo: <Time X> × <Time Y>" e o botão "Começar próximo jogo" (mesma ação da fila); com partida ativa,
   mantém o "Continuar" de hoje. Sem sessão, mantém o comportamento atual.
4. Textos novos no FIM de `lib/l10n/app_pt.arb` e `app_en.arb` (prefixos `queueSession`/`gameHubNext`), depois
   `.toolchain/bin/flutter gen-l10n`. Remova chaves que ficarem sem uso só se forem exclusivas da fila antiga.

## Escopo
- Alterar: `lib/features/queue/`, `test/features/queue/`, `lib/features/game_hub/`, `test/features/game_hub/`,
  `lib/l10n/`, `test/app_test.dart` (só se algum teste da fila antiga quebrar).
- NÃO alterar: `lib/core/`, `lib/data/`, `lib/features/pelada/`, `lib/app/`, `lib/ui/`, outras features,
  `test/helpers/`, `pubspec.yaml`.

## Testes (obrigatório)
`test/helpers/screen.dart` (`testScreen`, `pumpScreen(seed:)`, `settle`; nunca `pumpAndSettle` com stream do
drift); gravações com `tester.runAsync`; textos via `ptL10n`. Semeie com `PeladaSessionRepository.startSession`.
- Fila sem sessão → estado vazio.
- Sessão com 3 times e sem partida ativa → mostra os 2 em quadra e o 3º na fila; tocar "Começar próximo jogo"
  cria 1 partida `em_andamento` (verifique no banco).
- Com partida ativa → mostra "Abrir placar", não "Começar próximo jogo".
- Hub: sessão ativa sem partida → "Próximo jogo" com os nomes dos 2 times.

## Orçamento de tempo
Não rode a suíte inteira nem `just gate`. Rode só os arquivos de teste que criar/alterar (uma vez cada,
`LD_LIBRARY_PATH=$PWD/.sqlite/lib .toolchain/bin/flutter test --timeout 60s <arquivo>`) e
`.toolchain/bin/dart format lib test` ao final.

## Critério de pronto
- `just gate-feature queue game_hub` verde e `.toolchain/bin/flutter test --timeout 60s test/app_test.dart` verde.
