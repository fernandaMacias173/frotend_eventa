// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/catalogo_repositorio.dart' show ResultadoEscritura;
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../datos/repositorios/soporte_repositorio.dart';
import '../../../logica/soporte.dart';
import '../../../logica/soporte_remoto.dart';

/// Soporte interno del negocio con sesión (DERCAS 7.4, 9 y v2.11; F8): el
/// dueño elige la categoría y el nivel de emergencia y ve sus respuestas.
class PantallaSoporteNegocio extends ConsumerStatefulWidget {
  const PantallaSoporteNegocio({super.key});

  @override
  ConsumerState<PantallaSoporteNegocio> createState() => _PantallaSoporteNegocioState();
}

class _PantallaSoporteNegocioState extends ConsumerState<PantallaSoporteNegocio> {
  final _form = GlobalKey<FormState>();
  final _mensaje = TextEditingController();
  final _telefono = TextEditingController();
  late final Stream<Negocio?> _negocio = ref.read(proveedorPerfilRepositorio).observar();
  late Stream<List<TicketSoporte>> _tickets = ref.read(proveedorSoporteRepositorio).observarPropias();
  String _categoria = 'tecnico';
  String _subtipo = 'otro';
  String _prioridad = SubtipoTecnico.prioridad('otro');
  bool _prioridadElegida = false;
  bool _enviando = false;
  bool _telefonoListo = false;

  @override
  void dispose() {
    _mensaje.dispose();
    _telefono.dispose();
    super.dispose();
  }

  /// Emergencia sugerida: en lo técnico la decide el tipo de falla (v2.27).
  String get _sugerida =>
      _categoria == 'tecnico' ? SubtipoTecnico.prioridad(_subtipo) : CategoriaSoporte.prioridadSugerida(_categoria);

  Future<void> _enviar(Negocio negocio) async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      final envio = await ref.read(proveedorSoporteRepositorio).enviarDelNegocio(SolicitudNegocio(
            nombreNegocio: negocio.nombre,
            categoria: _categoria,
            prioridad: _prioridad,
            subtipo: _subtipo,
            mensaje: _mensaje.text,
            correoContacto: negocio.correo,
            telefonoContacto: _telefono.text,
          ));
      if (!mounted) return;
      final referencia = ValidacionSoporte.referencia(envio.id);
      _mensaje.clear();
      setState(() {
        _prioridadElegida = false;
        _prioridad = _sugerida;
      });
      _avisar(envio.resultado == ResultadoEscritura.pendiente
          ? 'Solicitud $referencia guardada. Se enviará al volver la conexión.'
          : 'Solicitud $referencia enviada. Te responderemos aquí y por tus datos de contacto.');
    } catch (e) {
      if (mounted) _avisar('No se pudo enviar la solicitud. ${ErroresApp.mensajeFirebase(e)}');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _avisar(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Soporte')),
        body: StreamBuilder<Negocio?>(
          stream: _negocio,
          builder: (context, snap) {
            if (snap.hasError) {
              return _Centro(icono: Icons.cloud_off_outlined, texto: ErroresApp.mensajeFirebase(snap.error!));
            }
            final negocio = snap.data;
            if (negocio == null) return const Center(child: CircularProgressIndicator());
            if (!_telefonoListo) {
              _telefono.text = negocio.telefono;
              _telefonoListo = true;
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [_formulario(context, negocio), const SizedBox(height: 28), _historial(context)],
            );
          },
        ),
      );

  Widget _formulario(BuildContext context, Negocio negocio) {
    final textos = Theme.of(context).textTheme;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Nueva solicitud', style: textos.titleMedium),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const ValueKey('soporte-categoria'),
            initialValue: _categoria,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Tipo de problema'),
            items: [
              for (final MapEntry(:key, :value) in CategoriaSoporte.etiquetas.entries)
                DropdownMenuItem(value: key, child: Text(value)),
            ],
            onChanged: (v) => setState(() {
              _categoria = v ?? _categoria;
              // Solo se sugiere mientras el dueño no haya elegido otro nivel.
              if (!_prioridadElegida) _prioridad = _sugerida;
            }),
          ),
          if (_categoria == 'tecnico') ...[
            const SizedBox(height: 16),
            // v2.27: reporte técnico clasificado para el panel de soporte.
            DropdownButtonFormField<String>(
              key: const ValueKey('soporte-subtipo'),
              initialValue: _subtipo,
              isExpanded: true,
              decoration: const InputDecoration(labelText: '¿Qué está fallando?'),
              items: [
                for (final MapEntry(:key, :value) in SubtipoTecnico.etiquetas.entries)
                  DropdownMenuItem(value: key, child: Text(value, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() {
                _subtipo = v ?? _subtipo;
                if (!_prioridadElegida) _prioridad = _sugerida;
              }),
            ),
          ],
          const SizedBox(height: 16),
          Text('Nivel de emergencia', style: textos.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            key: const ValueKey('soporte-emergencia'),
            showSelectedIcon: false,
            segments: [
              for (final MapEntry(:key, :value) in CategoriaSoporte.prioridades.entries)
                ButtonSegment(
                  value: key,
                  label: Text(value, key: ValueKey('emergencia-$key')),
                  icon: Icon(_icono(key)),
                ),
            ],
            selected: {_prioridad},
            onSelectionChanged: (v) => setState(() {
              _prioridad = v.first;
              _prioridadElegida = true;
            }),
          ),
          const SizedBox(height: 6),
          Text(CategoriaSoporte.ayudaPrioridad[_prioridad]!, key: const ValueKey('soporte-ayuda-emergencia')),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('soporte-mensaje'),
            controller: _mensaje,
            maxLength: ValidacionSoporte.maxMensaje,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: '¿Qué pasó?',
              hintText: 'Qué estabas haciendo, qué viste y desde cuándo.',
              alignLabelWithHint: true,
            ),
            validator: ValidacionSoporte.mensaje,
          ),
          TextFormField(
            key: const ValueKey('soporte-telefono'),
            controller: _telefono,
            maxLength: ValidacionSoporte.maxTelefono,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Teléfono o WhatsApp de contacto (opcional)',
            ),
            validator: (v) => (v ?? '').trim().isEmpty ? null : ValidacionSoporte.telefono(v),
          ),
          const SizedBox(height: 4),
          Text('Te responderemos aquí o al correo ${negocio.correo}.', style: textos.bodySmall),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('soporte-enviar'),
            onPressed: _enviando ? null : () => _enviar(negocio),
            icon: _enviando
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.send_outlined),
            label: const Text('Enviar solicitud'),
          ),
        ],
      ),
    );
  }

  Widget _historial(BuildContext context) => StreamBuilder<List<TicketSoporte>>(
        stream: _tickets,
        builder: (context, snap) {
          final textos = Theme.of(context).textTheme;
          final hijos = <Widget>[Text('Tus solicitudes', style: textos.titleMedium), const SizedBox(height: 8)];
          if (snap.hasError) {
            hijos.add(ListTile(
              leading: const Icon(Icons.cloud_off_outlined),
              title: Text(ErroresApp.mensajeFirebase(snap.error!)),
              trailing: TextButton(
                onPressed: () => setState(() => _tickets = ref.read(proveedorSoporteRepositorio).observarPropias()),
                child: const Text('Reintentar'),
              ),
            ));
          } else if (!snap.hasData) {
            hijos.add(const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())));
          } else if (snap.data!.isEmpty) {
            hijos.add(const Text('Aún no has enviado solicitudes.'));
          } else {
            for (final t in snap.data!) {
              hijos.add(_TarjetaTicket(ticket: t));
            }
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: hijos);
        },
      );
}

