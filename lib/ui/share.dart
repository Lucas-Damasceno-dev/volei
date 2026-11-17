import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Interface para compartilhamento de texto na plataforma (ex.: WhatsApp).
abstract interface class TextSharer {
  Future<void> share(String text);
}

/// Implementação real de [TextSharer] baseada em [SharePlus].
///
/// Captura e ignora exceções para permitir execução segura em testes e plataformas
/// onde o plugin não estiver implementado.
class SharePlusTextSharer implements TextSharer {
  const SharePlusTextSharer();

  @override
  Future<void> share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      // Exceções ignoradas conforme especificação.
    }
  }
}

/// Provider do serviço de compartilhamento de texto.
final textSharerProvider = Provider<TextSharer>(
  (ref) => const SharePlusTextSharer(),
);
