import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'app/theme_mode.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key, this.locale});

  /// Força um idioma (testes); `null` segue o aparelho.
  final Locale? locale;

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    final pref = ref.watch(themePrefProvider);
    final colors = pref == ThemePref.sun ? VoleiColors.sun : VoleiColors.night;
    return MaterialApp.router(
      routerConfig: _router,
      locale: widget.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: buildTheme(colors),
      scrollBehavior: const VoleiScrollBehavior(),
      debugShowCheckedModeBanner: false,
    );
  }
}
