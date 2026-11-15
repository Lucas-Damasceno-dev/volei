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

/// Membros fixos (mensalistas) do protótipo (Turma-v2.dc.html).
const Set<String> defaultFixedMembers = {
  'Bruno',
  'Rafael',
  'Caio',
  'Gui',
  'Ícaro',
  'Fábio',
  'Hugo',
  'João',
  'Léo',
};

/// 18 jogadores confirmados inicialmente no protótipo.
const List<String> defaultConfirmedPlayers = [
  'Bruno',
  'Rafael',
  'Caio',
  'Gui',
  'Ícaro',
  'Fábio',
  'Hugo',
  'João',
  'Léo',
  'Diego',
  'Edu',
  'Kauã',
  'Marcos',
  'Tiago',
  'Vini',
  'Pedro',
  'Ana',
  'Rui',
];

/// Jogadores na lista de espera inicial no protótipo.
const List<String> defaultWaitingPlayers = ['Bia', 'Davi'];

/// Identificador padrão do usuário logado no app.
const String defaultCurrentUserId = 'Você';

/// Data de referência da pelada em exibição (qui 19 nov).
final DateTime defaultOccurrenceDate = DateTime(2026, 11, 19, 19, 30);

/// Datas inicialmente canceladas no protótipo (10/12 no índice 2).
final Set<DateTime> defaultCancelledDates = {DateTime(2026, 12, 10, 19, 30)};

/// Monta o [Roster] inicial da turma de exemplo.
Roster createInitialRoster({
  int capacity = 18,
  List<String> confirmed = defaultConfirmedPlayers,
  List<String> waiting = defaultWaitingPlayers,
  Set<String> fixedMembers = defaultFixedMembers,
  bool reserveActive = true,
}) => Roster(
  capacity: capacity,
  confirmed: List.unmodifiable(confirmed),
  waiting: List.unmodifiable(waiting),
  fixedMembers: fixedMembers,
  reserveActive: reserveActive,
);
