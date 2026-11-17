import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/ui/keep_screen_on.dart';

class FakeScreenWake implements ScreenWake {
  int enableCalls = 0;
  int disableCalls = 0;

  @override
  Future<void> enable() async {
    enableCalls++;
  }

  @override
  Future<void> disable() async {
    disableCalls++;
  }
}

void main() {
  testWidgets('KeepScreenOn chama enable ao montar e disable ao desmontar', (
    tester,
  ) async {
    final fakeWake = FakeScreenWake();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [screenWakeProvider.overrideWithValue(fakeWake)],
        child: const MaterialApp(home: KeepScreenOn(child: Text('Tela ativa'))),
      ),
    );

    expect(find.text('Tela ativa'), findsOneWidget);
    expect(fakeWake.enableCalls, 1);
    expect(fakeWake.disableCalls, 0);

    // Desmonta o widget substituindo a raiz
    await tester.pumpWidget(const SizedBox());

    expect(fakeWake.enableCalls, 1);
    expect(fakeWake.disableCalls, 1);
  });

  test('WakelockScreenWake lida silenciosamente com ausência de plataforma em enable e disable', () async {
    const wake = WakelockScreenWake();
    await expectLater(wake.enable(), completes);
    await expectLater(wake.disable(), completes);
  });
}
