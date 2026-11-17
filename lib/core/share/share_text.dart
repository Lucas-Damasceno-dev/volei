/// Formatador puro de texto para compartilhamento no WhatsApp.
///
/// Gera mensagens formatadas com markdown do WhatsApp (*negrito*, _itálico_)
/// para lista de presença, times sorteados, fila e resultado de partidas.
///
/// Domínio puro: sem dependência de Flutter.
library;

/// Formata a lista de presença da turma para o WhatsApp.
///
/// Data em formato `dd/MM` com zero à esquerda.
/// Com capacidade: `✅ Confirmados (N/capacidade)`.
/// Sem capacidade: `✅ Confirmados (N)`.
/// Seção de espera é omitida se vazia.
/// Se não houver confirmados, exibe `_Ninguém confirmado ainda_`.
String attendanceText({
  required String turmaName,
  required DateTime date,
  required List<String> confirmed,
  required List<String> waitlist,
  int? capacity,
}) {
  final buffer = StringBuffer();
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  buffer.write('🏐 *$turmaName* — $day/$month\n');

  final capacityPart = capacity != null ? '/$capacity' : '';
  buffer.write('✅ Confirmados (${confirmed.length}$capacityPart)');

  if (confirmed.isNotEmpty) {
    for (var i = 0; i < confirmed.length; i++) {
      buffer.write('\n${i + 1}. ${confirmed[i]}');
    }
  } else {
    buffer.write('\n_Ninguém confirmado ainda_');
  }

  if (waitlist.isNotEmpty) {
    buffer.write('\n\n⏳ Espera (${waitlist.length})');
    for (var i = 0; i < waitlist.length; i++) {
      buffer.write('\n${i + 1}. ${waitlist[i]}');
    }
  }

  return buffer.toString();
}

/// Formata a lista de times sorteados e banco de reservas.
///
/// Linha do banco é omitida se [bench] estiver vazio.
String teamsText({
  required List<({String name, List<String> players})> teams,
  List<String> bench = const [],
}) {
  final buffer = StringBuffer('🏐 *Times sorteados*');

  for (final team in teams) {
    buffer.write('\n\n*${team.name}* (${team.players.length})');
    for (final player in team.players) {
      buffer.write('\n• $player');
    }
  }

  if (bench.isNotEmpty) {
    buffer.write('\n\n🪑 Banco: ${bench.join(', ')}');
  }

  return buffer.toString();
}

/// Formata a fila de espera dos próximos times.
///
/// Se a fila estiver vazia, retorna `🔁 *Fila*\n_Fila vazia_`.
String queueText({required List<({String name, List<String> players})> queue}) {
  final buffer = StringBuffer('🔁 *Fila*');

  if (queue.isEmpty) {
    buffer.write('\n_Fila vazia_');
    return buffer.toString();
  }

  for (var i = 0; i < queue.length; i++) {
    final team = queue[i];
    final playersStr = team.players.isEmpty
        ? ''
        : ' — ${team.players.join(', ')}';
    buffer.write('\n${i + 1}º ${team.name}$playersStr');
  }

  return buffer.toString();
}

/// Formata o resultado de uma partida e os placares de cada set.
///
/// Placar de sets calculado a partir de [sets].
/// Se empatar em sets (ou não houver sets), usa `🤝` no lugar de `🏆`.
/// Sem sets, exibe apenas a linha do título com `0 × 0`.
String matchResultText({
  required String homeName,
  required String awayName,
  required List<(int home, int away)> sets,
}) {
  var homeSetsWon = 0;
  var awaySetsWon = 0;
  for (final s in sets) {
    if (s.$1 > s.$2) {
      homeSetsWon++;
    } else if (s.$2 > s.$1) {
      awaySetsWon++;
    }
  }

  final icon = (homeSetsWon == awaySetsWon) ? '🤝' : '🏆';
  final title = '$icon *$homeName $homeSetsWon × $awaySetsWon $awayName*';

  if (sets.isEmpty) {
    return title;
  }

  final setsLine = sets.map((s) => '${s.$1}-${s.$2}').join(' · ');
  return '$title\nSets: $setsLine';
}
