# Implementar a tela `rules` do app de vôlei (Flutter)

## Objetivo
Criar `RulesScreen` em `lib/features/rules/` reproduzindo o protótipo `docs/design/v2/Regras-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Regras-v2.dc.html`, `docs/design/README.md`, (sem núcleo: conteúdo estático), `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão já aprovado de `lib/features/queue/` e `lib/features/draw/` (provider Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Conteúdo dos capítulos e do quiz copiado do protótipo para `content.dart` (quadra e praia); busca sem acentos; quiz com placar de acertos; capítulos expansíveis com 'Na prática' e marca de lidos (estado em memória).

## Escopo
- Criar/alterar apenas `lib/features/rules/` e `test/features/rules/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `RulesScreen` público, sem parâmetros obrigatórios, renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Regra de negócio só via (sem núcleo: conteúdo estático) (não reimplementar).
4. Testes de widget das interações principais em `test/features/rules/`.

## Critério de pronto
- `just gate-feature rules` passa.
