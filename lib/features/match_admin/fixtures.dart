import '../../core/match/match.dart';
import 'match_admin_state.dart';

/// Jogadores padrão em quadra para a partida do protótipo.
const defaultOnCourt = ['Bruno', 'Diego', 'Caio', 'Rafael', 'Edu', 'Fábio'];

/// Jogadores padrão no banco para a partida do protótipo.
const defaultBench = ['Marcos', 'Gui', 'Kauã'];

/// Gera os 18 ralis iniciais reproduzindo exatamente o protótipo `Partida-v2.dc.html`.
List<MatchHistoryItem> createInitialHistoryItems() {
  const seq = 'ABAABBABAAABABBAAB';
  const textsA = [
    'Ataque #7 Rafael',
    'Bloqueio #12 Caio',
    'Erro de saque Azul',
    'Ataque #4 Diego',
  ];
  const textsB = [
    'Erro de ataque #9 Edu',
    'Ataque Azul',
    'Ace Azul',
    'Bloqueio Azul',
  ];

  final items = <MatchHistoryItem>[];
  var scoreA = 0;
  var scoreB = 0;

  for (var i = 0; i < seq.length; i++) {
    final isA = seq[i] == 'A';
    if (isA) {
      scoreA++;
    } else {
      scoreB++;
    }
    final text = isA ? textsA[i % 4] : textsB[i % 4];
    final side = isA ? Side.home : Side.away;
    items.add(
      MatchHistoryItem(
        id: 'r$i',
        seq: i + 1,
        kind: MatchHistoryItemKind.point,
        text: text,
        side: side,
        targetSeq: i + 1,
        score: '$scoreA–$scoreB',
      ),
    );
  }

  return items;
}

/// Gera o log correspondente de `MatchEvent` do core a partir dos ralis iniciais.
List<MatchEvent> createInitialCoreLog() {
  const seq = 'ABAABBABAAABABBAAB';
  return [
    for (var i = 0; i < seq.length; i++)
      RallyWon(i + 1, seq[i] == 'A' ? Side.home : Side.away),
  ];
}
