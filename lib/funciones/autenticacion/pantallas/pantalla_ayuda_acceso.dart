// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/textos_app.dart';
import '../../../l10n/textos.dart';
import '../textos_autenticacion.dart';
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
      if (mounted) setState(() => _error = _t.authNoEnviaSolicitud(ErroresApp.mensajeFirebase(e)));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Textos get _t => context.textos;

  @override
  Widget build(BuildContext context) {
    final enviado = _enviado;
    return MarcoAutenticacion(
      titulo: enviado == null ? context.textos.authAyudaAcceso : context.textos.authSolicitudEnviada,
      descripcion: enviado == null
          ? context.textos.authAyudaDesc
          : context.textos.authEnviadaDesc,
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
            decoration: InputDecoration(labelText: context.textos.perfilNombre),
            validator: validadorTraducido(context.textos, ValidacionSoporte.nombre),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('soporte-correo'),
            controller: _correo,
            maxLength: ValidacionSoporte.maxCorreo,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: context.textos.authCorreoRegistradoCampo),
            validator: validadorTraducido(context.textos, ValidacionSoporte.correo),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('soporte-telefono'),
            controller: _telefono,
            maxLength: ValidacionSoporte.maxTelefono,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: context.textos.authTelefonoContacto,
              helperText: context.textos.authTelefonoContactoAyuda,
            ),
            validator: validadorTraducido(context.textos, ValidacionSoporte.telefono),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<TipoProblema>(
            key: const ValueKey('soporte-tipo'),
            initialValue: _tipo,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.textos.soporteTipo),
            items: [
              for (final t in TipoProblema.values)
                DropdownMenuItem(value: t, child: Text(tipoProblema(context.textos, t), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: _enviando ? null : (t) => setState(() => _tipo = t ?? _tipo),
          ),
          if (critica) ...[
            const SizedBox(height: 8),
            _Nota(
              clave: 'soporte-critica',
              icono: Icons.priority_high_rounded,
              fondo: ColoresEventa.coral,
              texto: context.textos.authUrgente,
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
            decoration: InputDecoration(
              labelText: context.textos.authDescripcion,
              hintText: context.textos.authDescripcionAyuda,
              alignLabelWithHint: true,
            ),
            validator: validadorTraducido(context.textos, ValidacionSoporte.mensaje),
          ),
          const SizedBox(height: 8),
          // Aviso LOPDP (v2.11): finalidad limitada de los datos.
          Text(
            context.textos.authAvisoDatos,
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
                : Text(context.textos.soporteEnviar),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('soporte-volver'),
            onPressed: _enviando ? null : () => Navigator.pop(context),
            child: Text(context.textos.authVolverInicio),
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
                Text(context.textos.authReferencia, style: const TextStyle(color: ColoresEventa.primario)),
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
          context.textos.authTeContactaremos(_telefono.text.trim(), _correo.text.trim()),
          key: const ValueKey('soporte-contacto'),
        ),
        if (_tipo.prioridad == PrioridadSoporte.critica) ...[
          const SizedBox(height: 8),
          Text(context.textos.authCasoUrgente),
        ],
        if (pendiente) ...[
          const SizedBox(height: 12),
          _Nota(
            clave: 'soporte-pendiente',
            icono: Icons.cloud_off_outlined,
            fondo: ColoresEventa.ambar,
            texto: context.textos.authSolicitudPendiente,
          ),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          key: const ValueKey('soporte-listo'),
          onPressed: () => Navigator.pop(context),
          child: Text(context.textos.authVolverInicio),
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
