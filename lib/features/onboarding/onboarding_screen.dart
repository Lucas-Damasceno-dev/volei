import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'onboarding_controller.dart';
import 'onboarding_state.dart';
import '../../l10n/l10n.dart';

/// Tela pública de onboarding (primeiro uso do app).
///
/// Reproduz fielmente o protótipo `docs/design/v2/Onboarding-v2.dc.html`:
/// - Passo 0: Apresentação com ilustração SVG da quadra e benefícios chave
/// - Passo 1: Como você vai usar? (Criar turma, entrar com convite, só marcar)
/// - Passo 2: Duas permissões (Notificações e Microfone, com estados visuais)
/// - Funciona em modo Night e Sol, com suporte a alvos de toque ≥ 44 px.
String _optionTitle(OnboardingUseMode mode, AppLocalizations l10n) =>
    switch (mode) {
      OnboardingUseMode.create => l10n.onboardingUseCreateTitle,
      OnboardingUseMode.join => l10n.onboardingUseJoinTitle,
      OnboardingUseMode.solo => l10n.onboardingUseSoloTitle,
    };

String _optionDesc(OnboardingUseMode mode, AppLocalizations l10n) =>
    switch (mode) {
      OnboardingUseMode.create => l10n.onboardingUseCreateDesc,
      OnboardingUseMode.join => l10n.onboardingUseJoinDesc,
      OnboardingUseMode.solo => l10n.onboardingUseSoloDesc,
    };

String _permTitle(String key, AppLocalizations l10n) => switch (key) {
  'notif' => l10n.onboardingPermNotifTitle,
  'mic' => l10n.onboardingPermMicTitle,
  _ => key,
};

