# Tela sempre ligada no placar (scout) e no player de treino

## Objetivo
No meio de um set o mesário passa minutos sem tocar na tela e o Android bloqueia o celular. Enquanto
`ScoutScreen` ou `DrillPlayerScreen` estiverem abertas, a tela não pode apagar; ao sair, volta ao normal.

## Contexto
- Telas: `lib/features/scout/scout_screen.dart` (`ScoutScreen`, `ConsumerWidget`),
  `lib/features/drill_player/drill_player_screen.dart` (`DrillPlayerScreen`, `ConsumerStatefulWidget`).
- Widgets compartilhados: `lib/ui/` (ex.: `lib/ui/widgets.dart`). Riverpod 3.
- Testes de tela: `test/helpers/screen.dart` (`testScreen`, `pumpScreen`, `settle`).

## Requisitos
1. Dependência `wakelock_plus` (versão estável mais recente compatível) no `pubspec.yaml`; `just deps`.
2. `lib/ui/keep_screen_on.dart`:
   - interface `ScreenWake { Future<void> enable(); Future<void> disable(); }` e implementação real com
     `WakelockPlus.enable()/disable()` (capture e ignore exceções — sem plugin em teste/desktop não pode quebrar);
   - `final screenWakeProvider = Provider<ScreenWake>((ref) => const WakelockScreenWake());`
   - widget `KeepScreenOn({required Widget child})` (`ConsumerStatefulWidget`): `enable()` em `initState`,
     `disable()` em `dispose`.
3. Envolva o conteúdo de `ScoutScreen` e de `DrillPlayerScreen` com `KeepScreenOn` (mudança mínima no `build`).
4. Android: nada extra além do plugin (ele já declara a permissão `WAKE_LOCK` se precisar; confira e documente
   em "Dúvidas e riscos" se tiver que mexer em `android/`).

## Escopo
- Alterar: `pubspec.yaml`, `pubspec.lock`, `lib/ui/keep_screen_on.dart` (novo), `lib/features/scout/scout_screen.dart`,
  `lib/features/drill_player/drill_player_screen.dart`, `test/ui/` (novo), `test/features/scout/`,
  `test/features/drill_player/`.
- NÃO alterar: `lib/core/`, `lib/data/`, `lib/app/`, `lib/l10n/`, providers/controllers das features, `test/helpers/`.

## Testes (obrigatório)
- `test/ui/keep_screen_on_test.dart`: com um `FakeScreenWake` (conta chamadas) via override de `screenWakeProvider`,
  montar `KeepScreenOn` → `enable` 1×; desmontar → `disable` 1×.
- Os testes existentes de scout e drill_player continuam verdes (se o plugin quebrar algum, sobrescreva
  `screenWakeProvider` com o fake no teste — sem alterar `test/helpers/`).

## Orçamento de tempo
Não rode a suíte inteira nem `just gate`. Rode só `test/ui/keep_screen_on_test.dart` e, uma vez,
`test/features/scout test/features/drill_player`; `.toolchain/bin/dart format lib test` ao final.

## Critério de pronto
- `just gate-feature scout drill_player` verde e `.toolchain/bin/flutter test --timeout 60s test/ui` verde.
