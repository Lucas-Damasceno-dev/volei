import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/ui/share.dart';

class FakeTextSharer implements TextSharer {
  String? lastSharedText;
  int callCount = 0;

  @override
  Future<void> share(String text) async {
    lastSharedText = text;
    callCount++;
  }
}

void main() {
  test('textSharerProvider retorna SharePlusTextSharer por padrão', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final sharer = container.read(textSharerProvider);
    expect(sharer, isA<SharePlusTextSharer>());
  });

  test(
    'SharePlusTextSharer captura e ignora exceções silenciosamente',
    () async {
      const sharer = SharePlusTextSharer();
      await expectLater(sharer.share('mensagem'), completes);
    },
  );

  test(
    'FakeTextSharer registra chamadas e último texto compartilhado',
    () async {
      final fake = FakeTextSharer();
      await fake.share('Vôlei');
      expect(fake.callCount, 1);
      expect(fake.lastSharedText, 'Vôlei');
    },
  );
}
