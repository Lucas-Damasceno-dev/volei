import '../../core/turma/turma.dart';

/// Recorrência padrão da turma: toda quinta às 19:30, 18 vagas.
const defaultTurmaRecurrence = Recurrence(
  weekday: DateTime.thursday,
  hour: 19,
  minute: 30,
  capacity: 18,
  openHoursBefore: 48,
  fixedPriorityHours: 24,
);
