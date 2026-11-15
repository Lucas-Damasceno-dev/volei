# Plano — App de Vôlei (nome provisório: `volei`)

## Visão
App Flutter (Android primeiro), local-first, para **pelada, atleta, scout e técnico**:
times equilibrados, rotação visual, scout ao vivo, estatísticas, treinos e simulações.
Objetivo: portfólio + uso próprio. PT-BR + EN desde o início.

## Decisões fechadas
| Tema | Decisão |
|---|---|
| Stack | Flutter (Dart), Android primeiro; iOS/Web depois |
| Modalidades | Presets 6x6 / 4x4 / 2x2 (regras oficiais) + **custom** (N jogadores, sets, pontos, rotação on/off, líbero on/off) |
| Dados | Local-first (drift/SQLite) + sync opcional **Supabase** (auth, Postgres, realtime) |
| Rating | Manual por fundamento + ajuste por scout; **Elo por resultado** gera recomendações de rebalanceamento |
| Scout | Dois níveis: rápido (ponto/erro por jogador) e completo (fundamento + qualidade `# + ! - =`) |
| 3D | Adiado (fase 5). Antes: diagramas 2D animados (Rive/Lottie) e vídeo |
| i18n | ARB (`flutter_localizations`), pt-BR + en |
| Local | `portfolio/mobile/volei/` (repo Git próprio) |

## Arquitetura
```
lib/
  core/        # domínio PURO em Dart, sem Flutter — regras, rotação, rating, simulação
  data/        # drift (tabelas, DAOs), repositórios, outbox de sync Supabase
  features/    # players, teams, match, scout, stats, training, board, simulator
  l10n/        # app_pt.arb, app_en.arb
test/core/     # testes unitários do domínio (alvo principal de delegação)
```
- Estado: Riverpod · Rotas: go_router · Modelos: freezed + json_serializable
- Sync: tabela `outbox` local → push p/ Supabase; pull por `updated_at`; last-write-wins por campo
  (scout é append-only, então conflitos são raros).
- `core/` sem dependência de Flutter → `dart test` rápido, ideal para gate do agy.

## Modelo de domínio (núcleo)
- `Player` (nome, posição preferida, notas manuais 1–5 por fundamento: saque, recepção, levantamento, ataque, bloqueio, defesa; `elo`)
- `Team`, `Squad` (time fixo) vs `PickupSession` (pelada: lista de presentes → times sorteados)
- `RuleSet` (preset ou custom: jogadores em quadra, sets, pontos/set, tie-break, rotação, líbero, substituições)
- `Match` → `Set` → `Rally` → `Touch` (jogador, fundamento, qualidade, zona opcional)
- `Lineup` + `RotationState` (posições 1..N, sistema 5-1/6-2/4-2, líbero)

## Rating e equilíbrio
1. **Força por fundamento** = média ponderada `manual` ⊕ `scout`: peso do scout cresce com o nº de ações
   (`w = n / (n + k)`, k≈30). Assim, quem tem pouco scout fica perto da nota manual.
2. **Sorteio**: minimiza `|força(A) − força(B)|` + penalidade de cobertura de posição (ex.: cada time precisa de um levantador).
   Algoritmo: guloso (snake draft) + busca local por trocas (2-opt), determinístico com seed.
3. **Elo** (por jogador, atualizado pelo resultado do time, K adaptativo) → prob. de vitória prevista.
4. **Anti-hegemonia**: se um time ganha ≥ X seguidas, ou a prob. prevista sai de [40%, 60%],
   o app **sugere** 1–2 trocas que trazem a previsão para perto de 50% (o usuário aceita ou ignora).

## Fases
**F0 — Fundação (infra):** `flake.nix` (Flutter + Android SDK), `justfile` (`gate` = `dart format --set-exit-if-changed` + `flutter analyze` + `flutter test`), `.gitignore`, CI GitHub Actions, i18n, tema, drift, navegação.

**F1 — Jogadores, times, rotação:** CRUD de jogadores e notas · sorteio equilibrado · presets/custom de regras · quadra interativa (arrastar, sistemas 5-1/6-2/4-2, líbero, validação de sobreposição) · simulador de rotação (as N rotações, destaque das fracas).

**F2 — Partida e scout:** placar com rotação automática no side-out · scout rápido/completo · desfazer · stats (eficiência por fundamento/jogador/rotação, side-out %, break %) · Elo + recomendações de rebalanceamento · histórico/evolução com gráficos (fl_chart).

**F3 — Treinos:** biblioteca de drills (fundamento, nível, duração, miniatura do diagrama) · planejador de sessão com timer · presença · sugestão de drills a partir das piores stats.
**Editor de exercício** (CustomPainter + gestos): quadra (meia/inteira) com itens arrastáveis — cone, barreira, escada, alvo, bola, carrinho, atleta A/B, técnico; ferramentas Item/Mover/Corrida/Bola/Apagar; exercício = sequência de **passos**, cada passo com deslocamentos de atletas e trajetória da bola; reprodução animada (tela de execução usa o mesmo modelo). Modelo: `Drill { items[], steps[{name, note, moves[{itemId, kind: run|ball, to}]}] }` serializado em JSON.

**F4 — Simulações e sync:** prancheta tática animada (keyframes de posições) · simulador de partida Monte Carlo (prob. de side-out/break por rotação a partir das stats) · login + sync Supabase · scout multi-dispositivo.

**F5 — 3D:** demonstrações 3D (glTF + flutter_scene/model_viewer) de aquecimento, alongamento e gestos (passada, manchete).

## Estratégia com agy-delegate
- **Você (Claude) faz:** arquitetura, interfaces do `core/`, **testes primeiro**, UX da quadra/scout, revisão.
- **agy faz:** implementar `core/` contra testes protegidos (`--protect test/`), DAOs drift, telas CRUD seguindo
  uma tela-exemplo, ARB/traduções, seed da biblioteca de drills, testes de widget.
- Gate: `just gate` (sem `nix develop` por worktree); `--link .dart_tool` quando possível.
- Pré-requisito: o repo precisa ter commit (o worker não vê mudanças não commitadas).

## Pendências
- Nome final do app.
- Instalar Flutter/Android SDK (via flake) — hoje **não instalado** no host.
- Subir o daemon `agy-hub` (estava offline no smoke test).
