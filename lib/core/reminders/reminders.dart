/// Lembretes locais da próxima pelada: abertura da lista e aviso do jogo.
///
/// Domínio puro: sem dependência de Flutter.
library;

const kindListOpened = 'list_opened';
const kindGameReminder = 'game_reminder';

/// Tipos reagendados a cada mudança de turma/configuração.
const scheduledKinds = {kindListOpened, kindGameReminder};

/// Antecedência padrão do aviso do jogo.
const defaultGameLead = Duration(hours: 2);

class Reminder {
  const Reminder({
    required this.id,
    required this.osId,
    required this.kind,
    required this.at,
  });

  /// Id estável no feed do app (`<kind>:<occurrenceId>`).
  final String id;

  /// Id numérico para o agendador do sistema (um por tipo).
  final int osId;
  final String kind;
  final DateTime at;
}

/// Lembretes futuros (depois de [now]) da ocorrência; vazio se cancelada.
List<Reminder> planReminders({
  required String occurrenceId,
  required DateTime occurrenceAt,
  required int openHoursBefore,
  required DateTime now,
  bool cancelled = false,
  bool listOpened = true,
  bool gameReminder = true,
  Duration gameLead = defaultGameLead,
}) {
  if (cancelled) return const [];
  final opensAt = occurrenceAt.subtract(Duration(hours: openHoursBefore));
  final remindAt = occurrenceAt.subtract(gameLead);
  return [
    if (listOpened && opensAt.isAfter(now))
      Reminder(
        id: '$kindListOpened:$occurrenceId',
        osId: 1,
        kind: kindListOpened,
        at: opensAt,
      ),
    if (gameReminder && remindAt.isAfter(now))
      Reminder(
        id: '$kindGameReminder:$occurrenceId',
        osId: 2,
        kind: kindGameReminder,
        at: remindAt,
      ),
  ];
}
