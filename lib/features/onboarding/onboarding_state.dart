import 'package:flutter/foundation.dart';

import 'fixtures.dart';

/// Estado em memória do fluxo de onboarding.
@immutable
class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.use = OnboardingUseMode.create,
    this.inviteCode = '',
    this.notifAllowed,
    this.micAllowed,
  });

  /// Passo atual (0 = apresentação, 1 = como usar, 2 = permissões).
  final int step;

  /// Modo de uso selecionado.
  final OnboardingUseMode use;

  /// Código ou link de convite preenchido (se use == join).
  final String inviteCode;

  /// Estado da permissão de notificações (true = permitido, false = agora não, null = pendente).
  final bool? notifAllowed;

  /// Estado da permissão de microfone (true = permitido, false = agora não, null = pendente).
  final bool? micAllowed;

  bool get canBack => step > 0;
  bool get showInviteCode => use == OnboardingUseMode.join;

  OnboardingState copyWith({
    int? step,
    OnboardingUseMode? use,
    String? inviteCode,
    Object? notifAllowed = _sentinel,
    Object? micAllowed = _sentinel,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      use: use ?? this.use,
      inviteCode: inviteCode ?? this.inviteCode,
      notifAllowed: identical(notifAllowed, _sentinel)
          ? this.notifAllowed
          : notifAllowed as bool?,
      micAllowed: identical(micAllowed, _sentinel)
          ? this.micAllowed
          : micAllowed as bool?,
    );
  }

  static const Object _sentinel = Object();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OnboardingState &&
          runtimeType == other.runtimeType &&
          step == other.step &&
          use == other.use &&
          inviteCode == other.inviteCode &&
          notifAllowed == other.notifAllowed &&
          micAllowed == other.micAllowed;

  @override
  int get hashCode =>
      Object.hash(step, use, inviteCode, notifAllowed, micAllowed);
}
