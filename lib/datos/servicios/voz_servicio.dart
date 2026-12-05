import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum EstadoMicrofono { listo, denegado, noDisponible }

/// Voz del dispositivo (F13, DERCAS 19.6): reconocimiento nativo y lectura
/// en voz alta, sin APIs de pago. El permiso del micrófono se pide la
/// primera vez que se llama a [preparar] (al tocar el micrófono).
abstract class ServicioVoz {
  Future<EstadoMicrofono> preparar();

  /// Escucha una frase. [alTexto] recibe parciales y el definitivo.
  Future<void> escuchar({
    required void Function(String texto, bool definitivo) alTexto,
    required void Function() alTerminar,
  });

  Future<void> detener();

  Future<void> hablar(String texto);

  Future<void> callar();
}

class ServicioVozDispositivo implements ServicioVoz {
  final _stt = SpeechToText();
  final _tts = FlutterTts();
  bool _iniciado = false;
  String? _idioma;
  void Function()? _alTerminar;

  @override
  Future<EstadoMicrofono> preparar() async {
    try {
      if (!_iniciado) {
        _iniciado = await _stt.initialize(
          onStatus: (estado) {
            if (estado == SpeechToText.doneStatus || estado == SpeechToText.notListeningStatus) {
              _alTerminar?.call();
            }
          },
          onError: (_) => _alTerminar?.call(),
        );
        if (_iniciado) _idioma = await _elegirIdioma();
      }
      if (_iniciado) return EstadoMicrofono.listo;
      return await _stt.hasPermission ? EstadoMicrofono.noDisponible : EstadoMicrofono.denegado;
    } catch (e) {
      debugPrint('Voz no disponible: $e');
      return EstadoMicrofono.noDisponible;
    }
  }

  /// Español de Ecuador si el teléfono lo tiene; si no, otro español.
  Future<String?> _elegirIdioma() async {
    final ids = (await _stt.locales()).map((l) => l.localeId).toList();
    for (final preferido in ['es_EC', 'es-EC', 'es_419', 'es-419', 'es_ES', 'es-ES']) {
      if (ids.contains(preferido)) return preferido;
    }
    return ids.where((id) => id.toLowerCase().startsWith('es')).firstOrNull;
  }

  @override
  Future<void> escuchar({
    required void Function(String texto, bool definitivo) alTexto,
    required void Function() alTerminar,
  }) async {
    _alTerminar = alTerminar;
    await _tts.stop();
    await _stt.listen(
      onResult: (r) => alTexto(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        localeId: _idioma,
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Future<void> detener() => _stt.stop();

  @override
  Future<void> hablar(String texto) async {
    try {
      final ec = await _tts.isLanguageAvailable('es-EC');
      await _tts.setLanguage(ec == true ? 'es-EC' : 'es-ES');
      await _tts.speak(texto);
    } catch (e) {
      // La lectura en voz alta es opcional: si falla, el texto sigue visible.
      debugPrint('No se pudo leer en voz alta: $e');
    }
  }

  @override
  Future<void> callar() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

final proveedorServicioVoz = Provider<ServicioVoz>((ref) => ServicioVozDispositivo());
