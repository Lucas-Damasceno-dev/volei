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

/// Próximas [count] datas da pelada a partir de [from] (inclusive, se o
/// horário ainda não passou), pulando as datas em [cancelled].
/// Lança [ArgumentError] se `count < 0` ou campos inválidos em [r].
List<DateTime> nextOccurrences(
  Recurrence r, {
  required DateTime from,
  required int count,
  Set<DateTime> cancelled = const {},
}) {
  throw UnimplementedError();
}

/// Quando a lista da data [occurrence] abre.
DateTime listOpensAt(Recurrence r, DateTime occurrence) {
  throw UnimplementedError();
}

/// Até quando a vaga dos fixos fica reservada para [occurrence].
DateTime fixedReserveEndsAt(Recurrence r, DateTime occurrence) {
  throw UnimplementedError();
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
    throw UnimplementedError();
  }

  bool get isFull => confirmed.length >= capacity;
}

/// Resultado de uma operação na lista.
typedef RosterChange = ({Roster roster, List<String> promoted});

/// Confirma [id]: entra direto se houver vaga para ele (fixo usa a própria
/// reserva; não fixo usa [Roster.openSpotsForGuests]); senão vai para a
/// espera. Quem já está na lista ou na espera não muda nada.
Roster confirmPresence(Roster roster, String id) {
  throw UnimplementedError();
}

/// Remove [id] (dos confirmados ou da espera) e promove da espera, na
/// ordem, enquanto houver vaga para cada um (mesma regra de vaga de
/// [confirmPresence]; se o primeiro da espera não couber, ninguém atrás
/// dele passa na frente). Retorna quem foi promovido.
RosterChange withdraw(Roster roster, String id) {
  throw UnimplementedError();
}

/// Encerra a reserva dos fixos e promove da espera para as vagas liberadas.
RosterChange releaseFixedReserve(Roster roster) {
  throw UnimplementedError();
}
