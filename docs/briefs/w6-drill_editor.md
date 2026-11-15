# Implementar a tela `drill_editor` do app de vôlei (Flutter)

## Objetivo
Criar `DrillEditorScreen` em `lib/features/drill_editor/` reproduzindo o protótipo `docs/design/v2/Editor-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Editor-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Editor com CustomPainter + GestureDetector (InteractiveViewer para zoom): quadra, itens do editor com SVGs de assets/icons/editor/ (flutter_svg), ferramentas Item/Mover/Corrida/Bola/Apagar, ímã (grade 0,5 m), passos com movimentos (corrida reta, bola em arco), reprodução animada. Modelo serializável Drill { items, steps[{name, note, moves[{itemId, kind, to}]}] } com toJson/fromJson em drill_model.dart.

## Escopo
- Criar/alterar apenas `lib/features/drill_editor/` e `test/features/drill_editor/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `DrillEditorScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/drill_editor/`.

## Critério de pronto
- `just gate-feature drill_editor` passa.
