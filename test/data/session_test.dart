import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/data.dart';

import '../helpers/db.dart';

void main() {
  test(
    'currentTurmaProvider: null com banco vazio, turma após criar',
    () async {
      final db = memoryDb();
      addTearDown(db.close);
      final c = ProviderContainer(overrides: [dbOverride(db)]);
      addTearDown(c.dispose);

      final sub = c.listen(currentTurmaProvider, (_, _) {});
      addTearDown(sub.close);
      expect(await c.read(currentTurmaProvider.future), isNull);

      await c
          .read(turmaRepositoryProvider)
          .createTurma(
            TurmasCompanion.insert(
              id: 't1',
              nome: 'Quinta',
              weekday: 4,
              hour: 19,
            ),
          );
      c.invalidate(currentTurmaProvider);
      expect((await c.read(currentTurmaProvider.future))?.nome, 'Quinta');
    },
  );

  test('playersProvider: lista vazia com banco vazio', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final c = ProviderContainer(overrides: [dbOverride(db)]);
    addTearDown(c.dispose);
    final sub = c.listen(playersProvider, (_, _) {});
    addTearDown(sub.close);
    expect(await c.read(playersProvider.future), isEmpty);
  });
}
