# Pelada de ponta a ponta: sorteio → sessão → partidas → fila (lógica, sem telas novas)

## Objetivo
Ligar as peças que já existem para a pelada com fila "quem ganha fica":
confirmar o sorteio cria a **sessão** (N times) e a 1ª partida; finalizar uma partida registra o vencedor na
fila; o próximo jogo é criado a partir da fila, completando um time incompleto com jogadores do perdedor.
Telas de fila/hub ficam para outro lote — aqui é a lógica + ligação no sorteio e no encerramento da partida.

## Contexto (leia primeiro)
- Sessão: `lib/data/repositories/pelada_session_repository.dart` (`startSession`, `getActiveSession`,
  `watchActiveSession`, `recordWin`, `endSession`, `decodeTeams`, `decodeQueue`), tabela `PeladaSessions` em
  `lib/data/database/app_database.dart`, provider `peladaSessionRepositoryProvider` (`lib/data/providers.dart`).
- Fila pura: `lib/core/queue/queue.dart` (`QueueState.playing/waiting/resting`), `lib/core/queue/pelada_team.dart`
  (`PeladaTeam(id, name, playerIds)`).
- Partida: `lib/core/match/teams.dart` (`MatchTeams` com `homeTeamId/awayTeamId`), `MatchRules` em
  `lib/core/match/match.dart`; criação de partida: veja `startMatch` em `lib/features/draw/draw_controller.dart`.
- Sorteio: `liveDrawResult.teams` (N listas de ids; o último pode ser incompleto), nomes via
  `l10n.drawNTeamName(letter)`; modo capitães = 2 times (`draftTeamAPlayerIds/draftTeamBPlayerIds`).
- Encerramento: `endMatch` em `lib/features/match_admin/match_admin_controller.dart` (já atualiza Elo quando
  `_isFinishedWithResult`, calculando o vencedor em `_applyEloAndGamesUpdate`).

## Requisitos
1. **Coluna de regras na sessão** (schema continua 2 — a v2 nunca foi publicada): em `PeladaSessions` acrescente
   `TextColumn get regras => text().withDefault(const Constant('{}'))();`; `startSession` ganha parâmetro
   `String regras = '{}'`. Rode `just gen`. Ajuste `test/data/pelada_session_repository_test.dart` se preciso.
2. **Novo `lib/features/pelada/pelada_controller.dart`** (sem UI), provider `peladaControllerProvider`
   (Riverpod `Notifier` ou classe simples via `Provider`), com:
   - `Future<bool> startPelada({required List<PeladaTeam> teams, required MatchRules rules, List<String> bench = const []})`
     → se houver partida ativa (`em_andamento`/`pausada`) retorna false; senão `startSession(... regras: jsonEncode(rules.toJson()))`
     e `startNextMatch()`; retorna true.
   - `Future<String?> startNextMatch()` → sem sessão ativa ou com partida ativa → null. Senão cria partida com
     `playing[0]` (home) × `playing[1]` (away): `regras` da sessão, `times` = `MatchTeams(homeName/awayName =
     nomes dos times, homeTeamId/awayTeamId = ids dos times, homePlayers/awayPlayers = jogadores)`, status
     `em_andamento`; devolve o id da partida.
   - **Completar time incompleto**: se um time em quadra tem menos que `rules.playersPerSide` jogadores, empresta
     os primeiros jogadores (ordem da lista) do **último time de `waiting`** (o perdedor do jogo anterior) que não
     estejam em quadra, até completar. O empréstimo vale só para essa partida (não altera os times da sessão).
   - `Future<void> recordResult(MatchEntry match, Side winner)` → se `times` tem `homeTeamId/awayTeamId` e há
     sessão ativa com esses dois times em `playing`, chama `recordWin(sessionId, idDoVencedor)`; senão não faz nada.
3. **Encerramento**: em `endMatch`, quando `_isFinishedWithResult`, após o Elo, chame `recordResult` com o vencedor.
   Extraia o cálculo do vencedor (hoje dentro de `_applyEloAndGamesUpdate`) para um método reutilizado pelos dois;
   partida sem vencedor (empate) não registra.
4. **Sorteio**: `startMatch(preset, l10n)` do `draw_controller.dart` passa a montar `List<PeladaTeam>` (liveDraw:
   todos os times de `liveDrawResult.teams`, ids `T1..Tn`, nomes `drawNTeamName('A'..)`; capitães: 2 times) e
   chamar `startPelada`. Mantenha a assinatura e o retorno `bool` (a tela continua igual).

## Escopo
- Alterar: `lib/data/database/` (só a coluna + gerado), `lib/data/repositories/pelada_session_repository.dart`,
  `lib/features/pelada/` (novo), `lib/features/match_admin/match_admin_controller.dart`,
  `lib/features/draw/draw_controller.dart`, `test/features/pelada/` (novo), `test/features/match_admin/`,
  `test/features/draw/`, `test/data/pelada_session_repository_test.dart`.
- NÃO alterar: `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, telas (`*_screen.dart`), `test/helpers/`, `pubspec.yaml`.

## Testes (obrigatório) — `test/features/pelada/pelada_controller_test.dart`
`ProviderContainer` + `dbOverride(memoryDb())` (`test/helpers/db.dart`), mantendo `container.listen` nos
providers usados; gravações com `await` direto. Semeie jogadores no banco.
- startPelada com 3 times (6,6,2) e `MatchRules.official6x6` → sessão ativa, 1 partida `em_andamento` T1×T2 com
  `homeTeamId/awayTeamId` e jogadores corretos; com partida ativa → false.
- recordResult(T1 vence) → fila: playing [T1, T3], waiting [T2]; startNextMatch → T1 × T3 com T3 completado por
  4 jogadores de T2 (6 no total, sem repetir ninguém de T1).
- recordResult em partida sem `homeTeamId` (scout avulso) → fila inalterada.
- `test/features/match_admin/`: endMatch('FINALIZADA') numa partida da sessão avança a fila; 'ANULADA' não avança.
Rode com `LD_LIBRARY_PATH=$PWD/.sqlite/lib` (o `just` já define). NÃO altere `AppDatabase` para carregar sqlite.

## Orçamento de tempo
Não rode a suíte inteira nem `just gate`. Rode só os arquivos de teste que criar/alterar (uma vez cada, via
`LD_LIBRARY_PATH=$PWD/.sqlite/lib .toolchain/bin/flutter test --timeout 60s <arquivo>`) e
`.toolchain/bin/dart format lib test` ao final.

## Critério de pronto
- `just gate-feature pelada match_admin draw` verde.
