# Handoff — 2026-11-17 (noite)

Receita de workers: `docs/briefs/RECEITA.md` (agora com regra de design v2). Lacunas: `docs/AUDITORIA-F1-F3.md`.

## Feito nesta sessão (main, sem push)
- L7 35 drills · L1 abas Turma/Jogo + hub · L3 Elo ao finalizar · L2a textos WhatsApp · L4b sorteio→preset→partida
- Fila A: tabela `pelada_sessions` (schema v2, coluna `regras`) + `PeladaSessionRepository`
- Fila B: sorteio em N times (completos + incompleto por ordem de chegada; seletor 2/4/5/6)
- Fila C1: `lib/features/pelada/pelada_controller.dart` — sessão, próximo jogo, empréstimo do perdedor,
  `endMatch` avança a fila
- L8 wakelock (scout + drill player) · L2b compartilhar presença (Turma) e times (Sorteio)

## Feito em 2026-11-17 (manhã)
- C2 integrada (6b12f5b): Fila e hub leem a sessão real; "Começar próximo jogo", "Encerrar pelada", compartilhar fila.
  `queueProvider` reescrito como `FutureProvider` composto — o `StreamController` manual do worker travava o
  teste (hang sem respeitar `--timeout`).
- 0e5324d: status de partida com código estável (`finalizada`/`salva`/`anulada`); subtítulo do sorteio com
  data real + presentes + NxN; times nomeados pela cor em todo lugar (`lib/features/draw/team_names.dart`).
- Gate: 447 testes ok.

## Feito em 2026-11-17 (noite) — 3 workers carbon (Ultra agy-2/5/8)
- 431e727 Início fiel ao `Inicio-v2` (dados reais; atalhos num bottom sheet pelo avatar). Métricas ATAQUE/TREINOS
  mostram "—" (sem persistência); NxN deduzido da capacidade quando não há sessão.
- 2a1aa4e Turma fiel ao `Turma-v2` (barra verde, datas em chips, espera tracejada).
- 9abd601 Pelada: `pelada_flow_test.dart` + bugs corrigidos (endMatch encerrava partida errada/duplicava Elo,
  ids colidindo, placar ignorando regras salvas); Fila fiel ao `Fila-v2` com chips das regras da sessão.
- Gate: 457 testes ok.

## Riscos conhecidos
- `matches` não tem `sessionId`: histórico da Fila filtra por ids de time da sessão (`T1..`); sessões antigas com
  os mesmos ids podem aparecer no histórico. Resolver com migração de schema (coluna `session_id`).

## Próximos (ordem combinada)
1. `just apk-debug` e teste real no celular (turma, ~14 confirmados, sortear, 2–3 jogos, fila, compartilhar).
2. Pós-quinta (seguindo design): stats/confrontos com dados reais (lote 5), lista de jogadores (lote 6), sons.
3. Arremate de fidelidade ao design: Início como `Inicio-v2` (hoje usa checklist + "Atalhos"), Turma com barra
   verde e datas em chips, o que mais a revisão mostrar.
4. Limpeza: chaves ARB agora sem uso (`drawNTeamName`, `drawTeamA/B`); status legados em inglês em
   `_isFinishedWithResult`/scout.

## Lição de integração
`agy-delegate apply` leva só os commits do worker — ajustes feitos à mão no worktree se perdem. Corrigir no repo
depois do apply.

## Capturas de tela
Golden test em scratchpad (`shots_test.dart`): carrega fontes de `assets/fonts` + MaterialIcons de
`.toolchain/bin/cache/artifacts/material_fonts`, `--update-goldens`, view 1080×2340 @2.625.

## Cuidados
- Ao fim de cada lote, procurar `flutter_tester` órfão (worker morto deixa teste travado comendo 1 núcleo):
  processos com cwd em `~/.local/state/agy-delegate/worktrees/*(deleted)`.
- Workers: orçamento de tempo no brief (sem suíte inteira), máx. 2 em paralelo.
