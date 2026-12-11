import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../logica/asistente/texto_hablado.dart';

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

  /// v2.26: la voz se configura una sola vez (antes se cambiaba el idioma
  /// en cada respuesta y el motor se reiniciaba a media frase).
  Future<void>? _configuracion;

  /// Turno de lectura: cada respuesta nueva o [callar] lo invalida, así una
  /// respuesta vieja nunca se mezcla con la nueva.
  int _turno = 0;

  Future<void> _configurar() => _configuracion ??= () async {
    final ec = await _tts.isLanguageAvailable('es-EC');
    await _tts.setLanguage(ec == true ? 'es-EC' : 'es-ES');
    // Android: 0,5 es la velocidad normal; un poco más pausada se entiende mejor.
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    try {
      // Android: los fragmentos de una misma respuesta van en fila (sin cortes).
      await _tts.setQueueMode(1);
    } catch (_) {}
  }();

  @override
  Future<void> hablar(String texto) async {
    final turno = ++_turno;
    final fragmentos = TextoHablado.fragmentos(texto);
    try {
      await _configurar();
      // Calla la respuesta anterior antes de empezar: nunca dos voces a la vez.
      await _tts.stop();
      for (final f in fragmentos) {
        if (turno != _turno) return;
        await _tts.speak(f);
      }
    } catch (e) {
      // La lectura en voz alta es opcional: si falla, el texto sigue visible.
      debugPrint('No se pudo leer en voz alta: $e');
    }
  }

  @override
  Future<void> callar() async {
    _turno++;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

final proveedorServicioVoz = Provider<ServicioVoz>((ref) => ServicioVozDispositivo());
