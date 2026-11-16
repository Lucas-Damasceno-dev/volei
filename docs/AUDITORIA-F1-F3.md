# Auditoria F1–F3 — O que falta para fechar as Fases 1 a 3

**Data:** 16 de novembro de 2026  
**Status do Repositório:** Worktree de auditoria (`volei-audit1`)  
**Base de Comparação:** `docs/PLANO.md` (Fases F1, F2 e F3; seções *Regras da pelada*, *Pelada social*, *Feedback*, *Placar — correções e interrupções*, *Rating e equilíbrio*) contra o código em `lib/`, `test/` e schemas do Drift em `lib/data/database/`.

---

## 1. Auditoria Detalhada por Fase

### Fase F1 — Jogadores, times, rotação

| Item do Plano | Status | Evidência (Arquivo & Símbolo) | Falta / Observação |
|---|:---:|---|---|
| **CRUD de jogadores e notas** | **Parcial** | `lib/data/repositories/player_repository.dart` (`PlayerRepository`), `lib/features/player/player_screen.dart` (`PlayerScreen`), `lib/features/player/player_controller.dart` (`PlayerNotifier`), `test/features/player/player_screen_test.dart` | Repositório possui CRUD completo no Drift (`createPlayer`, `getPlayer`, `updatePlayer`, `deletePlayer`, `getAllPlayers`). A `PlayerScreen` edita apenas o jogador ativo/individual (nome, notas 1–5, posição, mão, flag convidado). Falta tela de listagem geral com busca/filtro e botão/fluxo de exclusão de atletas na UI. |
| **Turma + pelada recorrente + presença com vagas/espera (no aparelho do admin)** | **Feito** | `lib/core/turma/turma.dart` (`Recurrence`, `Roster`, `confirmPresence`, `withdraw`, `releaseFixedReserve`, `nextDates`), `lib/data/repositories/turma_repository.dart` (`TurmaRepository`), `lib/data/repositories/attendance_repository.dart` (`AttendanceRepository`), `lib/features/turma/turma_screen.dart` (`TurmaScreen`), `lib/features/turma/turma_provider.dart` (`TurmaController`), `lib/features/turma_setup/turma_setup_screen.dart` (`TurmaSetupScreen`), `test/core/turma/turma_test.dart`, `test/features/turma/turma_screen_test.dart` | Totalmente funcional localmente no aparelho do admin: geração de datas semanais, controle de vagas, reserva de fixos com expiração por prazo, lista de espera com promoção automática ao desistir e cancelamento de ocorrências (chuva/feriado). |
| **Sorteio equilibrado transparente + capitães/levantadores escolhem** | **Feito** | `lib/core/draw/draw.dart` (`drawTeams`, `captainsDraftOrder`, `_Lcg`, `DrawPlayer`, `DrawResult`), `lib/features/draw/draw_screen.dart` (`DrawScreen`), `lib/features/draw/draw_controller.dart` (`DrawNotifier`), `test/core/draw/draw_test.dart`, `test/features/draw/draw_screen_test.dart` | Totalmente funcional: PRNG LCG determinístico com código seed visível, revelação animada gradual, prioridade estrita para levantadores, modo alternativo capitães com ordem em cobra (A-B-B-A), timer e auto-pick da melhor nota. |
| **Cards de compartilhamento (WhatsApp)** | **Ausente** | Não encontrado em `lib/` (nenhum módulo de exportação ou dependência de compartilhamento em `pubspec.yaml`) | Falta gerador de imagem/card ou texto formatado da escalação/pelada e disparo de compartilhamento nativo para WhatsApp. |
| **Onboarding** | **Feito** | `lib/features/onboarding/onboarding_screen.dart` (`OnboardingScreen`), `lib/features/onboarding/onboarding_controller.dart` (`OnboardingNotifier`), `test/features/onboarding/onboarding_screen_test.dart` | Fluxo completo de boas-vindas (passo 0), escolha de modo criar turma ou entrar com código (passo 1), permissões (passo 2) e integração com criação de turma. |
| **Perfil / convidado** | **Feito** | `lib/features/player/player_screen.dart` (`PlayerScreen`), `lib/features/turma/turma_provider.dart` (`addGuest`), `lib/data/database/app_database.dart` (`Players.convidado`), `test/features/player/player_screen_test.dart` | Admin cadastra convidados sem o app, que entram no sorteio, fila e scout. (Herança de histórico por convite ao instalar depende do sync na nuvem em F4). |
| **Configurações e privacidade** | **Feito** | `lib/features/settings/settings_screen.dart` (`SettingsScreen`), `lib/features/settings/settings_controller.dart` (`SettingsNotifier`), `test/features/settings/settings_screen_test.dart` | Temas Night/Sol, idioma, visibilidade de notas/Elo (só admins / próprio / todos), exportar dados e exclusão de conta e de dados locais (LGPD) em 2 toques sem modal. |
| **Notificações** | **Parcial** | `lib/features/notifications/notifications_screen.dart` (`NotificationsScreen`), `lib/features/notifications/notifications_provider.dart`, `test/features/notifications/notifications_screen_test.dart` | Tela visual completa com filtros por categoria e marcar como lida, mas consome fixtures estáticas em memória sem persistência no banco nem alarmes/push nativos do SO. |
| **Estados vazios / offline** | **Feito** | `lib/ui/widgets.dart` (`EmptyState`), telas com estado vazio útil (`HomeScreen`, `DrawScreen`, `PlayerScreen`, `StatsScreen`, `ConfrontosScreen`, `MatchAdminScreen`), persistência 100% offline em SQLite (`AppDatabase`) | App é local-first por padrão, com estados vazios em todas as telas principais sem turmas, partidas ou atletas. |
| **Tela de Regras (capítulos FIVB quadra + praia, busca, quiz, link oficial)** | **Feito** | `lib/features/rules/rules_screen.dart` (`RulesScreen`), `lib/features/rules/content.dart`, `lib/features/rules/rules_provider.dart`, `test/features/rules/rules_screen_test.dart`, `test/features/rules/rules_provider_test.dart` | Contém regras completas FIVB quadra e praia, busca instantânea sem acentos, quiz interativo com resposta e pontuação, link externo oficial da FIVB e contador de lidos. |
| **Feedback (fila local; envio quando a nuvem chegar na F2)** | **Parcial** | `lib/data/repositories/feedback_repository.dart` (`FeedbackRepository`), `lib/features/feedback/feedback_screen.dart` (`FeedbackScreen`), `lib/features/feedback/feedback_controller.dart` (`FeedbackNotifier`), `test/data/feedback_repository_test.dart`, `test/features/feedback/feedback_screen_test.dart` | Tela, fila local no Drift (`Feedbacks`), tipos (bug/sugestão/elogio), anexos de áudio e imagem (simulados) e contexto do aparelho prontos. Falta sensor global de sacudir (shake-to-feedback) e envio para o backend Supabase. |
| **Fila da pelada com a regra das 2 vitórias** | **Feito** | `lib/core/queue/queue.dart` (`startQueue`, `recordWin`, `QueueState`, `winsToRest`), `lib/features/queue/queue_screen.dart` (`QueueScreen`), `lib/features/queue/queue_provider.dart` (`QueueNotifier`), `test/core/queue/queue_test.dart`, `test/features/queue/queue_screen_test.dart` | Totalmente implementado: fila 'quem ganha fica', descanso automático do campeão na 2ª vitória seguida, confronto dos 2 primeiros da fila, zeramento da sequência ao voltar e tag visual DESCANSA. |
| **Presets / custom de regras** | **Parcial** | `lib/core/match/match.dart` (`MatchRules`: `setsToWin`, `pointsPerSet`, `tieBreakPoints`, `minLead`), `lib/data/database/app_database.dart` (`Matches.regras`) | `MatchRules` define parâmetros numéricos básicos de sets e pontos. Falta suporte explícito aos presets 6x6, 4x4, 2x2, regras customizadas (número de atletas, líbero on/off, rotação on/off) e tela/modal para seleção pré-jogo. |
| **Quadra interativa (sistemas 5-1/6-2/4-2, líbero entra só no fundo e não saca, sobreposição FIVB 7.4, recepção por rotação)** | **Feito** | `lib/core/rotation/rotation.dart` (`rotateClockwise`, `checkOverlaps`, `liberoReplacement`, `validateLiberoRestrictions`), `lib/features/rotation/rotation_screen.dart` (`RotationScreen`), `lib/features/rotation/court_painter.dart` (`CourtPainter`), `lib/features/rotation/trails_painter.dart` (`TrailsPainter`), `test/core/rotation/rotation_test.dart`, `test/features/rotation/rotation_screen_test.dart` | Implementa regras oficiais completas: sistemas 5-1, 6-2 e 4-2, líbero só no fundo sem sacar (substituído pelo central na zona 1 no saque), checagem geométrica estrita da regra FIVB 7.4 e formação de recepção em W com trilhas tracejadas de infiltração. |
| **Simulador de rotação** | **Feito** | `lib/features/rotation/rotation_screen.dart` (seletor R1..R6, alternância saque/recepção, avanço dinâmico e explicação tática) | Integrado na `RotationScreen`: permite navegar por todas as rotações simulando o comportamento posicional dos atletas e visualizando as faltas de posição instantaneamente. |

