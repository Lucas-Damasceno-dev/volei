import '../../core/draw/draw.dart';

/// Posição do jogador no vôlei.
enum PlayerPosition {
  setter('P', 'Levantador'),
  opposite('O', 'Oposto'),
  middle('C', 'Central'),
  outside('Pt', 'Ponteiro'),
  libero('L', 'Líbero');

  const PlayerPosition(this.shortCode, this.label);
  final String shortCode;
  final String label;
}

/// Dados de exibição de um jogador para a tela de sorteio/escolha.
class DrawPlayerInfo {
  const DrawPlayerInfo({
    required this.id,
    required this.name,
    required this.position,
    required this.rating,
    this.elo,
  });

  final String id;
  final String name;
  final PlayerPosition position;
  final double rating;
  final int? elo;

  bool get isSetter => position == PlayerPosition.setter;

  int get playerElo => elo ?? (rating * 400).round();

  String get ratingFormatted => rating.toStringAsFixed(1).replaceAll('.', ',');

  DrawPlayer toDrawPlayer() => DrawPlayer(id, rating, isSetter: isSetter);
}

/// Seed inicial padrão conforme protótipo (docs/design/v2/Escolha-v2.dc.html).
const int defaultDrawSeed = 0x4F2A91C3;
