import 'package:flutter/foundation.dart';

import 'strings.dart';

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
    glyph: OnboardingStrings.useCreateGlyph,
    title: OnboardingStrings.useCreateTitle,
    desc: OnboardingStrings.useCreateDesc,
  ),
  OnboardingOption(
    mode: OnboardingUseMode.join,
    glyph: OnboardingStrings.useJoinGlyph,
    title: OnboardingStrings.useJoinTitle,
    desc: OnboardingStrings.useJoinDesc,
  ),
  OnboardingOption(
    mode: OnboardingUseMode.solo,
    glyph: OnboardingStrings.useSoloGlyph,
    title: OnboardingStrings.useSoloTitle,
    desc: OnboardingStrings.useSoloDesc,
  ),
];

/// Lista das duas permissões explicadas no passo 2.
const List<OnboardingPermissionInfo> defaultOnboardingPermissions = [
  OnboardingPermissionInfo(
    key: 'notif',
    glyph: OnboardingStrings.permNotifGlyph,
    title: OnboardingStrings.permNotifTitle,
    why: OnboardingStrings.permNotifWhy,
  ),
  OnboardingPermissionInfo(
    key: 'mic',
    glyph: OnboardingStrings.permMicGlyph,
    title: OnboardingStrings.permMicTitle,
    why: OnboardingStrings.permMicWhy,
  ),
];
