import '../../core/utilidades/fechas.dart';
import '../../datos/modelos/gasto.dart';
import '../../logica/asistente/asistente.dart';
import '../../logica/asistente/presupuesto_voz.dart';
import '../../logica/finanzas.dart';
import '../../logica/presupuesto_mensual.dart';
import '../clientes_finanzas/widgets/tarjeta_caja_mes.dart' show eventosDeCaja;
import '../cotizador/datos_operacion.dart';
import '../cotizador/widgets/lista_articulos.dart';

/// Ids de los eventos cuyos gastos necesita el asistente: los de la
/// ganancia del mes (F6) y los de la Caja del mes (v2.16).
List<String> eventosDelMes(DatosOperacion d, String hoy) => {
      for (final e in d.eventos) if (ResumenMes.cuentaEnMes(e.resumen, hoy)) e.id,
      ...eventosDeCaja(d.eventos, hoy),
    }.toList()
      ..sort();

/// Convierte los datos del negocio en el contexto de solo lectura del
/// asistente. [gastos] es null mientras se cargan.
///
/// [tope] es el tope de la Caja del mes (null mientras se lee) y
/// [finanzasProtegidas] indica que el dueño no desbloqueó sus finanzas.
ContextoVoz contextoAsistente(
  DatosOperacion d, {
  required String hoy,
  Map<String, List<Gasto>>? gastos,
  int? tope,
  bool finanzasProtegidas = false,
}) =>
    ContextoVoz(
      hoy: hoy,
      ahora: DateTime.now(),
      clientes: [
        for (final c in d.clientes)
          ClienteVoz(id: c.id, nombre: c.nombre, whatsapp: c.whatsapp, correo: c.correo, categoria: d.categoriaDe(c)),
      ],
      eventos: [
        for (final e in d.eventos)
          EventoVoz(
            id: e.id,
            clienteId: e.clienteId,
            clienteNombre: e.clienteNombre,
            fechaClave: e.fechaClave,
            estado: e.estado,
            totalCentavos: e.totalCentavos,
            pagadoCentavos: e.totalPagadoCentavos,
            lineas: e.items,
            pagos: [for (final p in e.pagos) MovimientoVoz(Fechas.fechaClave(p.fecha.toDate()), p.montoCentavos)],
          ),
      ],
      // Todo el catálogo con su control y stock (v2.22): consultas de
      // existencias y ajustes de stock.
      inventario: [
        for (final i in d.items)
          ArticuloVoz(
            id: i.id,
            nombre: i.nombre,
            categoria: i.categoria,
            control: i.control,
            stockTotal: i.stockTotal,
            activo: i.activo,
            precioCentavos: i.precioCentavos,
          ),
      ],
      limiteProduccion: d.negocio.limiteProduccionDiario,
      rubro: d.negocio.rubro,
      nombreNegocio: d.negocio.nombre,
      gastos: [
        for (final lista in gastos?.values ?? const <List<Gasto>>[])
          // Los gastos anulados (v2.35) no suman en las consultas.
          for (final g in lista)
            if (!g.anulado) MovimientoVoz(Fechas.fechaClave(g.fecha.toDate()), g.montoCentavos),
      ],
      // Solo productos activos, con la misma línea que arma el Cotizador.
      productos: [for (final i in d.items) if (i.activo) ProductoVoz(ListaArticulos.nueva(i))],
      resumenMes: gastos == null
          ? null
          : ResumenMes.calcular(
              eventos: {for (final e in d.eventos) e.id: e.resumen},
              gastosPorEvento: {
                for (final MapEntry(:key, :value) in gastos.entries) key: [for (final g in value) g.movimiento],
              },
              hoy: hoy,
            ),
      caja: gastos == null || tope == null
          ? null
          : EstadoCaja.calcular(
              topeCentavos: tope,
              eventos: {for (final e in d.eventos) e.id: e.resumen},
              gastosPorEvento: {
                for (final MapEntry(:key, :value) in gastos.entries) key: [for (final g in value) g.movimiento],
              },
              hoy: hoy,
            ),
      finanzasProtegidas: finanzasProtegidas,
    );
