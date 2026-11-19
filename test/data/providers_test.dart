import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/data/data.dart';

void main() {
  test('providers Riverpod instanciam repositórios vinculados ao banco', () {
    final memoryDb = AppDatabase(NativeDatabase.memory());
    addTearDown(memoryDb.close);

    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(memoryDb)],
    );
    addTearDown(container.dispose);

    expect(container.read(databaseProvider), equals(memoryDb));
    expect(container.read(playerRepositoryProvider), isA<PlayerRepository>());
    expect(container.read(turmaRepositoryProvider), isA<TurmaRepository>());
    expect(
      container.read(attendanceRepositoryProvider),
      isA<AttendanceRepository>(),
    );
    expect(container.read(matchRepositoryProvider), isA<MatchRepository>());
    expect(
      container.read(matchEventRepositoryProvider),
      isA<MatchEventRepository>(),
    );
    expect(container.read(drillRepositoryProvider), isA<DrillRepository>());
    expect(
      container.read(feedbackRepositoryProvider),
      isA<FeedbackRepository>(),
    );
    expect(
      container.read(peladaSessionRepositoryProvider),
      isA<PeladaSessionRepository>(),
    );
    expect(
      container.read(notificationRepositoryProvider),
      isA<NotificationRepository>(),
    );
    expect(
      container.read(preferencesRepositoryProvider),
      isA<PreferencesRepository>(),
    );
  });
}
