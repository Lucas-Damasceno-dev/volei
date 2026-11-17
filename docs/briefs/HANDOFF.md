# Handoff — 2026-11-17 (madrugada)

Receita de workers: `docs/briefs/RECEITA.md` (agora com regra de design v2). Lacunas: `docs/AUDITORIA-F1-F3.md`.

## Feito nesta sessão (main, sem push)
- L7 35 drills · L1 abas Turma/Jogo + hub · L3 Elo ao finalizar · L2a textos WhatsApp · L4b sorteio→preset→partida
- Fila A: tabela `pelada_sessions` (schema v2, coluna `regras`) + `PeladaSessionRepository`
- Fila B: sorteio em N times (completos + incompleto por ordem de chegada; seletor 2/4/5/6)
- Fila C1: `lib/features/pelada/pelada_controller.dart` — sessão, próximo jogo, empréstimo do perdedor,
  `endMatch` avança a fila
- L8 wakelock (scout + drill player) · L2b compartilhar presença (Turma) e times (Sorteio)

## Em andamento
| id | o quê | próximo passo |
|---|---|---|
| volei-fila-c2 | Fila e hub de Jogo lendo a sessão real; "Começar próximo jogo"; "Encerrar pelada" | **terminou TESTS_FAILED** (timeout do agente, diff parcial de 11 arquivos, gate exit 1): ver `agy-delegate report volei-fila-c2 --full`, decidir revise (1 de 2) ou terminar à mão → revisar (comparar com `docs/design/v2/Fila-v2.dc.html`) → gate no worktree → apply (ARB: merge 3-way, script em scratchpad antigo ou refazer: base + chaves novas de theirs) |

A C2 partiu antes do commit do L2b: o botão de compartilhar da Fila (`queueText` + `textSharerProvider`) não está nela — adicionar na integração.

## Próximos (ordem combinada)
1. Integrar C2 + botão compartilhar na Fila → `just gate` → commit.
2. `just apk-debug` e teste real no celular (turma, ~14 confirmados, sortear, 2–3 jogos, fila, compartilhar).
3. Pós-quinta (seguindo design): stats/confrontos com dados reais (lote 5), lista de jogadores (lote 6), sons.
4. Arremate de fidelidade ao design: Início como `Inicio-v2` (hoje usa checklist + "Atalhos"), Turma com barra
   verde e datas em chips, o que mais a revisão mostrar.

## Problemas vistos nas capturas
- Sorteio mostra "QUI 19 NOV" enquanto a Turma mostra a ocorrência aberta (TER 17 NOV nos dados de teste) — checar
  qual data o sorteio usa.
- Times "LARANJA/AZUL" no sorteio × "Time A/B" na sessão e no WhatsApp — padronizar.
- Status de partida gravado com rótulo traduzido ("FINALIZADA"/"FINISHED") — trocar por código estável.

## Capturas de tela
Golden test em scratchpad (`shots_test.dart`): carrega fontes de `assets/fonts` + MaterialIcons de
`.toolchain/bin/cache/artifacts/material_fonts`, `--update-goldens`, view 1080×2340 @2.625.

## Cuidados
- Ao fim de cada lote, procurar `flutter_tester` órfão (worker morto deixa teste travado comendo 1 núcleo):
  processos com cwd em `~/.local/state/agy-delegate/worktrees/*(deleted)`.
- Workers: orçamento de tempo no brief (sem suíte inteira), máx. 2 em paralelo.
