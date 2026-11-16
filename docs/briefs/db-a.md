# Ligar telas ao banco drift (sem dados de demonstração)

## Objetivo
As telas do SEU BLOCO (fim do documento) passam a ler e gravar dados do usuário pelo banco
drift em `lib/data/`, no lugar das fixtures. O app abre VAZIO e cada tela mostra um estado
vazio útil. Por quê: tudo que o usuário cria precisa persistir entre aberturas.

## Contexto necessário
- Flutter 3.47 + Riverpod 3 + drift. Leia primeiro: `lib/data/providers.dart` (providers dos
  repositórios), `lib/data/session.dart` (`currentTurmaProvider`, `playersProvider`),
  `lib/data/repositories/*.dart`, `lib/app/routes.dart` (`AppRoutes`), `test/helpers/db.dart`,
  `test/data/session_test.dart` (exemplo de teste com banco em memória).
- Estados vazios: use o widget existente `UnderConstruction` de `lib/ui/widgets.dart`
  (kicker, title, message, illustration, links `(rótulo, rota)`), com ilustrações de
  `assets/illustrations/` (`empty_court`, `empty_stats`, `waitlist`, `team_draw`...).
  Textos de referência: `docs/design/v2/Estados-v2.dc.html`.
- Textos novos de UI: SEMPRE em `lib/l10n/app_pt.arb` + `app_en.arb` (chaves prefixadas pela
  feature, acrescente no FIM do JSON), depois `.toolchain/bin/flutter gen-l10n`; use `context.l10n`.
- Rode sempre via `just` (o justfile ajusta `LD_LIBRARY_PATH` para o sqlite nos testes).

## Regras
1. Dados do usuário (turma, jogadores, presença, partidas, eventos, treinos criados, feedback)
   vêm SÓ do banco. Apague das `fixtures.dart` o que virou banco; conteúdo fixo do app
   (catálogo de exercícios, textos de regras) pode continuar em código.
2. Leitura reativa: `StreamProvider`/`ref.watch` dos streams `watch*` dos repositórios; trate
   `AsyncValue` (loading discreto, erro com texto, vazio com estado vazio).
3. Gravação: chame os repositórios a partir dos notifiers; ids com `DateTime.now().microsecondsSinceEpoch.toString()` se não houver gerador.
4. Navegação para fora da feature: `context.go(AppRoutes.x)`; não edite `lib/app/router.dart`
   (exceto o bloco B).
5. Testes de tela: `ProviderScope(overrides: [dbOverride(db)])` com `db = memoryDb()` e
   `addTearDown(db.close)`; cubra (a) estado vazio e (b) estado com dados inseridos pelos
   repositórios antes do pump, e (c) uma gravação que aparece na tela. Mantenha as asserções
   visuais existentes que ainda fazem sentido; não use `skip`.
6. NÃO altere: `lib/core/`, `lib/data/` (só leitura; se faltar um método, descreva em
   "Dúvidas e riscos" e contorne na feature), `lib/ui/`, `lib/app/routes.dart`, `test/helpers/`,
   `test/data/`, `pubspec.yaml`, features de outros blocos. Em `test/app_test.dart` só ajuste
   asserções que quebrarem por causa das SUAS telas.

## Critério de pronto
- `just gate` verde, zero avisos do analyzer.
- Com banco vazio suas telas mostram o estado vazio; dados gravados reaparecem após recriar o
  `ProviderScope` com o mesmo `db` (teste isso em pelo menos uma tela).

## Seu bloco (A): turma, draw
- `turma`: turma = `currentTurmaProvider`; sem turma → estado vazio "Quadra vazia por enquanto" com link Criar turma → `AppRoutes.turmaSetup`. Com turma: próxima ocorrência via `TurmaRepository` (crie a ocorrência da próxima data pela `Recurrence` se não existir), lista de presença/espera via `AttendanceRepository.buildRoster` + `setAttendance`/`removeAttendance` (mantenha a lógica de `lib/core/turma` para promoção da espera). Nomes vêm de `playersProvider`. O "usuário atual" é o primeiro jogador cadastrado até existir login (F2).
- `draw`: sorteio usa os jogadores confirmados da ocorrência atual (ou todos de `playersProvider` se não houver presença); menos de 4 jogadores → estado vazio com link para `AppRoutes.turmaSetup`.
