# Handoff — 2026-11-18

Receita de workers: `docs/briefs/RECEITA.md` (agora com regra de design v2). Lacunas: `docs/AUDITORIA-F1-F3.md`.

## Feito em 2026-11-18 (noite) — temporada, conquistas e notificações
- **Correção:** eficiência de ataque da Início agora usa `effectiveRallies` (ignorava desfazer/remoção). `MatchScore.leader` (vencedor ou quem lidera em sets/pontos).
- **Temporada** (`lib/core/season/season.dart`, `lib/features/season/`, rota `/stats/temporada`, banner na Stats): ranking por Elo + vitórias/MVPs (partidas com resultado do ano; linhas sem data contam) e 8 conquistas (`AchievementId`, SVG em `assets/badges/<asset>.svg`): estreia, MVP, 3 vitórias seguidas, 5 aces, 5 bloqueios, 20 recepções/defesas `#`, 5 vitórias com o mesmo parceiro, 10 presenças no ano (`AttendanceRepository.watchConfirmedCountsInYear`).
- **Notificações** (schema **v4**: tabela `app_notifications`): feed persistido (`NotificationRepository`, ids determinísticos `<kind>:<ref>`). Produtores: `MatchAdminNotifier.endMatch` (resultado + MVP), `TurmaController` (saída da espera, se ligado em Configurações), `reminderSyncProvider` (observado no `MainApp`: lista abriu + aviso 2 h antes, linhas com `createdAt` futuro ficam ocultas até o horário). Sistema: `flutter_local_notifications` 23 via `LocalNotifier` (`NoopLocalNotifier` nos testes).
- **Android:** desugaring + receivers no manifest; `compileSdk = 37` (o plugin e androidx.core 1.19 exigem) e `platformVersions` do flake com `"37"`. AGP 9.1.0 só avisa (recomenda ≤ 36). `just apk-debug` ok.
- **Riverpod 3:** provider sem ouvinte fica pausado — em teste com `ProviderContainer`, faça `container.listen` antes de `read(...future)`.
- Gate: **494 testes ok**.

## Feito em 2026-11-18 (tarde) — MVP pós-jogo
- `lib/core/mvp/mvp.dart` (`electMvp`): pontua toques de scout (`#` ataque/saque/bloqueio +3, `#` demais +1, `+` +0,5, `=` −2), +2 para o time vencedor, desempate determinístico. Card **Último jogo** da Início mostra `MVP · nome · N pontos`.
- `effectiveRallies` público em `core/match` (undo/remoção/correção preservando toques); `StatsNotifier` passou a usá-lo no lugar da cópia privada.
- Gate: **476 testes ok**.

## Feito em 2026-11-18 (evolução, correções e consolidação F1–F3)
- **Schema v3 & isolamento de sessão (`AppDatabase`):** coluna `matches.session_id` + migração `from < 3` e `just gen`. `PeladaController.startNextMatch()` grava `sessionId`; `queueProvider` e `PeladaController.recordResult()` isolam histórico e fila por `sessionId` (com fallback apenas para linhas legadas `sessionId == null`).
- **Domínio puro (`core/draw`, `core/match`):** `_Lcg.nextUint32()` em `lib/core/draw/draw.dart` convertido para multiplicação 16-bit web-safe (≤ 53 bits, exato mod 2³², validado contra `BigInt`); `MatchStatus` canônico centralizado em `lib/core/match/match.dart`; `RallyTouchRecord` adicionado a `RallyWon.touches` e persistido em JSON pelo `MatchEventRepository`.
- **Analytics reais no SQLite (Lote 5 + Home):** `StatsNotifier` (`lib/features/stats/`) calcula winRate, side-out %, break %, pts/set, eficiência de ataque, zonas/radar de scout e curva por partida a partir de `match_events` (preservando fallback do protótipo quando não há eventos), com seletor de atleta na `StatsScreen`. `ConfrontosNotifier` agrega confrontos diretos entre times e química de duplas/rivais a partir dos elencos e ralis gravados. `HomeScreen` exibe eficiência de ataque (`homeAttackEfficiencyProvider`) e treinos salvos (`homeWorkoutsCountProvider`) reais.
- **Gestão completa de elenco (Lote 6):** `PlayerRepository.deletePlayer` limpa `attendance` na mesma transação; `PlayerNotifier` ganha `createNewPlayer`/`deletePlayerById`; `PlayerRosterSheet` em `lib/features/player/player_roster_sheet.dart` traz busca em tempo real, filtros (Todos/Membros/Convidados), cadastro inline e exclusão em 2 toques.
- **Sinais em quadra (Lote 8b) e Exportação PNG (Lote 9):** `lib/ui/court_cues.dart` (`CourtCues`/`PlatformCourtCues`/`courtCuesProvider`) integrado ao `ScoutNotifier` e `DrillPlayerNotifier`, controlado por `courtSoundsEnabled` em `SettingsScreen`. `FileSharer`/`fileSharerProvider` em `lib/ui/share.dart` e `renderDrillStepToPng` em `lib/features/drill_editor/drill_png_exporter.dart` habilitam exportação PNG da prancheta.
- **Higiene i18n:** removidas 38 chaves ARB mortas e adicionadas 16 novas chaves com paridade PT/EN (`l10n_parity_test.dart`).
- **Gate:** `just svg-gate` (35 SVGs ok) e `just gate` (`dart format`, `flutter analyze`, **470 testes ok**, 0 órfãos `flutter_tester`).

## Feito em 2026-11-17 (noite) — 3 workers carbon (Ultra agy-2/5/8)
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

## Riscos conhecidos / Pendências remanescentes
- Linhas antigas de `matches` criadas antes do schema v3 (`session_id == null`) usam fallback por `homeTeamId` no histórico da Fila.
- Sem backend remoto ainda (F4 Supabase: login + presença distribuída e envio da fila de `Feedbacks`).

## Próximos (ordem combinada)
1. `just apk-debug` e teste real no celular (turma, ~14 confirmados, sortear, 2–3 jogos, fila, compartilhar, exportar prancheta PNG).
2. F4 (nuvem): autenticação e presença online no Supabase (Lote 10) + envio da fila de feedbacks.
3. Persistir Configurações (hoje em memória) — os interruptores de notificação voltam ao padrão ao reiniciar.
4. Melhorias opcionais F2/F3: sensor shake-to-feedback e contagem de toques no solo por áudio/voz.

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
