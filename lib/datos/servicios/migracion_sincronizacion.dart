import 'dart:io';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../../logica/maqueta/plantilla_maqueta.dart' show nombrePlantillaValido;
import '../../logica/portafolio.dart';
import '../repositorios/portafolio_repositorio.dart';
import '../repositorios/portafolio_sincronizado.dart';
import 'almacen_maqueta.dart';
import 'maqueta_sincronizada.dart';

/// Recuerda en el teléfono qué cuentas ya subieron su copia local.
abstract class MarcasMigracion {
  Future<bool> hecha(String clave);
  Future<void> marcar(String clave);
}

class MarcasEnPreferencias implements MarcasMigracion {
  const MarcasEnPreferencias();
  @override
  Future<bool> hecha(String clave) async => (await SharedPreferences.getInstance()).getBool(clave) ?? false;
  @override
  Future<void> marcar(String clave) async => (await SharedPreferences.getInstance()).setBool(clave, true);
}

/// Resultado de una migración: cuántos elementos se subieron y cuántos no
/// cupieron por los topes (siguen en el teléfono).
typedef ResultadoMigracion = ({int subidos, int omitidos});

/// Migración segura a la sincronización (DERCAS 12.7, v2.31): sube lo que el
/// teléfono tenía y la nube no, conservando los ids. **Nunca borra la copia
/// local**: los archivos se quedan en el teléfono aunque la subida termine
/// bien. La marca de "hecha" solo se guarda si todo se subió sin errores; si
/// algo falla, se reintenta la próxima vez sin duplicar (se compara por id).
/// Las fotos del espacio del cliente no se migran nunca.
class MigracionSincronizacion {
  MigracionSincronizacion({required this.uid, this.marcas = const MarcasEnPreferencias(), Future<List<int>> Function(String ruta)? leerArchivo})
      : _leerArchivo = leerArchivo ?? ((ruta) => File(ruta).readAsBytes());

  final String uid;
  final MarcasMigracion marcas;
  final Future<List<int>> Function(String ruta) _leerArchivo;

  String get clavePortafolio => 'sincronizacion.$uid.portafolio';
  String get claveMaqueta => 'sincronizacion.$uid.maqueta';

  Future<ResultadoMigracion> portafolio(PortafolioRepositorio local, PortafolioSincronizado nube) async {
    if (await marcas.hecha(clavePortafolio)) return (subidos: 0, omitidos: 0);
    final locales = await local.observar().first;
    final enNube = await nube.leerTodos();
    final ids = {for (final t in enNube) t.id};
    var libres = PortafolioReglas.maxTrabajos - enNube.length;
    var orden = PortafolioReglas.siguienteOrden(enNube);
    var subidos = 0, omitidos = 0;
    for (final t in locales.where((t) => !ids.contains(t.id))) {
      if (libres <= 0) {
        omitidos++;
        continue;
      }
      final foto = await local.foto(t);
      if (foto == null) {
        omitidos++; // Sin foto en el teléfono no hay nada que subir.
        continue;
      }
      await nube.guardarConId(t.copiar(orden: orden++), foto);
      libres--;
      subidos++;
    }
    await marcas.marcar(clavePortafolio);
    return (subidos: subidos, omitidos: omitidos);
  }

  Future<ResultadoMigracion> maqueta(AlmacenMaqueta local, MaquetaSincronizada nube) async {
    if (await marcas.hecha(claveMaqueta)) return (subidos: 0, omitidos: 0);
    var subidos = 0, omitidos = 0;
    var imagenes = (await nube.cargarRecortes()).length + (await nube.cargarPiezas()).length;

    final recortesNube = await nube.cargarRecortes();
    for (final MapEntry(key: inv, value: r) in (await local.cargarRecortes()).entries) {
      if (recortesNube.containsKey(inv)) continue;
      if (imagenes >= TopesMaqueta.imagenes) {
        omitidos++;
        continue;
      }
      await nube.guardarRecorte(inv, await _bytes(r.ruta), r.proporcion);
      imagenes++;
      subidos++;
    }

    final piezasNube = {for (final p in await nube.cargarPiezas()) p.id};
    for (final p in await local.cargarPiezas()) {
      if (piezasNube.contains(p.id)) continue;
      if (imagenes >= TopesMaqueta.imagenes) {
        omitidos++;
        continue;
      }
      // Mismo id: las plantillas guardadas siguen apuntando a la pieza.
      await nube.crearPiezaConId(
        id: p.id,
        inventarioId: p.inventarioId,
        categoria: p.categoria,
        tope: p.tope,
        nombre: p.nombre,
        precioCentavos: p.precioCentavos,
        png: await _bytes(local.rutaPieza(p)),
        proporcion: p.proporcion,
      );
      imagenes++;
      subidos++;
    }

    final plantillasNube = await nube.cargarPlantillas();
    // Se comparan los nombres ya ajustados a 40: una plantilla local de nombre
    // largo que ya subió (recortada) no se vuelve a copiar.
    final nombres = {for (final p in plantillasNube) nombrePlantillaValido(p.nombre)};
    final nuevas = (await local.cargarPlantillas()).where((p) => !nombres.contains(nombrePlantillaValido(p.nombre))).toList();
    final caben = (TopesMaqueta.plantillas - plantillasNube.length).clamp(0, nuevas.length);
    if (caben > 0) {
      await nube.guardarPlantillas([...plantillasNube, ...nuevas.take(caben)]);
      subidos += caben;
    }
    omitidos += nuevas.length - caben;

    await marcas.marcar(claveMaqueta);
    return (subidos: subidos, omitidos: omitidos);
  }

  Future<Uint8List> _bytes(String ruta) async => Uint8List.fromList(await _leerArchivo(ruta));
}
