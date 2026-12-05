import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../logica/hoja_ruta.dart';
import '../repositorios/autenticacion_repositorio.dart';

/// Preferencias de seguridad del dueño en este teléfono (DERCAS 24.1, v2.16).
class PreferenciasSeguridad {
  const PreferenciasSeguridad({this.bloqueoApp = false, this.bloqueoFinanzas = false});

  /// Pedir huella o PIN al abrir la app.
  final bool bloqueoApp;

  /// Pedir huella o PIN para ver las finanzas.
  final bool bloqueoFinanzas;

  bool get algunBloqueo => bloqueoApp || bloqueoFinanzas;

  PreferenciasSeguridad copiar({bool? bloqueoApp, bool? bloqueoFinanzas}) => PreferenciasSeguridad(
        bloqueoApp: bloqueoApp ?? this.bloqueoApp,
        bloqueoFinanzas: bloqueoFinanzas ?? this.bloqueoFinanzas,
      );
}

/// Datos de operación que viven **solo en el teléfono**, separados por uid
/// (v2.16): el tope de la Caja del mes, la hoja de ruta de cada evento y las
/// preferencias de bloqueo. No se escriben en Firestore ni se sincronizan.
abstract class AlmacenOperacionLocal {
  Future<int> leerTope(String uid);
  Future<void> guardarTope(String uid, int centavos);
  Future<HojaRuta> leerHoja(String uid, String eventoId);
  Future<void> guardarHoja(String uid, String eventoId, HojaRuta hoja);
  Future<PreferenciasSeguridad> leerSeguridad(String uid);
  Future<void> guardarSeguridad(String uid, PreferenciasSeguridad p);
}

class AlmacenOperacionPreferencias implements AlmacenOperacionLocal {
  const AlmacenOperacionPreferencias();

  static String _tope(String uid) => 'caja.$uid.topeCentavos';
  static String _hoja(String uid, String eventoId) => 'hojaRuta.$uid.$eventoId';
  static String _app(String uid) => 'seguridad.$uid.bloqueoApp';
  static String _finanzas(String uid) => 'seguridad.$uid.bloqueoFinanzas';

  @override
  Future<int> leerTope(String uid) async => (await SharedPreferences.getInstance()).getInt(_tope(uid)) ?? 0;

  @override
  Future<void> guardarTope(String uid, int centavos) async =>
      (await SharedPreferences.getInstance()).setInt(_tope(uid), centavos);

  @override
  Future<HojaRuta> leerHoja(String uid, String eventoId) async =>
      HojaRuta.desdeJson((await SharedPreferences.getInstance()).getString(_hoja(uid, eventoId)));

  @override
  Future<void> guardarHoja(String uid, String eventoId, HojaRuta hoja) async =>
      (await SharedPreferences.getInstance()).setString(_hoja(uid, eventoId), hoja.aJson());

  @override
  Future<PreferenciasSeguridad> leerSeguridad(String uid) async {
    final p = await SharedPreferences.getInstance();
    return PreferenciasSeguridad(
      bloqueoApp: p.getBool(_app(uid)) ?? false,
      bloqueoFinanzas: p.getBool(_finanzas(uid)) ?? false,
    );
  }

  @override
  Future<void> guardarSeguridad(String uid, PreferenciasSeguridad s) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_app(uid), s.bloqueoApp);
    await p.setBool(_finanzas(uid), s.bloqueoFinanzas);
  }
}

final proveedorAlmacenOperacion = Provider<AlmacenOperacionLocal>((ref) => const AlmacenOperacionPreferencias());

/// uid del dueño con sesión, o null (sin sesión o sin Firebase, como en
/// las pruebas que no lo configuran). Cada lectura es fresca: al cambiar de
/// cuenta se usan las preferencias de la nueva.
String? uidSesion(WidgetRef ref) {
  try {
    final uid = ref.read(proveedorAutenticacionRepositorio).usuarioActual?.uid;
    return uid == null || uid.isEmpty ? null : uid;
  } catch (_) {
    return null;
  }
}

/// Tope de la Caja del mes del uid dado: null mientras se lee; 0 sin tope.
class ControladorTope extends Notifier<int?> {
  ControladorTope(this.uid);

  final String uid;

  @override
  int? build() {
    _cargar();
    return null;
  }

  Future<void> _cargar() async {
    try {
      final v = await ref.read(proveedorAlmacenOperacion).leerTope(uid);
      if (ref.mounted) state = v;
    } catch (_) {
      if (ref.mounted) state = 0;
    }
  }

  /// Guarda el nuevo tope. Devuelve false si el teléfono no pudo guardarlo.
  Future<bool> fijar(int centavos) async {
    state = centavos;
    try {
      await ref.read(proveedorAlmacenOperacion).guardarTope(uid, centavos);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final proveedorTope = NotifierProvider.family<ControladorTope, int?, String>(ControladorTope.new);
