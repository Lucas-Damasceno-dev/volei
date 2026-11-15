# Implementar a tela `player` do app de vôlei (Flutter)

## Objetivo
Criar `PlayerScreen` em `lib/features/player/` reproduzindo o protótipo `docs/design/v2/Jogador-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Jogador-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Perfil: nome, apelido, tipo 'Tem o app' / 'Convidado (sem app)', posição, mão dominante, notas 1–5 por fundamento com valor do scout ao lado (fixture), aviso de privacidade; botão Salvar com estado 'Salvo ✓'. Use `Skill` de `lib/core/rating/rating.dart` para os fundamentos.

## Escopo
- Criar/alterar apenas `lib/features/player/` e `test/features/player/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `PlayerScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/player/`.

## Critério de pronto
- `just gate-feature player` passa.
