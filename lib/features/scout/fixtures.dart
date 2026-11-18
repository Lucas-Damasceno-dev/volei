import '../../l10n/l10n.dart';

/// Dados de exibição de um jogador para a tela de scout.
class ScoutPlayer {
  const ScoutPlayer({
    this.id = '',
    required this.number,
    this.name = '',
    required this.role,
  });

  final String id;
  final String number;
  final String name;
  final String role; // 'P', 'Pt', 'C', 'O', 'L'

  bool get isSetter => role == 'P';

  String displayName([AppLocalizations? l10n]) {
    if (name.isNotEmpty) return name;
    if (l10n != null) return l10n.scoutPlayerGeneric(number);
    return 'Jogador $number';
  }
}

/// Cria 6 vagas genéricas numeradas ("Jogador 1".."Jogador 6").
List<ScoutPlayer> createGenericScoutRoster([int count = 6]) {
  return List.generate(
    count,
    (i) => ScoutPlayer(
      number: '${i + 1}',
      name: '',
      role: i == 0 ? 'P' : (i == 5 ? 'L' : 'Pt'),
    ),
  );
}
