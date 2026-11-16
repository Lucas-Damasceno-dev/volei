import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/database/app_database.dart';

import 'db.dart';
import 'l10n.dart';

/// `testWidgets` que desmonta a árvore no fim (encerra os timers dos streams do drift,
/// evitando "A Timer is still pending"). Use em todo teste de tela que lê o banco.
void testScreen(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    await body(tester);
    await unmount(tester);
  });
}

/// Desmonta a árvore e deixa os timers pendentes do drift rodarem.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(Duration.zero);
}

/// Avança a UI sem `pumpAndSettle` (que trava com loading de stream).
Future<void> settle(
  WidgetTester tester, [
  Duration duration = const Duration(milliseconds: 100),
]) async {
  await tester.pump();
  await tester.pump(duration);
}

/// Monta [screen] num `Scaffold` com banco em memória, locale pt e tema.
/// [seed] grava dados antes do pump (dentro de `runAsync`). Retorna o banco.
Future<AppDatabase> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  AppDatabase? db,
  Future<void> Function(AppDatabase db)? seed,
  List<Override> overrides = const [],
  VoleiColors colors = VoleiColors.night,
}) async {
  final database = db ?? memoryDb();
  if (db == null) addTearDown(database.close);
  if (seed != null) await tester.runAsync(() => seed(database));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [dbOverride(database), ...overrides],
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: testDelegates,
        supportedLocales: testSupportedLocales,
        theme: buildTheme(colors),
        home: Scaffold(body: screen),
      ),
    ),
  );
  await settle(tester);
  return database;
}
