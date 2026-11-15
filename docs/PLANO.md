# Plano — App de Vôlei (nome provisório: `volei`)

## Visão
App Flutter (Android primeiro), local-first, para **pelada, atleta, scout e técnico**:
times equilibrados, rotação visual, scout ao vivo, estatísticas, treinos e simulações.
Objetivo: portfólio + uso próprio. PT-BR + EN desde o início.

## Decisões fechadas
| Tema | Decisão |
|---|---|
| Stack | Flutter (Dart), Android primeiro; iOS/Web depois |
| Modalidades | Presets 6x6 / 4x4 / 2x2 (regras oficiais) + **custom** (N jogadores, sets, pontos, rotação on/off, líbero on/off, posições exigidas) |
| Dados | Local-first (drift/SQLite) + sync opcional **Supabase** (auth, Postgres, realtime) |
| Rating | Manual por fundamento + ajuste por scout; **Elo por resultado** gera recomendações de rebalanceamento |
| Scout | Dois níveis: rápido (ponto/erro por jogador) e completo (rali como sequência de toques, qualidade `# + ! - =`) |
| Pelada | Fila **"quem ganha fica"** + **regra das 2 vitórias** (ver abaixo) |
| Placar | **Log de eventos** — tudo é desfazível/editável; pausa, substituição e encerramento com opções |
| Tema | **Night** (escuro, padrão) + **Modo Sol** (claro de alto contraste), alternável no placar |
| Toque | Alvos ≥ **48dp**; wakelock em jogo/treino; avisos sonoros/vibração |
| 3D | Adiado (fase 5). Antes: diagramas 2D animados |
| i18n | ARB (`flutter_localizations`), pt-BR + en |
| Local | `portfolio/mobile/volei/` (repo Git próprio) |

## Arquitetura
```
lib/
  core/        # domínio PURO em Dart, sem Flutter — regras, rotação, rating, fila, simulação
  data/        # drift (tabelas, DAOs), repositórios, sync Supabase
  features/    # players, teams, queue, match, scout, stats, training, drill_editor, simulator
  l10n/        # app_pt.arb, app_en.arb
test/core/     # testes unitários do domínio (alvo principal de delegação)
```
- Estado: Riverpod · Rotas: go_router · Persistência: drift (único code-gen obrigatório).
  No `core/`, preferir classes imutáveis + records/pattern matching do Dart 3; `freezed` só se pagar o custo.
- **Partida = event sourcing**: eventos append-only (`RallyStarted`, `Touch`, `Point`, `Undo`, `Correction`,
  `ScoreAdjust`, `Substitution`, `Pause/Resume`, `MatchEnded`) com `(deviceId, seq)`; placar, rotação e stats
  são **projeções** recalculadas do log. Cada toque é gravado no SQLite na hora (sobrevive ao Android matar o app).
- Sync: eventos de partida sobem como log (um aparelho "dono" por partida; outros enviam toques para ele).
  Entidades mutáveis (jogadores, treinos) usam last-write-wins por campo + `updated_at`.
- `core/` sem dependência de Flutter → `dart test` rápido, ideal para gate do agy.

## Modelo de domínio (núcleo)
- `Player` (nome, posição preferida, notas manuais 1–5 por fundamento: saque, recepção, levantamento, ataque, bloqueio, defesa; `elo`)
- `Team`, `Squad` (time fixo) vs `PickupSession` (pelada: presentes → times → **fila**)
- `RuleSet` (preset ou custom: jogadores em quadra, sets, pontos/set, tie-break, rotação, líbero, substituições/set, posições exigidas)
- `Match` → `Set` → `Rally` → `Touch` (jogador, fundamento, qualidade, zona opcional) — tudo derivado do log de eventos
- `Lineup` + `RotationState` (posições 1..N, sistema 5-1/6-2/4-2, líbero; formação de recepção **por rotação**)

## Regras da pelada — fila "quem ganha fica" + regra das 2 vitórias
- Normal: vencedor fica, perdedor vai para o fim da fila, entra o primeiro da fila.
- **Regra das 2 vitórias**: ao vencer a 2ª seguida, o time campeão **descansa** e o perdedor vai para o fim da fila;
  os **2 primeiros da fila** jogam entre si; o vencedor desse jogo enfrenta o campeão.
