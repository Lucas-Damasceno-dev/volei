# Implementar a tela `solo` do app de vôlei (Flutter)

## Objetivo
Criar `SoloScreen` em `lib/features/solo/` reproduzindo o protótipo `docs/design/v2/Solo-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Solo-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Monta a sessão por onde × equipamento × objetivo × tempo (catálogo em fixtures), modo apartamento sem impacto, recorde de toques.

## Escopo
- Criar/alterar apenas `lib/features/solo/` e `test/features/solo/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `SoloScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/solo/`.

## Critério de pronto
- `just gate-feature solo` passa.
