import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/l10n/app_localizations.dart';
import 'package:volei/main.dart';

void main() {
  testWidgets('suporta localização em português (pt)', (tester) async {
    await tester.pumpWidget(const MainApp(locale: Locale('pt')));
    await tester.pumpAndSettle();

    expect(find.text('Vôlei'), findsOneWidget);
    final context = tester.element(find.text('Vôlei'));
    final l10n = AppLocalizations.of(context)!;
    expect(l10n.appTitle, 'Vôlei');
    expect(l10n.confirmedPlayers(14), '14 confirmados');
    expect(l10n.navHome, 'Início');
    expect(l10n.navPickup, 'Pelada');
    expect(l10n.navGame, 'Jogo');
    expect(l10n.navTraining, 'Treinos');
    expect(l10n.navStats, 'Stats');
  });

  testWidgets('suporta localização em inglês (en)', (tester) async {
    await tester.pumpWidget(const MainApp(locale: Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Volleyball'), findsOneWidget);
    final context = tester.element(find.text('Volleyball'));
    final l10n = AppLocalizations.of(context)!;
    expect(l10n.appTitle, 'Volleyball');
    expect(l10n.confirmedPlayers(14), '14 confirmed');
    expect(l10n.navHome, 'Home');
    expect(l10n.navPickup, 'Pickup');
    expect(l10n.navGame, 'Game');
    expect(l10n.navTraining, 'Training');
    expect(l10n.navStats, 'Stats');
  });
}
