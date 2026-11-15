# Implementar a tela `turma` do app de vôlei (Flutter)

## Objetivo
Criar `TurmaScreen` em `lib/features/turma/` reproduzindo o protótipo `docs/design/v2/Turma-v2.dc.html` (layout, textos e interações de `renderVals()`).

## Contexto
- Leia: `docs/design/v2/Turma-v2.dc.html`, `docs/design/README.md`, `lib/core/turma/turma.dart`, `lib/app/theme.dart` (`context.colors`, `displayFont`), `lib/ui/widgets.dart`.
- Siga o padrão já aprovado de `lib/features/queue/` e `lib/features/draw/` (provider Riverpod em memória, `fixtures.dart`, `strings.dart` pt-BR).
- Recorrência (Recurrence) e próximas datas (nextOccurrences) com cancelamento por toque; lista com Roster: confirmPresence/withdraw (tocar num confirmado simula desistência e mostra quem foi promovido), espera, fixos com selo 'F'; botões 'Confirmar presença' e 'Montar times' (este último só um callback opcional `onBuildTeams`).

## Escopo
- Criar/alterar apenas `lib/features/turma/` e `test/features/turma/`.
- NÃO alterar `lib/core/`, `lib/app/`, `lib/ui/`, `lib/l10n/`, `pubspec.yaml`, `test/core/`.

## Requisitos
1. `TurmaScreen` público, sem parâmetros obrigatórios, renderizável num `Scaffold` existente.
2. Fiel ao protótipo; só cores de `context.colors`; funciona em Night e Sol; alvos de toque ≥ 44 px.
3. Regra de negócio só via `lib/core/turma/turma.dart` (não reimplementar).
4. Testes de widget das interações principais em `test/features/turma/`.

## Critério de pronto
- `just gate-feature turma` passa.
