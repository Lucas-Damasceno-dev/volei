import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/drill_repository.dart';
import 'package:volei/features/drill_editor/drill_model.dart';

void main() {
  late AppDatabase db;
  late DrillRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DrillRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('DrillRepository', () {
    test('salva e recupera Drill em JSON com items e steps', () async {
      const drill = Drill(
        id: 'drill-1',
        title: 'Aquecimento Rápido',
        duration: '10 min',
        reps: '2 × 15 rep.',
        level: 'Iniciante',
        focus: 'Manchete',
        items: [
          DrillItem(id: 'item-1', type: 'cone', x: 0.25, y: 0.75, txt: 'C1'),
          DrillItem(id: 'item-2', type: 'ball', x: 0.5, y: 0.5),
        ],
        steps: [
          DrillStep(
            name: 'Deslocamento lateral',
            note: 'Tocar o cone e voltar',
          ),
        ],
      );

      await repo.saveDrill(drill);

      final loaded = await repo.getDrill('drill-1');
      expect(loaded, isNotNull);
      expect(loaded!.id, equals('drill-1'));
      expect(loaded.title, equals('Aquecimento Rápido'));
      expect(loaded.items.length, equals(2));
      expect(loaded.items[0].type, equals('cone'));
      expect(loaded.items[0].txt, equals('C1'));
      expect(loaded.steps.length, equals(1));
      expect(loaded.steps[0].name, equals('Deslocamento lateral'));

      // Equality
      expect(loaded, equals(drill));

      final all = await repo.getAllDrills();
      expect(all.length, equals(1));
      expect(all.first, equals(drill));

      await repo.deleteDrill('drill-1');
      expect(await repo.getDrill('drill-1'), isNull);
    });
  });
}
