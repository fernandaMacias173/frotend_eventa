import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/textos_app.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/recordatorio.dart';
import '../../../datos/repositorios/recordatorios_repositorio.dart';
import '../../../datos/servicios/notificaciones_servicio.dart';
import '../../../logica/alertas.dart';
import '../../../logica/plan_notificaciones.dart';
import 'textos_dashboard.dart';
import '../../agenda/acciones_rapidas.dart';
import '../../agenda/widgets/ficha_evento.dart';
import '../../cotizador/acciones_evento.dart';
import '../../cotizador/datos_operacion.dart';
import 'formulario_recordatorio.dart';

/// Alertas automáticas, recordatorios y notificaciones locales del Dashboard
/// (DERCAS 9). Mantiene programadas las notificaciones del dispositivo.
class TableroAvisos extends ConsumerStatefulWidget {
  const TableroAvisos({super.key, required this.datos, required this.hoy});

  final DatosOperacion datos;

  /// fechaClave de hoy (Ecuador).
  final String hoy;

  @override
  ConsumerState<TableroAvisos> createState() => _TableroAvisosState();
}

class _TableroAvisosState extends ConsumerState<TableroAvisos> {
  StreamSubscription<List<Recordatorio>>? _sub;
  List<Recordatorio>? _recordatorios;
  Object? _error;
  bool? _permitidas;

  @override
  void initState() {
    super.initState();
    _suscribir();
    ref.read(proveedorServicioNotificaciones).permitidas().then((v) {
      if (mounted) setState(() => _permitidas = v);
    });
  }

  void _suscribir() {
    _sub?.cancel();
    _error = null;
    _sub = ref.read(proveedorRecordatoriosRepositorio).observar().listen(
          (r) => setState(() => _recordatorios = r),
          onError: (Object e) => setState(() => _error = e),
        );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  List<EventoAviso> get _eventos => [
        for (final e in widget.datos.eventos)
          EventoAviso(ocupacion: e.ocupacion, cliente: e.clienteNombre, saldoCentavos: e.saldoCentavos),
      ];

  Future<void> _activar() async {
    final ok = await ref.read(proveedorServicioNotificaciones).pedirPermiso();
    if (!mounted) return;
    setState(() => _permitidas = ok);
    avisar(context, ok ? context.textos.notificacionesActivadas : context.textos.notificacionesLuego);
  }

  Future<void> _completar(Recordatorio r, bool valor) async {
    try {
      await ref.read(proveedorRecordatoriosRepositorio).completar(r.id, valor);
    } catch (e) {
      if (mounted) avisar(context, context.textos.noSePudoActualizar(ErroresApp.mensajeFirebase(e)));
    }
  }

  Future<void> _eliminar(Recordatorio r) async {
    try {
      final res = await ref.read(proveedorRecordatoriosRepositorio).eliminar(r.id);
      if (mounted) avisar(context, mensajeEscritura(res, context.textos.recordatorioEliminado));
    } catch (e) {
      if (mounted) avisar(context, context.textos.noSePudoEliminar(ErroresApp.mensajeFirebase(e)));
    }
  }

  Widget? _botonWhatsapp(String? id) {
    for (final e in widget.datos.eventos) {
      if (e.id == id && whatsappDe(widget.datos, e).isNotEmpty) {
        return IconButton(
          key: ValueKey('alerta-whatsapp-${e.id}'),
          tooltip: context.textos.recordarSaldoWhatsapp,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.chat_outlined, color: ColoresEventa.primario),
          onPressed: () => escribirWhatsapp(context, ref, widget.datos, e, cobro: true),
        );
      }
    }
    return null;
  }

