# Registrar as rotas das telas prontas (fila, montar times, rotação)

## Objetivo
Tornar `QueueScreen`, `DrawScreen` e `RotationScreen` acessíveis no app via go_router.

## Contexto
- `lib/app/router.dart`: ramos por aba via `_branch(..., links:, routes:)`; já existe `/turma/fila` como exemplo a seguir.
- Telas: `lib/features/queue/queue_screen.dart`, `lib/features/draw/draw_screen.dart`, `lib/features/rotation/rotation_screen.dart`.

## Escopo
- Alterar: `lib/app/router.dart`, `test/app_test.dart`.
- NÃO alterar: `lib/features/`, `lib/core/`, `lib/ui/`, `test/core/`, `test/features/`.

## Requisitos
1. Rotas: `/turma/montar-times` → `DrawScreen`; `/jogo/rotacao` → `RotationScreen` (mantendo `/turma/fila`), cada uma em `Scaffold(body: SafeArea(child: ...))` como a da fila.
2. Atalhos (`links:`): aba Turma = "Montar times" + "Fila da pelada"; aba Jogo = "Rotação".
3. Em `test/app_test.dart`, um teste por atalho novo (abre a aba, toca o atalho, verifica um texto da tela pelo `strings.dart` da feature).

## Critério de pronto
- `just gate` passa.
