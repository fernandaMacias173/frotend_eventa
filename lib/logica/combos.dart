import 'dart:convert';

import 'cotizacion.dart';

/// Artículo de un combo: qué ítem del catálogo y cuántos.
class LineaCombo {
  const LineaCombo({
    required this.inventarioId,
    required this.cantidad,
    this.duracion = 1,
  });

  final String inventarioId;
  final int cantidad;

  /// Horas o días si el ítem se cobra por hora o por día (v2.9); si no, 1.
  final int duracion;

  Map<String, Object> aMapa() => {
    'inventarioId': inventarioId,
    'cantidad': cantidad,
    'duracion': duracion,
  };

  static LineaCombo? desdeMapa(Object? m) {
    if (m is! Map) return null;
    final id = m['inventarioId'],
        cantidad = m['cantidad'],
        duracion = m['duracion'];
    if (id is! String || id.isEmpty || cantidad is! int || cantidad <= 0) {
      return null;
    }
    return LineaCombo(
      inventarioId: id,
      cantidad: cantidad,
      duracion: duracion is int && duracion > 0 ? duracion : 1,
    );
  }
}

/// Paquete rápido del Cotizador, p. ej. "Combo Básico: 50 sillas + 5 mesas"
/// (DERCAS v2.17). Se guarda **solo en el teléfono**: no crea campos ni
/// colecciones en Firestore. Solo guarda ids y cantidades; los precios se
/// toman del catálogo vigente al aplicarlo.
class Combo {
  const Combo({required this.id, required this.nombre, required this.lineas});

  final String id;
  final String nombre;
  final List<LineaCombo> lineas;

  Map<String, Object> aMapa() => {
    'id': id,
    'nombre': nombre,
    'lineas': [for (final l in lineas) l.aMapa()],
  };

  static Combo? desdeMapa(Object? m) {
    if (m is! Map) return null;
    final id = m['id'], nombre = m['nombre'], lineas = m['lineas'];
    if (id is! String ||
        nombre is! String ||
        nombre.trim().isEmpty ||
        lineas is! List) {
      return null;
    }
    final validas = [for (final l in lineas) ?LineaCombo.desdeMapa(l)];
    return validas.isEmpty
        ? null
        : Combo(id: id, nombre: nombre.trim(), lineas: validas);
  }
}

class ResultadoCombo {
  const ResultadoCombo({
    required this.lineas,
    required this.agregados,
    required this.omitidos,
  });

  /// Carrito completo tras aplicar el combo (inventarioId → línea).
  final Map<String, LineaCotizacion> lineas;

  /// Artículos del combo que se sumaron.
  final int agregados;

  /// Artículos que ya no están activos en el catálogo.
  final int omitidos;
}

class ReglasCombos {
  ReglasCombos._();

  static const maxCombos = 20;
  static const maxNombre = 40;
  static const maxLineas = 30;

  static String? validarNombre(String nombre, List<Combo> existentes) {
    final t = nombre.trim();
    if (t.isEmpty) return 'Escribe un nombre para el combo.';
    if (t.length > maxNombre) return 'Usa como máximo $maxNombre caracteres.';
    if (existentes.any((c) => c.nombre.toLowerCase() == t.toLowerCase())) {
      return 'Ya tienes un combo con ese nombre.';
    }
    if (existentes.length >= maxCombos) {
      return 'Puedes guardar hasta $maxCombos combos. Elimina alguno.';
    }
    return null;
  }

  /// Combo a partir de los artículos elegidos en la cotización.
  static Combo desdeSeleccion(
    String id,
    String nombre,
    Iterable<LineaCotizacion> lineas,
  ) => Combo(
    id: id,
    nombre: nombre.trim(),
    lineas: [
      for (final l in lineas.take(maxLineas))
        LineaCombo(
          inventarioId: l.inventarioId,
          cantidad: l.cantidad,
          duracion: l.usaDuracion ? l.duracion : 1,
        ),
    ],
  );

  /// Suma el combo al carrito: si el artículo ya estaba, suma la cantidad.
  /// [disponibles] son líneas nuevas (cantidad 1) de los ítems **activos**
  /// del catálogo, con el precio y la regla vigentes.
  static ResultadoCombo aplicar(
    Combo combo,
    Map<String, LineaCotizacion> actuales,
    Map<String, LineaCotizacion> disponibles,
  ) {
    final lineas = Map<String, LineaCotizacion>.of(actuales);
    var agregados = 0, omitidos = 0;
    for (final c in combo.lineas) {
      final base = lineas[c.inventarioId] ?? disponibles[c.inventarioId];
      if (base == null || !disponibles.containsKey(c.inventarioId)) {
        omitidos++;
        continue;
      }
      final previa = lineas[c.inventarioId];
      lineas[c.inventarioId] = base.con(
        cantidad: (previa?.cantidad ?? 0) + c.cantidad,
        duracion: base.usaDuracion ? (previa?.duracion ?? c.duracion) : 1,
      );
      agregados++;
    }
    return ResultadoCombo(
      lineas: lineas,
      agregados: agregados,
      omitidos: omitidos,
    );
  }

  static List<Combo> listaDesdeJson(String? texto) {
    if (texto == null || texto.isEmpty) return const [];
    try {
      final datos = jsonDecode(texto);
      if (datos is! List) return const [];
      return [for (final m in datos) ?Combo.desdeMapa(m)];
    } catch (_) {
      return const [];
    }
  }

  static String listaAJson(List<Combo> combos) =>
      jsonEncode([for (final c in combos) c.aMapa()]);
}
