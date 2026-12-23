// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../agenda/mensajes_cliente.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/textos_app.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../logica/agenda_operativa.dart';
import '../../../logica/hoja_ruta.dart';
import 'textos_dashboard.dart';
import '../../agenda/acciones_rapidas.dart';
import '../../agenda/widgets/boton_whatsapp.dart';
import '../../cotizador/datos_operacion.dart';

/// "Hoy y mañana: entregas y retiros" (DERCAS v2.17): qué hay que llevar o
/// recoger y cuánto va del checklist de la hoja de ruta (guardado solo en
/// el teléfono, v2.16). Tocar una fila abre la hoja de ruta.
class EntregasRetiros extends ConsumerStatefulWidget {
  const EntregasRetiros({super.key, required this.datos, required this.hoy});

  final DatosOperacion datos;

  /// fechaClave de hoy (Ecuador).
  final String hoy;

  @override
  ConsumerState<EntregasRetiros> createState() => _EntregasRetirosState();
}

class _EntregasRetirosState extends ConsumerState<EntregasRetiros> {
  /// eventoId → hoja de ruta guardada en el teléfono.
  final _hojas = <String, HojaRuta>{};

  List<MovimientoDia> get _movimientos =>
      _calcular(widget.datos.eventos, widget.hoy);

  @override
  void initState() {
    super.initState();
    _cargarHojas();
  }

  @override
  void didUpdateWidget(EntregasRetiros anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.datos != widget.datos || anterior.hoy != widget.hoy) {
      _cargarHojas();
    }
  }

  Future<void> _cargarHojas() async {
    final uid = uidSesion(ref);
    if (uid == null) return;
    final almacen = ref.read(proveedorAlmacenOperacion);
    for (final id in {for (final m in _movimientos) m.eventoId}) {
      try {
        final hoja = await almacen.leerHoja(uid, id);
        if (mounted) setState(() => _hojas[id] = hoja);
      } catch (_) {
        // Sin almacenamiento local: la fila se muestra sin progreso.
      }
    }
  }

  Future<void> _cerrar(Evento e) async {
    final nuevo = await alternarCierre(context, ref, e, widget.datos.negocio.rubro);
    if (nuevo != null && mounted) await _cargarHojas();
  }

  Future<void> _abrir(Evento e) async {
    await abrirHojaRuta(context, widget.datos, e);
    // Al volver, el checklist pudo cambiar.
    if (mounted) await _cargarHojas();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final eventos = {for (final e in widget.datos.eventos) e.id: e};
    final movimientos = _movimientos
        .where((m) => eventos.containsKey(m.eventoId))
        .toList();
    return Column(
      key: const ValueKey('entregas-retiros'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.textos.entregasTitulo, style: textos.titleMedium),
        const SizedBox(height: 8),
        if (movimientos.isEmpty)
          Card(
            key: const ValueKey('sin-entregas'),
            child: ListTile(
              leading: const Icon(Icons.local_shipping_outlined),
              title: Text(context.textos.entregasVacio),
              subtitle: Text(
                context.textos.entregasVacioDetalle,
              ),
            ),
          )
        else
          for (final m in movimientos)
            _Fila(
              movimiento: m,
              evento: eventos[m.eventoId]!,
              hoy: widget.hoy,
              hoja: _hojas[m.eventoId],
              rubro: widget.datos.negocio.rubro,
              alTocar: () => _abrir(eventos[m.eventoId]!),
              // Sin sesión no hay dónde guardar el cierre.
              alCerrar: uidSesion(ref) == null ? null : () => _cerrar(eventos[m.eventoId]!),
              alWhatsapp: whatsappDe(widget.datos, eventos[m.eventoId]!).isEmpty
                  ? null
                  : () => escribirWhatsapp(
                        context,
                        ref,
                        widget.datos,
                        eventos[m.eventoId]!,
                        mensaje: () => mensajeMovimiento(
                          textosActuales,
                          cliente: eventos[m.eventoId]!.clienteNombre,
                          negocio: widget.datos.negocio.nombre,
                          entrega: m.tipo == TipoMovimiento.entrega,
                          hoy: m.fechaClave == widget.hoy,
                        ),
                      ),
            ),
      ],
    );
  }
}

