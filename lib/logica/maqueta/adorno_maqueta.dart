// Maqueta Visual (DERCAS 12.7, v2.36): nivel de la Maqueta según el rubro y
// adornos rápidos (ramos, globos y lazos). Puro Dart, sin Flutter ni Firebase.

import '../perfil_rubro.dart';
import 'dibujo_sugerido.dart';

/// Qué parte de la Maqueta ve el negocio.
enum NivelMaqueta { oculta, ligera, completa }

class MaquetaPorRubro {
  MaquetaPorRubro._();

  /// [todosLosRubros] es el flag de compilación `EVENTAFLEX_MAQUETA_TODOS_RUBROS`
  /// (apagado por defecto): la única excepción a la tabla de 12.7.
  static NivelMaqueta nivel(String rubro, {bool todosLosRubros = false}) {
    if (todosLosRubros) return NivelMaqueta.completa;
    var mejor = NivelMaqueta.oculta;
    // Varios rubros ("A · B"): gana el más completo.
    for (final parte in rubro.split(PerfilRubro.separador)) {
      final n = _nivelDe(parte.trim());
      if (n.index > mejor.index) mejor = n;
    }
    return mejor;
  }

  static NivelMaqueta _nivelDe(String rubro) => switch (PerfilRubro.tipoDe(rubro)) {
        TipoRubro.decoracion => NivelMaqueta.completa,
        TipoRubro.mobiliario => NivelMaqueta.ligera,
        TipoRubro.reposteria || TipoRubro.catering => NivelMaqueta.oculta,
        // "Otro" personalizado que suena a comida se trata como Repostería.
        TipoRubro.otro => PerfilRubro.esOtroDeConsumo(rubro) ? NivelMaqueta.oculta : NivelMaqueta.ligera,
      };
}

enum TipoAdorno { ramo, racimoGlobos, columnaGlobos, guirnaldaGlobos, lazo }

/// Colores permitidos: la paleta oficial sin el Lila fuerte (19.2).
enum ColorAdorno { azulNoche, lila, menta, ambar, coral, blanco }

enum ModoAdorno { visual, enlazado, estimado }

/// Tope del precio estimado, igual que el de una pieza (22.1): $1 000 000,00.
const maxPrecioAdorno = 100000000;

/// Tipos que admiten "Con lazo" (v2.37): el adorno armado.
const tiposConLazo = {TipoAdorno.ramo, TipoAdorno.racimoGlobos, TipoAdorno.columnaGlobos};

const dibujoDeAdorno = <TipoAdorno, Dibujo>{
  TipoAdorno.ramo: Dibujo.arregloFloral,
  TipoAdorno.racimoGlobos: Dibujo.racimoGlobos,
  TipoAdorno.columnaGlobos: Dibujo.columnaGlobos,
  TipoAdorno.guirnaldaGlobos: Dibujo.guirnaldaGlobos,
  TipoAdorno.lazo: Dibujo.lazo,
};

/// Un adorno configurado. [id] es local; en el Cotizador su clave es
/// `adorno:<id>` (salvo enlazado, que cuenta como el artículo).
class AdornoMaqueta {
  const AdornoMaqueta({
    required this.id,
    required this.tipo,
    required this.colores,
    this.modo = ModoAdorno.visual,
    this.inventarioId,
    this.precioCentavos,
    this.conLazo = false,
  });

  final String id;
  final TipoAdorno tipo;

  /// Uno o dos colores.
  final List<ColorAdorno> colores;
  final ModoAdorno modo;

  /// Artículo del catálogo (solo enlazado).
  final String? inventarioId;

  /// Precio estimado por unidad (solo estimado).
  final int? precioCentavos;

  /// Adorno armado con un lazo (v2.37; solo [tiposConLazo]).
  final bool conLazo;

  static const prefijo = 'adorno:';
  String get clave => '$prefijo$id';
  Dibujo get dibujo => dibujoDeAdorno[tipo]!;

  /// Null si es válido; si no, qué falta (el texto lo pone la pantalla).
  static String? validar({
    required List<ColorAdorno> colores,
    required ModoAdorno modo,
    String? inventarioId,
    int? precioCentavos,
    TipoAdorno? tipo,
    bool conLazo = false,
  }) {
    if (colores.isEmpty || colores.length > 2) return 'colores';
    if (conLazo && tipo != null && !tiposConLazo.contains(tipo)) return 'lazo';
    if (modo == ModoAdorno.enlazado && (inventarioId == null || inventarioId.isEmpty)) return 'articulo';
    if (modo == ModoAdorno.estimado &&
        (precioCentavos == null || precioCentavos <= 0 || precioCentavos > maxPrecioAdorno)) {
      return 'precio';
    }
    return null;
  }

  bool get valido =>
      validar(
        colores: colores,
        modo: modo,
        inventarioId: inventarioId,
        precioCentavos: precioCentavos,
        tipo: tipo,
        conLazo: conLazo,
      ) ==
      null;

  /// Forma guardada en la plantilla (22.1): `{tipo, colores, modo, inventarioId?, precioCentavos?, conLazo?}`.
  Map<String, Object> aJson() => {
        'tipo': tipo.name,
        'colores': [for (final c in colores) c.name],
        'modo': modo.name,
        if (modo == ModoAdorno.enlazado) 'inventarioId': ?inventarioId,
        if (modo == ModoAdorno.estimado) 'precioCentavos': ?precioCentavos,
        if (conLazo) 'conLazo': true,
      };

  /// Null si el JSON no es un adorno válido (una plantilla dañada no rompe la
  /// Maqueta: ese elemento se omite).
  static AdornoMaqueta? desdeJson(String id, Object? j) {
    if (j is! Map) return null;
    T? porNombre<T extends Enum>(List<T> valores, Object? v) {
      for (final x in valores) {
        if (x.name == v) return x;
      }
      return null;
    }

    final tipo = porNombre(TipoAdorno.values, j['tipo']);
    final modo = porNombre(ModoAdorno.values, j['modo']);
    final lista = j['colores'];
    if (tipo == null || modo == null || lista is! List) return null;
    final colores = [for (final c in lista) ?porNombre(ColorAdorno.values, c)];
    if (colores.length != lista.length) return null;
    final a = AdornoMaqueta(
      id: id,
      tipo: tipo,
      colores: colores,
      modo: modo,
      inventarioId: j['inventarioId'] as String?,
      precioCentavos: (j['precioCentavos'] as num?)?.toInt(),
      conLazo: j['conLazo'] == true,
    );
    return a.valido ? a : null;
  }
}
