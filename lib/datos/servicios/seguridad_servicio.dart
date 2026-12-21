import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/plataforma.dart';
import 'operacion_local.dart';

enum ResultadoBloqueo { aprobado, cancelado, noDisponible, error }

/// Huella, rostro o PIN/patrón del propio teléfono (`local_auth`). La app no
/// guarda ni ve la huella ni el PIN: solo recibe "aprobado" o no.
abstract class ServicioBiometrico {
  /// ¿El teléfono tiene huella o un PIN/patrón configurado?
  Future<bool> disponible();
  Future<ResultadoBloqueo> autenticar(String motivo);
}

class ServicioBiometricoLocal implements ServicioBiometrico {
  ServicioBiometricoLocal();

  final _auth = LocalAuthentication();

  @override
  Future<bool> disponible() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<ResultadoBloqueo> autenticar(String motivo) async {
    try {
      // biometricOnly: false → si no hay huella, se acepta el PIN o patrón
      // del teléfono.
      final ok = await _auth.authenticate(
        localizedReason: motivo,
        persistAcrossBackgrounding: true,
      );
      return ok ? ResultadoBloqueo.aprobado : ResultadoBloqueo.cancelado;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.authInProgress =>
          ResultadoBloqueo.cancelado,
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          ResultadoBloqueo.noDisponible,
        _ => ResultadoBloqueo.error,
      };
    } catch (_) {
      return ResultadoBloqueo.error;
    }
  }
}

/// En el navegador no hay huella ni PIN del dispositivo (v2.30).
class ServicioBiometricoNoDisponible implements ServicioBiometrico {
  const ServicioBiometricoNoDisponible();

  @override
  Future<bool> disponible() async => false;

  @override
  Future<ResultadoBloqueo> autenticar(String motivo) async => ResultadoBloqueo.noDisponible;
}

final proveedorServicioBiometrico = Provider<ServicioBiometrico>((ref) =>
    ref.watch(proveedorCapacidades).bloqueoLocal ? ServicioBiometricoLocal() : const ServicioBiometricoNoDisponible());

/// Estado del bloqueo en esta sesión de la app.
class EstadoSeguridad {
  const EstadoSeguridad({
    this.cargado = false,
    this.preferencias = const PreferenciasSeguridad(),
    this.appAbierta = false,
    this.finanzasAbiertas = false,
  });

  final bool cargado;
  final PreferenciasSeguridad preferencias;
  final bool appAbierta;
  final bool finanzasAbiertas;

  /// Mientras se leen las preferencias la app no muestra datos (evita un
  /// destello del contenido antes del candado).
  bool get appBloqueada => !cargado || (preferencias.bloqueoApp && !appAbierta);
  bool get finanzasBloqueadas => preferencias.bloqueoFinanzas && !finanzasAbiertas;

  EstadoSeguridad copiar({bool? cargado, PreferenciasSeguridad? preferencias, bool? appAbierta, bool? finanzasAbiertas}) =>
      EstadoSeguridad(
        cargado: cargado ?? this.cargado,
        preferencias: preferencias ?? this.preferencias,
        appAbierta: appAbierta ?? this.appAbierta,
        finanzasAbiertas: finanzasAbiertas ?? this.finanzasAbiertas,
      );
}

/// Bloqueo opcional por uid (DERCAS 24.1, v2.16). Las preferencias se
/// guardan en el teléfono; el desbloqueo dura hasta que la app pasa un rato
/// en segundo plano.
class ControladorSeguridad extends Notifier<EstadoSeguridad> {
  ControladorSeguridad(this.uid);

  /// '' sin sesión: no hay bloqueo.
  final String uid;

  @override
  EstadoSeguridad build() {
    if (uid.isEmpty) return const EstadoSeguridad(cargado: true);
    _cargar();
    return const EstadoSeguridad();
  }

  Future<void> _cargar() async {
    var p = const PreferenciasSeguridad();
    try {
      p = await ref.read(proveedorAlmacenOperacion).leerSeguridad(uid);
    } catch (_) {
      // Sin almacenamiento: sin bloqueo (la sesión de Firebase sigue protegiendo los datos).
    }
    if (ref.mounted) state = state.copiar(cargado: true, preferencias: p);
  }

  Future<bool> _guardar(PreferenciasSeguridad p) async {
    state = state.copiar(preferencias: p);
    try {
      await ref.read(proveedorAlmacenOperacion).guardarSeguridad(uid, p);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Activar exige comprobar antes la huella o el PIN, para no dejar al
  /// dueño fuera de su propia app por un sensor que no funciona.
  Future<String?> cambiar({bool? bloqueoApp, bool? bloqueoFinanzas}) async {
    final activa = bloqueoApp == true || bloqueoFinanzas == true;
    if (activa) {
      final r = await ref.read(proveedorServicioBiometrico).autenticar('Confirma tu identidad para activar el bloqueo');
      if (r != ResultadoBloqueo.aprobado) return mensaje(r);
    }
    final ok = await _guardar(state.preferencias.copiar(bloqueoApp: bloqueoApp, bloqueoFinanzas: bloqueoFinanzas));
    if (activa) state = state.copiar(appAbierta: true, finanzasAbiertas: true);
    return ok ? null : 'No se pudo guardar en el teléfono. Se aplicará solo en esta sesión.';
  }

  /// Pide huella o PIN. Devuelve null si se abrió o el motivo si no.
  Future<String?> desbloquear({required bool finanzas}) async {
    final r = await ref
        .read(proveedorServicioBiometrico)
        .autenticar(finanzas ? 'Desbloquea tus finanzas' : 'Desbloquea EventaFlex');
    if (r != ResultadoBloqueo.aprobado) return mensaje(r);
    // Abrir la app con huella también abre las finanzas en esta sesión.
    state = state.copiar(appAbierta: true, finanzasAbiertas: true);
    return null;
  }

  /// "Cerrar sesión y entrar con contraseña": la contraseña de Firebase
  /// reemplaza a la huella en esta sesión, para no volver a trabar al dueño
  /// con el mismo sensor que falló.
  void abrirPorContrasena() => state = state.copiar(appAbierta: true, finanzasAbiertas: true);

  /// Al volver de un rato en segundo plano todo se vuelve a cerrar.
  void cerrar() {
    if (!state.preferencias.algunBloqueo) return;
    state = state.copiar(appAbierta: false, finanzasAbiertas: false);
  }

  static String mensaje(ResultadoBloqueo r) => switch (r) {
        ResultadoBloqueo.aprobado => '',
        ResultadoBloqueo.cancelado => 'No se confirmó tu identidad. Inténtalo de nuevo.',
        ResultadoBloqueo.noDisponible =>
          'Este teléfono no tiene huella ni PIN configurado. Actívalo en los ajustes del teléfono.',
        ResultadoBloqueo.error => 'No se pudo usar el bloqueo del teléfono. Inténtalo de nuevo.',
      };
}

final proveedorSeguridad =
    NotifierProvider.family<ControladorSeguridad, EstadoSeguridad, String>(ControladorSeguridad.new);
