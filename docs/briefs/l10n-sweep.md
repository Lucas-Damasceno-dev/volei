# Varredura final de textos fixos + roster vazio do scout

## Objetivo
1. Nenhum texto visível ao usuário escrito direto no código em `lib/features/` e `lib/app/`:
   tudo via ARB (`context.l10n`). Ex.: `turma_provider.dart` ('Você saiu da lista', 'Lista cheia...'),
   `home_screen.dart` ('Erro ao carregar dados: $err'), `turma_screen.dart`, `drill_model.dart`,
   `*_state.dart`.
2. Scout sem jogadores cadastrados NÃO mostra nomes fictícios: remova `defaultScoutRoster`
   (`lib/features/scout/fixtures.dart`) e use 6 vagas genéricas numeradas ("Jogador 1".."Jogador 6",
   via ARB, com `name` vindo do l10n na tela).

3. Textos ARB com dado fixo embutido: ex. `trainingAttendanceKicker` = "Chamada · terça 17 · toque para
   marcar" — a data vem da ocorrência real: vire placeholder ICU (`{date}` formatado com `intl` no locale).
   Procure outras chaves com datas, placares, nomes ou números fixos que deveriam vir do banco
   (`rg -n '[0-9]{1,2}' lib/l10n/app_pt.arb` e revise à mão) e corrija as que forem dado do usuário.

## Contexto
- Flutter 3.47 + Riverpod 3. ARB: `lib/l10n/app_pt.arb` (template) e `app_en.arb`; regenerar com
  `.toolchain/bin/flutter gen-l10n`; extensão `context.l10n` em `lib/l10n/l10n.dart`.
- Notifiers sem `BuildContext`: guarde no estado um código/enum (ex. `TurmaNote.withdrew(name)`) e
  traduza na tela; ou receba `AppLocalizations` por parâmetro. Não guarde strings traduzidas no banco.
- Conteúdo de referência (textos de regras em `rules/content.dart`, catálogo de exercícios) fica como está.
- Rode via `just` (ajusta `LD_LIBRARY_PATH` do sqlite).

## Escopo
- Alterar: `lib/features/`, `test/features/`, `lib/app/router.dart`, `lib/l10n/app_*.arb` + gerados,
  `test/app_test.dart` (só asserções afetadas).
- NÃO alterar: `lib/core/`, `lib/data/`, `lib/ui/`, `lib/l10n/l10n.dart`, `test/helpers/`, `test/data/`,
  `test/l10n_parity_test.dart`, `pubspec.yaml`.

## Requisitos
- Chaves novas prefixadas pela feature, no FIM do JSON, com `@chave.description`; tradução en natural.
- Testes continuam verificando os mesmos textos pt (use `ptL10n.<chave>` de `test/helpers/l10n.dart`).
- Teste novo: scout com banco vazio mostra "Jogador 1" e nenhum dos nomes antigos (Bruno, Diego...).
- Em testes de widget, NÃO use `pumpAndSettle` com tela em loading de stream do drift: use
  `pump()` + `pump(const Duration(milliseconds: 100))`; gravações no banco dentro de `tester.runAsync`.

## Critério de pronto
- `just gate` verde, zero avisos.
- `rg -n "'[^']*[áàâãéêíóôõúç][^']*'" lib/features lib/app -g '!fixtures.dart' -g '!content.dart' -g '!*_catalog*'`
  só retorna comentários, chaves de teste ou dados de catálogo.
