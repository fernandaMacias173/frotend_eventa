import '../../datos/modelos/gasto.dart';
import '../../logica/asistente/asistente.dart';
import '../../logica/asistente/presupuesto_voz.dart';
import '../../logica/finanzas.dart';
import '../cotizador/datos_operacion.dart';
import '../cotizador/widgets/lista_articulos.dart';

/// Ids de los eventos que entran en la ganancia del mes (F6).
List<String> eventosDelMes(DatosOperacion d, String hoy) =>
    [for (final e in d.eventos) if (ResumenMes.cuentaEnMes(e.resumen, hoy)) e.id];

/// Convierte los datos del negocio en el contexto de solo lectura del
/// asistente. [gastos] es null mientras se cargan.
ContextoVoz contextoAsistente(DatosOperacion d, {required String hoy, Map<String, List<Gasto>>? gastos}) => ContextoVoz(
      hoy: hoy,
      ahora: DateTime.now(),
      clientes: [
        for (final c in d.clientes) ClienteVoz(id: c.id, nombre: c.nombre, whatsapp: c.whatsapp, correo: c.correo),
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
          ),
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
    );
