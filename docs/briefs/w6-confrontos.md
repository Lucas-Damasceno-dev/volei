# Implementar a tela `confrontos` do app de vôlei (Flutter)

## Objetivo
Criar `ConfrontosScreen` em `lib/features/confrontos/` reproduzindo o protótipo `docs/design/v2/Confrontos-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Confrontos-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Abas Times e Com e contra com fixtures; barras de vitórias; curiosidade por jogador.

## Escopo
- Criar/alterar apenas `lib/features/confrontos/` e `test/features/confrontos/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `ConfrontosScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/confrontos/`.

## Critério de pronto
- `just gate-feature confrontos` passa.
