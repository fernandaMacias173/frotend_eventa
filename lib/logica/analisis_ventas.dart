import 'apariencia.dart' show Temporadas;
import 'catalogo.dart';
import 'cotizacion.dart';

/// Lo mínimo de un evento para analizar ventas (sin Firebase).
class VentaEvento {
  const VentaEvento({required this.estado, required this.fechaClave, required this.lineas, this.totalCentavos});
  final String estado;
  final String fechaClave;
  final List<LineaCotizacion> lineas;

  /// Total guardado (con descuento y envío); si falta, la suma de líneas.
  final int? totalCentavos;
  int get total => totalCentavos ?? lineas.fold(0, (s, l) => s + l.subtotalCentavos);
}

/// Lo mínimo de un artículo del catálogo.
class ArticuloVenta {
  const ArticuloVenta({required this.id, required this.nombre, this.categoria = '', this.activo = true});
  final String id;
  final String nombre;
  final String categoria;
  final bool activo;
}

/// Cuánto salió un artículo en los eventos vendidos.
class VentaArticulo {
  const VentaArticulo({
    required this.id,
    required this.nombre,
    required this.unidades,
    required this.ingresosCentavos,
    required this.eventos,
  });
  final String id;
  final String nombre;
  final int unidades;
  final int ingresosCentavos;

  /// En cuántos eventos distintos apareció.
  final int eventos;
}

/// Recomendaciones de Flexi para el negocio (v2.26).
class Recomendacion {
  const Recomendacion({
    this.masPedido,
    this.masIngresos,
    this.combos = const [],
    this.sinMovimiento = const [],
    this.temporada,
    this.ticketPromedioCentavos,
    this.cerradas = 0,
    this.cotizadas = 0,
  });

  /// Venta promedio por evento vendido; null sin ventas.
  final int? ticketPromedioCentavos;

  /// Tasa de cierre: [cerradas] de [cotizadas] (ver [AnalisisVentas.cierre]).
  final int cerradas;
  final int cotizadas;

  final VentaArticulo? masPedido;
  final VentaArticulo? masIngresos;

  /// Combos activos del catálogo (los más vendidos primero).
  final List<String> combos;

  /// Activos que nunca se vendieron: buenos candidatos para promocionar.
  final List<String> sinMovimiento;

  /// Festividad vigente (Navidad, San Valentín, Día de la Madre) o null.
  final String? temporada;

  bool get sinDatos => masPedido == null;
}

/// Análisis de ventas y venta cruzada (v2.26). Lógica pura: no guarda nada.
///
/// Solo cuentan los eventos vendidos (Reserva parcial, Confirmado y
/// Finalizado), igual que la Ganancia Neta Real (F6). El catálogo no
/// guarda costos (v2.12): se habla de ingresos, nunca de margen.
class AnalisisVentas {
  AnalisisVentas._();

  static const estadosVendidos = {
    EstadosEvento.reservaParcial,
    EstadosEvento.confirmado,
    EstadosEvento.finalizado,
  };

  static Iterable<VentaEvento> _vendidos(Iterable<VentaEvento> eventos) =>
      eventos.where((e) => estadosVendidos.contains(e.estado));

  /// Venta promedio por evento vendido (centavos enteros); null sin ventas.
  static int? ticketPromedio(Iterable<VentaEvento> eventos) {
    final v = _vendidos(eventos).toList();
    if (v.isEmpty) return null;
    return (v.fold<int>(0, (s, e) => s + e.total) / v.length).round();
  }

  /// Cotizaciones que terminaron en venta: (vendidas, vendidas + canceladas
  /// + Enviadas de fechas ya pasadas). Los Borradores y las Enviadas aún
  /// vigentes no cuentan: todavía pueden cerrarse.
  static (int, int) cierre(Iterable<VentaEvento> eventos, String hoy) {
    var cerradas = 0, decididas = 0;
    for (final e in eventos) {
      if (estadosVendidos.contains(e.estado)) {
        cerradas++;
        decididas++;
      } else if (e.estado == EstadosEvento.cancelado ||
          (e.estado == EstadosEvento.enviado && e.fechaClave.compareTo(hoy) < 0)) {
        decididas++;
      }
    }
    return (cerradas, decididas);
  }

