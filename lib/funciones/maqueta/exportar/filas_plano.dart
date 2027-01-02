// Filas del plano en PDF de la Maqueta (DERCAS 12.7, v2.37): la maqueta del
// espacio y, aparte, los adornos rápidos como capa adicional.

import 'package:intl/intl.dart';

import '../../../core/utilidades/dinero.dart';
import '../../../l10n/textos.dart';
import '../../../logica/maqueta/adorno_maqueta.dart';
import '../../../logica/maqueta/ficha_maqueta.dart';
import '../maqueta_controlador.dart';
import '../widgets/dialogo_adorno.dart' show nombreColorAdorno, nombreTipoAdorno;

/// Una fila ya redactada para el PDF.
class FilaPlano {
  const FilaPlano({
    required this.nombre,
    required this.cantidad,
    required this.acabado,
    required this.medida,
    required this.ubicacion,
    required this.precio,
    this.estimado = false,
  });
  final String nombre;
  final int cantidad;
  final String acabado;
  final String medida;
  final String ubicacion;
  final String precio;
  final bool estimado;
}

/// Metros con dos decimales en el idioma del documento ("1,20 m").
String metros(Textos t, int cm) => '${NumberFormat('0.00', t.localeName).format(cm / 100)} m';

String nombreZona(Textos t, ({ZonaProfundidad profundidad, ZonaHorizontal lado}) z) {
  final p = switch (z.profundidad) {
    ZonaProfundidad.fondo => t.zonaFondo,
    ZonaProfundidad.centro => t.zonaCentro,
    ZonaProfundidad.frente => t.zonaFrente,
  };
  return switch (z.lado) {
    ZonaHorizontal.centro => p,
    ZonaHorizontal.izquierda => '$p · ${t.ladoIzquierda}',
    ZonaHorizontal.derecha => '$p · ${t.ladoDerecha}',
  };
}

/// Ubicación propuesta: zonas con su cantidad o, con medidas, la posición
/// aproximada de cada unidad (hasta 3 y "+N").
String ubicacionDe(Textos t, List<PosicionFicha> posiciones) {
  final conMedidas = posiciones.first.xCm != null || posiciones.first.yCm != null;
  if (!conMedidas) {
    final cuenta = <String, int>{};
    for (final p in posiciones) {
      cuenta.update(nombreZona(t, p.zona), (n) => n + 1, ifAbsent: () => 1);
    }
    return [for (final MapEntry(:key, :value) in cuenta.entries) value > 1 ? '$key ×$value' : key].join(', ');
  }
  String una(PosicionFicha p) => [
        nombreZona(t, p.zona),
        if (p.xCm != null) t.planoDesdeIzquierda(metros(t, p.xCm!)),
        if (p.yCm != null) t.planoDesdeFondo(metros(t, p.yCm!)),
      ].join(' · ');
  final visibles = posiciones.take(3).map(una).toList();
  if (posiciones.length > 3) visibles.add('+${posiciones.length - 3}');
  return visibles.join('; ');
}

String acabadoDe(Textos t, ArticuloMaqueta a) {
  final adorno = a.adorno;
  if (adorno == null) return a.pieza != null ? t.planoPiezaPropia : t.planoDelCatalogo;
  return [
    if (adorno.modo == ModoAdorno.enlazado) nombreTipoAdorno(t, adorno.tipo),
    adorno.colores.map((c) => nombreColorAdorno(t, c)).join(' + '),
    if (adorno.conLazo) t.planoConLazo,
  ].join(' · ');
}

({List<FilaPlano> espacio, List<FilaPlano> adornos}) filasPlano(
  MaquetaControlador c,
  Textos t, {
  MedidasEspacio medidas = const MedidasEspacio(),
}) {
  final ficha = FichaMaqueta.filas([
    for (final e in c.elementos)
      ElementoFicha(
        clave: e.articulo.id,
        nombre: e.articulo.nombre,
        x: e.centro.dx,
        y: e.centro.dy,
        anchoFraccion: e.articulo.anchoBase * e.escala,
        adorno: e.articulo.adorno,
      ),
  ], medidas: medidas);
  FilaPlano fila(FilaFicha f) {
    final a = c.buscar(f.clave) ?? c.elementos.firstWhere((e) => e.articulo.id == f.clave).articulo;
    final anchos = [for (final p in f.posiciones) ?p.anchoCm];
    final medida = anchos.isEmpty ? '—' : t.planoAncho(metros(t, anchos.reduce((x, y) => x + y) ~/ anchos.length));
    return FilaPlano(
      nombre: f.nombre,
      cantidad: f.cantidad,
      acabado: acabadoDe(t, a),
      medida: medida,
      ubicacion: ubicacionDe(t, f.posiciones),
      precio: a.soloVisual ? t.adornoSoloVisual : Dinero.formatear(a.linea(f.cantidad).subtotalCentavos),
      estimado: a.adorno?.modo == ModoAdorno.estimado,
    );
  }

  return (espacio: [for (final f in ficha.espacio) fila(f)], adornos: [for (final f in ficha.adornos) fila(f)]);
}
