# UX/UI e Fluxo de Uso: Sorteio da Pelada Fiel ao Pelada-v2

## Objetivo
Alinhar a tela de sorteio (`DrawScreen` em `lib/features/draw/`) ao protótipo `docs/design/v2/Pelada-v2.dc.html`, conectando o fluxo de uso da pelada: header com atalho para a Fila, seletor de formatos (6v6, 4v4, 2v2, Livre com +/-), troca manual de jogadores por toque, indicador de cobertura de levantador e card inteligente de Anti-Hegemonia.

## Contexto necessário
- Protótipo de referência: `docs/design/v2/Pelada-v2.dc.html` (leia o HTML e o script `renderVals()`).
- Tokens de design: `lib/app/theme.dart` (`context.colors`, `displayFont`).
- Código existente: `lib/features/draw/draw_screen.dart`, `draw_controller.dart`, `draw_state.dart`.
- Sessão e fila da pelada: `lib/features/pelada/pelada_controller.dart`, `lib/features/home/home_provider.dart` (`homeHegemonyAlertProvider`).
- Testes: `test/features/draw/draw_screen_test.dart`, `test/helpers/screen.dart`.

## Escopo
- Alterar: `lib/features/draw/` e `test/features/draw/`. Se estritamente necessário para strings, adicionar em `lib/l10n/app_pt.arb` e `app_en.arb` e rodar `flutter gen-l10n` (ou usar strings locais se houver convenção).
- NÃO alterar: `lib/core/`, `lib/data/`, tabelas do Drift, `lib/app/router.dart`.

## Requisitos
1. **Header com atalho para Fila (`Pelada-v2.dc.html`):**
   - Header com botão voltar, kicker da turma/pelada, título "SORTEIO" e botão `Fila · N times ›` no canto direito (navegando para `/turma/fila` ou invocando callback `onQueueTap`).
2. **Seletores de Formato:**
   - Barra de formatos no topo: `6v6`, `4v4`, `2v2`, `Livre`.
   - No modo `Livre`, exibe controles `−` e `+` para alterar o número de jogadores por lado (mín 1, máx 9).
3. **Card de Equilíbrio & Cobertura:**
   - Barra de chances de vitória proporcional (`probA%` Laranja vs `probB%` Azul) calculada pelo Elo médio.
   - Força total e Elo médio de cada time.
   - Indicador de cobertura posicional: `✓ tem levantador` (verde) ou `sem levantador` (vermelho).
4. **Troca Manual por Toque:**
   - Tocar em um atleta do Time A e depois em um atleta do Time B realiza a troca imediata entre eles (swap), recalculando Elo e probabilidades.
5. **Sugestão Contextual Anti-Hegemonia:**
   - Se a sessão ativa tiver hegemonia (um time com streak >= 3 vitórias seguidas), exibir card com estilo de destaque:
     `ANTI-HEGEMONIA · N VITÓRIAS SEGUIDAS`
     `Trocar Atleta A ↔ Atleta B → 50%` com botão `Aplicar`.
   - Ao tocar em `Aplicar`, troca os atletas sugeridos e recalcula o equilíbrio.
6. **Tema e Acessibilidade:**
   - Funciona em Night e Sol; alvos de toque >= 44 px.

## Critério de pronto
- `just gate-feature draw` passa com 0 erros e novos testes cobrindo as interações.
