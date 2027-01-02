// Maqueta Visual (DERCAS 12.7, v2.37): ficha del plano en PDF y marca de las
// salidas exportadas. Puro Dart, sin Flutter ni Firebase.

import 'adorno_maqueta.dart';

/// Firma de texto de las salidas (nunca el logo de EventaFlex).
const firmaEventaFlex = 'Creado con EventaFlex';

/// El pie "Creado con EventaFlex" va solo si el negocio no tiene `accesoWeb`.
bool llevaFirmaEventaFlex({required bool accesoWeb}) => !accesoWeb;

/// Ancho de la imagen para WhatsApp.
const anchoJpegWhatsapp = 1080;
const calidadJpegWhatsapp = 85;

enum ZonaHorizontal { izquierda, centro, derecha }

enum ZonaProfundidad { fondo, centro, frente }

/// Zona propuesta de un punto del lienzo: arriba de la foto es el fondo del
/// espacio y abajo, el frente.
({ZonaProfundidad profundidad, ZonaHorizontal lado}) zonaDe(double x, double y) => (
      profundidad: y < 1 / 3 ? ZonaProfundidad.fondo : (y > 2 / 3 ? ZonaProfundidad.frente : ZonaProfundidad.centro),
      lado: x < 1 / 3 ? ZonaHorizontal.izquierda : (x > 2 / 3 ? ZonaHorizontal.derecha : ZonaHorizontal.centro),
    );

/// Medidas opcionales del espacio, en centímetros (enteros, sin `double` en
/// lo guardado). No se guardan en ningún lado.
class MedidasEspacio {
  const MedidasEspacio({this.anchoCm, this.fondoCm});
  final int? anchoCm;
  final int? fondoCm;

  static const minCm = 50;
  static const maxCm = 20000;

  bool get conAncho => anchoCm != null;
  bool get conFondo => fondoCm != null;

  /// Metros escritos por el dueño ("4,5" o "4.5") → centímetros; null si
  /// está vacío. Lanza [FormatException] si no es un número válido o se sale
  /// del rango de 0,5 a 200 m.
  static int? leerMetros(String texto) {
    final t = texto.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(t)) throw const FormatException('medida');
    final partes = t.split('.');
    final cm = int.parse(partes[0]) * 100 + (partes.length > 1 ? int.parse(partes[1].padRight(2, '0')) : 0);
    if (cm < minCm || cm > maxCm) throw const FormatException('medida');
    return cm;
  }
}

/// Un elemento colocado, tal como lo necesita la ficha.
class ElementoFicha {
  const ElementoFicha({
    required this.clave,
    required this.nombre,
    required this.x,
    required this.y,
    required this.anchoFraccion,
    this.adorno,
  });

  /// Artículo, pieza o `adorno:<id>`: agrupa las unidades iguales.
  final String clave;
  final String nombre;
  final double x;
  final double y;

  /// Ancho del elemento como fracción del ancho del lienzo.
  final double anchoFraccion;
  final AdornoMaqueta? adorno;
}

/// Una posición de la ficha: zona y, con medidas, metros aproximados.
class PosicionFicha {
  const PosicionFicha({required this.zona, this.xCm, this.yCm, this.anchoCm});
  final ({ZonaProfundidad profundidad, ZonaHorizontal lado}) zona;
  final int? xCm;
  final int? yCm;
  final int? anchoCm;
}

/// Una fila de la ficha: todas las unidades de una misma clave.
class FilaFicha {
  const FilaFicha({required this.clave, required this.nombre, required this.posiciones, this.adorno});
  final String clave;
  final String nombre;
  final AdornoMaqueta? adorno;
  final List<PosicionFicha> posiciones;

  int get cantidad => posiciones.length;
  bool get esAdorno => adorno != null;
}

class FichaMaqueta {
  FichaMaqueta._();

  /// Filas en el orden en que se colocaron: primero la maqueta del espacio
  /// y después los adornos, que son una capa adicional (nunca la reemplazan).
  static ({List<FilaFicha> espacio, List<FilaFicha> adornos}) filas(
    List<ElementoFicha> elementos, {
    MedidasEspacio medidas = const MedidasEspacio(),
  }) {
    final grupos = <String, List<ElementoFicha>>{};
    for (final e in elementos) {
      (grupos[e.clave] ??= []).add(e);
    }
    int? cm(int? total, double f) => total == null ? null : (total * f).round();
    final lista = [
      for (final MapEntry(:key, :value) in grupos.entries)
        FilaFicha(
          clave: key,
          nombre: value.first.nombre,
          adorno: value.first.adorno,
          posiciones: [
            for (final e in value)
              PosicionFicha(
                zona: zonaDe(e.x, e.y),
                xCm: cm(medidas.anchoCm, e.x),
                yCm: cm(medidas.fondoCm, e.y),
                anchoCm: cm(medidas.anchoCm, e.anchoFraccion),
              ),
          ],
        ),
    ];
    return (
      espacio: [for (final f in lista) if (!f.esAdorno) f],
      adornos: [for (final f in lista) if (f.esAdorno) f],
    );
  }
}
