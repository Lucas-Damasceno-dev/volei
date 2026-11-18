import '../../l10n/l10n.dart';

const _teamColorKeys = ['orange', 'blue', 'green', 'purple', 'yellow', 'red'];

/// Nome do time pelo índice no sorteio, seguindo a cor (Laranja, Azul, Verde…),
/// como no protótipo. Mesma ordem da paleta de cores dos times.
String teamColorName(AppLocalizations l10n, int index) =>
    l10n.teamColorName(_teamColorKeys[index % _teamColorKeys.length]);
