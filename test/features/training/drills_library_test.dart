import 'package:flutter_test/flutter_test.dart';
import 'package:volei/features/training/fixtures.dart';

void main() {
  group('defaultDrills library', () {
    test('contém pelo menos 30 exercícios pré-instalados', () {
      expect(defaultDrills.length, greaterThanOrEqualTo(30));
    });

    test('todos os exercícios possuem nomes únicos e não vazios', () {
      final names = defaultDrills.map((d) => d.name).toList();
      for (final name in names) {
        expect(
          name.trim().isNotEmpty,
          isTrue,
          reason: 'Nome não pode ser vazio',
        );
      }
      final uniqueNames = names.toSet();
      expect(
        uniqueNames.length,
        equals(defaultDrills.length),
        reason: 'Todos os nomes de exercícios devem ser únicos',
      );
    });

    test('toda tag pertence ao conjunto de filtros da tela (exceto Todos)', () {
      final validTags = trainingFilters.where((f) => f != 'Todos').toSet();
      for (final drill in defaultDrills) {
        expect(
          validTags.contains(drill.tag),
          isTrue,
          reason:
              'Tag "${drill.tag}" do exercício "${drill.name}" não está nos filtros válidos',
        );
      }
    });

    test('cada tag principal possui pelo menos 4 exercícios', () {
      final validTags = trainingFilters.where((f) => f != 'Todos').toSet();
      for (final tag in validTags) {
        final count = defaultDrills.where((d) => d.tag == tag).length;
        expect(
          count,
          greaterThanOrEqualTo(4),
          reason: 'Tag "$tag" deve ter pelo menos 4 exercícios (possui $count)',
        );
      }
    });

    test('cada exercício possui duração plausível (min entre 5 e 20)', () {
      for (final drill in defaultDrills) {
        expect(
          drill.min,
          inInclusiveRange(5, 20),
          reason:
              'Duração do exercício "${drill.name}" deve estar entre 5 e 20 min',
        );
      }
    });

    test('cada exercício possui entre 2 e 8 marcas na miniatura', () {
      for (final drill in defaultDrills) {
        expect(
          drill.marks.length,
          inInclusiveRange(2, 8),
          reason: 'Exercício "${drill.name}" deve ter entre 2 e 8 marcas',
        );
      }
    });
  });
}
