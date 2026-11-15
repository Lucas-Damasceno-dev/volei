/// Turma recorrente: datas da pelada e lista de presença com vagas e espera.
///
/// docs/PLANO.md, "Pelada social":
/// - A pelada se repete toda semana no mesmo dia/hora; cada data pode ser
///   cancelada (feriado, chuva).
/// - A lista abre [Recurrence.openHoursBefore] horas antes do jogo.
/// - Vagas limitadas; quem confirma com a lista cheia vai para a espera.
/// - Quando alguém confirmado desiste, o primeiro da espera é promovido.
/// - Membros fixos têm vaga **reservada** enquanto a reserva estiver ativa
///   (até [Recurrence.fixedPriorityHours] antes do jogo); depois, a reserva
///   é liberada e as vagas sobrando vão para a espera.
///
/// Datas são `DateTime` locais; comparação de "mesma data" ignora a hora.
/// Domínio puro: sem dependência de Flutter.
library;

class Recurrence {
  const Recurrence({
    required this.weekday,
    required this.hour,
    this.minute = 0,
    this.capacity = 18,
    this.openHoursBefore = 48,
    this.fixedPriorityHours = 24,
  });

  /// `DateTime.monday` (1) … `DateTime.sunday` (7).
  final int weekday;
  final int hour;
  final int minute;
  final int capacity;
  final int openHoursBefore;
  final int fixedPriorityHours;
}

void _validateRecurrence(Recurrence r) {
  if (r.weekday < DateTime.monday || r.weekday > DateTime.sunday) {
    throw ArgumentError.value(
      r.weekday,
      'weekday',
      'Dia da semana deve estar entre 1 (segunda) e 7 (domingo).',
    );
  }
  if (r.hour < 0 || r.hour > 23) {
    throw ArgumentError.value(r.hour, 'hour', 'Hora deve estar entre 0 e 23.');
  }
  if (r.minute < 0 || r.minute > 59) {
    throw ArgumentError.value(
      r.minute,
      'minute',
      'Minuto deve estar entre 0 e 59.',
    );
  }
  if (r.capacity < 1) {
    throw ArgumentError.value(
      r.capacity,
      'capacity',
      'Capacidade deve ser pelo menos 1.',
    );
  }
  if (r.openHoursBefore < 0) {
    throw ArgumentError.value(
      r.openHoursBefore,
      'openHoursBefore',
      'openHoursBefore não pode ser negativo.',
    );
  }
  if (r.fixedPriorityHours < 0) {
    throw ArgumentError.value(
      r.fixedPriorityHours,
      'fixedPriorityHours',
      'fixedPriorityHours não pode ser negativo.',
    );
  }
}

/// Próximas [count] datas da pelada a partir de [from] (inclusive, se o
/// horário ainda não passou), pulando as datas em [cancelled].
/// Lança [ArgumentError] se `count < 0` ou campos inválidos em [r].
List<DateTime> nextOccurrences(
  Recurrence r, {
  required DateTime from,
  required int count,
  Set<DateTime> cancelled = const {},
}) {
  if (count < 0) {
    throw ArgumentError.value(count, 'count', 'count não pode ser negativo.');
  }
  _validateRecurrence(r);

  if (count == 0) {
    return const [];
  }

  // Dias até o próximo dia da semana correspondente (0 a 6).
  var daysAhead = (r.weekday - from.weekday) % 7;
  if (daysAhead < 0) {
    daysAhead += 7;
  }

  var candidate = DateTime(
    from.year,
    from.month,
    from.day + daysAhead,
    r.hour,
    r.minute,
  );

  // Se cair no mesmo dia de `from` mas o horário já passou, avança uma semana.
  if (daysAhead == 0 && candidate.isBefore(from)) {
    candidate = DateTime(
      candidate.year,
      candidate.month,
      candidate.day + 7,
      r.hour,
      r.minute,
    );
  }

  final occurrences = <DateTime>[];
  var current = candidate;

  while (occurrences.length < count) {
    final isCancelled = cancelled.any(
      (c) =>
          c.year == current.year &&
          c.month == current.month &&
          c.day == current.day,
    );

    if (!isCancelled) {
      occurrences.add(current);
    }

    current = DateTime(
      current.year,
      current.month,
      current.day + 7,
      r.hour,
      r.minute,
    );
  }

  return List.unmodifiable(occurrences);
}

/// Quando a lista da data [occurrence] abre.
DateTime listOpensAt(Recurrence r, DateTime occurrence) {
  _validateRecurrence(r);
  return occurrence.subtract(Duration(hours: r.openHoursBefore));
}

/// Até quando a vaga dos fixos fica reservada para [occurrence].
DateTime fixedReserveEndsAt(Recurrence r, DateTime occurrence) {
  _validateRecurrence(r);
  return occurrence.subtract(Duration(hours: r.fixedPriorityHours));
}

/// Lista de presença de uma data (imutável).
class Roster {
  const Roster({
    required this.capacity,
    this.confirmed = const [],
    this.waiting = const [],
    this.fixedMembers = const {},
    this.reserveActive = true,
  });

  final int capacity;

  /// Confirmados, na ordem de confirmação.
  final List<String> confirmed;

  /// Espera, na ordem de chegada.
  final List<String> waiting;

  /// Membros fixos da turma.
  final Set<String> fixedMembers;

  /// Se as vagas dos fixos que ainda não confirmaram estão reservadas.
  final bool reserveActive;

  /// Vagas que um NÃO fixo pode ocupar agora: `capacity − confirmados −
  /// (fixos ainda não confirmados, se a reserva estiver ativa)`, mínimo 0.
  int get openSpotsForGuests {
    final reserved = reserveActive
        ? fixedMembers.difference(confirmed.toSet()).length
        : 0;
    final spots = capacity - confirmed.length - reserved;
    return spots > 0 ? spots : 0;
  }

  bool get isFull => confirmed.length >= capacity;
}

/// Resultado de uma operação na lista.
typedef RosterChange = ({Roster roster, List<String> promoted});

bool _hasSpotFor(Roster roster, String id) {
  if (roster.confirmed.length >= roster.capacity) {
    return false;
  }
  final isFixed = roster.fixedMembers.contains(id);
  if (isFixed && roster.reserveActive) {
    return true;
  }
  return roster.openSpotsForGuests > 0;
}

RosterChange _promoteWaiting(Roster roster) {
  final currentConfirmed = List<String>.from(roster.confirmed);
  final currentWaiting = List<String>.from(roster.waiting);
  final promoted = <String>[];

  while (currentWaiting.isNotEmpty) {
    final candidate = currentWaiting.first;
    final tempRoster = Roster(
      capacity: roster.capacity,
      confirmed: currentConfirmed,
      waiting: currentWaiting,
      fixedMembers: roster.fixedMembers,
      reserveActive: roster.reserveActive,
    );

    if (_hasSpotFor(tempRoster, candidate)) {
      currentWaiting.removeAt(0);
      currentConfirmed.add(candidate);
      promoted.add(candidate);
    } else {
      break;
    }
  }

  return (
    roster: Roster(
      capacity: roster.capacity,
      confirmed: List.unmodifiable(currentConfirmed),
      waiting: List.unmodifiable(currentWaiting),
      fixedMembers: roster.fixedMembers,
      reserveActive: roster.reserveActive,
    ),
    promoted: List.unmodifiable(promoted),
  );
}

/// Confirma [id]: entra direto se houver vaga para ele (fixo usa a própria
/// reserva; não fixo usa [Roster.openSpotsForGuests]); senão vai para a
/// espera. Quem já está na lista ou na espera não muda nada.
Roster confirmPresence(Roster roster, String id) {
  if (roster.confirmed.contains(id) || roster.waiting.contains(id)) {
    return roster;
  }

  if (_hasSpotFor(roster, id)) {
    return Roster(
      capacity: roster.capacity,
      confirmed: List.unmodifiable([...roster.confirmed, id]),
      waiting: List.unmodifiable(roster.waiting),
      fixedMembers: roster.fixedMembers,
      reserveActive: roster.reserveActive,
    );
  } else {
    return Roster(
      capacity: roster.capacity,
      confirmed: List.unmodifiable(roster.confirmed),
      waiting: List.unmodifiable([...roster.waiting, id]),
      fixedMembers: roster.fixedMembers,
      reserveActive: roster.reserveActive,
    );
  }
}

/// Remove [id] (dos confirmados ou da espera) e promove da espera, na
/// ordem, enquanto houver vaga para cada um (mesma regra de vaga de
/// [confirmPresence]; se o primeiro da espera não couber, ninguém atrás
/// dele passa na frente). Retorna quem foi promovido.
RosterChange withdraw(Roster roster, String id) {
  final inConfirmed = roster.confirmed.contains(id);
  final inWaiting = roster.waiting.contains(id);

  if (!inConfirmed && !inWaiting) {
    return (roster: roster, promoted: const []);
  }

  final nextConfirmed = inConfirmed
      ? roster.confirmed.where((item) => item != id).toList()
      : List<String>.from(roster.confirmed);

  final nextWaiting = inWaiting
      ? roster.waiting.where((item) => item != id).toList()
      : List<String>.from(roster.waiting);

  return _promoteWaiting(
    Roster(
      capacity: roster.capacity,
      confirmed: nextConfirmed,
      waiting: nextWaiting,
      fixedMembers: roster.fixedMembers,
      reserveActive: roster.reserveActive,
    ),
  );
}

/// Encerra a reserva dos fixos e promove da espera para as vagas liberadas.
RosterChange releaseFixedReserve(Roster roster) {
  if (!roster.reserveActive) {
    return (roster: roster, promoted: const []);
  }

  final updatedRoster = Roster(
    capacity: roster.capacity,
    confirmed: roster.confirmed,
    waiting: roster.waiting,
    fixedMembers: roster.fixedMembers,
    reserveActive: false,
  );

  return _promoteWaiting(updatedRoster);
}
