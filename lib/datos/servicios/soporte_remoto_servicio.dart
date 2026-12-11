import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../logica/soporte_remoto.dart';
import 'eliminacion_cuenta.dart' show urlWorkerEventaFlex;

/// Resultado de "Recuperar por WhatsApp" (v2.27). [whatsapp] solo llega
/// cuando el negocio existe y está activo.
enum EstadoVerificacion { existe, noExiste, demasiados, sinConexion, noDisponible }

class ResultadoVerificacion {
  const ResultadoVerificacion(this.estado, {this.whatsapp});
  final EstadoVerificacion estado;
  final String? whatsapp;
}

/// Resultado del canje de un código de soporte (v2.27).
enum ResultadoCanje { actualizada, codigoInvalido, demasiados, sinConexion, noDisponible }

/// Soporte remoto desde la app, sin sesión, mediante el Worker (DERCAS v2.27):
/// canjear el código de recuperación y preguntar si soporte anuló un bloqueo.
abstract class SoporteRemotoApp {
  Future<ResultadoCanje> canjear({required String correo, required String codigo, required String clave});

  /// true si soporte anuló el bloqueo que empezó en [desde]; null si no se
  /// pudo consultar (sin red o sin servicio).
  Future<bool?> desbloqueado({required String correo, required DateTime desde});

  /// ¿Hay un negocio activo con este correo o teléfono? El Worker, si existe,
  /// registra la solicitud en Soporte y devuelve el WhatsApp de soporte.
  Future<ResultadoVerificacion> verificarNegocio(String dato);
}

class SoporteRemotoWorkerApp implements SoporteRemotoApp {
  SoporteRemotoWorkerApp({required this.urlBase, http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final String urlBase;
  final http.Client _cliente;

  bool get disponible {
    final uri = Uri.tryParse(urlBase);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty && !uri.hasQuery;
  }

  Future<http.Response> _post(String ruta, Map<String, Object> cuerpo) => _cliente
      .post(
        Uri.parse('${urlBase.replaceAll(RegExp(r'/+$'), '')}$ruta'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(cuerpo),
      )
      .timeout(const Duration(seconds: 20));

  @override
  Future<ResultadoCanje> canjear({required String correo, required String codigo, required String clave}) async {
    if (!disponible) return ResultadoCanje.noDisponible;
    try {
      final r = await _post('/cuenta/recuperar', {
        'correo': correo.trim(),
        'codigo': CodigoSoporte.normalizar(codigo) ?? codigo.trim(),
        'clave': clave,
      });
      return switch (r.statusCode) {
        200 => ResultadoCanje.actualizada,
        400 => ResultadoCanje.codigoInvalido,
        429 => ResultadoCanje.demasiados,
        _ => ResultadoCanje.noDisponible,
      };
    } catch (_) {
      return ResultadoCanje.sinConexion;
    }
  }

  @override
  Future<ResultadoVerificacion> verificarNegocio(String dato) async {
    if (!disponible) return const ResultadoVerificacion(EstadoVerificacion.noDisponible);
    try {
      final r = await _post('/cuenta/verificar-negocio', {'dato': dato.trim()});
      if (r.statusCode == 429) return const ResultadoVerificacion(EstadoVerificacion.demasiados);
      if (r.statusCode == 400) return const ResultadoVerificacion(EstadoVerificacion.noExiste);
      if (r.statusCode != 200) return const ResultadoVerificacion(EstadoVerificacion.noDisponible);
      final d = jsonDecode(r.body);
      if (d is! Map) return const ResultadoVerificacion(EstadoVerificacion.noDisponible);
      if (d['existe'] != true) return const ResultadoVerificacion(EstadoVerificacion.noExiste);
      final numero = d['whatsapp'];
      return numero is String && RegExp(r'^\d{8,15}$').hasMatch(numero)
          ? ResultadoVerificacion(EstadoVerificacion.existe, whatsapp: numero)
          : const ResultadoVerificacion(EstadoVerificacion.noDisponible);
    } catch (_) {
      return const ResultadoVerificacion(EstadoVerificacion.sinConexion);
    }
  }

  @override
  Future<bool?> desbloqueado({required String correo, required DateTime desde}) async {
    if (!disponible) return null;
    try {
      final r = await _post('/seguridad/estado-bloqueo', {
        'correo': correo.trim(),
        'tipoAcceso': 'app_dueno_negocio',
        'desde': desde.toUtc().millisecondsSinceEpoch ~/ 1000,
      });
      if (r.statusCode != 200) return null;
      final d = jsonDecode(r.body);
      return d is Map && d['desbloqueado'] == true;
    } catch (_) {
      return null;
    }
  }
}

final proveedorSoporteRemotoApp =
    Provider<SoporteRemotoApp>((ref) => SoporteRemotoWorkerApp(urlBase: urlWorkerEventaFlex));
