import 'package:flutter_test/flutter_test.dart';
import 'package:volei/features/drill_editor/drill_editor.dart';

import '../../helpers/l10n.dart';

void main() {
  group('Drill and related models serialization', () {
    test('DrillPoint serializes and deserializes correctly', () {
      const pt = DrillPoint(120.5, 340.0);
      final json = pt.toJson();
      expect(json, {'x': 120.5, 'y': 340.0});

      final fromJson = DrillPoint.fromJson(json);
      expect(fromJson, pt);
      expect(fromJson.x, 120.5);
      expect(fromJson.y, 340.0);
    });

    test('DrillMove serializes and deserializes correctly', () {
      const move = DrillMove(
        itemId: 'ball',
        kind: 'ball',
        to: DrillPoint(92.0, 284.0),
      );
      final json = move.toJson();
      expect(json['itemId'], 'ball');
      expect(json['kind'], 'ball');
      expect(json['to'], {'x': 92.0, 'y': 284.0});

      final fromJson = DrillMove.fromJson(json);
      expect(fromJson, move);
    });

    test('DrillStep serializes and deserializes correctly', () {
      const step = DrillStep(
        name: 'Saque',
        note: 'Técnico saca na zona 5.',
        moves: [
          DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(92.0, 284.0)),
        ],
      );
      final json = step.toJson();
      expect(json['name'], 'Saque');
      expect(json['note'], 'Técnico saca na zona 5.');
      expect(json['moves'], isA<List<dynamic>>());

      final fromJson = DrillStep.fromJson(json);
      expect(fromJson, step);
    });

    test('DrillItem serializes and deserializes correctly', () {
      const item = DrillItem(
        id: 'rec',
        type: 'pa',
        x: 90.0,
        y: 300.0,
        txt: 'R',
      );
      final json = item.toJson();
      expect(json['id'], 'rec');
      expect(json['type'], 'pa');
      expect(json['x'], 90.0);
      expect(json['y'], 300.0);
      expect(json['txt'], 'R');

      final fromJson = DrillItem.fromJson(json);
      expect(fromJson, item);
    });

    test('Drill round-trip serialization preserves defaultDrill data', () {
      final json = defaultDrill.toJson();
      expect(json['title'], 'Recepção + ataque de entrada');
      expect(json['duration'], '8 min');
      expect(json['items'], hasLength(12));
      expect(json['steps'], hasLength(5));

      final restored = Drill.fromJson(json);
      expect(restored.id, defaultDrill.id);
      expect(restored.title, defaultDrill.title);
      expect(restored.duration, defaultDrill.duration);
      expect(restored.reps, defaultDrill.reps);
      expect(restored.level, defaultDrill.level);
      expect(restored.focus, defaultDrill.focus);
      expect(restored.items.length, defaultDrill.items.length);
      expect(restored.steps.length, defaultDrill.steps.length);

      for (var i = 0; i < defaultDrill.items.length; i++) {
        expect(restored.items[i], defaultDrill.items[i]);
      }
      for (var i = 0; i < defaultDrill.steps.length; i++) {
        expect(restored.steps[i], defaultDrill.steps[i]);
      }
    });

    test('DrillItemType.fromId handles known and fallback types', () {
      expect(DrillItemType.fromId('cone'), DrillItemType.cone);
      expect(DrillItemType.fromId('hurdle'), DrillItemType.hurdle);
      expect(DrillItemType.fromId('ladder'), DrillItemType.ladder);
      expect(DrillItemType.fromId('hoop'), DrillItemType.hoop);
      expect(DrillItemType.fromId('ball'), DrillItemType.ball);
      expect(DrillItemType.fromId('cart'), DrillItemType.cart);
      expect(DrillItemType.fromId('pa'), DrillItemType.pa);
      expect(DrillItemType.fromId('pb'), DrillItemType.pb);
      expect(DrillItemType.fromId('coach'), DrillItemType.coach);
      expect(DrillItemType.fromId('unknown'), DrillItemType.cone);
    });

    test('DrillItemType e Drill localizam textos via ARB', () {
      expect(
        DrillItemType.cone.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeCone,
      );
      expect(
        DrillItemType.hurdle.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeBarrier,
      );
      expect(
        DrillItemType.ladder.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeLadder,
      );
      expect(
        DrillItemType.hoop.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeTarget,
      );
      expect(
        DrillItemType.ball.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeBall,
      );
      expect(
        DrillItemType.cart.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeCart,
      );
      expect(
        DrillItemType.pa.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeAthleteA,
      );
      expect(
        DrillItemType.pb.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeAthleteB,
      );
      expect(
        DrillItemType.coach.localizedLabel(ptL10n),
        ptL10n.drillEditorItemTypeCoach,
      );

      const customDrill = Drill(title: 'Teste');
      expect(customDrill.localizedLevel(ptL10n), ptL10n.drillEditorLevel);
      expect(customDrill.localizedFocus(ptL10n), ptL10n.drillEditorFocus);
    });
  });
}
