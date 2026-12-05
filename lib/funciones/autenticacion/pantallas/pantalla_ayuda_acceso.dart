// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/repositorios/catalogo_repositorio.dart' show ResultadoEscritura;
import '../../../datos/repositorios/soporte_repositorio.dart';
import '../../../logica/soporte.dart';
import '../widgets/marco_autenticacion.dart';

/// "Ayuda de acceso / Soporte": pública, sin sesión (DERCAS v2.11). La
/// prioridad la decide el tipo de problema, no la persona que escribe.
class PantallaAyudaAcceso extends ConsumerStatefulWidget {
  const PantallaAyudaAcceso({super.key});

  @override
  ConsumerState<PantallaAyudaAcceso> createState() => _PantallaAyudaAccesoState();
}

class _PantallaAyudaAccesoState extends ConsumerState<PantallaAyudaAcceso> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _mensaje = TextEditingController();
  TipoProblema _tipo = TipoProblema.acceso;
  bool _enviando = false;
  String? _error;
  EnvioSoporte? _enviado;

  @override
  void dispose() {
    for (final c in [_nombre, _correo, _telefono, _mensaje]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      final envio = await ref.read(proveedorSoporteRepositorio).enviarPublico(SolicitudPublica(
            nombreNegocio: _nombre.text,
            correoContacto: _correo.text,
            telefonoContacto: _telefono.text,
            tipo: _tipo,
            mensaje: _mensaje.text,
          ));
      if (mounted) setState(() => _enviado = envio);
    } catch (e) {
      if (mounted) setState(() => _error = 'No se pudo enviar la solicitud. ${ErroresApp.mensajeFirebase(e)}');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enviado = _enviado;
    return MarcoAutenticacion(
      titulo: enviado == null ? 'Ayuda de acceso' : 'Solicitud enviada',
      descripcion: enviado == null
          ? 'Escríbenos aunque no puedas iniciar sesión. Te responderemos por WhatsApp, teléfono o correo.'
          : 'Ya tenemos tu solicitud. Guarda la referencia por si nos escribes de nuevo.',
      child: enviado == null ? _formulario(context) : _confirmacion(context, enviado),
    );
  }

  Widget _formulario(BuildContext context) {
    final critica = _tipo.prioridad == PrioridadSoporte.critica;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const ValueKey('soporte-nombre'),
            controller: _nombre,
            maxLength: ValidacionSoporte.maxNombre,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Nombre del negocio'),
            validator: ValidacionSoporte.nombre,
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('soporte-correo'),
            controller: _correo,
            maxLength: ValidacionSoporte.maxCorreo,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Correo registrado'),
            validator: ValidacionSoporte.correo,
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('soporte-telefono'),
            controller: _telefono,
            maxLength: ValidacionSoporte.maxTelefono,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Teléfono o WhatsApp de contacto',
              helperText: 'Por aquí te contactaremos si no puedes usar tu correo.',
            ),
            validator: ValidacionSoporte.telefono,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<TipoProblema>(
            key: const ValueKey('soporte-tipo'),
            initialValue: _tipo,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Tipo de problema'),
            items: [
              for (final t in TipoProblema.values)
                DropdownMenuItem(value: t, child: Text(t.etiqueta, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: _enviando ? null : (t) => setState(() => _tipo = t ?? _tipo),
          ),
          if (critica) ...[
            const SizedBox(height: 8),
            const _Nota(
              clave: 'soporte-critica',
              icono: Icons.priority_high_rounded,
              fondo: ColoresEventa.coral,
              texto: 'Lo atenderemos como urgente.',
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('soporte-mensaje'),
            controller: _mensaje,
            maxLength: ValidacionSoporte.maxMensaje,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Descripción',
              hintText: 'Qué pasó, desde cuándo y qué necesitas.',
              alignLabelWithHint: true,
            ),
            validator: ValidacionSoporte.mensaje,
          ),
          const SizedBox(height: 8),
          // Aviso LOPDP (v2.11): finalidad limitada de los datos.
          Text(
            'Usaremos estos datos solo para responder tu solicitud.',
            key: const ValueKey('soporte-aviso-privacidad'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            _Nota(clave: 'soporte-error', icono: Icons.error_outline, fondo: ColoresEventa.coral, texto: _error!),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            key: const ValueKey('soporte-enviar'),
            onPressed: _enviando ? null : _enviar,
            child: _enviando
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Enviar solicitud'),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('soporte-volver'),
            onPressed: _enviando ? null : () => Navigator.pop(context),
            child: const Text('Volver a iniciar sesión'),
          ),
        ],
      ),
    );
  }

  Widget _confirmacion(BuildContext context, EnvioSoporte envio) {
    final textos = Theme.of(context).textTheme;
    final pendiente = envio.resultado == ResultadoEscritura.pendiente;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColoresEventa.terciario,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Referencia', style: TextStyle(color: ColoresEventa.primario)),
                SelectableText(
                  ValidacionSoporte.referencia(envio.id),
                  key: const ValueKey('soporte-referencia'),
                  style: textos.headlineSmall?.copyWith(
                    color: ColoresEventa.primario,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Te contactaremos directamente por WhatsApp o teléfono al ${_telefono.text.trim()}, '
          'o por correo a ${_correo.text.trim()}.',
          key: const ValueKey('soporte-contacto'),
        ),
        if (_tipo.prioridad == PrioridadSoporte.critica) ...[
          const SizedBox(height: 8),
          const Text('Marcamos tu caso como urgente.'),
        ],
        if (pendiente) ...[
          const SizedBox(height: 12),
          const _Nota(
            clave: 'soporte-pendiente',
            icono: Icons.cloud_off_outlined,
            fondo: ColoresEventa.ambar,
            texto: 'Sin conexión: la solicitud quedó guardada en el teléfono y se enviará sola al volver la red.',
          ),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          key: const ValueKey('soporte-listo'),
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver a iniciar sesión'),
        ),
      ],
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota({required this.clave, required this.icono, required this.fondo, required this.texto});

  final String clave;
  final IconData icono;
  final Color fondo;
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
        key: ValueKey(clave),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(14)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: ColoresEventa.primario),
            const SizedBox(width: 10),
            Expanded(child: Text(texto, style: const TextStyle(color: ColoresEventa.primario))),
          ],
        ),
      );
}
