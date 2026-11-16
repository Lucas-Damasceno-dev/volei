import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/turma_repository.dart';

void main() {
  late AppDatabase db;
  late TurmaRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TurmaRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('TurmaRepository', () {
    test('CRUD de turma e conversão para Recurrence', () async {
      await repo.createTurma(
        TurmasCompanion.insert(
          id: 't-1',
          nome: 'Pelada de Terça',
          local: const Value('Ginásio Poliesportivo'),
          weekday: DateTime.tuesday,
          hour: 20,
          minute: const Value(30),
          capacity: const Value(18),
          openHoursBefore: const Value(48),
          fixedPriorityHours: const Value(24),
        ),
      );

      final turma = await repo.getTurma('t-1');
      expect(turma, isNotNull);
      expect(turma!.nome, equals('Pelada de Terça'));
      expect(turma.local, equals('Ginásio Poliesportivo'));

      final rec = TurmaRepository.toRecurrence(turma);
      expect(rec.weekday, equals(DateTime.tuesday));
      expect(rec.hour, equals(20));
      expect(rec.minute, equals(30));
      expect(rec.capacity, equals(18));
      expect(rec.openHoursBefore, equals(48));
      expect(rec.fixedPriorityHours, equals(24));

      // Update
      await repo.updateTurma(
        turma
            .toCompanion(true)
            .copyWith(
              nome: const Value('Pelada de Terça Noturna'),
              capacity: const Value(24),
            ),
      );
      final updated = await repo.getTurma('t-1');
      expect(updated!.nome, equals('Pelada de Terça Noturna'));
      expect(updated.capacity, equals(24));

      // Delete
      await repo.deleteTurma('t-1');
      expect(await repo.getTurma('t-1'), isNull);
    });

    test('CRUD de ocorrências da turma', () async {
      await repo.createTurma(
        TurmasCompanion.insert(
          id: 't-1',
          nome: 'Turma A',
          weekday: 2,
          hour: 19,
        ),
      );

      final date = DateTime(2026, 11, 17, 19, 0);
      await repo.createOccurrence(
        OccurrencesCompanion.insert(
          id: 'occ-1',
          turmaId: 't-1',
          data: date,
          cancelada: const Value(false),
        ),
      );

      final occ = await repo.getOccurrence('occ-1');
      expect(occ, isNotNull);
      expect(occ!.data, equals(date));
      expect(occ.cancelada, isFalse);

      await repo.setOccurrenceCancelled('occ-1', true);
      final cancelled = await repo.getOccurrence('occ-1');
      expect(cancelled!.cancelada, isTrue);

      final list = await repo.getOccurrences('t-1');
      expect(list.length, equals(1));

      await repo.deleteOccurrence('occ-1');
      expect(await repo.getOccurrence('occ-1'), isNull);
    });
  });
}
