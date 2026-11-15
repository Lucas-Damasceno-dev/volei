/// Informações de perfil padrão para exibição em configurações.
class UserProfileFixture {
  const UserProfileFixture({
    required this.name,
    required this.initials,
    required this.subtitle,
  });

  final String name;
  final String initials;
  final String subtitle;
}

const defaultUserProfile = UserProfileFixture(
  name: 'Meu perfil',
  initials: 'LD',
  subtitle: 'Ponteiro · destro · admin do Vôlei de Quinta',
);
