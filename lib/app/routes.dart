/// Caminhos de rota compartilhados entre telas (navegue com `context.go`).
abstract final class AppRoutes {
  static const home = '/';
  static const turma = '/turma';
  static const game = '/jogo';
  static const training = '/treinos';
  static const stats = '/stats';

  /// Fluxo de criação da primeira turma + cadastro de jogadores (tela cheia).
  static const turmaSetup = '/nova-turma';
  static const onboarding = '/onboarding';
}
