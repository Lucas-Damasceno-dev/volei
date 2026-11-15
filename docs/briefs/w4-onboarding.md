# Implementar a tela `onboarding` do app de vôlei (Flutter)

## Objetivo
Criar `OnboardingScreen` em `lib/features/onboarding/` reproduzindo o protótipo `docs/design/v2/Onboarding-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Onboarding-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- 3 passos (apresentação com `assets/illustrations/onboarding_hero.svg` via flutter_svg; 'Como você vai usar?' com campo de código de convite; permissões explicadas — só estado visual, sem pedir permissão real). Callback opcional `onDone`.

## Escopo
- Criar/alterar apenas `lib/features/onboarding/` e `test/features/onboarding/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `OnboardingScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/onboarding/`.

## Critério de pronto
- `just gate-feature onboarding` passa.