/// Movimientos de hoy y mañana a partir de los eventos del negocio.
List<MovimientoDia> _calcular(List<Evento> eventos, String hoy) =>
    PlanEntregas.calcular([
      for (final e in eventos)
        EventoOperativo(
          id: e.id,
          cliente: e.clienteNombre,
          fechaClave: e.fechaClave,
          estado: e.estado,
          items: e.items,
        ),
    ], hoy);

class _Fila extends StatelessWidget {
  const _Fila({
    required this.movimiento,
    required this.evento,
    required this.hoy,
    required this.hoja,
    required this.rubro,
    required this.alTocar,
    required this.alCerrar,
    this.alWhatsapp,
  });

  final MovimientoDia movimiento;
  final Evento evento;
  final String hoy;
  final HojaRuta? hoja;
  final String rubro;
  final VoidCallback alTocar;

  /// Cierre rápido (v2.18); null si no se puede guardar.
  final VoidCallback? alCerrar;

  /// Aviso por WhatsApp al cliente (v2.23); null si no tiene número.
  final VoidCallback? alWhatsapp;

  @override
  Widget build(BuildContext context) {
    final entrega = movimiento.tipo == TipoMovimiento.entrega;
    final t = context.textos;
    final cuando = movimiento.fechaClave == hoy ? t.cuandoHoy : t.cuandoManana;
    final h = hoja;
    final conChecklist = h != null && h.tareas.isNotEmpty;
    final hora = ValidacionHojaRuta.horaDeNotas(evento.notas);
    final cerrado = h?.cerrado ?? false;
    return Card(
      key: ValueKey('movimiento-${movimiento.tipo.name}-${evento.id}'),
      child: ListTile(
        onTap: alTocar,
        minVerticalPadding: 12,
        leading: CircleAvatar(
          // Menta = entrega (sale); Lila = retiro (vuelve). Texto Azul noche.
          backgroundColor: entrega
              ? ColoresEventa.terciario
              : ColoresEventa.secundario,
          child: Icon(
            entrega
                ? Icons.local_shipping_outlined
                : Icons.assignment_return_outlined,
            color: ColoresEventa.primario,
          ),
        ),
        title: Text(
          entrega ? t.movimientoEntrega(evento.clienteNombre) : t.movimientoRetiro(evento.clienteNombre),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                cuando,
                if (hora.isNotEmpty) hora,
                conChecklist
                    ? t.checklistProgreso('${h.hechas}', '${h.tareas.length}')
                    : t.sinChecklist,
              ].join(' · '),
            ),
            if (conChecklist) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: h.fraccion,
                  minHeight: 6,
                  color: ColoresEventa.terciario,
                  backgroundColor: context.colorSuave,
                ),
              ),
            ],
            if (alCerrar != null) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: cerrado
                    ? TextButton.icon(
                        key: ValueKey('reabrir-${evento.id}'),
                        style: TextButton.styleFrom(minimumSize: const Size(0, 48), foregroundColor: context.colorTexto),
                        onPressed: alCerrar,
                        icon: const Icon(Icons.check_circle, color: ColoresEventa.terciario),
                        label: Text(t.cierreDeshacer(estadoCierre(t, rubro))),
                      )
                    : OutlinedButton.icon(
                        key: ValueKey('cerrar-${evento.id}'),
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                        onPressed: alCerrar,
                        icon: const Icon(Icons.task_alt),
                        label: Text(accionCierre(t, rubro)),
                      ),
              ),
            ],
          ],
        ),
        trailing: alWhatsapp == null
            ? const Icon(Icons.chevron_right)
            : BotonWhatsapp(
                key: ValueKey('whatsapp-movimiento-${evento.id}'),
                compacto: true,
                texto: t.avisarWhatsapp,
                alTocar: alWhatsapp,
              ),
      ),
    );
  }
}
