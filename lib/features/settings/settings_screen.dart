import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/theme_mode.dart';
import '../../data/data.dart';
import '../../ui/widgets.dart';
import 'fixtures.dart';
import 'settings_controller.dart';
import 'settings_state.dart';
import '../../l10n/l10n.dart';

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
    this.onClearAllData,
    this.userProfile = defaultUserProfile,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final VoidCallback? onFeedbackTap;
  final VoidCallback? onRulesTap;
  final VoidCallback? onOnboardingTap;
  final VoidCallback? onExportData;
  final VoidCallback? onDeleteAccount;
  final VoidCallback? onClearAllData;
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
                _buildDemoDataSection(context, ref),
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
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Semantics(
            label: l10n.settingsBack,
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
              l10n.settingsTitle.toUpperCase(),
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
    final l10n = context.l10n;
    final themePref = ref.watch(themePrefProvider);

    final themeHint = switch (themePref) {
      ThemePref.auto => l10n.settingsThemeHintAuto,
      ThemePref.sun => l10n.settingsThemeHintSun,
      ThemePref.night => l10n.settingsThemeHintNight,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.settingsAppearanceAndLanguage),
        const SizedBox(height: 8),
        Semantics(
          label: l10n.settingsThemeLabel,
          child: VSegmented<ThemePref>(
            options: [
              (ThemePref.night, l10n.settingsThemeNight),
              (ThemePref.sun, l10n.settingsThemeSun),
              (ThemePref.auto, l10n.settingsThemeAuto),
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
          label: l10n.settingsLanguageLabel,
          child: VSegmented<LanguagePref>(
            options: [
              (LanguagePref.pt, l10n.settingsLangPt),
              (LanguagePref.en, l10n.settingsLangEn),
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
    final l10n = context.l10n;
    final notifs = [
      (
        l10n.settingsNotifTurmaOpened,
        state.notifTurmaOpened,
        notifier.toggleTurmaOpened,
      ),
      (
        l10n.settingsNotifWaitlistLeft,
        state.notifWaitlistLeft,
        notifier.toggleWaitlistLeft,
      ),
      (
        l10n.settingsNotifGameReminder,
        state.notifGameReminder,
        notifier.toggleGameReminder,
      ),
      (
        l10n.settingsNotifFeedbackReply,
        state.notifFeedbackReply,
        notifier.toggleFeedbackReply,
      ),
      (
        l10n.settingsCourtSounds,
        state.courtSoundsEnabled,
        notifier.toggleCourtSounds,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.settingsNotifications),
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
    final l10n = context.l10n;
    final steppers = [
      (
        label: l10n.settingsPointsPerSet,
        hint: l10n.settingsPointsPerSetHint,
        displayValue: '${state.pointsPerSet}',
        onDec: notifier.decreasePointsPerSet,
        onInc: notifier.increasePointsPerSet,
      ),
      (
        label: l10n.settingsWinsToRest,
        hint: l10n.settingsWinsToRestHint,
        displayValue: state.winsToRest == 0
            ? l10n.settingsOff
            : '${state.winsToRest}',
        onDec: notifier.decreaseWinsToRest,
        onInc: notifier.increaseWinsToRest,
      ),
      (
        label: l10n.settingsSpotsPerDate,
        hint: l10n.settingsSpotsPerDateHint,
        displayValue: '${state.spotsPerDate}',
        onDec: notifier.decreaseSpotsPerDate,
        onInc: notifier.increaseSpotsPerDate,
      ),
      (
        label: l10n.settingsListOpensBefore,
        hint: l10n.settingsListOpensBeforeHint,
        displayValue: l10n.settingsHoursFormat(state.listOpensBeforeHours),
        onDec: notifier.decreaseListOpensBefore,
        onInc: notifier.increaseListOpensBefore,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.settingsDefaultTurmaRules),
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
    final l10n = context.l10n;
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
            label: l10n.settingsDecreaseLabel(label),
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
            label: l10n.settingsIncreaseLabel(label),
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
    final l10n = context.l10n;

    final noteOptions = [
      (
        NoteVisibility.admins,
        l10n.settingsNoteVisAdmins,
        l10n.settingsNoteVisAdminsDesc,
      ),
      (
        NoteVisibility.self,
        l10n.settingsNoteVisSelf,
        l10n.settingsNoteVisSelfDesc,
      ),
      (
        NoteVisibility.all,
        l10n.settingsNoteVisAll,
        l10n.settingsNoteVisAllDesc,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.settingsPrivacy),
        const SizedBox(height: 8),
        Text(
          l10n.settingsWhoSeesPlayerNotes,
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
          l10n.settingsEloRankingMatches,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: l10n.settingsEloVisibilityLabel,
          child: VSegmented<EloVisibility>(
            options: [
              (EloVisibility.all, l10n.settingsEloAll),
              (EloVisibility.self, l10n.settingsEloSelf),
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
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.settingsYourDataLgpd),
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
              onTap: () async {
                await notifier.exportData();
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
                              ? l10n.settingsExportDataReady
                              : l10n.settingsExportData,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ),
                      Text(
                        l10n.settingsExportFormats,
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
        Semantics(
          button: true,
          child: Material(
            color: state.isConfirmingClearData
                ? c.danger.withValues(alpha: 0.20)
                : c.danger.withValues(alpha: 0.12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.danger, width: c.borderWidth),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                if (state.isConfirmingClearData) {
                  onClearAllData?.call();
                  await notifier.clearAllData();
                } else {
                  notifier.requestClearData();
                }
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      state.isConfirmingClearData
                          ? l10n.settingsClearAllDataConfirm
                          : l10n.settingsClearAllData,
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
                        l10n.settingsDeleteAccount,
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
                  l10n.settingsDeleteConfirmationText,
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
                          child: Text(
                            l10n.settingsCancel,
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
                          onPressed: () async {
                            await notifier.confirmDeleteAccount();
                            onDeleteAccount?.call();
                          },
                          child: Text(
                            l10n.settingsDeleteForGood,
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

  Widget _buildDemoDataSection(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Dados de demonstração'),
        const SizedBox(height: 6),
        VCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Popula turma, jogadores, partidas, scout e fila para testar todas as telas.',
                style: TextStyle(fontSize: 12, color: c.muted, height: 1.35),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: FilledButton(
                        key: const Key('settings_load_demo_button'),
                        style: FilledButton.styleFrom(
                          backgroundColor: c.teamA,
                          foregroundColor: c.onTeam,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final db = ref.read(databaseProvider);
                          final messenger = ScaffoldMessenger.maybeOf(context);
                          await DemoDataSeeder(db).seedDemoData();
                          if (!context.mounted) return;
                          ref.invalidate(currentTurmaProvider);
                          ref.invalidate(playersProvider);
                          messenger
                            ?..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Dados de demonstração carregados!',
                                ),
                              ),
                            );
                        },
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Carregar dados demo',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        key: const Key('settings_clear_demo_button'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: c.surface2,
                          foregroundColor: c.danger,
                          side: BorderSide(
                            color: c.danger,
                            width: c.borderWidth,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final db = ref.read(databaseProvider);
                          final messenger = ScaffoldMessenger.maybeOf(context);
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Limpar dados'),
                              content: const Text(
                                'Remover turma, jogadores, partidas, fila e notificações?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(true),
                                  child: const Text('Limpar'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed != true) return;
                          await DemoDataSeeder(db).clearAllUserData();
                          if (!context.mounted) return;
                          ref.invalidate(currentTurmaProvider);
                          ref.invalidate(playersProvider);
                          messenger
                            ?..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(content: Text('Dados removidos!')),
                            );
                        },
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Limpar dados',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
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
    final l10n = context.l10n;
    final links = [
      (l10n.settingsFeedbackBugsSuggestions, onFeedbackTap),
      (l10n.settingsVolleyballRules, onRulesTap),
      (l10n.settingsReplayOnboarding, onOnboardingTap),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.settingsHelp),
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
          l10n.settingsFooterVersion,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: c.muted),
        ),
      ],
    );
  }
}