String _permWhy(String key, AppLocalizations l10n) => switch (key) {
  'notif' => l10n.onboardingPermNotifWhy,
  'mic' => l10n.onboardingPermMicWhy,
  _ => '',
};

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    super.key,
    this.onDone,
    this.onDoneWithMode,
    this.onBack,
  });

  /// Callback acionado quando o usuário conclui o fluxo tocando em 'TUDO PRONTO'.
  final VoidCallback? onDone;

  /// Callback acionado informando o modo de uso selecionado.
  final ValueChanged<OnboardingUseMode>? onDoneWithMode;

  /// Callback opcional de retorno se acionado a partir da primeira etapa.
  final VoidCallback? onBack;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    final initialCode = ref.read(onboardingControllerProvider).inviteCode;
    _codeController = TextEditingController(text: initialCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final notifier = ref.read(onboardingControllerProvider.notifier);

    // Sincroniza controller de texto caso o estado mude externamente (ex. reset).
    if (_codeController.text != state.inviteCode) {
      _codeController.value = TextEditingValue(
        text: state.inviteCode,
        selection: TextSelection.collapsed(offset: state.inviteCode.length),
      );
    }

    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTopBar(context, state, notifier),
                        const SizedBox(height: 16),
                        Expanded(
                          child: switch (state.step) {
                            0 => _buildStep0(context, notifier),
                            1 => _buildStep1(context, state, notifier),
                            _ => _buildStep2(context, state, notifier),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    OnboardingState state,
    OnboardingNotifier notifier,
  ) {
    final c = context.colors;
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: l10n.onboardingProgressAria(state.step + 1, 3),
          child: Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 6,
                  width: i == state.step ? 28 : 12,
                  decoration: BoxDecoration(
                    color: i <= state.step ? c.teamA : c.line,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (state.canBack)
          Semantics(
            label: l10n.onboardingBack,
            button: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => notifier.back(),
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    l10n.onboardingBack,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.muted,
                    ),
                  ),
                ),
              ),
            ),
          )
        else if (widget.onBack != null)
          Semantics(
            label: l10n.onboardingBack,
            button: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: widget.onBack,
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    l10n.onboardingBack,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.muted,
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          const SizedBox(height: 44),
      ],
    );
  }

  Widget _buildStep0(BuildContext context, OnboardingNotifier notifier) {
    final c = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Ilustração da quadra de vôlei',
          child: Container(
            height: 240,
            decoration: BoxDecoration(
              color: c.freeZone,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: c.line, width: c.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: SvgPicture.asset(
              'assets/illustrations/onboarding_hero.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.onboardingHeroTitle,
          style: TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w800,
            fontSize: 40,
            height: 0.95,
            color: c.text,
          ),
        ),
        const SizedBox(height: 14),
        _buildFeatureItem(
          c,
          l10n.onboardingFeature1Num,
          l10n.onboardingFeature1Text,
        ),
        const SizedBox(height: 10),
        _buildFeatureItem(
          c,
          l10n.onboardingFeature2Num,
          l10n.onboardingFeature2Text,
        ),
        const SizedBox(height: 10),
        _buildFeatureItem(
          c,
          l10n.onboardingFeature3Num,
          l10n.onboardingFeature3Text,
        ),
        const Spacer(),
        const SizedBox(height: 16),
        _buildActionButton(
          label: l10n.onboardingBtnStart,
          backgroundColor: c.teamA,
          textColor: c.onTeam,
          onTap: notifier.next,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingDisclaimer,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: c.muted),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(VoleiColors c, String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: TextStyle(
            color: c.teamA,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 15, color: c.text)),
        ),
      ],
    );
  }

  Widget _buildStep1(
    BuildContext context,
    OnboardingState state,
    OnboardingNotifier notifier,
  ) {
    final c = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingUseTitle,
          style: TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w800,
            fontSize: 38,
            height: 1.0,
            color: c.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.onboardingUseSubtitle,
          style: TextStyle(fontSize: 14, color: c.muted),
        ),
        const SizedBox(height: 16),
        for (final opt in defaultOnboardingOptions) ...[
          _buildUseOptionCard(
            context: context,
            option: opt,
            isSelected: state.use == opt.mode,
            onTap: () => notifier.selectUse(opt.mode),
          ),
          const SizedBox(height: 10),
        ],
        if (state.showInviteCode) ...[
          const SizedBox(height: 6),
          SectionLabel(l10n.onboardingInviteCodeLabel),
          const SizedBox(height: 6),
          SizedBox(
            height: 52,
            child: TextField(
              controller: _codeController,
              onChanged: notifier.setInviteCode,
              textCapitalization: TextCapitalization.characters,
              style: TextStyle(
                fontFamily: displayFont,
                fontWeight: FontWeight.w700,
                fontSize: 18,
                letterSpacing: 2,
                color: c.text,
              ),
              decoration: InputDecoration(
                hintText: l10n.onboardingInviteCodePlaceholder,
                hintStyle: TextStyle(
                  fontFamily: displayFont,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  letterSpacing: 2,
                  color: c.muted,
                ),
                filled: true,
                fillColor: c.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.line, width: c.borderWidth),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: c.teamA,
                    width: c.borderWidth == 1 ? 2 : c.borderWidth,
                  ),
                ),
              ),
            ),
          ),
        ],
        const Spacer(),
        const SizedBox(height: 16),
        _buildActionButton(
          label: l10n.onboardingBtnContinue,
          backgroundColor: c.teamA,
          textColor: c.onTeam,
          onTap: notifier.next,
        ),
      ],
    );
  }

  Widget _buildUseOptionCard({
    required BuildContext context,
    required OnboardingOption option,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    final l10n = context.l10n;
    final borderColor = isSelected ? c.teamA : c.line;
    final borderWidth = isSelected ? 2.0 : c.borderWidth;
    final bgColor = isSelected ? c.teamA.withValues(alpha: 0.12) : c.surface;

    return Semantics(
      selected: isSelected,
      button: true,
      label:
          '${_optionTitle(option.mode, l10n)}, ${_optionDesc(option.mode, l10n)}',
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? c.teamA : c.surface2,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    option.glyph,
                    style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? c.onTeam : c.text,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _optionTitle(option.mode, l10n),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _optionDesc(option.mode, l10n),
                        style: TextStyle(fontSize: 13, color: c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep2(
    BuildContext context,
    OnboardingState state,
    OnboardingNotifier notifier,
  ) {
    final c = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingPermsTitle,
          style: TextStyle(
            fontFamily: displayFont,
            fontWeight: FontWeight.w800,
            fontSize: 38,
            height: 1.0,
            color: c.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.onboardingPermsSubtitle,
          style: TextStyle(fontSize: 14, color: c.muted),
        ),
        const SizedBox(height: 16),
        for (final perm in defaultOnboardingPermissions) ...[
          _buildPermissionCard(
            context: context,
            perm: perm,
            status: perm.key == 'notif' ? state.notifAllowed : state.micAllowed,
            onAllow: () => notifier.setPermission(perm.key, true),
            onLater: () => notifier.setPermission(perm.key, false),
          ),
          const SizedBox(height: 12),
        ],
        const Spacer(),
        const SizedBox(height: 16),
        _buildActionButton(
          label: l10n.onboardingBtnDone,
          backgroundColor: c.text,
          textColor: c.bg,
          onTap: () {
            final mode = ref.read(onboardingControllerProvider).use;
            widget.onDoneWithMode?.call(mode);
            widget.onDone?.call();
          },
        ),
      ],
    );
  }

  Widget _buildPermissionCard({
    required BuildContext context,
    required OnboardingPermissionInfo perm,
    required bool? status,
    required VoidCallback onAllow,
    required VoidCallback onLater,
  }) {
    final c = context.colors;
    final l10n = context.l10n;
    final isAllowed = status == true;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.surface2,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  perm.glyph,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: c.teamA,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _permTitle(perm.key, l10n),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _permWhy(perm.key, l10n),
                      style: TextStyle(fontSize: 13, color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: isAllowed ? c.success : c.teamA,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onAllow,
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      child: Text(
                        isAllowed
                            ? l10n.onboardingBtnAllowed
                            : l10n.onboardingBtnAllow,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: c.onTeam,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: c.line, width: c.borderWidth),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onLater,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    child: Text(
                      l10n.onboardingBtnLater,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color backgroundColor,
    required Color textColor,
    VoidCallback? onTap,
  }) {
    return SizedBox(
      height: 56,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
