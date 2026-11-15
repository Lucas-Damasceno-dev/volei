import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/stats/stats.dart';

void main() {
  group('Stats Painters', () {
    testWidgets('RadarChartPainter desenha sem erro e respeita shouldRepaint', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                height: 174,
                child: CustomPaint(
                  painter: RadarChartPainter(
                    colors: VoleiColors.night,
                    manualRatings: defaultManualRatings,
                    scoutRatings: defaultScoutRatingsGeneral,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final painter1 = RadarChartPainter(
        colors: VoleiColors.night,
        manualRatings: defaultManualRatings,
        scoutRatings: defaultScoutRatingsGeneral,
      );

      final painterSame = RadarChartPainter(
        colors: VoleiColors.night,
        manualRatings: defaultManualRatings,
        scoutRatings: defaultScoutRatingsGeneral,
      );

      final painterDiffScout = RadarChartPainter(
        colors: VoleiColors.night,
        manualRatings: defaultManualRatings,
        scoutRatings: defaultScoutRatingsGame,
      );

      final painterDiffTheme = RadarChartPainter(
        colors: VoleiColors.sun,
        manualRatings: defaultManualRatings,
        scoutRatings: defaultScoutRatingsGeneral,
      );

      expect(painter1.shouldRepaint(painterSame), isFalse);
      expect(painter1.shouldRepaint(painterDiffScout), isTrue);
      expect(painter1.shouldRepaint(painterDiffTheme), isTrue);
    });

    testWidgets(
      'AttackEfficiencyPainter desenha sem erro e respeita shouldRepaint',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 334,
                  height: 70,
                  child: CustomPaint(
                    painter: AttackEfficiencyPainter(
                      colors: VoleiColors.night,
                      points: defaultEfficiencyPoints,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final p1 = AttackEfficiencyPainter(
          colors: VoleiColors.night,
          points: defaultEfficiencyPoints,
        );
        final pSame = AttackEfficiencyPainter(
          colors: VoleiColors.night,
          points: defaultEfficiencyPoints,
        );
        final pDiff = AttackEfficiencyPainter(
          colors: VoleiColors.sun,
          points: defaultEfficiencyPoints,
        );
        final pDiffPoints = const AttackEfficiencyPainter(
          colors: VoleiColors.night,
          points: [Offset(0, 0)],
        );

        expect(p1.shouldRepaint(pSame), isFalse);
        expect(p1.shouldRepaint(pDiff), isTrue);
        expect(p1.shouldRepaint(pDiffPoints), isTrue);
      },
    );

    testWidgets('NetStripPainter e DashedLinePainter desenham sem exceções', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SizedBox(
                  height: 4,
                  width: 100,
                  child: CustomPaint(
                    painter: NetStripPainter(colors: VoleiColors.night),
                  ),
                ),
                SizedBox(
                  height: 2,
                  width: 10,
                  child: CustomPaint(
                    painter: DashedLinePainter(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final net1 = NetStripPainter(colors: VoleiColors.night);
      final net2 = NetStripPainter(colors: VoleiColors.sun);
      expect(net1.shouldRepaint(net2), isTrue);

      final dash1 = DashedLinePainter(color: Colors.white);
      final dash2 = DashedLinePainter(color: Colors.red);
      expect(dash1.shouldRepaint(dash2), isTrue);
    });
  });
}
