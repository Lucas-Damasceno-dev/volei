# Sorteio em N times completos + time incompleto (pelada com fila)

## Objetivo
Hoje o sorteio sempre faz 2 times (`teamCount: 2`). Numa pelada com 20 confirmados e 6 por lado, o certo é
3 times completos de 6 (equilibrados pelo sorteio) + 1 time incompleto com os 2 que chegaram por último
(ele espera na fila e é completado depois, em outro lote). Implementar isso no domínio e na tela de sorteio.

## Contexto
- Domínio: `lib/core/draw/draw.dart` (`DrawPlayer`, `DrawResult`, `drawTeams(players, seed:, teamCount:)`,
  determinístico, testado em `test/core/draw/`).
- Tela: `lib/features/draw/` — `draw_state.dart` (`DrawState.initial` chama `drawTeams(... teamCount: 2)`,
  `liveDrawResult`, `_buildSequence`), `draw_controller.dart` (carrega confirmados da ocorrência ~linha 80;
  métodos de sorteio ~linha 185; `startMatch` usa `teams[0]`/`teams[1]` — mantenha), `draw_screen.dart`
  (`_LiveDrawCard`, `_TeamsGrid`, `_TeamBox`, `_BalanceBar`).
- Modo capitães (`DrawMode.captains`) continua com 2 times: NÃO mexa nele.

## Requisitos
1. Domínio — ACRESCENTE em `lib/core/draw/draw.dart` (sem mudar `drawTeams`):
   `DrawResult drawPeladaTeams(List<DrawPlayer> playersInArrivalOrder, {required int seed, int playersPerSide = 6})`
   - `n < 2 * playersPerSide` → `drawTeams(players, seed:, teamCount: 2)` (ex.: 10 jogadores → 5 × 5).
   - Senão `full = n ~/ playersPerSide`, `rest = n % playersPerSide`:
     - `rest == 0` → `drawTeams(players, seed:, teamCount: full)`.
     - `rest > 0` → os ÚLTIMOS `rest` da lista (chegada) formam o time incompleto; `drawTeams` nos primeiros
       `full * playersPerSide` com `teamCount: full`; resultado = times completos + `[incompleto]` por último,
       `strengths` idem.
   - `ArgumentError` se `playersPerSide < 1` ou `n < 2`.
2. Ordem de chegada: no controller, os confirmados devem ficar na ordem da presença (`ordem` da attendance),
   não na ordem da lista de jogadores.
3. Estado/tela (só modo sorteio): `playersPerSide` no `DrawState` (padrão 6) com seletor de chips 2/4/5/6 no
   `_LiveDrawCard`; trocar refaz o sorteio. `_TeamsGrid` mostra N times (grade de 2 colunas, quebra linhas),
   nomes "Time A", "Time B", "Time C"… (l10n com placeholder da letra); time incompleto ganha selo
   "incompleto" (l10n). Com > 2 times, `_BalanceBar` mostra a diferença maior−menor entre os times completos
   (texto l10n) em vez da barra A×B. Animação/sequência (`_buildSequence`) precisa funcionar com N times.
4. Textos novos no FIM de `lib/l10n/app_pt.arb` e `app_en.arb` (prefixo `drawN`), depois
   `.toolchain/bin/flutter gen-l10n`.

## Escopo
- Alterar: `lib/core/draw/draw.dart`, `test/core/draw/`, `lib/features/draw/`, `test/features/draw/`, `lib/l10n/`.
- NÃO alterar: `lib/data/`, `lib/app/`, `lib/ui/`, `lib/core/queue/`, `lib/core/match/`, outras features,
  `test/helpers/`, `pubspec.yaml`.

## Testes (obrigatório)
- Domínio: 20 jogadores/6 → 4 times com tamanhos [6,6,6,2] e o incompleto = 2 últimos ids da entrada;
  18/6 → 3 × 6; 10/6 → 2 × 5; 12/4 → 3 × 4; determinismo (mesmo seed ⇒ mesmo resultado); erros.
- Tela (`test/helpers/screen.dart`: `testScreen`, `pumpScreen(seed:)`, `settle`; textos via `ptL10n`):
  com 14 confirmados semeados e 6 por lado → 3 times visíveis (A, B, C) e selo "incompleto" no C; trocar para
  4 por lado → 4 times.

## Orçamento de tempo
Não rode a suíte inteira nem `just gate`. Rode só os arquivos de teste que você criar/alterar (uma vez cada,
`.toolchain/bin/flutter test --timeout 60s <arquivo>`) e `.toolchain/bin/dart format lib test` ao final.

## Critério de pronto
- `just gate-feature draw` verde e `.toolchain/bin/flutter test --timeout 60s test/core/draw` verde.
