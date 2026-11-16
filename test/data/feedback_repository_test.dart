import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/feedback_repository.dart';

void main() {
  late AppDatabase db;
  late FeedbackRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = FeedbackRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('FeedbackRepository', () {
    test('CRUD de feedback com anexos JSON e atualização de status', () async {
      await repo.submitFeedback(
        id: 'fb-1',
        tipo: 'bug',
        texto: 'Placar travou no 24x24',
        images: ['/tmp/screenshot.png'],
        audioPath: '/tmp/audio.m4a',
        status: 'sent',
      );

      final fb = await repo.getFeedback('fb-1');
      expect(fb, isNotNull);
      expect(fb!.tipo, equals('bug'));
      expect(fb.texto, equals('Placar travou no 24x24'));
      expect(fb.anexos, contains('/tmp/screenshot.png'));
      expect(fb.anexos, contains('/tmp/audio.m4a'));
      expect(fb.status, equals('sent'));

      await repo.updateFeedbackStatus('fb-1', 'in_analysis');
      expect((await repo.getFeedback('fb-1'))!.status, equals('in_analysis'));

      await repo.updateFeedbackStatus('fb-1', 'resolved');
      expect((await repo.getFeedback('fb-1'))!.status, equals('resolved'));

      final all = await repo.getAllFeedback();
      expect(all.length, equals(1));

      await repo.deleteFeedback('fb-1');
      expect(await repo.getFeedback('fb-1'), isNull);
    });
  });
}
