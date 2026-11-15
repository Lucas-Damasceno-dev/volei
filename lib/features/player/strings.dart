/// Strings em português (pt-BR) da tela de perfil do jogador.
abstract final class PlayerStrings {
  static const kickerGuest = 'CONVIDADO · VÔLEI DE QUINTA';
  static const kickerMember = 'MEMBRO · VÔLEI DE QUINTA';
  static const back = 'Voltar';
  static const changePhoto = 'Trocar foto';

  // Perfil
  static const nameLabel = 'NOME';
  static const nicknameLabel = 'APELIDO NO PLACAR';

  // Tipo
  static const typeSection = 'TIPO';
  static const typeApp = 'Tem o app';
  static const typeGuest = 'Convidado (sem app)';
  static const guestNotice =
      'Convidado não precisa instalar nada: o admin confirma a presença por '
      'ele e ele entra no sorteio, na fila e no scout normalmente.';
  static const inviteToApp = 'Convidar para o app (leva o histórico junto)';

  // Posição e mão
  static const preferredPositionSection = 'POSIÇÃO PREFERIDA';
  static const dominantHandSection = 'MÃO DOMINANTE';
  static const positionSetter = 'Levantador';
  static const positionOpposite = 'Oposto';
  static const positionMiddle = 'Central';
  static const positionOutside = 'Ponteiro';
  static const positionLibero = 'Líbero';
  static const positionAny = 'Qualquer';
  static const handRight = 'Destro';
  static const handLeft = 'Canhoto';

  // Fundamentos
  static const skillsSection = 'NOTAS POR FUNDAMENTO';
  static const scoutHint = 'scout entre parênteses';
  static const skillServe = 'Saque';
  static const skillReception = 'Recepção';
  static const skillSet = 'Levant.';
  static const skillAttack = 'Ataque';
  static const skillBlock = 'Bloqueio';
  static const skillDig = 'Defesa';
  static const skillsFootnote =
      'A nota final mistura a sua com o scout: quanto mais jogos com scout, '
      'mais peso para os números.';

  // Privacidade
  static const privacyTitle = 'Notas: admins e o próprio jogador';
  static const privacySubtitle =
      'O jogador vê as próprias; ninguém vê a nota dos outros';
  static const privacyAction = 'Alterar';

  // Salvar
  static const save = 'SALVAR';
  static const saved = 'Salvo ✓';

  // Acessibilidade
  static String skillRatingAria(String skillName) => 'Nota de $skillName';
  static String skillDotAria(String skillName, int rating) =>
      '$skillName $rating';
}