- A sequência do campeão **zera ao voltar** (precisa de mais 2 vitórias para descansar de novo).
- Se o desafiante vencer o campeão e chegar a 2 seguidas, a regra dispara de novo (campeão vai pro fim da fila).
- Precisa de ≥ 2 times na fila; com menos, vale só "quem ganha fica".
- Configurável: nº de vitórias para descanso (padrão 2), pontos por jogo, limite de tempo.
- Anti-hegemonia (Elo) atua na **formação dos times da fila**, não desmonta quem está em quadra.

## Pelada social
- **Turma**: grupo com admin(s), convite por link/QR, pelada **recorrente** (ex.: toda quinta 19h30) que abre a lista X horas antes.
- **Presença com vagas**: limite de vagas, **lista de espera com promoção automática** quando alguém desiste, prioridade mensalista > avulso,
  **check-in por QR** no ginásio (presença real ≠ confirmação), lembrete push, cancelamento (chuva/quadra) com aviso a todos.
- **Confiabilidade**: índice de quem confirma e falta ("furão"), visível só para admins; pode virar critério de prioridade.
- **Financeiro**: rateio por pessoa, mensalistas × diaristas, quem pagou, QR **Pix** (copia-e-cola), caixa da turma (bola, rede) com prestação de contas.
- **Sorteio transparente**: animação do sorteio ao vivo + seed visível ("ninguém armou"); modo alternativo **capitães escolhem** (draft alternado com timer).
- **Compartilhar no WhatsApp**: card (imagem) do sorteio, da fila e do resultado; texto pronto da lista de presença.
- **MVP e reconhecimento**: votação de MVP pós-jogo, **ranking da temporada**, **conquistas** (sequências, "muralha", 100% presença),
  **resenha semanal** automática (quem mais venceu, maior sequência, MVP) para postar no grupo.
- **Química de duplas**: % de vitórias juntos; o sorteio pode separar "panelinhas" (opção).
- **Avaliação entre pares** (anônima, moderada): calibra as notas manuais e reduz o viés do admin.
- **Mural da turma**: resultados, fotos, recordes, aniversários; enquete de data/horário.
- Dependência: link de presença, check-in, Pix compartilhado e mural exigem **nuvem** (Supabase). Offline (F1/F2): turma local,
  recorrência, presença marcada pelo admin, rateio, sorteio transparente, cards de compartilhamento, MVP/ranking/conquistas.

## Placar — correções e interrupções
- **Desfazer** (último evento) sempre visível no placar.
- **Histórico do set**: lista de ralis; qualquer rali pode ser **removido ou editado** (quem pontuou, autor, fundamento);
  placar, saque e rotação são recalculados a partir do log.
- **Ajustar placar** (+/− por time): gera `ScoreAdjust` com motivo; não cria estatística.
- **Pausar/Retomar**: congela relógio; a partida fica salva e pode ser retomada depois (inclusive após fechar o app).
- **Substituição / troca de jogadores** no meio do jogo: evento com entra/sai; stats e Elo creditados por ralis jogados.
- **Encerrar** com 3 opções: finalizar com placar atual (conta), salvar para continuar depois, anular (não conta para Elo/stats).

## Rating e equilíbrio
1. **Força por fundamento** = `manual` ⊕ `scout` com `w = n / (n + k_f)`, **k por fundamento** (ex.: recepção 60, ataque 40,
   bloqueio 15). Nota do scout vem de **eficiência** (positivas − erros) normalizada por fundamento/posição, não de média linear `# … =`.
2. **Sorteio**: minimiza `|força(A) − força(B)|` + penalidade de cobertura; **levantador tem prioridade máxima**;
   posições exigidas vêm do `RuleSet` (pelada padrão: só levantador). Guloso (snake) + 2-opt, determinístico com seed.
3. **Elo** (por jogador, resultado do time) com K reduzido quando há poucos jogos; K modulado por eficiência quando houver scout.
4. **Anti-hegemonia**: ver regra da fila; sugere trocas na formação dos próximos times.

