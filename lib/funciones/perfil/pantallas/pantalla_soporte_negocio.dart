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
import '../../../core/textos_app.dart';
import '../widgets/textos_perfil.dart';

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
          ? context.textos.soportePendiente(referencia)
          : context.textos.soporteEnviada(referencia));
    } catch (e) {
      if (mounted) _avisar(context.textos.soporteNoEnviada(ErroresApp.mensajeFirebase(e)));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _avisar(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.textos.menuSoporte)),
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
          Text(context.textos.soporteNueva, style: textos.titleMedium),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const ValueKey('soporte-categoria'),
            initialValue: _categoria,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.textos.soporteTipo),
            items: [
              for (final clave in CategoriaSoporte.etiquetas.keys)
                DropdownMenuItem(value: clave, child: Text(categoriaSoporte(context.textos, clave))),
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
              decoration: InputDecoration(labelText: context.textos.soporteQueFalla),
              items: [
                for (final clave in SubtipoTecnico.etiquetas.keys)
                  DropdownMenuItem(
                    value: clave,
                    child: Text(subtipoTecnico(context.textos, clave), overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() {
                _subtipo = v ?? _subtipo;
                if (!_prioridadElegida) _prioridad = _sugerida;
              }),
            ),
          ],
          const SizedBox(height: 16),
          Text(context.textos.soporteEmergencia, style: textos.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            key: const ValueKey('soporte-emergencia'),
            showSelectedIcon: false,
            segments: [
              for (final key in CategoriaSoporte.prioridades.keys)
                ButtonSegment(
                  value: key,
                  label: Text(prioridadSoporte(context.textos, key), key: ValueKey('emergencia-$key')),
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
          Text(ayudaPrioridad(context.textos, _prioridad), key: const ValueKey('soporte-ayuda-emergencia')),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('soporte-mensaje'),
            controller: _mensaje,
            maxLength: ValidacionSoporte.maxMensaje,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.textos.soporteQuePaso,
              hintText: context.textos.soporteQuePasoAyuda,
              alignLabelWithHint: true,
            ),
            validator: (v) => validarMensajeSoporte(context.textos, v),
          ),
          TextFormField(
            key: const ValueKey('soporte-telefono'),
            controller: _telefono,
            maxLength: ValidacionSoporte.maxTelefono,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: context.textos.soporteTelefono,
            ),
            validator: (v) => (v ?? '').trim().isEmpty ? null : validarTelefonoSoporte(context.textos, v),
          ),
          const SizedBox(height: 4),
          Text(context.textos.soporteRespuestaCorreo(negocio.correo), style: textos.bodySmall),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('soporte-enviar'),
            onPressed: _enviando ? null : () => _enviar(negocio),
            icon: _enviando
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.send_outlined),
            label: Text(context.textos.soporteEnviar),
          ),
        ],
      ),
    );
  }

  Widget _historial(BuildContext context) => StreamBuilder<List<TicketSoporte>>(
        stream: _tickets,
        builder: (context, snap) {
          final textos = Theme.of(context).textTheme;
          final hijos = <Widget>[Text(context.textos.soporteTusSolicitudes, style: textos.titleMedium), const SizedBox(height: 8)];
          if (snap.hasError) {
            hijos.add(ListTile(
              leading: const Icon(Icons.cloud_off_outlined),
              title: Text(ErroresApp.mensajeFirebase(snap.error!)),
              trailing: TextButton(
                onPressed: () => setState(() => _tickets = ref.read(proveedorSoporteRepositorio).observarPropias()),
                child: Text(context.textos.botonReintentar),
              ),
            ));
          } else if (!snap.hasData) {
            hijos.add(const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())));
          } else if (snap.data!.isEmpty) {
            hijos.add(Text(context.textos.soporteSinSolicitudes));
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

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    // Crítica en Coral, Media en Ámbar, Baja neutra (DERCAS 19.3).
    final fondo = switch (t.prioridad) {
      PrioridadSoporte.critica => ColoresEventa.coral,
      PrioridadSoporte.baja => ColoresEventa.fondo,
      _ => ColoresEventa.ambar,
    };
    final tx = context.textos;
    final fecha = t.creadoEn == null ? tx.soporteEnviando : Fechas.legible(Fechas.fechaClave(t.creadoEn!));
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
                label: Text(prioridadSoporte(tx, t.prioridad),
                    style: const TextStyle(color: ColoresEventa.primario)),
                backgroundColor: fondo,
                visualDensity: VisualDensity.compact,
              ),
              Text(tx.soporteTicket(estadoTicket(tx, t.estado), fecha, ValidacionSoporte.referencia(t.id))),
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
                child: Text(tx.soporteRespuesta(t.respuesta), key: ValueKey('respuesta-${t.id}')),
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
