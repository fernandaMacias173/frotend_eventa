import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Texto que sale de la app por el menú nativo de compartir (RF-06), por
/// ejemplo las indicaciones para el ayudante. La app no envía nada por su
/// cuenta: el dueño elige WhatsApp u otra app. Reemplazable en pruebas.
class SalidaTexto {
  const SalidaTexto();

  Future<void> compartir(String texto, {String asunto = ''}) async {
    await SharePlus.instance.share(ShareParams(text: texto, subject: asunto.isEmpty ? null : asunto));
  }
}

final proveedorSalidaTexto = Provider<SalidaTexto>((ref) => const SalidaTexto());
