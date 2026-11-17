import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Interface para manter a tela ligada ou liberar o bloqueio do dispositivo.
abstract class ScreenWake {
  Future<void> enable();
  Future<void> disable();
}

/// Implementação real de [ScreenWake] baseada em [WakelockPlus].
///
/// Captura e ignora exceções para permitir execução segura em testes e plataformas
/// onde o plugin não estiver implementado.
class WakelockScreenWake implements ScreenWake {
  const WakelockScreenWake();

  @override
  Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } catch (_) {
      // Ignora exceções quando o plugin não estiver disponível (ex.: testes ou desktop).
    }
  }

  @override
  Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } catch (_) {
      // Ignora exceções quando o plugin não estiver disponível (ex.: testes ou desktop).
    }
  }
}

/// Provider do serviço de controle de tela ativa.
final screenWakeProvider = Provider<ScreenWake>(
  (ref) => const WakelockScreenWake(),
);

/// Widget que ativa o wakelock ao ser montado e desativa ao ser desmontado.
class KeepScreenOn extends ConsumerStatefulWidget {
  const KeepScreenOn({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<KeepScreenOn> createState() => _KeepScreenOnState();
}

class _KeepScreenOnState extends ConsumerState<KeepScreenOn> {
  late final ScreenWake _wake;

  @override
  void initState() {
    super.initState();
    _wake = ref.read(screenWakeProvider);
    _wake.enable();
  }

  @override
  void dispose() {
    _wake.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
