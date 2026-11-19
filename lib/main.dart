import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/router.dart';
import 'app/routes.dart';
import 'app/theme.dart';
import 'app/theme_mode.dart';
import 'data/providers.dart';
import 'features/notifications/reminder_sync.dart';
import 'features/settings/settings_controller.dart';
import 'features/settings/settings_state.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  // Datas do feed de notificações formatadas fora da árvore de widgets.
  await initializeDateFormatting();
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key, this.locale});

  /// Força um idioma (testes); `null` segue a preferência persistida.
  final Locale? locale;

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  late final GoRouter _router = buildRouter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _checkFirstRunOnboarding(),
    );
  }

  Future<void> _checkFirstRunOnboarding() async {
    if (!mounted || !ref.read(onboardingAutoOpenProvider)) return;
    await ref.read(settingsProvider.notifier).ensureHydrated();
    if (!mounted || ref.read(settingsProvider).onboardingCompleted) return;
    try {
      final turmas = await ref.read(turmaRepositoryProvider).getAllTurmas();
      final players = await ref.read(playerRepositoryProvider).getAllPlayers();
      if (!mounted) return;
      if (turmas.isNotEmpty || players.isNotEmpty) {
        await ref.read(settingsProvider.notifier).markOnboardingCompleted();
        return;
      }
      _router.go(AppRoutes.onboarding);
    } catch (_) {
      // Ignora erro caso o banco não esteja disponível (ex.: teardown).
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mantém os lembretes da próxima pelada agendados no aparelho.
    ref.watch(reminderSyncProvider);
    final pref = ref.watch(themePrefProvider);
    final lang = ref.watch(settingsProvider.select((s) => s.language));
    final colors = pref == ThemePref.sun ? VoleiColors.sun : VoleiColors.night;
    return MaterialApp.router(
      routerConfig: _router,
      locale: widget.locale ?? Locale(lang == LanguagePref.en ? 'en' : 'pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: buildTheme(colors),
      scrollBehavior: const VoleiScrollBehavior(),
      debugShowCheckedModeBanner: false,
    );
  }
}
