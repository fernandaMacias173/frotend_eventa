import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_datos;
import 'package:timezone/timezone.dart' as tz;

import '../../core/plataforma.dart';
import '../../core/textos_app.dart';
import '../../logica/plan_notificaciones.dart';

/// Notificaciones locales del dispositivo (DERCAS 9): no usan internet ni
/// servidores; el plan se recalcula con los datos locales.
abstract class ServicioNotificaciones {
  /// ¿El sistema permite mostrar notificaciones? (null si no se sabe).
  Future<bool?> permitidas();

  /// Pide el permiso (Android 13+, iOS). Solo se llama cuando el dueño toca
  /// "Activar", nunca al abrir la app.
  Future<bool> pedirPermiso();

  /// Reemplaza las notificaciones pendientes por [plan].
  Future<void> programar(List<NotificacionPlan> plan);
}

class ServicioNotificacionesLocal implements ServicioNotificaciones {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _inicio;
  String? _ultimaFirma;

  // Nombre del canal en el idioma vigente (lo muestra Android en sus ajustes).
  static NotificationDetails get _detalles => NotificationDetails(
    android: AndroidNotificationDetails(
      'recordatorios',
      textosActuales.notificacionesCanal,
      channelDescription: textosActuales.notificacionesCanalDetalle,
      icon: 'ic_notificacion',
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> _iniciar() => _inicio ??= () async {
        tz_datos.initializeTimeZones();
        tz.setLocalLocation(tz.getLocation('America/Guayaquil'));
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_notificacion'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
        );
      }();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool?> permitidas() async {
    await _iniciar();
    return _android?.areNotificationsEnabled();
  }

  @override
  Future<bool> pedirPermiso() async {
    await _iniciar();
    final android = _android;
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  @override
  Future<void> programar(List<NotificacionPlan> plan) async {
    final firma = plan.map((n) => n.firma).join('\n');
    if (firma == _ultimaFirma) return;
    try {
      await _iniciar();
      await _plugin.cancelAllPendingNotifications();
      for (final n in plan) {
        await _plugin.zonedSchedule(
          id: n.id,
          title: n.titulo,
          body: n.cuerpo,
          scheduledDate: tz.TZDateTime.from(n.cuando, tz.local),
          notificationDetails: _detalles,
          // Inexacta: no requiere el permiso de alarmas exactas.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      _ultimaFirma = firma;
    } catch (e) {
      // Un fallo del sistema de notificaciones no debe romper la app; las
      // alertas del Dashboard siguen visibles.
      debugPrint('No se pudieron programar las notificaciones: $e');
    }
  }
}

/// Navegador (v2.30): sin notificaciones programadas; los avisos siguen en el Dashboard.
class ServicioNotificacionesNulo implements ServicioNotificaciones {
  const ServicioNotificacionesNulo();

  /// null: no se ofrece "Activar notificaciones".
  @override
  Future<bool?> permitidas() async => null;

  @override
  Future<bool> pedirPermiso() async => false;

  @override
  Future<void> programar(List<NotificacionPlan> plan) async {}
}

final proveedorServicioNotificaciones = Provider<ServicioNotificaciones>(
  (ref) => ref.watch(proveedorCapacidades).notificaciones
      ? ServicioNotificacionesLocal()
      : const ServicioNotificacionesNulo(),
);