---

### Fase F2 — Partida e scout

| Item do Plano | Status | Evidência (Arquivo & Símbolo) | Falta / Observação |
|---|:---:|---|---|
| **Log de eventos (append-only: RallyWon, Point, Touch, Undo, Correction, ScoreAdjust, etc.)** | **Feito** | `lib/core/match/match.dart` (`MatchEvent`, `RallyWon`, `RallyCorrected`, `RallyRemoved`, `ScoreAdjusted`, `UndoLast`, `projectMatch`), `lib/data/database/app_database.dart` (`MatchEvents`), `lib/data/repositories/match_event_repository.dart` (`MatchEventRepository`), `test/core/match/match_test.dart`, `test/data/match_event_repository_test.dart` | Event sourcing funcional: o placar, rotações e vencedores de sets são recalculados do zero projetando o log de eventos do Drift. Suporta desfazer, remoção e correção de ralis passados. |
| **Placar com rotação automática no side-out** | **Feito** | `lib/core/match/match.dart` (`projectMatch`), `lib/features/scout/scout_screen.dart` (`ScoutScreen`), `lib/features/scout/scout_provider.dart` (`ScoutNotifier`), `test/core/match/match_test.dart`, `test/features/scout/scout_provider_test.dart` | Quando o time receptor vence o rali (side-out), o placar é atualizado, a posse do saque alterna e os jogadores giram no sentido horário (zona 2 vai para 1, 1 para 6). |
| **Scout rápido + scout em fluxo de rali** | **Feito** | `lib/features/scout/scout_screen.dart` (`ScoutScreen`), `lib/features/scout/scout_provider.dart` (`ScoutNotifier`, `setMode`), `lib/features/scout/scout_state.dart` (`ScoutMode.quick` vs `rally`), `test/features/scout/scout_screen_test.dart`, `test/features/scout/scout_provider_test.dart` | Alternância em tempo real entre modo Rápido (botões diretos Ponto Nosso / Erro Adversário) e fluxo de Rali com fundamentos sugeridos (saque → recepção → levantamento → ataque), qualidades (#, +, !, -, =) e 2 toques por ação. |
| **Histórico editável, ajuste, pausa, substituição, encerramento** | **Feito** | `lib/features/match_admin/match_admin_screen.dart` (`MatchAdminScreen`), `lib/features/match_admin/match_admin_controller.dart` (`MatchAdminController`), `test/features/match_admin/match_admin_screen_test.dart` | Totalmente implementado: botão DESFAZER sempre visível, histórico com correção de vencedor e remoção de rali, ajuste manual de pontos (+/- com motivo), pausar/retomar jogo, painel de substituição de atletas e 3 opções de encerramento (finalizar com placar atual, salvar para continuar depois, anular). |
| **Stats (eficiência, side-out %, break %; radar por posição)** | **Parcial** | `lib/features/stats/stats_screen.dart` (`StatsScreen`), `lib/features/stats/stats_painters.dart` (`RadarChartPainter`, `AttackEfficiencyPainter`), `lib/features/stats/stats_provider.dart` (`StatsNotifier`), `test/features/stats/stats_screen_test.dart` | UI, gráficos de radar e curvas de eficiência prontos. Porém, o provedor ainda utiliza fixtures fixas (`defaultKpisByPeriod`, winrate fixo 61%, `defaultAttackZones`), sem calcular os KPIs dinamicamente a partir dos ralis de `match_events` no SQLite. |
| **Elo + rebalanceamento** | **Parcial** | `lib/core/rating/rating.dart` (`updateElo`, `teamAverageElo`, `eloExpectedScore`, `blendRating`, `scoutRating`), `lib/data/database/app_database.dart` (`Players.elo`), `test/core/rating/rating_test.dart` | A matemática pura de cálculo de Elo (K adaptativo para novatos/veteranos, conservação de Elo) e blend com notas de scout está 100% pronta e testada no core. Falta acoplar a atualização do Elo no Drift ao finalizar partidas e implementar as sugestões de trocas/anti-hegemonia na fila. |
| **Wakelock + sons** | **Ausente** | Não encontrado em `lib/` nem em `pubspec.yaml` | Falta integração com pacote de manter a tela ligada durante a partida (ex.: `wakelock_plus`) e reprodução de avisos sonoros/haptic feedback em apitos e pontuação. |
| **Botão erro nosso com tipo (rede, invasão, saque/ataque fora, dois toques, condução, rotação)** | **Feito** | `lib/features/scout/scout_screen.dart` (`_ErrorTypeSelector`), `lib/features/scout/scout_provider.dart` (`recordOurError`, `toggleErrorMenu`), `test/features/scout/scout_screen_test.dart` | Botão 'ERRO NOSSO' abre seletor com os 7 tipos oficiais de faltas/erros (rede, invasão, saque fora, ataque fora, dois toques, condução, rotação) e credita o ponto ao adversário. |
| **MVP, ranking da temporada, conquistas, química de duplas, histórico de confrontos** | **Parcial** | `lib/features/confrontos/confrontos_screen.dart` (`ConfrontosScreen`), `lib/features/confrontos/confrontos_provider.dart`, `assets/badges/`, `test/features/confrontos/confrontos_screen_test.dart` | `ConfrontosScreen` exibe abas Times e Com e contra (parceiros e rivais), mas alimentada por fixtures estáticas. Falta eleição automática de MVP pós-jogo, tela de ranking da temporada, badges/conquistas e química de duplas calculada dinamicamente. |
| **Login + presença online (Supabase mínimo: cada jogador confirma no próprio celular; resto do sync fica na F4)** | **Ausente** | Não encontrado em `lib/` nem em `pubspec.yaml` | Não há biblioteca Supabase nem tela de login/auth configurada; confirmação de presença opera exclusivamente de forma local no aparelho do admin. |

---

### Fase F3 — Treinos

| Item do Plano | Status | Evidência (Arquivo & Símbolo) | Falta / Observação |
|---|:---:|---|---|
| **Biblioteca de drills pré-instalada (≥ 30 exercícios)** | **Parcial** | `lib/features/training/fixtures.dart` (`defaultDrills`), `lib/data/repositories/drill_repository.dart` (`DrillRepository`), `test/features/training/training_screen_test.dart` | A estrutura de armazenamento e modelo existem no Drift, mas o arquivo de sementes possui apenas 8 exercícios padrão. Faltam 22 exercícios para atingir a meta contratual de ≥ 30 drills. |
| **Planejador de sessão com timer e avisos sonoros** | **Parcial** | `lib/features/training/training_screen.dart` (`TrainingScreen`), `lib/features/drill_player/drill_player_screen.dart` (`DrillPlayerScreen`), `lib/features/drill_player/drill_player_controller.dart` (`DrillPlayerNotifier`), `test/features/drill_player/drill_player_screen_test.dart` | O planejador de blocos com cálculo de tempo total, montagem da sessão e player interativo com cronômetro de relógio e séries (+1 repetição) estão prontos. Faltam avisos sonoros/áudio na troca de blocos. |
| **Presença em treinos** | **Feito** | `lib/features/training/training_screen.dart` (`_buildAttendanceTab`), `lib/features/training/training_controller.dart` (`togglePlayerAttendance`), `lib/data/database/app_database.dart` (`Attendance`), `test/features/training/training_screen_test.dart` | Aba de presença interativa com lista de chamada na tela de treinos, cálculo de frequência percentual e gravação direta na tabela de presenças do Drift. |
| **Sugestão de drills a partir das piores stats** | **Feito** | `lib/features/stats/stats_screen.dart` (`StatsScreen`), `lib/features/training/training_controller.dart` (`addScoutSuggestion`, `scoutSuggestedBlock`), `test/features/stats/stats_screen_test.dart`, `test/features/training/training_screen_test.dart` | Integrado: a tela de estatísticas exibe o banner de treino sugerido com atalho para a tela de treinos, que por sua vez permite adicionar o drill sugerido pelo scout à sessão. |
| **Treino sozinho (matriz onde × equip × objetivo × tempo, modo apartamento, recorde)** | **Parcial** | `lib/features/solo/solo_screen.dart` (`SoloScreen`), `lib/features/solo/solo_state.dart` (`SoloState`, `plan`), `lib/features/solo/solo_controller.dart` (`SoloNotifier`), `test/features/solo/solo_screen_test.dart`, `test/features/solo/solo_state_test.dart` | Matriz completa funcional: local × equipamento × objetivo × tempo (10/20/30 min) com montagem automática de aquecimento + exercícios + alongamento, modo apartamento (filtra exercícios sem impacto) e contador de repetições na parede. Falta timer com voz e contagem por som da bola via microfone. |
| **Editor de exercício (CustomPainter, itens, ferramentas, ímã, passos, JSON)** | **Parcial** | `lib/features/drill_editor/drill_editor_screen.dart` (`DrillEditorScreen`), `lib/features/drill_editor/drill_court_painter.dart` (`DrillCourtPainter`), `lib/features/drill_editor/drill_model.dart` (`Drill`, `DrillStep`, `DrillMove`), `lib/data/repositories/drill_repository.dart` (`DrillRepository`), `test/features/drill_editor/drill_editor_screen_test.dart`, `test/features/drill_editor/drill_model_test.dart` | Editor tático completo: quadra meia/inteira, 8 itens (cone, barreira, escada, alvo, bola, carrinho, atleta A/B, técnico), 5 ferramentas (Item, Mover, Corrida, Bola, Apagar), ímã com grade de 0,5 m, passos com atraso (`delayMs`), bola em arco e corrida, reprodução animada e gravação no Drift em JSON. Falta exportar PNG/PDF e zoom/pan com `InteractiveViewer`. |

---

## 2. Próximos Lotes Sugeridos

Ordenados estritamente pelo valor para a utilização real na **pelada de quinta-feira** (impacto imediato em quadra primeiro).

### Lote 1: Conectar rotas diretas de Turma e Jogo (Eliminar telas provisórias `UnderConstruction`)
- **Valor para a pelada:** Crítico. Atualmente, clicar na aba 'Turma' ou 'Jogo' na barra de navegação inferior ou no botão principal da Home abre uma tela de "Em construção", obrigando o usuário a clicar em links textuais para chegar na tela de gerenciar pelada ou marcar placar.
- **Arquivos envolvidos:** `lib/app/router.dart`, `lib/app/routes.dart`, `lib/features/home/home_screen.dart`, `test/features/home/home_screen_test.dart`, `test/app_test.dart`.
- **Critério de pronto testável:** Tocar na aba 'Turma' leva diretamente a `TurmaScreen`; tocar na aba 'Jogo' abre diretamente `ScoutScreen` (ou menu operacional direto); botão 'Montar times e começar' na Home navega direto para o fluxo da pelada. Testes de widget garantem navegação sem exibir `UnderConstruction`.

### Lote 2: Cards e texto de compartilhamento para WhatsApp
- **Valor para a pelada:** Muito alto. O organizador da pelada precisa exportar a lista de confirmados/espera, os times sorteados e o resultado final dos jogos para o grupo do WhatsApp da galera.
- **Arquivos envolvidos:** `lib/core/formatters/` (novo formatador puro de texto de pelada/times), `lib/features/turma/turma_screen.dart`, `lib/features/draw/draw_screen.dart`, `lib/features/queue/queue_screen.dart`, `test/`.
- **Critério de pronto testável:** Botão de compartilhar em Turma, Sorteio e Fila copia texto legível com emojis (ou abre intent de envio) com a lista de times, banco e placares. Teste unitário valida o texto formatado para cópia.

### Lote 3: Atualização automática de Elo e finalização da partida no Drift
- **Valor para a pelada:** Alto. Permite que as vitórias e derrotas da quinta-feira realmente alimentem o nível dos jogadores ao longo das semanas.
- **Arquivos envolvidos:** `lib/features/match_admin/match_admin_controller.dart`, `lib/data/repositories/player_repository.dart`, `lib/core/rating/rating.dart`, `test/features/match_admin/match_admin_screen_test.dart`.
- **Critério de pronto testável:** Ao selecionar 'Finalizar com placar atual' no painel de encerramento de `MatchAdminScreen`, os jogadores dos times têm o `elo` recalculado via `updateElo` e o campo `jogos` incrementado e persistido no SQLite. Teste automatizado confirma alteração de saldo de Elo no banco.

### Lote 4: Presets e customização rápida de regras de partida
- **Valor para a pelada:** Alto. Nem toda pelada joga melhor de 5 sets a 25 pontos; partidas de pelada costumam ser set único de 15, 21 ou 25 pontos, ou modalidades 4x4 / 2x2.
- **Arquivos envolvidos:** `lib/core/match/match.dart` (`RuleSet`), `lib/features/match_admin/` ou diálogo de configuração antes de iniciar o jogo, `test/core/match/match_test.dart`.
- **Critério de pronto testável:** O usuário pode escolher presets (Pelada 1 set a 25 pts, Pelada 15 pts, 4x4, 2x2, Oficial 6x6); a projeção de `projectMatch` encerra o set/jogo de acordo com a regra escolhida. Testes unitários cobrindo o encerramento em cada preset.

### Lote 5: Projeção dinâmica real de estatísticas a partir do log de ralis (Desmocar Stats e Confrontos)
- **Valor para a pelada:** Médio-alto. Atualmente, os gráficos e confrontos usam números fixos (ex.: 61% winrate, histórico mockado), não refletindo os ralis realmente registrados no scout.
- **Arquivos envolvidos:** `lib/features/stats/stats_provider.dart`, `lib/features/confrontos/confrontos_provider.dart`, `test/features/stats/stats_provider_test.dart`, `test/features/confrontos/confrontos_screen_test.dart`.
- **Critério de pronto testável:** `StatsProvider` e `ConfrontosProvider` realizam consultas agregadas no SQLite (`MatchEvents` e `Matches`) para extrair eficiência real de ataque, percentual de side-out, vitórias/derrotas reais e confrontos diretos entre atletas cadastrados. Testes garantem que partidas inseridas alterem os KPIs na tela.

### Lote 6: CRUD de jogadores: Listagem, busca e exclusão
- **Valor para a pelada:** Médio. Permite gerenciar o elenco da turma: remover quem saiu do grupo, pesquisar atletas e ajustar notas manuais rapidamente.
- **Arquivos envolvidos:** `lib/features/player/player_screen.dart`, `lib/features/player/player_controller.dart`, `test/features/player/player_screen_test.dart`.
- **Critério de pronto testável:** Tela ou aba de elenco exibe a lista completa de atletas do banco com campo de busca em tempo real, permite selecionar qualquer um para editar notas/posição e botão para deletar jogador com diálogo de confirmação.

### Lote 7: Expansão da biblioteca de treinos para ≥ 30 drills
- **Valor para a pelada:** Médio. Cumpre o requisito contratual da Fase F3 fornecendo uma biblioteca completa de exercícios táticos e técnicos pré-carregados.
- **Arquivos envolvidos:** `lib/features/training/fixtures.dart`, `test/features/training/training_screen_test.dart`.
- **Critério de pronto testável:** Lista `defaultDrills` contém 30 ou mais exercícios estruturados abrangendo saque, recepção, levantamento, ataque, bloqueio, defesa e transição; teste unitário valida `defaultDrills.length >= 30`.

### Lote 8: Wakelock e sons para operação em quadra
- **Valor para a pelada:** Médio. Evita que o celular do mesário/árbitro desligue a tela no meio de um set e adiciona bips sonoros em marcações.
- **Arquivos envolvidos:** `pubspec.yaml`, `lib/features/scout/scout_screen.dart`, `lib/features/drill_player/drill_player_screen.dart`, `test/`.
- **Critério de pronto testável:** Ao entrar no Scout ou no Drill Player, a tela é impedida de suspender via `wakelock_plus` e restaura o comportamento padrão ao sair da tela.

### Lote 9: Exportação de treinos em imagem PNG no Editor
- **Valor para a pelada:** Baixo-médio. Permite que o técnico ou treinador envie o diagrama desenhado na prancheta para os atletas antes do treino.
- **Arquivos envolvidos:** `lib/features/drill_editor/drill_editor_screen.dart`, `lib/features/drill_editor/drill_court_painter.dart`, `test/features/drill_editor/drill_editor_screen_test.dart`.
- **Critério de pronto testável:** Botão 'Exportar PNG' renderiza a quadra vetorial em imagem rasterizada e disponibiliza o arquivo para salvar/compartilhar.

### Lote 10: Autenticação e sincronização mínima Supabase (F2/F4)
- **Valor para a pelada:** Baixo para o uso local do admin; alto quando cada peladeiro quiser confirmar presença no próprio celular.
- **Arquivos envolvidos:** `pubspec.yaml`, `lib/data/`, telas de login e sincronização de presenças.
- **Critério de pronto testável:** Jogador efetua login anônimo ou social e marca presença na ocorrência da turma remotamente.

---

## 3. Riscos e Bugs Notados

1. **Rotas órfãs ou intermediárias com telas `UnderConstruction`:**
   - Em `lib/app/router.dart`, `/turma` e `/jogo` são instanciadas via helper `_branch` que renderiza o componente `UnderConstruction`. Se o usuário usar a navegação padrão de abas do Flutter (`navigationShell.goBranch`), ele é recebido por uma tela de obras em vez do conteúdo funcional (`/turma/turma` ou `/jogo/scout`), exigindo cliques extras de navegação.
2. **Dados fixados (hardcoded) em estatísticas e confrontos:**
   - Em `lib/features/stats/stats_provider.dart`, os mapas de calor de ataque (`defaultAttackZones`), pontos de evolução (`defaultEfficiencyPoints`), KPIs e o cálculo de taxa de vitória (`return 61;`) são constantes ou dados fixos, não refletindo os ralis gravados no banco de dados.
   - Em `lib/features/confrontos/confrontos_provider.dart`, os confrontos de times e atletas continuam usando `defaultProfiles` e `defaultMatchups`.
3. **Elo não persistido após encerramento da partida:**
   - O algoritmo de Elo em `lib/core/rating/rating.dart` está correto e possui excelente suíte de testes unitários, mas não há chamada para atualizar o Elo dos atletas no repositório de jogadores quando a partida é concluída no `MatchAdminController`.
4. **Ausência de tela para listagem e exclusão geral de atletas:**
   - `PlayerScreen` é estritamente uma tela de edição de perfil do jogador atualmente selecionado. Não existe uma interface para visualizar a lista completa de jogadores cadastrados no banco ou deletar atletas.
5. **Notificações em memória:**
   - `NotificationsScreen` consome uma lista em memória de fixtures e não possui vínculo com tabela do Drift ou agendador de notificações locais do sistema operacional.
6. **Inexistência de prevenção de bloqueio de tela (Wakelock):**
   - Durante uma partida de vôlei ou marcação de scout, o operador passa minutos sem tocar na tela. Sem `wakelock`, o Android bloqueia o aparelho no meio da contagem de pontos.
7. **Ausência de detecção de sacudir para feedback:**
   - O plano especifica abertura automática do formulário de feedback ao sacudir o aparelho em qualquer tela; não há integração com sensores de acelerômetro.
