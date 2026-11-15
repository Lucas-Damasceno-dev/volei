# Implementar a tela `notifications` do app de vôlei (Flutter)

## Objetivo
Criar `NotificationsScreen` em `lib/features/notifications/` reproduzindo o protótipo `docs/design/v2/Notificacoes-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Notificacoes-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Lista agrupada (Hoje/Ontem/Esta semana) de `fixtures.dart`, filtros Todas/Turma/Jogos/Sistema, não lidas com marcador, 'Marcar lidas', ação inline por notificação que muda para o estado concluído.

## Escopo
- Criar/alterar apenas `lib/features/notifications/` e `test/features/notifications/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `NotificationsScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/notifications/`.

## Critério de pronto
- `just gate-feature notifications` passa.
