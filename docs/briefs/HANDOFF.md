# Handoff — 2026-11-16 (tarde)

Receita de workers: `docs/briefs/RECEITA.md`. Lacunas e lotes: `docs/AUDITORIA-F1-F3.md`.

## Feito hoje (main, sem push)
- Passo 2: todas as telas ligadas ao banco drift; app abre vazio + onboarding cria turma.
- Ícone do app (adaptive icon), varredura de textos fixos (A e B), helper de teste `test/helpers/screen.dart`,
  gate com timeout/concurrency, auditoria F1–F3.

## Em andamento (`agy-delegate list`)
| id | lote | gate |
|---|---|---|
| volei-presets1 | presets de regras no domínio (`lib/core/match`) | `just gate-mod match` |
| volei-l1-abas | abas Turma/Jogo abrem telas reais + hub de Jogo | gate-feature game_hub turma + app_test |
| volei-l3-elo | Elo e jogos atualizados ao finalizar partida | gate-feature match_admin |

## Próximos (da auditoria), depois destes
- Lote 2: compartilhar no WhatsApp (texto formatado; core puro + botões em turma/draw/fila).
- Lote 4b: UI de escolha de preset antes do jogo (depende de presets1).
- Lote 5: stats/confrontos calculados dos eventos reais (hoje usam números fixos).
- Lote 6: lista de jogadores com busca e exclusão.
- Lote 7: biblioteca ≥ 30 drills. Lote 8: wakelock + sons.

## Integração
Aplicar um por vez; ARB = união de chaves (script em scratchpad `merge_arb.py`; se clash, a versão do
grupo dono da chave vence) + `.toolchain/bin/flutter gen-l10n`; `just gate` completo antes do commit.
