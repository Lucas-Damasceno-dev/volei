import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fixtures.dart';
import 'onboarding_state.dart';

/// Notifier que gerencia as etapas e dados selecionados no fluxo de onboarding.
class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  /// Avança para a próxima etapa (máximo 2).
  void next() {
    if (state.step < 2) {
      state = state.copyWith(step: state.step + 1);
    }
  }

  /// Retorna para a etapa anterior (mínimo 0).
  void back() {
    if (state.step > 0) {
      state = state.copyWith(step: state.step - 1);
    }
  }

  /// Define a etapa diretamente.
  void setStep(int step) {
    final clamped = step.clamp(0, 2);
    if (state.step != clamped) {
      state = state.copyWith(step: clamped);
    }
  }

  /// Seleciona o modo de uso da etapa 1.
  void selectUse(OnboardingUseMode use) {
    if (state.use != use) {
      state = state.copyWith(use: use);
    }
  }

  /// Atualiza o texto do código/link de convite.
  void setInviteCode(String code) {
    state = state.copyWith(inviteCode: code);
  }

  /// Define o status da permissão informada por chave ('notif' ou 'mic').
  void setPermission(String key, bool allowed) {
    if (key == 'notif') {
      state = state.copyWith(notifAllowed: allowed);
    } else if (key == 'mic') {
      state = state.copyWith(micAllowed: allowed);
    }
  }

  /// Reinicia o estado para os valores iniciais.
  void reset() {
    state = const OnboardingState();
  }
}

/// Provider do controller da tela de onboarding.
final onboardingControllerProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );
