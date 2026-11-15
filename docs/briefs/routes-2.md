# Registrar as rotas das telas novas

## Objetivo
Tornar acessíveis no app: `TurmaScreen`, `RulesScreen`, `OnboardingScreen`, `PlayerScreen`, `SettingsScreen`, `FeedbackScreen` (e `NotificationsScreen` se existir em `lib/features/notifications/`).

## Contexto
- Siga o padrão de `lib/app/router.dart` (`_branch(..., links:, routes:)`, `Scaffold(body: SafeArea(child: X()))`).

## Escopo
- Alterar: `lib/app/router.dart`, `test/app_test.dart`. NÃO alterar `lib/features/`, `lib/core/`, `lib/ui/`.

## Requisitos
1. Rotas: `/turma/turma` (Turma recorrente), `/treinos/regras`, `/onboarding` (fora do shell, tela cheia), `/perfil`, `/config`, `/feedback`, `/notificacoes` (fora do shell, com AppBar de voltar).
2. Atalhos: aba Início → Configurações, Perfil, Notificações, Feedback, Primeiro uso; aba Turma → Turma recorrente (primeiro), Montar times, Fila; aba Treinos → Regras.
3. Callbacks opcionais das telas (onDone, onBuildTeams, onManage…) ligados às rotas correspondentes quando existirem.
4. Um teste de navegação por rota nova em `test/app_test.dart`.

## Critério de pronto
- `just gate` passa.
