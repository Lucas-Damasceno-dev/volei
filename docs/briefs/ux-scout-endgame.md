# UX/UI e Fluxo de Uso: Encerramento de Partida e Scout Fluido

## Objetivo
Melhorar o fluxo de uso e a experiência de quadra na tela de Scout (`ScoutScreen` em `lib/features/scout/`) e Gerenciamento (`MatchAdminScreen` em `lib/features/match_admin/`), permitindo que o operador identifique o encerramento da partida (`isMatchOver`) diretamente na tela de scout com um banner/card de vitória, visualização do MVP eleito e transição fluida para a Fila ou Próxima Partida, sem obrigar navegação oculta por menus complexos.

## Contexto necessário
- Protótipos de referência: `docs/design/v2/Scout-v2.dc.html` e `docs/design/v2/Partida-v2.dc.html`.
- Tokens de design: `lib/app/theme.dart` (`context.colors`, `displayFont`).
- Código existente: `lib/features/scout/scout_screen.dart`, `scout_provider.dart`, `scout_state.dart`.
- Gerenciamento de partida e MVP: `lib/features/match_admin/match_admin_screen.dart`, `match_admin_controller.dart`, `lib/core/mvp/mvp.dart`.
- Testes: `test/features/scout/scout_screen_test.dart`, `test/features/match_admin/match_admin_screen_test.dart`, `test/helpers/screen.dart`.

## Escopo
- Alterar: `lib/features/scout/` e `lib/features/match_admin/`, bem como os respectivos testes em `test/features/scout/` e `test/features/match_admin/`.
- NÃO alterar: `lib/core/` (usar as funções existentes como `projectMatch`, `electMvp`), tabelas do Drift, `lib/data/`.

## Requisitos
1. **Detecção Visual de Fim de Partida no Scout:**
   - Quando `matchScore.isMatchOver` for verdadeiro (um time atingiu a quantidade necessária de sets para vencer a partida de acordo com o RuleSet configurado):
   - Exibir na tela de Scout um card destacado de "Fim de Jogo":
     - Nome do time vencedor em destaque (ex.: `TIME LARANJA VENCEU! 25–21`).
     - MVP da partida eleito dinamicamente via `electMvp` (ex.: `MVP · Atleta X (N pts)`).
     - Botão de ação principal em destaque: `FINALIZAR PARTIDA E IR PARA FILA`.
2. **Ação Direta de Finalização:**
   - Ao tocar no botão de finalizar no card de encerramento do Scout, dispara o encerramento da partida (atualizando Elo no banco e gravando status `finalizada`) e navega para `/turma/fila` (ou callback de finalização configurado).
3. **Fluxo de Retorno e Atalhos em MatchAdminScreen:**
   - No `MatchAdminScreen`, após selecionar "Finalizar com placar atual", exibir confirmação amigável com opção direta de voltar para a tela de Fila (`/turma/fila`) ou Próximo Jogo (`/jogo`).
4. **Alvos de Toque e Modos:**
   - Funciona perfeitamente em modo Night e Modo Sol.
   - Alvos de toque >= 44 px.

## Critério de pronto
- `just gate-feature scout match_admin` passa com 0 erros e novos testes validando o banner de fim de partida e o fluxo de encerramento.
