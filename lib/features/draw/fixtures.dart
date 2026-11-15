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
  });

  final String id;
  final String name;
  final PlayerPosition position;
  final double rating;

  bool get isSetter => position == PlayerPosition.setter;

  String get ratingFormatted => rating.toStringAsFixed(1).replaceAll('.', ',');

  DrawPlayer toDrawPlayer() => DrawPlayer(id, rating, isSetter: isSetter);
}

/// Seed inicial padrão conforme protótipo (docs/design/v2/Escolha-v2.dc.html).
const int defaultDrawSeed = 0x4F2A91C3;

/// Lista padrão de 12 jogadores do protótipo.
const List<DrawPlayerInfo> defaultTurma = [
  DrawPlayerInfo(
    id: 'Bruno',
    name: 'Bruno',
    position: PlayerPosition.setter,
    rating: 4.1,
  ),
  DrawPlayerInfo(
    id: 'Gui',
    name: 'Gui',
    position: PlayerPosition.setter,
    rating: 3.7,
  ),
  DrawPlayerInfo(
    id: 'Rafael',
    name: 'Rafael',
    position: PlayerPosition.opposite,
    rating: 4.3,
  ),
  DrawPlayerInfo(
    id: 'Hugo',
    name: 'Hugo',
    position: PlayerPosition.opposite,
    rating: 3.9,
  ),
  DrawPlayerInfo(
    id: 'Caio',
    name: 'Caio',
    position: PlayerPosition.middle,
    rating: 3.8,
  ),
  DrawPlayerInfo(
    id: 'Ícaro',
    name: 'Ícaro',
    position: PlayerPosition.middle,
    rating: 4.0,
  ),
  DrawPlayerInfo(
    id: 'Diego',
    name: 'Diego',
    position: PlayerPosition.outside,
    rating: 3.6,
  ),
  DrawPlayerInfo(
    id: 'João',
    name: 'João',
    position: PlayerPosition.outside,
    rating: 3.8,
  ),
  DrawPlayerInfo(
    id: 'Edu',
    name: 'Edu',
    position: PlayerPosition.outside,
    rating: 3.4,
  ),
  DrawPlayerInfo(
    id: 'Kauã',
    name: 'Kauã',
    position: PlayerPosition.outside,
    rating: 3.5,
  ),
  DrawPlayerInfo(
    id: 'Fábio',
    name: 'Fábio',
    position: PlayerPosition.libero,
    rating: 3.9,
  ),
  DrawPlayerInfo(
    id: 'Léo',
    name: 'Léo',
    position: PlayerPosition.libero,
    rating: 3.7,
  ),
];
