import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/router.dart';
import 'package:volei/features/drill_player/drill_player_controller.dart';
import 'package:volei/l10n/app_localizations.dart';
import 'package:volei/main.dart';
import 'package:volei/ui/local_notifications.dart';

import 'helpers/db.dart';
import 'helpers/screen.dart';

Future<AppLocalizations> pumpIn(WidgetTester tester, String lang) async {
  final db = memoryDb();
  addTearDown(db.close);
  final container = ProviderContainer(
    overrides: [
      dbOverride(db),
      localNotifierProvider.overrideWithValue(const NoopLocalNotifier()),
      onboardingAutoOpenProvider.overrideWithValue(false),
      drillPlayerAutoTimersProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MainApp(locale: Locale(lang)),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;
}

void main() {
  testScreen('textos em português (pt)', (tester) async {
    final l10n = await pumpIn(tester, 'pt');
    expect(l10n.appTitle, 'Vôlei');
    expect(l10n.confirmedPlayers(14), '14 confirmados');
    expect(l10n.navHome, 'Início');
    expect(l10n.navGroup, 'Turma');
    expect(l10n.navGame, 'Jogo');
    expect(l10n.navTraining, 'Treinos');
    expect(l10n.navStats, 'Stats');
    expect(l10n.sunMode, 'Modo Sol');
    expect(find.text('Turma'), findsWidgets);
  });

  testScreen('textos em inglês (en)', (tester) async {
    final l10n = await pumpIn(tester, 'en');
    expect(l10n.appTitle, 'Volleyball');
    expect(l10n.confirmedPlayers(14), '14 confirmed');
    expect(l10n.navHome, 'Home');
    expect(l10n.navGroup, 'Group');
    expect(l10n.navGame, 'Game');
    expect(l10n.navTraining, 'Training');
    expect(l10n.navStats, 'Stats');
    expect(find.text('Group'), findsWidgets);
  });
}
