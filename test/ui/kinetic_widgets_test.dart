import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:volei/app/shell.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/ui/widgets.dart';

import '../helpers/l10n.dart';

Widget _wrapTheme(VoleiColors colors, Widget child) => MaterialApp(
  locale: testLocale,
  localizationsDelegates: testDelegates,
  supportedLocales: testSupportedLocales,
  theme: buildTheme(colors),
  home: Scaffold(
    body: Center(child: SizedBox(width: 340, child: child)),
  ),
);

GoRouter _buildShellRouter() {
  const routes = ['/a', '/b', '/c', '/d', '/e'];
  return GoRouter(
    initialLocation: routes.first,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          for (final path in routes)
            StatefulShellBranch(
              routes: [
                GoRoute(path: path, builder: (_, _) => Text('Tela $path')),
              ],
            ),
        ],
      ),
    ],
  );
}

void main() {
  group('VoleiColors e kineticDisplay', () {
    test('tokens Kinetic Arena Broadcast em night e alto contraste em sun', () {
      expect(VoleiColors.night.isDark, isTrue);
      expect(VoleiColors.night.bg, const Color(0xFF0A0E17));
      expect(VoleiColors.night.surface, const Color(0xFF131822));
      expect(VoleiColors.night.surface2, const Color(0xFF1A2130));
      expect(VoleiColors.night.line, const Color(0x1AFFFFFF));
      expect(VoleiColors.night.borderWidth, 1);

      expect(VoleiColors.sun.isDark, isFalse);
      expect(VoleiColors.sun.borderWidth, 2);
      expect(VoleiColors.sun.bg, const Color(0xFFFFFFFF));
    });

    test('kineticDisplay aplica glow em night e omite shadows em sun', () {
      final glowNight = kineticDisplay(
        VoleiColors.night,
        40,
        glowColor: VoleiColors.night.teamA,
      );
      expect(glowNight.fontFamily, displayFont);
      expect(glowNight.fontWeight, FontWeight.w800);
      expect(glowNight.fontSize, 40);
      expect(glowNight.height, 1.0);
      expect(glowNight.fontStyle, FontStyle.italic);
      expect(glowNight.color, VoleiColors.night.text);
      expect(glowNight.fontFeatures, const [FontFeature.tabularFigures()]);
      expect(glowNight.shadows, hasLength(1));
      expect(
        glowNight.shadows!.single.color,
        VoleiColors.night.teamA.withValues(alpha: 0.45),
      );
      expect(glowNight.shadows!.single.blurRadius, 16);

      final plainNight = kineticDisplay(
        VoleiColors.night,
        28,
        color: VoleiColors.night.teamB,
        italic: false,
      );
      expect(plainNight.fontStyle, FontStyle.normal);
      expect(plainNight.color, VoleiColors.night.teamB);
      expect(plainNight.shadows, isNull);

      final sunStyle = kineticDisplay(
        VoleiColors.sun,
        40,
        glowColor: VoleiColors.sun.teamA,
      );
      expect(sunStyle.color, VoleiColors.sun.text);
      expect(sunStyle.shadows, isNull);
    });
  });

  group('CourtLinesBackdrop e SplitMatchupCard', () {
    for (final entry in [
      ('night', VoleiColors.night),
      ('sun', VoleiColors.sun),
    ]) {
      testWidgets(
        'CourtLinesBackdrop renderiza sem erros no tema ${entry.$1}',
        (tester) async {
          await tester.pumpWidget(
            _wrapTheme(
              entry.$2,
              const SizedBox(height: 140, child: CourtLinesBackdrop()),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(CourtLinesBackdrop), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(CourtLinesBackdrop),
              matching: find.byType(IgnorePointer),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(CourtLinesBackdrop),
              matching: find.byType(CustomPaint),
            ),
            findsOneWidget,
          );

          // Tamanho zero (borda extrema) não deve lançar exceções no CustomPainter.
          await tester.pumpWidget(
            _wrapTheme(
              entry.$2,
              const SizedBox.shrink(child: CourtLinesBackdrop()),
            ),
          );
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'SplitMatchupCard renderiza header, left, right, footer e VS em ${entry.$1}',
        (tester) async {
          await tester.pumpWidget(
            _wrapTheme(
              entry.$2,
              const SplitMatchupCard(
                header: Text('JOGO AO VIVO'),
                left: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('Time Laranja'), Text('25 pts')],
                ),
                right: Text('Time Azul'),
                footer: Text('Melhor de 3 sets'),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(find.text('JOGO AO VIVO'), findsOneWidget);
          expect(find.text('Time Laranja'), findsOneWidget);
          expect(find.text('25 pts'), findsOneWidget);
          expect(find.text('Time Azul'), findsOneWidget);
          expect(find.text('VS'), findsOneWidget);
          expect(find.text('Melhor de 3 sets'), findsOneWidget);
          expect(find.byType(CourtLinesBackdrop), findsOneWidget);
        },
      );
    }

    testWidgets('SplitMatchupCard oculta quadra e footer quando omitidos', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapTheme(
          VoleiColors.night,
          const SplitMatchupCard(
            showCourtLines: false,
            dividerLabel: 'x',
            leftAccent: Colors.green,
            rightAccent: Colors.purple,
            left: Text('A'),
            right: Text('B'),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(CourtLinesBackdrop), findsNothing);
      expect(find.text('X'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
    });
  });

  group('AppShell cápsula flutuante', () {
    for (final entry in [
      ('night', VoleiColors.night),
      ('sun', VoleiColors.sun),
    ]) {
      testWidgets(
        'AppShell usa extendBody false e alterna estilo no tema ${entry.$1}',
        (tester) async {
          final router = _buildShellRouter();
          addTearDown(router.dispose);

          await tester.pumpWidget(
            MaterialApp.router(
              locale: testLocale,
              localizationsDelegates: testDelegates,
              supportedLocales: testSupportedLocales,
              theme: buildTheme(entry.$2),
              routerConfig: router,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(scaffold.extendBody, isFalse);

          final capsule = tester.widget<Container>(
            find.descendant(
              of: find.byType(AppShell),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    w.decoration is BoxDecoration &&
                    (w.decoration as BoxDecoration).borderRadius ==
                        BorderRadius.circular(32),
              ),
            ),
          );
          final capsuleDecoration = capsule.decoration! as BoxDecoration;
          expect(
            capsuleDecoration.color,
            entry.$2.isDark ? const Color(0xFF111622) : entry.$2.surface,
          );
          expect(
            capsuleDecoration.boxShadow,
            entry.$2.isDark ? isNotNull : isNull,
          );

          await tester.tap(find.text(ptL10n.navGroup));
          await tester.pumpAndSettle();
          expect(find.text('Tela /b'), findsOneWidget);
        },
      );
    }
  });
}
