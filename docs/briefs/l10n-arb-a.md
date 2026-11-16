# Migrar textos das telas para ARB (pt/en)

## Objetivo
Substituir as classes `XStrings` de `lib/features/<f>/strings.dart` das features do SEU GRUPO
(lista no fim) por mensagens ARB, com tradução em inglês, e apagar esses `strings.dart`.
Por quê: o app precisa trocar o idioma (pt padrão, en) pelo `Locale`.

## Contexto necessário
- Flutter 3.47, `generate: true` no pubspec, `l10n.yaml` com template `lib/l10n/app_pt.arb`.
- Leia primeiro: `lib/l10n/app_pt.arb`, `lib/l10n/app_en.arb`, `lib/l10n/l10n.dart`
  (extensão `context.l10n`), `test/helpers/l10n.dart`, `test/l10n_parity_test.dart`.
- Exemplo de uso já existente: `lib/app/shell.dart` (`AppLocalizations.of(context)!`).
- Regenerar: `.toolchain/bin/flutter gen-l10n` (gera `lib/l10n/app_localizations*.dart`; commite o gerado).

## Escopo
- Alterar: `lib/features/<f>/` e `test/features/<f>/` das SUAS features, `lib/l10n/app_pt.arb`,
  `lib/l10n/app_en.arb`, `lib/l10n/app_localizations*.dart` (gerados) e, em `test/app_test.dart`,
  APENAS as linhas que usam `XStrings` das suas features.
- NÃO alterar: `lib/l10n/l10n.dart`, `test/helpers/`, `test/l10n_parity_test.dart`, `lib/core/`,
  `lib/data/`, `lib/app/`, `lib/ui/`, `pubspec.yaml`, features de outros grupos.

## Requisitos
1. Chaves camelCase prefixadas pela feature: `QueueStrings.title` → `queueTitle`;
   `DrillEditorStrings.back` → `drillEditorBack`. Cada chave nova em `app_pt.arb` com o texto pt
   EXATO de hoje e um `@chave` com `description` curta; em `app_en.arb`, tradução natural em inglês.
2. Funções com parâmetros viram placeholders ICU tipados (`{gameNo}` int/String; plurais com
   `{n, plural, =1{...} other{...}}` quando o pt já varia). Mantenha o texto pt idêntico.
3. Nas telas: `final l10n = context.l10n;` (import `package:volei/l10n/l10n.dart` ou relativo) e
   troque cada uso. Remova `const` onde o texto passou a ser dinâmico. Se um widget sem
   `BuildContext` recebia a string, passe-a por parâmetro.
4. Apague `lib/features/<f>/strings.dart` e tire o export do barrel `<f>.dart` se houver.
   Dados de fixture/protótipo (nomes de jogadores, times) NÃO são textos de UI: podem ficar no código.
5. Testes: no `MaterialApp` de teste adicione `locale: testLocale,
   localizationsDelegates: testDelegates, supportedLocales: testSupportedLocales`
   (de `test/helpers/l10n.dart`). Asserções que usavam `XStrings.y` passam a usar `ptL10n.<chave>`.
   Não remova nem afrouxe asserções.
6. Adicione chaves só para suas features; não reordene nem reformate chaves existentes do ARB
   (acrescente as suas no FIM do JSON).

## Critério de pronto
- `just gate` verde (inclui `test/l10n_parity_test.dart`), zero avisos do analyzer.
- `rg "Strings\." lib/features/<suas features>` sem resultados; seus `strings.dart` apagados.

## Seu grupo
Features: scout settings match_admin notifications drill_player rotation (pastas em lib/features/ e test/features/).