  void _abrirEvento(String? id) {
    if (id == null) return;
    for (final e in widget.datos.eventos) {
      if (e.id == id) {
        abrirFicha(context, ref, widget.datos, e);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final t = context.textos;
    final recordatorios = _recordatorios ?? const <Recordatorio>[];
    final tareas = recordatorios.map((r) => r.tarea).toList();
    final eventos = _eventos;
    final alertas = Alertas.calcular(
      eventos: eventos,
      recordatorios: tareas,
      stockTotales: widget.datos.stockTotales,
      nombres: {for (final i in widget.datos.items) i.id: i.nombre},
      limiteProduccionDiario: widget.datos.negocio.limiteProduccionDiario,
      hoy: widget.hoy,
    );
    // Reprograma solo con los recordatorios ya cargados (el servicio ignora
    // planes idénticos).
    if (_recordatorios != null) {
      final plan = PlanNotificaciones.calcular(
        eventos: eventos,
        recordatorios: tareas,
        ahora: DateTime.now(),
        textos: TextosNotificacionesApp(t),
      );
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(proveedorServicioNotificaciones).programar(plan),
      );
    }
    final pendientes = recordatorios.where((r) => !r.completado).toList();
    final nombres = {for (final e in widget.datos.eventos) e.id: e.clienteNombre};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.alertasTitulo, style: textos.titleMedium),
        const SizedBox(height: 8),
        if (alertas.isEmpty)
          _Aviso(
            clave: 'sin-alertas',
            icono: Icons.check_circle_outline,
            titulo: t.alertasVacio,
            detalle: t.alertasVacioDetalle,
          )
        else
          for (final (i, a) in alertas.indexed)
            _Aviso(
              clave: 'alerta-$i',
              icono: _icono(a.tipo),
              fondo: _fondo(a.tipo),
              titulo: textoAlerta(t, a, widget.hoy).$1,
              detalle: textoAlerta(t, a, widget.hoy).$2,
              alTocar: a.eventoId == null ? null : () => _abrirEvento(a.eventoId),
              // "Por cobrar": recordatorio de cobro por WhatsApp (v2.17).
              accion: a.tipo == TipoAlerta.saldoPendiente ? _botonWhatsapp(a.eventoId) : null,
            ),
        if (_permitidas == false) ...[
          const SizedBox(height: 8),
          Card(
            key: const ValueKey('activar-notificaciones'),
            color: ColoresEventa.secundario,
            child: ListTile(
              leading: const Icon(Icons.notifications_off_outlined, color: ColoresEventa.primario),
              title: Text(t.notificacionesActivar, style: const TextStyle(color: ColoresEventa.primario)),
              subtitle: Text(
                t.notificacionesActivarDetalle,
                style: const TextStyle(color: ColoresEventa.primario),
              ),
              trailing: TextButton(onPressed: _activar, child: Text(t.botonActivar)),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Text(t.recordatoriosTitulo, style: textos.titleMedium)),
          TextButton.icon(
            key: const ValueKey('nuevo-recordatorio'),
            onPressed: () => crearRecordatorio(context, ref, widget.datos.eventos),
            icon: const Icon(Icons.add_alarm_outlined),
            label: Text(t.botonNuevo),
          ),
        ]),
        if (_error != null)
          ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: Text(ErroresApp.mensajeFirebase(_error!)),
            trailing: TextButton(onPressed: () => setState(_suscribir), child: Text(t.botonReintentar)),
          )
        else if (_recordatorios == null)
          const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()))
        else if (pendientes.isEmpty)
          // Vacío en una sola línea discreta: Inicio no se satura.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(children: [
              Icon(Icons.check_circle_outline, size: 18, color: Theme.of(context).textTheme.bodySmall?.color),
              const SizedBox(width: 8),
              Expanded(child: Text(t.recordatoriosVacio, style: Theme.of(context).textTheme.bodySmall)),
            ]),
          )
        else
          for (final r in pendientes.take(6))
            Card(
              key: ValueKey('recordatorio-${r.id}'),
              child: CheckboxListTile(
                value: r.completado,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (v) => _completar(r, v ?? false),
                title: Text(r.titulo),
                subtitle: Text([
                  '${Fechas.legible(r.tarea.fechaClave)} ${Fechas.horaEcuador(r.fechaHora)}',
                  if (r.tarea.fechaClave.compareTo(widget.hoy) < 0) t.recordatorioVencido,
                  if (nombres[r.eventoId] != null) nombres[r.eventoId]!,
                ].join(' · ')),
                secondary: IconButton(
                  key: ValueKey('eliminar-recordatorio-${r.id}'),
                  tooltip: t.recordatorioEliminar,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _eliminar(r),
                ),
              ),
            ),
      ],
    );
  }

  static IconData _icono(TipoAlerta t) => switch (t) {
        TipoAlerta.conflicto => Icons.warning_amber_rounded,
        TipoAlerta.recordatorioVencido => Icons.alarm_off,
        TipoAlerta.recordatorioHoy => Icons.alarm,
        TipoAlerta.saldoPendiente => Icons.account_balance_wallet_outlined,
        TipoAlerta.eventoProximo => Icons.event_available_outlined,
      };

  // Coral para lo crítico, Ámbar para cobros y vencidos, Lila para lo
  // informativo (DERCAS 19.3); el texto siempre es Azul noche.
  static Color _fondo(TipoAlerta t) => switch (t) {
        TipoAlerta.conflicto => ColoresEventa.coral,
        TipoAlerta.recordatorioVencido || TipoAlerta.saldoPendiente => ColoresEventa.ambar,
        TipoAlerta.recordatorioHoy || TipoAlerta.eventoProximo => ColoresEventa.secundario,
      };
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.clave,
    required this.icono,
    this.fondo,
    required this.titulo,
    required this.detalle,
    this.alTocar,
    this.accion,
  });

  final String clave;
  final IconData icono;
  /// null = tarjeta del tema (texto según el modo); con color, texto Azul noche.
  final Color? fondo;
  final String titulo;
  final String detalle;
  final VoidCallback? alTocar;

  /// Botón propio a la derecha (reemplaza la flecha), p. ej. WhatsApp.
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final texto = fondo == null ? context.colorTexto : ColoresEventa.primario;
    return Card(
      key: ValueKey(clave),
      color: fondo,
      child: ListTile(
        onTap: alTocar,
        leading: Icon(icono, color: texto),
        title: Text(titulo, style: TextStyle(color: texto, fontWeight: FontWeight.w600)),
        subtitle: Text(detalle, style: TextStyle(color: texto)),
        trailing: accion ?? (alTocar == null ? null : Icon(Icons.chevron_right, color: texto)),
      ),
    );
  }
}
