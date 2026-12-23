import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' show Locale, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/idioma.dart';
import '../../l10n/textos.dart';
import '../../logica/apariencia.dart';

/// Guarda la apariencia en el teléfono (no en Firestore: es del dispositivo).
abstract class PreferenciasApariencia {
  Future<Apariencia> leer();
  Future<void> guardar(Apariencia a);
}

class PreferenciasLocales implements PreferenciasApariencia {
  const PreferenciasLocales();

  static const _prefijo = 'apariencia.';

  @override
  Future<Apariencia> leer() async {
    final p = await SharedPreferences.getInstance();
    return Apariencia.desdeMapa({
      for (final k in p.getKeys().where((k) => k.startsWith(_prefijo))) k.substring(_prefijo.length): p.get(k),
    });
  }

  @override
  Future<void> guardar(Apariencia a) async {
    final p = await SharedPreferences.getInstance();
    for (final e in a.aMapa().entries) {
      final k = '$_prefijo${e.key}';
      switch (e.value) {
        case final bool v:
          await p.setBool(k, v);
        case final double v:
          await p.setDouble(k, v);
        case final String v:
          await p.setString(k, v);
      }
    }
  }
}

final proveedorPreferenciasApariencia = Provider<PreferenciasApariencia>((ref) => const PreferenciasLocales());

/// Estado de la apariencia: arranca con los valores por defecto y se
/// reemplaza por lo guardado en cuanto se lee. Si el almacenamiento falla,
/// la app sigue con los valores por defecto.
class ControladorApariencia extends Notifier<Apariencia> {
  bool _tocado = false;

  @override
  Apariencia build() {
    _cargar();
    return const Apariencia();
  }

  Future<void> _cargar() async {
    try {
      final guardada = await ref.read(proveedorPreferenciasApariencia).leer();
      if (!_tocado) state = guardada;
    } catch (_) {
      // Sin almacenamiento disponible: valores por defecto.
    }
  }

  Future<void> _cambiar(Apariencia nueva) async {
    _tocado = true;
    state = nueva;
    try {
      await ref.read(proveedorPreferenciasApariencia).guardar(nueva);
    } catch (_) {
      // Se aplica igual en esta sesión aunque no se pueda guardar.
    }
  }

  Future<void> cambiarModo(ModoApariencia m) => _cambiar(state.copiar(modo: m));
  Future<void> cambiarEstilo(EstiloRubro? e) => _cambiar(state.copiar(estilo: () => e));
  Future<void> activarTemporada(bool v) => _cambiar(state.copiar(temporadaActiva: v));
  Future<void> elegirTemporada(Temporada? t) => _cambiar(state.copiar(temporada: () => t));
  Future<void> activarAnimaciones(bool v) => _cambiar(state.copiar(animaciones: v));
  /// Cambio pedido al asistente (F13): se aplica y guarda de una vez.
  Future<void> aplicar(Apariencia Function(Apariencia) cambio) => _cambiar(cambio(state));
  Future<void> moverMicrofono({required bool derecha, required double altura}) =>
      _cambiar(state.copiar(micDerecha: derecha, micAltura: altura));
  /// v2.32 (19.8): idioma de la interfaz, guardado solo en el dispositivo.
  Future<void> cambiarIdioma(IdiomaApp idioma) => _cambiar(state.copiar(idioma: idioma));
}

final proveedorApariencia = NotifierProvider<ControladorApariencia, Apariencia>(ControladorApariencia.new);

/// Idioma efectivo (`es` o `en`, DERCAS 19.8). "Igual que el teléfono" lee el
/// idioma del dispositivo. Además lo fija para el formato de dinero y fechas.
final proveedorIdioma = Provider<Locale>((ref) {
  final elegido = ref.watch(proveedorApariencia.select((a) => a.idioma));
  final codigo = elegido.codigo(WidgetsBinding.instance.platformDispatcher.locale.languageCode);
  IdiomaActual.usar(codigo);
  return Locale(codigo);
});

/// Lo que cada `MaterialApp` necesita para mostrar la app en el idioma elegido.
const delegadosIdioma = Textos.localizationsDelegates;
const idiomasSoportados = Textos.supportedLocales;

/// En `flutter test` el movimiento continuo se apaga para que las pruebas
/// puedan esperar a que la pantalla quede quieta.
// En el navegador no existe Platform.environment (App Web, v2.30).
final bool enPruebas = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

/// ¿Se permite el movimiento continuo y las entradas animadas? Lo apagan el
/// interruptor de Apariencia y las pruebas; además, cada widget respeta
/// "Quitar animaciones" del sistema (MediaQuery.disableAnimations).
final proveedorMovimiento = Provider<bool>((ref) => !enPruebas && ref.watch(proveedorApariencia).animaciones);
