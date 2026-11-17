# Começar partida a partir do sorteio (preset de regras + ids dos jogadores na partida)

## Objetivo
Hoje o sorteio (`DrawScreen`) não leva a lugar nenhum ("CONFIRMAR TIMES" não faz nada sem `onConfirm`), o scout
cria a partida com regras fixas (3 sets a 25) e `matches.times` guarda só nomes (`{'home','away'}`). Isso impede
Elo e estatísticas reais. Ao final: confirmar os times abre a escolha de preset, cria a partida no banco com as
regras do preset e os ids dos jogadores de cada lado, e abre o scout, que passa a respeitar as regras gravadas.

## Contexto
- Presets prontos e testados: `MatchRules` em `lib/core/match/match.dart` (`presets`, `byId`, `toJson`,
  `fromJson`, `labelKey`). `projectMatch(events, rules: ...)` já aceita regras.
- Partida: `MatchRepository.createMatch(MatchesCompanion.insert(id:, regras:, times:, status: 'em_andamento',
  createdAt:))` — veja o exemplo em `lib/features/scout/scout_provider.dart` (~linha 340). Partida ativa:
  `activeMatchProvider` no mesmo arquivo.
- Sorteio: `lib/features/draw/draw_screen.dart` (`_ConfirmButton`, `onConfirm`), `draw_controller.dart`,
  `draw_state.dart` (times sorteados em `liveDrawResult.teams` = listas de ids; draft em
  `draftTeamAPlayerIds`/`draftTeamBPlayerIds`; confira qual vale para cada `DrawMode`).
- Rotas: `AppRoutes.game` = `/jogo`; o scout fica em `/jogo/scout`. O router (`lib/app/router.dart`) cria
  `DrawScreen()` sem `onConfirm` e NÃO pode ser alterado: quando `onConfirm == null`, a própria tela navega
  com `GoRouter.maybeOf(context)?.go('/jogo/scout')` após criar a partida.

## Requisitos
1. Novo arquivo puro `lib/core/match/teams.dart`: classe imutável `MatchTeams(homeName, awayName,
   homePlayerIds, awayPlayerIds)` com `toJson()` → `{'home','away','homePlayers':[...],'awayPlayers':[...]}` e
   `MatchTeams.fromJson` tolerante ao formato antigo (só `home`/`away` → listas vazias) e a JSON vazio/inválido
   (`MatchTeams.tryParse(String)` devolve nomes vazios e listas vazias). Exporte-o onde `match.dart` é exportado
   se houver barrel; não altere `match.dart`.
2. Sorteio: tocar "CONFIRMAR TIMES" abre um bottom sheet com os 6 presets (rótulos l10n por `id`, mostrando
   resumo ex.: "1 set · 25 pts"). Escolher um cria a partida (`regras` = `preset.toJson()`, `times` =
   `MatchTeams` com nomes "Time A"/"Time B" via l10n existente se houver e os ids sorteados) e navega ao scout.
   Se já existir partida ativa, NÃO cria outra: mostra SnackBar com texto l10n e não navega.
   A gravação fica num método do controller do sorteio (testável), não na tela.
3. Scout (`scout_provider.dart`): ao carregar uma partida, ler `MatchRules.fromJson(jsonDecode(match.regras))`
   (fallback `MatchRules.official6x6` se inválido) e usar em TODAS as chamadas de `projectMatch`; ler os nomes
   via `MatchTeams.tryParse`. Quando o próprio scout cria a partida, gravar `MatchRules.official6x6.toJson()` e
   `MatchTeams(...)` com listas vazias (comportamento atual preservado).
4. Textos novos no FIM de `lib/l10n/app_pt.arb` e `app_en.arb` (prefixos `drawStart`/`matchPreset`), depois
   `.toolchain/bin/flutter gen-l10n`.

## Escopo
- Alterar: `lib/core/match/teams.dart` (novo), `test/core/match/teams_test.dart` (novo), `lib/features/draw/`,
  `test/features/draw/`, `lib/features/scout/scout_provider.dart`, `test/features/scout/`, `lib/l10n/`.
- NÃO alterar: `lib/core/match/match.dart`, `lib/data/`, `lib/app/`, `lib/ui/`, `test/helpers/`, `pubspec.yaml`,
  outras features.

## Testes (obrigatório)
- `teams_test.dart`: ida e volta JSON; formato antigo; string vazia/inválida.
- Draw: com jogadores semeados, confirmar → escolher "pelada 21" cria 1 partida `em_andamento` cujo `regras`
  decodifica para `MatchRules.pelada21` e cujo `times` tem os ids dos dois times; com partida ativa semeada,
  não cria outra.
- Scout: partida semeada com `MatchRules.pelada15` e 15 ralis do lado home → set encerrado conforme o preset
  (não continua até 25).
- Use `test/helpers/screen.dart` (`testScreen`, `pumpScreen(seed: ...)`, `settle`; nunca `pumpAndSettle` com
  stream do drift), gravações com `tester.runAsync`, textos via `ptL10n` (`test/helpers/l10n.dart`).

## Critério de pronto
- `just gate-feature draw scout` verde e `.toolchain/bin/flutter test --timeout 60s test/core/match` verde.
