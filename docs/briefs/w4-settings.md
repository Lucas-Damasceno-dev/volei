# Implementar a tela `settings` do app de vôlei (Flutter)

## Objetivo
Criar `SettingsScreen` em `lib/features/settings/` reproduzindo o protótipo `docs/design/v2/Config-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Config-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Tema Night/Sol/Automático deve ler e escrever `themePrefProvider` de `lib/app/theme_mode.dart` (só usar, não alterar). Demais seções (idioma, notificações, regras da turma com steppers, privacidade, exportar/apagar com confirmação, ajuda) em estado local.

## Escopo
- Criar/alterar apenas `lib/features/settings/` e `test/features/settings/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `SettingsScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/settings/`.

## Critério de pronto
- `just gate-feature settings` passa.
