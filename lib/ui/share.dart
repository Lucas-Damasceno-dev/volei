import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Interface para compartilhamento de texto na plataforma (ex.: WhatsApp).
abstract interface class TextSharer {
  Future<void> share(String text);
}

/// Interface para compartilhamento de arquivos PNG exportados (ex.: prancheta).
abstract interface class FileSharer {
  Future<void> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  });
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

/// Implementação real de [FileSharer] baseada em [SharePlus].
class SharePlusFileSharer implements FileSharer {
  const SharePlusFileSharer();

  @override
  Future<void> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  }) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'image/png', name: fileName)],
          text: text,
        ),
      );
    } catch (_) {
      // Exceções ignoradas em ambientes sem suporte nativo.
    }
  }
}

/// Provider do serviço de compartilhamento de arquivos PNG.
final fileSharerProvider = Provider<FileSharer>(
  (ref) => const SharePlusFileSharer(),
);
