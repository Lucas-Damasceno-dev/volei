import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interface para sinais sonoros e táteis operacionais em quadra.
abstract interface class CourtCues {
  Future<void> playPoint();
  Future<void> playSideOut();
  Future<void> playMatchWon();
  Future<void> playTimerDone();
  Future<void> playSetAdvance();
}

/// Implementação padrão usando canais nativos do Flutter com fallback seguro.
class PlatformCourtCues implements CourtCues {
  const PlatformCourtCues();

  @override
  Future<void> playPoint() async {
    await _safe(() async {
      await HapticFeedback.lightImpact();
      await SystemSound.play(SystemSoundType.click);
    });
  }

  @override
  Future<void> playSideOut() async {
    await _safe(() async {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    });
  }

  @override
  Future<void> playMatchWon() async {
    await _safe(() async {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.alert);
    });
  }

  @override
  Future<void> playTimerDone() async {
    await _safe(() async {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.alert);
    });
  }

  @override
  Future<void> playSetAdvance() async {
    await _safe(() async {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    });
  }

  Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Ignora indisponibilidade de canal em ambiente headless/testes.
    }
  }
}

/// Provider global para os sinais sonoros/táteis de quadra.
final courtCuesProvider = Provider<CourtCues>(
  (ref) => const PlatformCourtCues(),
);
