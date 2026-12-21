import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../logica/acceso_web.dart';
import 'eliminacion_cuenta.dart' show urlWorkerEventaFlex;

/// Pide al Worker la sesión de la App Web (DERCAS 24.3, v2.30).
abstract class SesionWebServicio {
  /// [tokenId] es el ID token recién obtenido con correo y contraseña.
  Future<ResultadoSesionWeb> solicitar(String tokenId);
}

class SesionWebWorker implements SesionWebServicio {
  SesionWebWorker({required this.urlBase, http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final String urlBase;
  final http.Client _cliente;

  bool get disponible {
    final uri = Uri.tryParse(urlBase);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty && !uri.hasQuery;
  }

  @override
  Future<ResultadoSesionWeb> solicitar(String tokenId) async {
    if (!disponible) return const ResultadoSesionWeb(MotivoAccesoWeb.noDisponible);
    try {
      final r = await _cliente
          .post(
            Uri.parse('${urlBase.replaceAll(RegExp(r'/+$'), '')}/cuenta/sesion-web'),
            headers: {'Authorization': 'Bearer $tokenId'},
          )
          .timeout(const Duration(seconds: 20));
      return ResultadoSesionWeb.desdeRespuesta(r.statusCode, r.body);
    } catch (_) {
      return const ResultadoSesionWeb(MotivoAccesoWeb.sinConexion);
    }
  }
}

final proveedorSesionWebServicio =
    Provider<SesionWebServicio>((ref) => SesionWebWorker(urlBase: urlWorkerEventaFlex));
