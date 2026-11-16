import '../../helpers/l10n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/features/solo/solo.dart';

void main() {
  group('SoloState & Plan Algorithm', () {
    test('estado inicial corresponde aos valores do protótipo Solo-v2', () {
      final state = SoloState.initial();

      expect(state.place, 'casa');
      expect(state.gear, {'bola': true, 'parede': true});
      expect(state.goal, 'fund');
      expect(state.time, 20);
      expect(state.quiet, false);
      expect(state.reps, 47);

      expect(state.isGearActive('bola'), isTrue);
      expect(state.isGearActive('parede'), isTrue);
      expect(state.isGearActive('corda'), isFalse);
      expect(state.isGearActive('nada'), isFalse);

      expect(state.sessionTitle, ptL10n.soloSessionTitleFundamentals);
      expect(state.totalMinutes, 17);
      expect(state.plan.map((d) => d.name).toList(), [
        'Mobilidade de ombro e quadril',
        'Manchete na parede',
        'Toque na parede',
        'Alongamento final',
      ]);
    });

    test('gear nada desmarca todos os equipamentos', () {
      final state = SoloState.initial().copyWith(gear: const {});

      expect(state.isGearActive('nada'), isTrue);
      expect(state.isGearActive('bola'), isFalse);
      expect(state.isGearActive('parede'), isFalse);

      final planNames = state.plan.map((d) => d.name).toList();
      expect(planNames, contains('Mobilidade de ombro e quadril'));
      expect(planNames, contains('Alongamento final'));
      expect(planNames, isNot(contains('Manchete na parede')));
      expect(planNames, isNot(contains('Toque na parede')));
    });

    test('local parede ou quadra disponibiliza parede mesmo sem equipamento marcado', () {
      final stateWithWall = SoloState.initial().copyWith(
        place: 'parede',
        gear: {'bola': true}, // sem parede no gear
      );

      final plan = stateWithWall.plan.map((d) => d.name).toList();
      expect(plan, contains('Manchete na parede'));
      expect(plan, contains('Toque na parede'));
    });

    test('modo apartamento filtra exercícios com impacto sonoro ou salto', () {
      final quietState = SoloState.initial().copyWith(quiet: true);

      expect(quietState.totalMinutes, 19);
      final names = quietState.plan.map((d) => d.name).toList();

      expect(names, isNot(contains('Manchete na parede')));
      expect(names, isNot(contains('Toque na parede')));
      expect(names, contains('Controle de bola sentado'));
      expect(names, contains('Deslocamento lateral de defesa'));
      expect(names, contains('Prancha + prancha lateral'));
    });

    test('tempo de 10 min inclui apenas mobilidade e alongamento', () {
      final shortState = SoloState.initial().copyWith(time: 10);

      expect(shortState.totalMinutes, 7);
      expect(shortState.plan.length, 2);
      expect(shortState.plan.first.name, 'Mobilidade de ombro e quadril');
      expect(shortState.plan.last.name, 'Alongamento final');
    });

    test('tempo de 30 min expande a sessão com mais exercícios', () {
      final longState = SoloState.initial().copyWith(time: 30);

      expect(longState.totalMinutes, 29);
      expect(longState.plan.length, 7);
      expect(longState.plan.first.name, 'Mobilidade de ombro e quadril');
      expect(longState.plan.last.name, 'Alongamento final');
    });

    test('objetivo altera o título da sessão e prioriza os exercícios correspondentes', () {
      final saltoState = SoloState.initial().copyWith(goal: 'salto');
      expect(saltoState.sessionTitle, ptL10n.soloSessionTitleJump);

      final saltoDrills = saltoState.plan.map((d) => d.name).toList();
      expect(saltoDrills, contains('Passada de ataque sem bola'));
      expect(saltoDrills, contains('Agachamento com salto'));

      final fisState = SoloState.initial().copyWith(goal: 'fis');
      expect(fisState.sessionTitle, ptL10n.soloSessionTitlePhysical);

      final prevState = SoloState.initial().copyWith(goal: 'prev');
      expect(prevState.sessionTitle, ptL10n.soloSessionTitlePrevention);
    });
  });

  group('SoloNotifier', () {
    test('ações do controller atualizam o estado e permitem reset', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(soloControllerProvider.notifier);

      notifier.setPlace('praca');
      expect(container.read(soloControllerProvider).place, 'praca');

      notifier.setGoal('prev');
      expect(container.read(soloControllerProvider).goal, 'prev');

      notifier.setTime(30);
      expect(container.read(soloControllerProvider).time, 30);

      notifier.toggleQuiet();
      expect(container.read(soloControllerProvider).quiet, isTrue);

      notifier.toggleGear('bola');
      expect(container.read(soloControllerProvider).gear['bola'], isFalse);

      notifier.toggleGear('nada');
      expect(container.read(soloControllerProvider).gear, isEmpty);
      expect(
        container.read(soloControllerProvider).isGearActive('nada'),
        isTrue,
      );

      notifier.reset();
      expect(container.read(soloControllerProvider).place, 'casa');
      expect(container.read(soloControllerProvider).goal, 'fund');
      expect(container.read(soloControllerProvider).time, 20);
      expect(container.read(soloControllerProvider).quiet, false);
      expect(container.read(soloControllerProvider).gear['bola'], isTrue);
    });
  });
}
