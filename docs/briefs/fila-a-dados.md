# Persistir a sessão da pelada (times + fila) no banco

## Objetivo
A fila "quem ganha fica" (`lib/core/queue/queue.dart`) funciona, mas a tela usa times falsos em memória.
Criar a camada de dados para uma **sessão de pelada**: os N times sorteados (com ids dos jogadores), o banco
de reservas e o estado da fila, persistidos no drift, para que sobrevivam ao fechar o app. Telas virão depois.

## Contexto
- Banco: `lib/data/database/app_database.dart` (drift, `schemaVersion => 1`, sem `MigrationStrategy`);
  gerado em `app_database.g.dart` via `just gen` (build_runner). Repositórios em `lib/data/repositories/`
  (imite `match_repository.dart`), providers em `lib/data/providers.dart`, testes em `test/data/`
  (imite `test/data/match_repository_test.dart`; banco em memória por `test/helpers/db.dart`).
- Fila pura: `QueueState(playing, waiting, resting, streak, winsToRest)`, `startQueue`, `recordWin`.
- Partida: `lib/core/match/teams.dart` (`MatchTeams`, JSON `home/away/homePlayers/awayPlayers`).

## Requisitos
1. `lib/core/queue/queue.dart`: ACRESCENTE (sem mudar o que existe) `Map<String, dynamic> toJson()` e
   `factory QueueState.fromJson(Map<String, dynamic>)` em `QueueState` (chaves `playing`, `waiting`,
   `resting`, `streak`, `winsToRest`).
2. Novo `lib/core/queue/pelada_team.dart`: classe imutável `PeladaTeam(id, name, playerIds)` com
   `toJson`/`fromJson` e `==`/`hashCode`.
3. `lib/core/match/teams.dart`: acrescente campos opcionais `String? homeTeamId`, `String? awayTeamId`
   (JSON `homeTeamId`/`awayTeamId`, omitidos quando null; `fromJson` tolera ausência). Não mude o resto.
4. Nova tabela drift `PeladaSessions` (`tableName` `pelada_sessions`, `@DataClassName('PeladaSessionEntry')`):
   `id` text PK, `occurrenceId` text nullable, `teams` text (JSON lista de `PeladaTeam`), `bench` text
   default `'[]'` (JSON lista de ids), `queue` text (JSON de `QueueState`), `gameNumber` int default 1,
   `status` text (`'ativa'` | `'encerrada'`), `createdAt` dateTime default agora.
   `schemaVersion => 2` com `MigrationStrategy(onCreate: m.createAll(), onUpgrade: se from < 2 →
   m.createTable(peladaSessions))`. Rode `just gen`.
5. `lib/data/repositories/pelada_session_repository.dart` (`PeladaSessionRepository(db)`):
   - `Future<String> startSession({required List<PeladaTeam> teams, List<String> bench = const [], int winsToRest = 2, String? occurrenceId})`
     → encerra qualquer sessão `ativa`, cria nova com `startQueue(teams ids, winsToRest:)`, devolve o id.
   - `Future<PeladaSessionEntry?> getActiveSession()`, `Stream<PeladaSessionEntry?> watchActiveSession()`.
   - `Future<QueueState> recordWin(String sessionId, String winnerTeamId)` → aplica `recordWin` do core,
     incrementa `gameNumber`, persiste e devolve o novo estado.
   - `Future<void> endSession(String id)`.
   - helpers estáticos `List<PeladaTeam> decodeTeams(String)`, `QueueState decodeQueue(String)`.
   - Provider `peladaSessionRepositoryProvider` em `lib/data/providers.dart`.

## Escopo
- Alterar: `lib/core/queue/`, `lib/core/match/teams.dart`, `lib/data/`, `test/core/queue/`,
  `test/core/match/teams_test.dart`, `test/data/`.
- NÃO alterar: `lib/features/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `test/features/`, `test/helpers/`,
  `pubspec.yaml`.

## Testes (obrigatório)
- `test/core/queue/`: ida e volta JSON de `QueueState` (com `resting` null e não-null) e de `PeladaTeam`.
- `test/core/match/teams_test.dart`: `homeTeamId/awayTeamId` ida e volta e ausência.
- `test/data/pelada_session_repository_test.dart`: startSession com 4 times → playing = 2 primeiros, waiting
  = 2 últimos; startSession de novo encerra a anterior (só 1 `ativa`); recordWin persiste (getActiveSession
  reflete novo `queue` e `gameNumber` 2); 2 vitórias seguidas com 4 times → campeão em `resting`; endSession →
  getActiveSession null.

## Orçamento de tempo
Não rode a suíte inteira nem `just gate`. Rode só os arquivos de teste que você criar/alterar (uma vez cada,
`.toolchain/bin/flutter test --timeout 60s <arquivo>`) e `.toolchain/bin/dart format lib test` ao final.

## Critério de pronto
- `just gate-mod queue` verde e `.toolchain/bin/flutter test --timeout 60s test/data test/core/match` verde.
