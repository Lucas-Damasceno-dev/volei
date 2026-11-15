# Deixar `just gate` verde: atalhos para telas prontas + avisos do analyze

## Objetivo
`UnderConstruction` (lib/ui/widgets.dart) recebe `links: List<(String, String)>` (rótulo, rota) mas não os desenha e importa go_router sem usar. Renderizar os atalhos e zerar os avisos.

## Escopo
- Alterar: `lib/ui/widgets.dart`, `lib/features/queue/queue_screen.dart`, `test/app_test.dart`.
- NÃO alterar: `lib/core/`, `test/core/`, `pubspec.yaml`.

## Requisitos
1. Em `UnderConstruction.build`, depois do texto `message`, para cada `(label, route)`: `VCard` com `onTap: () => context.go(route)`, `label` em titleMedium e `Icon(Icons.chevron_right)`; 10 de espaço entre itens.
2. Remover a variável local não usada `c` em `_buildQueueSection` (`queue_screen.dart`).
3. Em `test/app_test.dart`: teste que, na aba Turma, toca "Fila da pelada" e verifica um texto da QueueScreen (ver `lib/features/queue/strings.dart`).

## Critério de pronto
- `just gate` passa.