IconData _icono(String prioridad) => switch (prioridad) {
      PrioridadSoporte.critica => Icons.warning_amber_rounded,
      PrioridadSoporte.baja => Icons.low_priority,
      _ => Icons.flag_outlined,
    };

class _TarjetaTicket extends StatelessWidget {
  const _TarjetaTicket({required this.ticket});

  final TicketSoporte ticket;

  static const _estados = {'abierto': 'Abierta', 'respondido': 'Respondida', 'cerrado': 'Cerrada'};

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    // Crítica en Coral, Media en Ámbar, Baja neutra (DERCAS 19.3).
    final fondo = switch (t.prioridad) {
      PrioridadSoporte.critica => ColoresEventa.coral,
      PrioridadSoporte.baja => ColoresEventa.fondo,
      _ => ColoresEventa.ambar,
    };
    final fecha = t.creadoEn == null ? 'Enviando…' : Fechas.legible(Fechas.fechaClave(t.creadoEn!));
    return Card(
      key: ValueKey('ticket-${t.id}'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Chip(
                avatar: Icon(_icono(t.prioridad), size: 16, color: ColoresEventa.primario),
                label: Text(CategoriaSoporte.prioridades[t.prioridad] ?? t.prioridad,
                    style: const TextStyle(color: ColoresEventa.primario)),
                backgroundColor: fondo,
                visualDensity: VisualDensity.compact,
              ),
              Text('${_estados[t.estado] ?? t.estado} · $fecha · Ref. ${ValidacionSoporte.referencia(t.id)}'),
            ]),
            const SizedBox(height: 8),
            Text(t.mensaje),
            if (t.respuesta.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.colorSuave,
                  borderRadius: BorderRadius.circular(12),
                  border: const Border(left: BorderSide(color: ColoresEventa.secundario, width: 4)),
                ),
                child: Text('Respuesta: ${t.respuesta}', key: ValueKey('respuesta-${t.id}')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Centro extends StatelessWidget {
  const _Centro({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icono, size: 40), const SizedBox(height: 12), Text(texto, textAlign: TextAlign.center)]),
        ),
      );
}
