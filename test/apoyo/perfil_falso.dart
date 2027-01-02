import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventaflex/datos/modelos/negocio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/logica/logo_negocio.dart';
import 'package:eventaflex/logica/validacion_perfil.dart';

Negocio negocioPrueba({
  String estado = 'activo',
  String logoPath = '',
  List<String> categorias = const ['Tortas'],
  String rubro = 'Repostería y Postres',
  bool accesoWeb = false,
}) {
  final fecha = Timestamp.fromMillisecondsSinceEpoch(1000);
  return Negocio(
    nombre: 'Negocio de prueba',
    correo: 'prueba@example.com',
    telefono: '0000000000',
    estado: estado,
    logoPath: logoPath,
    rubro: rubro,
    categorias: categorias,
    clausulas: ['Condición de prueba'],
    limiteProduccionDiario: 3,
    ultimoAcceso: fecha,
    consentimientos: {'terminos': fecha},
    creadoEn: fecha,
    actualizadoEn: fecha,
    accesoWeb: accesoWeb,
  );
}

/// Doble explícito del contrato, no emula reglas ni red de Firebase.
class PerfilFalso implements PerfilRepositorio {
  PerfilFalso({
    this.negocio,
    this.errorLectura,
    this.errorGuardado,
    this.lectura,
    this.esperaGuardado,
  });
  Negocio? negocio;
  Object? errorLectura;
  Object? errorGuardado;
  Stream<Negocio?>? lectura;
  Completer<void>? esperaGuardado;
  CambiosPerfil? recibido;
  int escrituras = 0;

  @override
  Stream<Negocio?> observar() =>
      lectura ??
      (errorLectura != null
          ? Stream.error(errorLectura!)
          : Stream.value(negocio));

  @override
  Future<void> guardar(CambiosPerfil cambios) async {
    recibido = cambios;
    escrituras++;
    if (esperaGuardado != null) await esperaGuardado!.future;
    if (errorGuardado != null) throw errorGuardado!;
  }

  String? logoGuardado;

  @override
  Future<void> guardarLogo(String url) async {
    escrituras++;
    if (errorGuardado != null) throw errorGuardado!;
    logoGuardado = url;
  }
}

/// Doble del servicio de imágenes: no hace red.
class LogoFalso implements LogoRepositorio {
  LogoFalso({this.url, this.error});
  String? url;
  Object? error;
  int subidas = 0;
  DestinoImagen? ultimoDestino;

  @override
  Future<String> subir({
    required Uint8List bytes,
    required String nombre,
    DestinoImagen destino = LogoNegocio.logo,
  }) async {
    subidas++;
    ultimoDestino = destino;
    if (error != null) throw error!;
    return url!;
  }
}
