# Implementar a tela `stats` do app de vôlei (Flutter)

## Objetivo
Criar `StatsScreen` em `lib/features/stats/` reproduzindo o protótipo `docs/design/v2/Stats-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Stats-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Estatísticas com fixtures: períodos, KPIs, radar (CustomPainter) manual × scout, mapa de ataque, evolução (CustomPainter), sugestão de treino. Use `Skill` de lib/core/rating/rating.dart.

## Escopo
- Criar/alterar apenas `lib/features/stats/` e `test/features/stats/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `StatsScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/stats/`.

## Critério de pronto
- `just gate-feature stats` passa.
