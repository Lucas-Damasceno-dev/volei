# Implementar a tela `drill_player` do app de vôlei (Flutter)

## Objetivo
Criar `DrillPlayerScreen` em `lib/features/drill_player/` reproduzindo o protótipo `docs/design/v2/Execucao-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Execucao-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Reproduz em loop um Drill de lib/features/drill_editor/drill_model.dart (só importar, não alterar) com a quadra animada, legenda do passo, cronômetro, séries/repetições, a seguir.

## Escopo
- Criar/alterar apenas `lib/features/drill_player/` e `test/features/drill_player/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `DrillPlayerScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/drill_player/`.

## Critério de pronto
- `just gate-feature drill_player` passa.
