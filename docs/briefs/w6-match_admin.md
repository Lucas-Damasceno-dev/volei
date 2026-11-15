# Implementar a tela `match_admin` do app de vôlei (Flutter)

## Objetivo
Criar `MatchAdminScreen` em `lib/features/match_admin/` reproduzindo o protótipo `docs/design/v2/Partida-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Partida-v2.dc.html`, `docs/design/README.md`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão aprovado de `lib/features/queue/` e `lib/features/draw/` (Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Gerenciar partida sobre o mesmo log de `lib/core/match/match.dart`: histórico do set com 'ponto foi do outro' (RallyCorrected) e 'remover rali' (RallyRemoved), ajuste +/− (ScoreAdjusted), pausar/retomar, substituição (estado local), encerrar com 3 opções.

## Escopo
- Criar/alterar apenas `lib/features/match_admin/` e `test/features/match_admin/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `MatchAdminScreen` público, sem parâmetros obrigatórios (callbacks opcionais para navegação), renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Testes de widget das interações principais em `test/features/match_admin/`.

## Critério de pronto
- `just gate-feature match_admin` passa.
