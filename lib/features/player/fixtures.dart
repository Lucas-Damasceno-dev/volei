import '../../core/rating/rating.dart';
import 'strings.dart';

/// Tipo de vínculo do jogador na turma.
enum PlayerType {
  /// Membro que tem o app instalado.
  app,

  /// Convidado gerenciado pelo admin da pelada.
  guest,
}

/// Posição preferida do jogador em quadra.
enum PlayerPosition {
  setter('P', PlayerStrings.positionSetter),
  opposite('O', PlayerStrings.positionOpposite),
  middleBlocker('C', PlayerStrings.positionMiddle),
  outsideHitter('Pt', PlayerStrings.positionOutside),
  libero('L', PlayerStrings.positionLibero),
  any('*', PlayerStrings.positionAny);

  const PlayerPosition(this.code, this.label);

  final String code;
  final String label;

  static PlayerPosition fromCode(String code) {
    return PlayerPosition.values.firstWhere(
      (p) => p.code == code,
      orElse: () => PlayerPosition.any,
    );
  }
}

/// Mão dominante do jogador.
enum DominantHand {
  right('D', PlayerStrings.handRight),
  left('C', PlayerStrings.handLeft);

  const DominantHand(this.code, this.label);

  final String code;
  final String label;

  static DominantHand fromCode(String code) {
    return DominantHand.values.firstWhere(
      (h) => h.code == code,
      orElse: () => DominantHand.right,
    );
  }
}

/// Metadados de exibição de um fundamento na tela de perfil.
class SkillMeta {
  const SkillMeta({
    required this.skill,
    required this.label,
    required this.scoutDisplay,
    required this.defaultRating,
  });

  final Skill skill;
  final String label;
  final String scoutDisplay;
  final int defaultRating;
}

/// Fundamentos na ordem do protótipo (docs/design/v2/Jogador-v2.dc.html).
const defaultSkillsList = <SkillMeta>[
  SkillMeta(
    skill: Skill.serve,
    label: PlayerStrings.skillServe,
    scoutDisplay: '(3,2)',
    defaultRating: 3,
  ),
  SkillMeta(
    skill: Skill.reception,
    label: PlayerStrings.skillReception,
    scoutDisplay: '(3,8)',
    defaultRating: 4,
  ),
  SkillMeta(
    skill: Skill.set,
    label: PlayerStrings.skillSet,
    scoutDisplay: '—',
    defaultRating: 2,
  ),
  SkillMeta(
    skill: Skill.attack,
    label: PlayerStrings.skillAttack,
    scoutDisplay: '(2,9)',
    defaultRating: 3,
  ),
  SkillMeta(
    skill: Skill.block,
    label: PlayerStrings.skillBlock,
    scoutDisplay: '(2,1)',
    defaultRating: 2,
  ),
  SkillMeta(
    skill: Skill.dig,
    label: PlayerStrings.skillDig,
    scoutDisplay: '(3,6)',
    defaultRating: 4,
  ),
];

/// Notas iniciais padrão do protótipo.
final defaultPlayerRatings = Map<Skill, int>.unmodifiable({
  for (final meta in defaultSkillsList) meta.skill: meta.defaultRating,
});
