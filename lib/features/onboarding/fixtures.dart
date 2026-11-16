import 'package:flutter/foundation.dart';

/// Modos de uso disponíveis no passo 1 do onboarding.
enum OnboardingUseMode {
  create('create'),
  join('join'),
  solo('solo');

  const OnboardingUseMode(this.id);
  final String id;
}

/// Representação de uma opção de uso da tela de onboarding.
@immutable
class OnboardingOption {
  const OnboardingOption({
    required this.mode,
    required this.glyph,
    required this.title,
    required this.desc,
  });

  final OnboardingUseMode mode;
  final String glyph;
  final String title;
  final String desc;
}

/// Representação visual de um pedido de permissão do passo 2 do onboarding.
@immutable
class OnboardingPermissionInfo {
  const OnboardingPermissionInfo({
    required this.key,
    required this.glyph,
    required this.title,
    required this.why,
  });

  final String key;
  final String glyph;
  final String title;
  final String why;
}

/// Opções padrões do passo 1 ("Como você vai usar?").
const List<OnboardingOption> defaultOnboardingOptions = [
  OnboardingOption(
    mode: OnboardingUseMode.create,
    glyph: '+',
    title: 'Criar uma turma',
    desc: 'Sou quem organiza a pelada ou o time',
  ),
  OnboardingOption(
    mode: OnboardingUseMode.join,
    glyph: '→',
    title: 'Entrar com convite',
    desc: 'Recebi um link ou código da turma',
  ),
  OnboardingOption(
    mode: OnboardingUseMode.solo,
    glyph: '#',
    title: 'Só marcar placar',
    desc: 'Sem turma: placar, scout e regras',
  ),
];

/// Lista das duas permissões explicadas no passo 2.
const List<OnboardingPermissionInfo> defaultOnboardingPermissions = [
  OnboardingPermissionInfo(
    key: 'notif',
    glyph: '!',
    title: 'Notificações',
    why: 'Avisar quando a lista abrir, quando você sair da espera e lembrar do jogo.',
  ),
  OnboardingPermissionInfo(
    key: 'mic',
    glyph: '◉',
    title: 'Microfone',
    why: 'Só para mandar feedback em áudio. Nunca grava sem você tocar.',
  ),
];
