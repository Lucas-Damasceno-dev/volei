# Implementar a tela `feedback` do app de vôlei (Flutter)

## Objetivo
Criar `FeedbackScreen` em `lib/features/feedback/` reproduzindo o protótipo `docs/design/v2/Feedback-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Feedback-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Tipos Bug/Ideia/Elogio/Outro, texto, anexos (imagens e áudio) SÓ COMO ESTADO VISUAL simulado — sem plugins de câmera/microfone (pubspec é protegido); toggle de info do aparelho; enviar → confirmação com protocolo; 'Meus envios' com status.

## Escopo
- Criar/alterar apenas `lib/features/feedback/` e `test/features/feedback/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `FeedbackScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/feedback/`.

## Critério de pronto
- `just gate-feature feedback` passa.
