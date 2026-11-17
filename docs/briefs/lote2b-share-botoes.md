# Botões "Compartilhar no WhatsApp" na Turma e no Sorteio

## Objetivo
O organizador manda no grupo a lista de presença e os times sorteados. Os textos já existem
(`lib/core/share/share_text.dart`: `attendanceText`, `teamsText`); falta o botão nas telas, abrindo a folha de
compartilhamento do Android (WhatsApp aparece lá).

## Contexto
- Turma: `lib/features/turma/turma_screen.dart` + `turma_state.dart` (`roster.confirmed`, `roster.waitlist` ou
  equivalente, `capacity`, `occurrenceDate`, nome da turma; nomes dos jogadores: confira como a tela os exibe).
- Sorteio: `lib/features/draw/draw_screen.dart` + `draw_state.dart` (`liveDrawResult.teams` = N listas de ids,
  nomes via `l10n.drawNTeamName(letter)`, `allPlayers` com nomes; modo capitães = 2 times draft).
- Botões no topo seguem o padrão visual dos ícones 44×44 já existentes nessas telas (ex.: botão da fila e de
  configurações na `TurmaScreen`).

## Requisitos
1. Dependência `share_plus` (versão estável mais recente compatível) no `pubspec.yaml`; `just deps`.
2. `lib/ui/share.dart`: interface `TextSharer { Future<void> share(String text); }`, implementação real com
   `SharePlus.instance.share(ShareParams(text: text))` (ou a API da versão instalada), exceções ignoradas; provider
   `textSharerProvider`.
3. Turma: botão de compartilhar (ícone `Icons.share`, rótulo de acessibilidade l10n) ao lado do botão da fila →
   `attendanceText(turmaName, date, confirmed: nomes, waitlist: nomes, capacity)`.
4. Sorteio: botão de compartilhar no cabeçalho → `teamsText(teams: [(name: 'Time A', players: nomes)...])` com os
   times do modo ativo; desabilitado se não houver times.
5. Textos novos (só rótulos de acessibilidade/tooltip) no FIM de `lib/l10n/app_pt.arb` e `app_en.arb` (prefixo
   `share`), depois `.toolchain/bin/flutter gen-l10n`. O conteúdo das mensagens vem de `share_text.dart` (não traduza).

## Escopo
- Alterar: `pubspec.yaml`, `pubspec.lock`, `lib/ui/share.dart` (novo), `lib/features/turma/turma_screen.dart`,
  `lib/features/draw/draw_screen.dart`, `lib/l10n/`, `test/ui/`, `test/features/turma/`, `test/features/draw/`.
- NÃO alterar: `lib/core/`, `lib/data/`, `lib/app/`, controllers/providers/state das features
  (`*_controller.dart`, `*_provider.dart`, `*_state.dart`), `test/helpers/`.

## Testes (obrigatório)
Fake `TextSharer` (guarda o último texto) via override de `textSharerProvider`; `test/helpers/screen.dart`
(`testScreen`, `pumpScreen(seed:)`, `settle`), textos via `ptL10n`.
- Turma com 2 confirmados semeados: tocar em compartilhar → texto contém `✅ Confirmados (2` e os 2 nomes.
- Sorteio com 12 confirmados semeados: tocar em compartilhar → texto começa com `🏐 *Times sorteados*` e contém
  `*Time A*` e `*Time B*`.
Se `pumpScreen` não aceitar overrides, envolva com `ProviderScope(overrides: ...)` no próprio teste.

## Orçamento de tempo
Não rode a suíte inteira nem `just gate`. Rode só os arquivos de teste que criar/alterar (uma vez cada,
`LD_LIBRARY_PATH=$PWD/.sqlite/lib .toolchain/bin/flutter test --timeout 60s <arquivo>`) e
`.toolchain/bin/dart format lib test` ao final.

## Critério de pronto
- `just gate-feature turma draw` verde.
