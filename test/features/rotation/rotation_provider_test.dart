import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/core/rotation/rotation.dart';
import 'package:volei/features/rotation/fixtures.dart';
import 'package:volei/features/rotation/models.dart';
import 'package:volei/features/rotation/rotation_provider.dart';

void main() {
  group('RotationNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('estado inicial corresponde ao protótipo (R4, 5-1, Recepção)', () {
      final state = container.read(rotationProvider);

      expect(state.rotation, 4);
      expect(state.system, RotationSystem.v5_1);
      expect(state.phase, Phase.receive);
      expect(state.currentSideOut, 41);
      expect(state.isWeak, isTrue);
      expect(state.isLegal, isTrue);
      expect(state.players.length, 6);
      expect(state.trails, isNotEmpty);
      expect(state.sideOutPercentages, defaultSideOutPercentages);
    });

    test('setRotation altera a rotação ativa e atualiza métricas', () {
      final notifier = container.read(rotationProvider.notifier);

      notifier.setRotation(1);
      var state = container.read(rotationProvider);
      expect(state.rotation, 1);
      expect(state.currentSideOut, 62);
      expect(state.isWeak, isFalse);

      notifier.setRotation(4);
      state = container.read(rotationProvider);
      expect(state.rotation, 4);
      expect(state.currentSideOut, 41);
      expect(state.isWeak, isTrue);

      // Valores inválidos são ignorados
      notifier.setRotation(0);
      expect(container.read(rotationProvider).rotation, 4);
      notifier.setRotation(7);
      expect(container.read(rotationProvider).rotation, 4);
      notifier.setRotation(4);
      expect(container.read(rotationProvider).rotation, 4);
    });

    test('setSystem altera sistema e atualiza elenco', () {
      final notifier = container.read(rotationProvider.notifier);

      notifier.setSystem(RotationSystem.v6_2);
      var state = container.read(rotationProvider);
      expect(state.system, RotationSystem.v6_2);
      expect(state.players.any((p) => p.name == 'Gui'), isTrue);

      notifier.setSystem(RotationSystem.v4_2);
      state = container.read(rotationProvider);
      expect(state.system, RotationSystem.v4_2);

      // Chamar mesmo sistema não altera
      notifier.setSystem(RotationSystem.v4_2);
      expect(container.read(rotationProvider).system, RotationSystem.v4_2);
    });

    test('setPhase altera fase e ajusta trilhas de deslocamento', () {
      final notifier = container.read(rotationProvider.notifier);

      // Fase de saque: sem trilhas
      notifier.setPhase(Phase.serve);
      var state = container.read(rotationProvider);
      expect(state.phase, Phase.serve);
      expect(state.trails, isEmpty);

      // Fase de recepção: com trilhas
      notifier.setPhase(Phase.receive);
      state = container.read(rotationProvider);
      expect(state.phase, Phase.receive);
      expect(state.trails, isNotEmpty);

      // Chamar mesma fase não altera
      notifier.setPhase(Phase.receive);
      expect(container.read(rotationProvider).phase, Phase.receive);
    });

    test('rotate avança no sentido horário ciclicamente de 1 a 6', () {
      final notifier = container.read(rotationProvider.notifier);
      notifier.setRotation(1);

      expect(container.read(rotationProvider).rotation, 1);
      notifier.rotate();
      expect(container.read(rotationProvider).rotation, 2);
      notifier.rotate();
      expect(container.read(rotationProvider).rotation, 3);
      notifier.rotate();
      expect(container.read(rotationProvider).rotation, 4);
      notifier.rotate();
      expect(container.read(rotationProvider).rotation, 5);
      notifier.rotate();
      expect(container.read(rotationProvider).rotation, 6);
      notifier.rotate();
      expect(container.read(rotationProvider).rotation, 1);
    });
  });
}
