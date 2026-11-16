import 'package:flutter/foundation.dart';

import 'fixtures.dart';
import '../../l10n/l10n.dart';

/// Estado imutável da tela de treino sozinho (Solo).
@immutable
class SoloState {
  const SoloState({
    required this.place,
    required this.gear,
    required this.goal,
    required this.time,
    required this.quiet,
    required this.drills,
    this.reps = 47,
  });

  /// Identificador do local ('casa', 'parede', 'praca', 'quadra').
  final String place;

  /// Mapa de disponibilidade de equipamentos.
  final Map<String, bool> gear;

  /// Objetivo selecionado ('fund', 'salto', 'fis', 'prev').
  final String goal;

  /// Tempo alvo em minutos (10, 20, 30).
  final int time;

  /// Modo apartamento ativado (sem saltos, sem bola batendo no chão).
  final bool quiet;

  /// Catálogo de exercícios disponíveis.
  final List<SoloDrill> drills;

  /// Recorde de repetições seguidas na parede.
  final int reps;

  /// Cria o estado inicial padrão conforme o protótipo Solo-v2.dc.html.
  factory SoloState.initial({List<SoloDrill>? drills}) {
    return SoloState(
      place: 'casa',
      gear: const {'bola': true, 'parede': true},
      goal: 'fund',
      time: 20,
      quiet: false,
      drills: drills ?? defaultSoloDrills,
      reps: 47,
    );
  }

  /// Verifica se um equipamento está ativo (ou se 'nada' está ativo quando nenhum está marcado).
  bool isGearActive(String gearId) {
    if (gearId == 'nada') {
      return !gear.values.any((active) => active);
    }
    return gear[gearId] ?? false;
  }

  bool _hasNeeds(String? needs) {
    if (needs == null || needs.isEmpty) return true;
    final parts = needs.split('+');
    return parts.every((n) {
      final hasItem = gear[n] ?? false;
      final wallAvailable =
          n == 'parede' && (place == 'parede' || place == 'quadra');
      return hasItem || wallAvailable;
    });
  }

  bool _isDrillEligible(SoloDrill drill) {
    if (!_hasNeeds(drill.needs)) return false;
    if (quiet && drill.impact) return false;
    return true;
  }

  /// Calcula a sequência de exercícios da sessão de acordo com tempo, local, equipamento e objetivo.
  List<SoloDrill> get plan {
    if (drills.length < 2) return drills;

    final first = drills.first;
    final last = drills.last;
    final body = drills
        .sublist(1, drills.length - 1)
        .where(_isDrillEligible)
        .toList();

    // Ordenação estável priorizando exercícios com o mesmo objetivo selecionado
    body.sort((a, b) {
      final aMatches = a.goal == goal ? 1 : 0;
      final bMatches = b.goal == goal ? 1 : 0;
      return bMatches.compareTo(aMatches);
    });

    final result = <SoloDrill>[first];
    var currentTotal = first.minutes + last.minutes;

    for (final d in body) {
      if (currentTotal + d.minutes <= time) {
        result.add(d);
        currentTotal += d.minutes;
      }
    }

    result.add(last);
    return result;
  }

  /// Minutos totais da sessão calculada.
  int get totalMinutes {
    return plan.fold<int>(0, (sum, d) => sum + d.minutes);
  }

  /// Título contextual da sessão com base no objetivo.
  String get sessionTitle {
    return switch (goal) {
      'salto' => 'Explosão',
      'fis' => 'Motor ligado',
      'prev' => 'Ombro e joelho em dia',
      _ => 'Bola na mão',
    };
  }

  String localizedSessionTitle(AppLocalizations l10n) {
    return switch (goal) {
      'salto' => l10n.soloSessionTitleJump,
      'fis' => l10n.soloSessionTitlePhysical,
      'prev' => l10n.soloSessionTitlePrevention,
      _ => l10n.soloSessionTitleFundamentals,
    };
  }

  SoloState copyWith({
    String? place,
    Map<String, bool>? gear,
    String? goal,
    int? time,
    bool? quiet,
    List<SoloDrill>? drills,
    int? reps,
  }) {
    return SoloState(
      place: place ?? this.place,
      gear: gear ?? this.gear,
      goal: goal ?? this.goal,
      time: time ?? this.time,
      quiet: quiet ?? this.quiet,
      drills: drills ?? this.drills,
      reps: reps ?? this.reps,
    );
  }
}
