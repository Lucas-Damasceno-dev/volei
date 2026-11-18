import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'drill_court_painter.dart';
import 'drill_editor_state.dart';
import 'drill_model.dart';

/// Renderiza o passo atual do exercício (quadra, trajetórias e itens) em PNG.
Future<Uint8List> renderDrillStepToPng({
  required DrillEditorState state,
  required VoleiColors colors,
  String opponentSideText = '',
  String freeZoneStationsText = '',
  double scale = 2.0,
}) async {
  const logicalSize = Size(358, 430);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.scale(scale);

  DrillCourtPainter(
    colors: colors,
    state: state,
    opponentSideText: opponentSideText,
    freeZoneStationsText: freeZoneStationsText,
  ).paint(canvas, logicalSize);

  // Pinta os marcadores dos itens na posição do passo atual
  for (final item in state.drill.items) {
    final pos = state.posAt(item.id, state.currentStep);
    _drawItemMarker(canvas, colors, item, Offset(pos.x, pos.y));
  }

  final picture = recorder.endRecording();
  final width = (logicalSize.width * scale).round();
  final height = (logicalSize.height * scale).round();
  final image = await picture.toImage(width, height);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List() ?? Uint8List(0);
  } finally {
    image.dispose();
    picture.dispose();
  }
}

void _drawItemMarker(
  Canvas canvas,
  VoleiColors colors,
  DrillItem item,
  Offset center,
) {
  final (fillColor, radius, defaultLabel) = switch (item.type) {
    'pa' => (colors.teamA, 14.0, 'A'),
    'pb' => (colors.teamB, 14.0, 'B'),
    'ball' => (colors.warning, 9.0, ''),
    'coach' => (colors.success, 13.0, 'T'),
    _ => (colors.surface2, 11.0, ''),
  };

  final fillPaint = Paint()..color = fillColor;
  canvas.drawCircle(center, radius, fillPaint);

  final borderPaint = Paint()
    ..color = colors.bg
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  canvas.drawCircle(center, radius, borderPaint);

  final label = (item.txt != null && item.txt!.isNotEmpty)
      ? item.txt!
      : defaultLabel;
  if (label.isNotEmpty) {
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: colors.onTeam,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
}
