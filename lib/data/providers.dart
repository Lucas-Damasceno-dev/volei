import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';
import 'repositories/attendance_repository.dart';
import 'repositories/drill_repository.dart';
import 'repositories/feedback_repository.dart';
import 'repositories/match_event_repository.dart';
import 'repositories/match_repository.dart';
import 'repositories/notification_repository.dart';
import 'repositories/pelada_session_repository.dart';
import 'repositories/player_repository.dart';
import 'repositories/preferences_repository.dart';
import 'repositories/turma_repository.dart';

/// Provider do banco de dados SQLite Drift.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Provider do repositório de jogadores.
final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return PlayerRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de turmas e ocorrências.
final turmaRepositoryProvider = Provider<TurmaRepository>((ref) {
  return TurmaRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de presenças (attendance).
final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de partidas.
final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de eventos de rali (event sourcing).
final matchEventRepositoryProvider = Provider<MatchEventRepository>((ref) {
  return MatchEventRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de treinos e pranchetas (drills).
final drillRepositoryProvider = Provider<DrillRepository>((ref) {
  return DrillRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de feedbacks.
final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return FeedbackRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de sessões da pelada.
final peladaSessionRepositoryProvider = Provider<PeladaSessionRepository>((
  ref,
) {
  return PeladaSessionRepository(ref.watch(databaseProvider));
});

/// Provider do feed local de notificações.
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(databaseProvider));
});

/// Provider do repositório de preferências locais (chave/valor).
final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  return PreferencesRepository(ref.watch(databaseProvider));
});