## Fases
**F0 — Fundação (infra):** ✅ flake, justfile/gate, i18n. Falta: tema Night + Sol, drift, navegação, CI.

**F1 — Jogadores, times, rotação:** CRUD de jogadores e notas · **turma + pelada recorrente + presença com vagas/espera (local)** · sorteio equilibrado **transparente** (+ modo capitães) · cards de compartilhamento (WhatsApp) · **fila da pelada com a regra das 2 vitórias** · presets/custom de regras · quadra interativa (sistemas 5-1/6-2/4-2, líbero entra só no fundo e **não saca**, sobreposição FIVB 7.4, recepção por rotação) · simulador de rotação.

**F2 — Partida e scout:** log de eventos · placar com rotação automática no side-out · scout rápido + **scout em fluxo de rali** (próximo fundamento sugerido; 2 toques por ação; botões diretos ponto/erro adversário) · histórico editável, ajuste, pausa, substituição, encerramento · stats (eficiência, side-out %, break %; radar por posição) · Elo + rebalanceamento · wakelock + sons · botão **erro nosso** com tipo (rede, invasão, saque/ataque fora, dois toques, condução, rotação) · **MVP, ranking da temporada, conquistas, resenha semanal, química de duplas** · **rateio/financeiro** (local).

**F3 — Treinos:** biblioteca de drills **pré-instalada** (≥ 30 exercícios) · planejador de sessão com timer e avisos sonoros · presença · sugestão de drills a partir das piores stats.
**Editor de exercício** (CustomPainter + gestos, `InteractiveViewer` p/ zoom/pan): quadra (meia/inteira) com itens — cone, barreira, escada, alvo, bola, carrinho, atleta A/B, técnico; ferramentas Item/Mover/Corrida/Bola/Apagar; **ímã** (grade de 0,5 m), alvo de toque ≥ 48dp; exercício = **passos**, cada um com movimentos de atletas e da bola (bola em **arco**, com altura), **atraso** relativo no passo, **orientação** do atleta e **filas de rodízio**; reprodução animada; exportar PNG/PDF; melhor em tablet/horizontal.
Modelo: `Drill { items[], steps[{name, note, moves[{itemId, kind: run|ball, to, delayMs, apex?, facing?}]}], rotations[] }` em JSON.

**F4 — Simulações e sync:** prancheta tática animada · simulador Monte Carlo **com intervalo de confiança** e aviso de amostra pequena · login + sync Supabase · scout multi-dispositivo · **turma online**: convite e presença por link, check-in QR, lembretes push, Pix compartilhado, mural, avaliação entre pares.
**Regras** (tela de consulta, transversal — pode entrar já na F1): capítulos FIVB quadra + praia em linguagem própria, busca, quiz, link para o texto oficial; **conferir os resumos com o texto oficial antes de publicar**.

**F5 — 3D:** demonstrações 3D (glTF + flutter_scene/model_viewer) de aquecimento, alongamento e gestos.

## Revisão externa
`docs/review/agy-review.md` (agy, 15/11/2026). Aceito: fila, 4-2, líbero no saque, scout por rali, alvos 48dp,
wakelock/sons, k por fundamento, eficiência, posições configuráveis, event sourcing, melhorias do editor, radar por posição,
Monte Carlo com incerteza, Modo Sol. Rejeitado (verificado): "sobreposição cria restrições extras" (o código compara só pares
adjacentes + frente/fundo), "contraste reprova WCAG" (7,5:1 e 6,6:1), "cortar o editor" (decisão de produto: fica).

## Estratégia com agy-delegate
- **Claude faz:** arquitetura, interfaces do `core/`, **testes primeiro**, UX da quadra/scout, revisão.
- **agy faz:** implementar `core/` contra testes protegidos (`--protect test/`), DAOs drift, telas seguindo
  `docs/design/`, ARB/traduções, seed da biblioteca de drills, testes de widget.
- Receita: `agy-delegate start ... --link .toolchain --setup "just deps" --test "just gate"` (rodar dentro do repo).
- Pré-requisito: o repo precisa ter commit (o worker não vê mudanças não commitadas).

## Pendências
- Nome final do app.
- `agy-hub-daemon` não sobe no login (habilitar no home-manager).