  /// Artículos vendidos, de más a menos unidades.
  static List<VentaArticulo> ranking(Iterable<VentaEvento> eventos) {
    final unidades = <String, int>{};
    final ingresos = <String, int>{};
    final enEventos = <String, int>{};
    final nombres = <String, String>{};
    for (final e in _vendidos(eventos)) {
      final vistos = <String>{};
      for (final l in e.lineas) {
        final id = l.inventarioId.isEmpty ? l.nombre.toLowerCase() : l.inventarioId;
        nombres[id] = l.nombre;
        unidades[id] = (unidades[id] ?? 0) + l.cantidad;
        ingresos[id] = (ingresos[id] ?? 0) + l.subtotalCentavos;
        if (vistos.add(id)) enEventos[id] = (enEventos[id] ?? 0) + 1;
      }
    }
    final lista = [
      for (final id in unidades.keys)
        VentaArticulo(
          id: id,
          nombre: nombres[id]!,
          unidades: unidades[id]!,
          ingresosCentavos: ingresos[id]!,
          eventos: enEventos[id]!,
        ),
    ]..sort((a, b) {
        final u = b.unidades.compareTo(a.unidades);
        return u != 0 ? u : a.nombre.compareTo(b.nombre);
      });
    return lista;
  }

  static Recomendacion recomendar({
    required Iterable<VentaEvento> eventos,
    required List<ArticuloVenta> catalogo,
    required String hoy,
  }) {
    final r = ranking(eventos);
    final (cerradas, cotizadas) = cierre(eventos, hoy);
    final porIngresos = [...r]..sort((a, b) => b.ingresosCentavos.compareTo(a.ingresosCentavos));
    final vendidos = {for (final v in r) v.id};
    final posicion = {for (var i = 0; i < r.length; i++) r[i].id: i};
    final activos = catalogo.where((a) => a.activo).toList();
    final combos = activos.where((a) => Catalogo.esCombo(a.categoria)).toList()
      ..sort((a, b) => (posicion[a.id] ?? 1 << 20).compareTo(posicion[b.id] ?? 1 << 20));
    return Recomendacion(
      masPedido: r.firstOrNull,
      masIngresos: porIngresos.firstOrNull,
      combos: [for (final c in combos.take(3)) c.nombre],
      sinMovimiento: [
        for (final a in activos)
          if (!vendidos.contains(a.id) && !Catalogo.esCombo(a.categoria)) a.nombre,
      ].take(3).toList(),
      temporada: Temporadas.vigente(hoy)?.nombre,
      ticketPromedioCentavos: ticketPromedio(eventos),
      cerradas: cerradas,
      cotizadas: cotizadas,
    );
  }

  /// Venta cruzada al armar una cotización: artículos que suelen ir con los
  /// [elegidos] en eventos anteriores (cualquier estado salvo Cancelado).
  /// Sin historial, sugiere Combos activos y luego lo más vendido. Nunca
  /// repite lo ya elegido ni ofrece inactivos.
  static List<String> complementos({
    required Set<String> elegidos,
    required Iterable<VentaEvento> eventos,
    required List<ArticuloVenta> catalogo,
    int maximo = 3,
  }) {
    if (elegidos.isEmpty) return const [];
    final activos = {for (final a in catalogo) if (a.activo) a.id: a};
    final juntos = <String, int>{};
    for (final e in eventos.where((e) => e.estado != EstadosEvento.cancelado)) {
      final ids = {for (final l in e.lineas) l.inventarioId};
      if (!ids.any(elegidos.contains)) continue;
      for (final id in ids) {
        if (elegidos.contains(id) || !activos.containsKey(id)) continue;
        juntos[id] = (juntos[id] ?? 0) + 1;
      }
    }
    final orden = juntos.keys.toList()
      ..sort((a, b) {
        final c = juntos[b]!.compareTo(juntos[a]!);
        return c != 0 ? c : activos[a]!.nombre.compareTo(activos[b]!.nombre);
      });
    final salida = <String>[...orden];
    void sumar(Iterable<String> ids) {
      for (final id in ids) {
        if (salida.length >= maximo) return;
        if (!elegidos.contains(id) && activos.containsKey(id) && !salida.contains(id)) salida.add(id);
      }
    }

    // Sin historial suficiente: primero los Combos, luego lo más vendido.
    final elegidoEsCombo = elegidos.any((id) => Catalogo.esCombo(activos[id]?.categoria ?? ''));
    if (!elegidoEsCombo) sumar(activos.values.where((a) => Catalogo.esCombo(a.categoria)).map((a) => a.id));
    sumar(ranking(eventos).map((v) => v.id));
    return salida.take(maximo).toList();
  }
}
