# Implementar a tela `scout` do app de vôlei (Flutter)

## Objetivo
Criar `ScoutScreen` em `lib/features/scout/` reproduzindo o protótipo `docs/design/v2/Scout-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Scout-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Placar e scout por rali usando `lib/core/match/match.dart` (log de eventos + projectMatch; desfazer = UndoLast). Modos Rápido/Rali completo, fundamento sugerido, jogador→qualidade, botões Ponto nosso/Erro deles/Erro nosso (com tipo)/Ponto deles, momento, botão SOL alterna `themePrefProvider` (de lib/app/theme_mode.dart). Callback opcional onManage.

## Escopo
- Criar/alterar apenas `lib/features/scout/` e `test/features/scout/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `ScoutScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/scout/`.

## Critério de pronto
- `just gate-feature scout` passa.
