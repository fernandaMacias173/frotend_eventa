// Maqueta Visual (DERCAS 12.7): plantillas guardadas en el teléfono y reglas
// de stock dentro de la maqueta. Puro Dart, sin Flutter ni Firebase.

import 'adorno_maqueta.dart';

/// Un artículo colocado: [x] e [y] en fracciones (0–1) del lienzo.
class Colocacion {
  const Colocacion(this.inventarioId, this.x, this.y, {this.escala = 1, this.rotacion = 0, this.adorno});
  final String inventarioId;
  final double x;
  final double y;
  final double escala;
  final double rotacion;

  /// Adorno rápido con su configuración (22.1, v2.36); [inventarioId] es
  /// entonces su clave `adorno:<id>` dentro de la plantilla.
  final AdornoMaqueta? adorno;

  Map<String, Object> aJson() => {
        'id': inventarioId,
        'x': x,
        'y': y,
        'escala': escala,
        'rotacion': rotacion,
        if (adorno case final a?) 'adorno': a.aJson(),
      };

  static Colocacion desdeJson(Map<String, Object?> j) {
    final id = j['id']! as String;
    return Colocacion(
      id,
      (j['x']! as num).toDouble(),
      (j['y']! as num).toDouble(),
      escala: (j['escala'] as num? ?? 1).toDouble(),
      rotacion: (j['rotacion'] as num? ?? 0).toDouble(),
      adorno: j.containsKey('adorno')
          ? AdornoMaqueta.desdeJson(id.startsWith(AdornoMaqueta.prefijo) ? id.substring(AdornoMaqueta.prefijo.length) : id, j['adorno'])
          : null,
    );
  }
}

/// Largo máximo del nombre de una plantilla (DERCAS 22.1 v2.31: 1–40).
const maxNombrePlantilla = 40;

/// Nombre listo para guardar: sin espacios sobrantes y con 1 a 40 caracteres.
/// Recorta por caracteres Unicode (runas), como cuentan las reglas de
/// Firestore, para que una plantilla antigua con un nombre largo o con emojis
/// no bloquee el guardado ni la migración de las demás.
String nombrePlantillaValido(String nombre) {
  final limpio = nombre.trim();
  if (limpio.isEmpty) return 'Plantilla';
  final runas = limpio.runes;
  return runas.length <= maxNombrePlantilla ? limpio : String.fromCharCodes(runas.take(maxNombrePlantilla)).trim();
}

/// Composición guardada por el dueño para reutilizarla.
class PlantillaMaqueta {
  const PlantillaMaqueta({
    required this.nombre,
    required this.presupuestoCentavos,
    required this.envioCentavos,
    required this.colocaciones,
    this.id,
  });

  /// v2.31: id del documento sincronizado; null si solo está en el teléfono.
  final String? id;
  final String nombre;
  final int presupuestoCentavos;
  final int envioCentavos;
  final List<Colocacion> colocaciones;

  PlantillaMaqueta conId(String id) =>
      PlantillaMaqueta(id: id, nombre: nombre, presupuestoCentavos: presupuestoCentavos, envioCentavos: envioCentavos, colocaciones: colocaciones);

  Map<String, Object> aJson() => {
        'id': ?id,
        'nombre': nombre,
        'presupuesto': presupuestoCentavos,
        'envio': envioCentavos,
        'colocaciones': [for (final c in colocaciones) c.aJson()],
      };

  static PlantillaMaqueta desdeJson(Map<String, Object?> j) => PlantillaMaqueta(
        id: j['id'] as String?,
        nombre: j['nombre']! as String,
        presupuestoCentavos: (j['presupuesto']! as num).toInt(),
        envioCentavos: (j['envio']! as num).toInt(),
        colocaciones: [
          for (final c in (j['colocaciones']! as List<Object?>)) Colocacion.desdeJson((c! as Map).cast<String, Object?>()),
        ],
      );
}

/// Unidades que aún se pueden colocar de un artículo (null = sin límite).
/// * `stock`: libres ese día (o `stockTotal` sin fecha) − puestas en la maqueta.
/// * `produccion`: 0 si el día ya alcanzó el límite de producción, si no sin
///   límite (cada evento cuenta 1, DERCAS 14).
/// * `ninguno`: sin límite.
int? disponibleEnMaqueta({
  required String control,
  required int? libresDelDia,
  required int usados,
  bool produccionLlena = false,
}) {
  switch (control) {
    case 'stock':
      final libres = libresDelDia ?? 0;
      final quedan = libres - usados;
      return quedan < 0 ? 0 : quedan;
    case 'produccion':
      return produccionLlena ? 0 : null;
    default:
      return null;
  }
}

/// Aviso al intentar pasar del stock (texto acordado con la responsable).
String mensajeAgotado(String nombre, int maximo) =>
    'Stock agotado: no puedes añadir más unidades de $nombre (máximo disponible: $maximo).';

/// Aviso al colocar un artículo de producción con el día lleno.
String mensajeProduccionLlena(int pedidos, int limite) =>
    'Límite de producción alcanzado ese día: ya hay $pedidos de $limite pedidos.';
