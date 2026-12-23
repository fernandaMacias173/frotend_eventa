// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/textos_app.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/modelos/recordatorio.dart';
import '../../../datos/repositorios/recordatorios_repositorio.dart';
import '../../../logica/cotizacion.dart';
import '../../../logica/plan_notificaciones.dart';
import 'textos_dashboard.dart';
import '../../cotizador/acciones_evento.dart';

/// Pide un recordatorio (DERCAS 9). Con [eventoId] queda ligado a ese evento.
/// Devuelve el recordatorio sin id, o null si se cancela.
Future<Recordatorio?> pedirRecordatorio(
  BuildContext context, {
  required List<Evento> eventos,
  String eventoId = '',
}) =>
    showModalBottomSheet<Recordatorio>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _Formulario(eventos: eventos, eventoId: eventoId),
    );

/// Pide y guarda un recordatorio; informa el resultado con un SnackBar.
Future<void> crearRecordatorio(
  BuildContext context,
  WidgetRef ref,
  List<Evento> eventos, {
  String eventoId = '',
}) async {
  final r = await pedirRecordatorio(context, eventos: eventos, eventoId: eventoId);
  if (r == null || !context.mounted) return;
  final repo = ref.read(proveedorRecordatoriosRepositorio);
  try {
    final resultado = await repo.crear(Recordatorio(
      id: repo.nuevoId(),
      titulo: r.titulo,
      fechaHora: r.fechaHora,
      eventoId: r.eventoId,
    ));
    if (context.mounted) avisar(context, mensajeEscritura(resultado, context.textos.recordatorioGuardado));
  } catch (e) {
    if (context.mounted) avisar(context, context.textos.recordatorioNoGuardado(ErroresApp.mensajeFirebase(e)));
  }
}

class _Formulario extends StatefulWidget {
  const _Formulario({required this.eventos, required this.eventoId});
  final List<Evento> eventos;
  final String eventoId;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  final _form = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  late String _eventoId = widget.eventoId;
  late String _dia;
  TimeOfDay _hora = const TimeOfDay(hour: 9, minute: 0);

  /// Eventos que aún pueden necesitar tareas: no cerrados ni pasados.
  late final List<Evento> _opciones = widget.eventos
      .where((e) => !EstadosEvento.cerrado(e.estado) && e.fechaClave.compareTo(Fechas.ahora()) >= 0)
      .toList()
    ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));

  @override
  void initState() {
    super.initState();
    final hoy = Fechas.ahora();
    _dia = Fechas.sumarDias(hoy, 1);
    for (final e in widget.eventos) {
      // Por defecto, la víspera del evento a las 09:00 (o mañana si ya pasó).
      if (e.id == widget.eventoId) {
        final vispera = Fechas.sumarDias(e.fechaClave, -1);
        if (vispera.compareTo(hoy) > 0) _dia = vispera;
      }
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  Future<void> _elegirDia() async {
    final p = _dia.split('-').map(int.parse).toList();
    final hoy = Fechas.ahora().split('-').map(int.parse).toList();
    final elegido = await showDatePicker(
      context: context,
      initialDate: DateTime(p[0], p[1], p[2]),
      firstDate: DateTime(hoy[0], hoy[1], hoy[2]),
      lastDate: DateTime(hoy[0] + 3, 12, 31),
    );
    if (elegido != null) setState(() => _dia = Fechas.claveDeDia(elegido));
  }

  Future<void> _elegirHora() async {
    final elegida = await showTimePicker(context: context, initialTime: _hora);
    if (elegida != null) setState(() => _hora = elegida);
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Recordatorio(
        id: '',
        titulo: _titulo.text.trim(),
        fechaHora: Fechas.instanteEcuador(_dia, _hora.hour, _hora.minute),
        eventoId: _eventoId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final t = context.textos;
    final hora = '${_hora.hour.toString().padLeft(2, '0')}:${_hora.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.recordatorioNuevo, style: textos.titleLarge),
                const SizedBox(height: 4),
                Text(t.recordatorioAyuda),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (i, s) in sugerenciasRecordatorio(t).indexed)
                      ActionChip(
                        key: ValueKey('sugerencia-$i'),
                        label: Text(s),
                        onPressed: () => setState(() => _titulo.text = s),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('recordatorio-titulo'),
                  controller: _titulo,
                  maxLength: ValidacionRecordatorio.maxTitulo,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: t.recordatorioQue),
                  validator: (v) => validarRecordatorio(t, v ?? ''),
                ),
                Row(children: [
                  Expanded(
                    child: ListTile(
                      key: const ValueKey('recordatorio-dia'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(t.recordatorioDia),
                      subtitle: Text(Fechas.legible(_dia)),
                      onTap: _elegirDia,
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      key: const ValueKey('recordatorio-hora'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule),
                      title: Text(t.recordatorioHora),
                      subtitle: Text(hora),
                      onTap: _elegirHora,
                    ),
                  ),
                ]),
                if (_opciones.isNotEmpty)
                  DropdownButtonFormField<String>(
                    key: const ValueKey('recordatorio-evento'),
                    initialValue: _opciones.any((e) => e.id == _eventoId) ? _eventoId : '',
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t.recordatorioEvento),
                    items: [
                      DropdownMenuItem(value: '', child: Text(t.recordatorioSinEvento)),
                      for (final e in _opciones)
                        DropdownMenuItem(
                          value: e.id,
                          child: Text('${e.clienteNombre} · ${Fechas.legible(e.fechaClave)}', overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _eventoId = v ?? ''),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const ValueKey('recordatorio-guardar'),
                  onPressed: _guardar,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(t.recordatorioGuardar),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
