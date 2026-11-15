import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/theme_mode.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'settings_controller.dart';
import 'settings_state.dart';
import 'strings.dart';

/// Tela pública de configurações do aplicativo.
///
/// Reproduz fielmente o protótipo `docs/design/v2/Config-v2.dc.html`:
/// - Preferência de tema (Night, Sol, Automático) ligada ao [themePrefProvider]
/// - Idioma (Português, English)
/// - Notificações com switches interativos
/// - Regras padrão da turma (steppers de pontos, vitórias para descanso, vagas e antecedência)
/// - Privacidade (visibilidade das notas e do Elo)
/// - Gestão de dados pessoais / LGPD (exportar dados e exclusão de conta com confirmação)
/// - Links de ajuda e rodapé de versão
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    super.key,
    this.onBack,
    this.onProfileTap,
    this.onFeedbackTap,
    this.onRulesTap,
    this.onOnboardingTap,
    this.onExportData,
    this.onDeleteAccount,
    this.userProfile = defaultUserProfile,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final VoidCallback? onFeedbackTap;
  final VoidCallback? onRulesTap;
  final VoidCallback? onOnboardingTap;
  final VoidCallback? onExportData;
  final VoidCallback? onDeleteAccount;
  final UserProfileFixture userProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SafeArea(
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                _buildProfileCard(context),
                const SizedBox(height: 18),
                _buildAppearanceAndLanguageSection(
                  context,
                  ref,
                  state,
                  notifier,
                ),
                const SizedBox(height: 18),
                _buildNotificationsSection(context, state, notifier),
                const SizedBox(height: 18),
                _buildRulesSection(context, state, notifier),
                const SizedBox(height: 18),
                _buildPrivacySection(context, state, notifier),
                const SizedBox(height: 18),
                _buildLgpdSection(context, state, notifier),
                const SizedBox(height: 18),
                _buildHelpSection(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Semantics(
            label: SettingsStrings.back,
            button: true,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    if (onBack != null) {
                      onBack!();
                    } else if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  child: Center(
                    child: Icon(Icons.chevron_left, color: c.text, size: 28),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              SettingsStrings.title.toUpperCase(),
              style: TextStyle(
                fontFamily: displayFont,
                fontWeight: FontWeight.w800,
                fontSize: 28,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.line, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onProfileTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: c.teamA,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    userProfile.initials,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: c.onTeam,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userProfile.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userProfile.subtitle,
                        style: TextStyle(fontSize: 12, color: c.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceAndLanguageSection(
    BuildContext context,
    WidgetRef ref,
    SettingsState state,
    SettingsNotifier notifier,
  ) {
    final c = context.colors;
    final themePref = ref.watch(themePrefProvider);

    final themeHint = switch (themePref) {
      ThemePref.auto => SettingsStrings.themeHintAuto,
      ThemePref.sun => SettingsStrings.themeHintSun,
      ThemePref.night => SettingsStrings.themeHintNight,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(SettingsStrings.appearanceAndLanguage),
        const SizedBox(height: 8),
        Semantics(
          label: 'Tema',
          child: VSegmented<ThemePref>(
            options: const [
              (ThemePref.night, SettingsStrings.themeNight),
              (ThemePref.sun, SettingsStrings.themeSun),
              (ThemePref.auto, SettingsStrings.themeAuto),
            ],
            value: themePref,
            onChanged: (pref) {
              ref.read(themePrefProvider.notifier).set(pref);
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(themeHint, style: TextStyle(fontSize: 11, color: c.muted)),
        const SizedBox(height: 8),
        Semantics(
          label: 'Idioma',
          child: VSegmented<LanguagePref>(
            options: const [
              (LanguagePref.pt, SettingsStrings.langPt),
              (LanguagePref.en, SettingsStrings.langEn),
            ],
            value: state.language,
            onChanged: notifier.setLanguage,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationsSection(
    BuildContext context,
    SettingsState state,
    SettingsNotifier notifier,
  ) {
    final notifs = [
      (
        SettingsStrings.notifTurmaOpened,
        state.notifTurmaOpened,
        notifier.toggleTurmaOpened,
      ),
      (
        SettingsStrings.notifWaitlistLeft,
        state.notifWaitlistLeft,
        notifier.toggleWaitlistLeft,
      ),
      (
        SettingsStrings.notifGameReminder,
        state.notifGameReminder,
        notifier.toggleGameReminder,
      ),
      (
        SettingsStrings.notifFeedbackReply,
        state.notifFeedbackReply,
        notifier.toggleFeedbackReply,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(SettingsStrings.notifications),
        const SizedBox(height: 6),
        for (final (label, on, toggle) in notifs) ...[
          _buildNotificationTile(
            context,
            label: label,
            on: on,
            onToggle: toggle,
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildNotificationTile(
    BuildContext context, {
    required String label,
    required bool on,
    required VoidCallback onToggle,
  }) {
    final c = context.colors;
    final knobColor = c.bg.computeLuminance() < 0.5 ? c.text : c.bg;

    return Semantics(
      toggled: on,
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.line, width: c.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 44,
                    height: 26,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: on ? c.success : c.surface2,
                      border: Border.all(
                        color: on ? c.success : c.line,
                        width: c.borderWidth,
                      ),
                    ),
                    alignment: on
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: knobColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRulesSection(
    BuildContext context,
    SettingsState state,
    SettingsNotifier notifier,
  ) {
    final steppers = [
      (
        label: SettingsStrings.pointsPerSet,
        hint: SettingsStrings.pointsPerSetHint,
        displayValue: '${state.pointsPerSet}',
        onDec: notifier.decreasePointsPerSet,
        onInc: notifier.increasePointsPerSet,
      ),
      (
        label: SettingsStrings.winsToRest,
        hint: SettingsStrings.winsToRestHint,
        displayValue: state.winsToRest == 0
            ? SettingsStrings.off
            : '${state.winsToRest}',
        onDec: notifier.decreaseWinsToRest,
        onInc: notifier.increaseWinsToRest,
      ),
      (
        label: SettingsStrings.spotsPerDate,
        hint: SettingsStrings.spotsPerDateHint,
        displayValue: '${state.spotsPerDate}',
        onDec: notifier.decreaseSpotsPerDate,
        onInc: notifier.increaseSpotsPerDate,
      ),
      (
        label: SettingsStrings.listOpensBefore,
        hint: SettingsStrings.listOpensBeforeHint,
        displayValue: SettingsStrings.hoursFormat(state.listOpensBeforeHours),
        onDec: notifier.decreaseListOpensBefore,
        onInc: notifier.increaseListOpensBefore,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(SettingsStrings.defaultTurmaRules),
        const SizedBox(height: 6),
        for (final st in steppers) ...[
          _buildStepperTile(
            context,
            label: st.label,
            hint: st.hint,
            value: st.displayValue,
            onDecrease: st.onDec,
            onIncrease: st.onInc,
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildStepperTile(
    BuildContext context, {
    required String label,
    required String hint,
    required String value,
    required VoidCallback onDecrease,
    required VoidCallback onIncrease,
  }) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 1),
                Text(hint, style: TextStyle(fontSize: 11, color: c.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: SettingsStrings.decreaseLabel(label),
            button: true,
            excludeSemantics: true,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: c.surface2,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onDecrease,
                  child: Center(
                    child: Text(
                      '−',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: displayFont,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
          ),
          Semantics(
            label: SettingsStrings.increaseLabel(label),
            button: true,
            excludeSemantics: true,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: c.surface2,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onIncrease,
                  child: Center(
                    child: Text(
                      '+',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection(
    BuildContext context,
    SettingsState state,
    SettingsNotifier notifier,
  ) {
    final c = context.colors;

    final noteOptions = [
      (
        NoteVisibility.admins,
        SettingsStrings.noteVisAdmins,
        SettingsStrings.noteVisAdminsDesc,
      ),
      (
        NoteVisibility.self,
        SettingsStrings.noteVisSelf,
        SettingsStrings.noteVisSelfDesc,
      ),
      (
        NoteVisibility.all,
        SettingsStrings.noteVisAll,
        SettingsStrings.noteVisAllDesc,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(SettingsStrings.privacy),
        const SizedBox(height: 8),
        Text(
          SettingsStrings.whoSeesPlayerNotes,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 6),
        for (final (vis, label, desc) in noteOptions) ...[
          _buildRadioCard(
            context,
            selected: state.noteVisibility == vis,
            label: label,
            desc: desc,
            onTap: () => notifier.setNoteVisibility(vis),
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 6),
        Text(
          SettingsStrings.eloRankingMatches,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: 'Visibilidade do Elo',
          child: VSegmented<EloVisibility>(
            options: const [
              (EloVisibility.all, SettingsStrings.eloAll),
              (EloVisibility.self, SettingsStrings.eloSelf),
            ],
            value: state.eloVisibility,
            onChanged: notifier.setEloVisibility,
          ),
        ),
      ],
    );
  }

  Widget _buildRadioCard(
    BuildContext context, {
    required bool selected,
    required String label,
    required String desc,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    final borderColor = selected ? c.teamA : c.line;
    final bgColor = selected ? c.teamA.withValues(alpha: 0.10) : c.surface;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: borderColor,
            width: selected ? 2.0 : c.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? c.teamA : c.muted,
                        width: selected ? 6 : 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          desc,
                          style: TextStyle(fontSize: 11, color: c.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLgpdSection(
    BuildContext context,
    SettingsState state,
    SettingsNotifier notifier,
  ) {
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(SettingsStrings.yourDataLgpd),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.line, width: c.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                notifier.exportData();
                onExportData?.call();
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          state.isExported
                              ? SettingsStrings.exportDataReady
                              : SettingsStrings.exportData,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ),
                      Text(
                        SettingsStrings.exportFormats,
                        style: TextStyle(fontSize: 12, color: c.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (!state.isConfirmingDelete)
          Semantics(
            button: true,
            child: Material(
              color: c.danger.withValues(alpha: 0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: c.danger, width: c.borderWidth),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: notifier.askDelete,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        SettingsStrings.deleteAccount,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.danger,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: c.danger.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.danger, width: c.borderWidth),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  SettingsStrings.deleteConfirmationText,
                  style: TextStyle(fontSize: 13, color: c.text, height: 1.4),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: c.surface,
                            foregroundColor: c.text,
                            side: BorderSide(
                              color: c.line,
                              width: c.borderWidth,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: notifier.cancelDelete,
                          child: const Text(
                            SettingsStrings.cancel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: c.danger,
                            foregroundColor: c.onTeam,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () {
                            onDeleteAccount?.call();
                          },
                          child: const Text(
                            SettingsStrings.deleteForGood,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildHelpSection(BuildContext context) {
    final c = context.colors;
    final links = [
      (SettingsStrings.feedbackBugsSuggestions, onFeedbackTap),
      (SettingsStrings.volleyballRules, onRulesTap),
      (SettingsStrings.replayOnboarding, onOnboardingTap),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(SettingsStrings.help),
        const SizedBox(height: 6),
        for (final (label, callback) in links) ...[
          Semantics(
            button: true,
            child: Material(
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: c.line, width: c.borderWidth),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: callback,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 4),
        Text(
          SettingsStrings.footerVersion,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: c.muted),
        ),
      ],
    );
  }
}
