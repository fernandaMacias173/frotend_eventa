// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/textos_app.dart';
import '../../../l10n/textos.dart';
import '../textos_autenticacion.dart';
import '../../../core/tema/colores.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';
import '../../../datos/servicios/intentos_acceso_servicio.dart';
import '../../../logica/intentos_acceso.dart';
import '../../../logica/validacion_autenticacion.dart';
import '../../perfil/widgets/selector_rubro.dart';
import '../widgets/campo_contrasena.dart';
import 'pantalla_ayuda_acceso.dart';
import 'pantalla_codigo_soporte.dart';
import 'pantalla_recuperar_whatsapp.dart';
import '../widgets/consentimientos_registro.dart';
import '../widgets/decoracion_acceso.dart';
import '../widgets/marco_autenticacion.dart';

enum _Vista { inicio, registro, recuperacion }

/// Mensaje neutro de recuperación: no revela si el correo está registrado.
const mensajeRecuperacionNeutro =
    'Si el correo está registrado, te enviaremos un enlace para restablecer tu contraseña. '
    'Revisa también la carpeta de spam.';

class PantallaAutenticacion extends ConsumerStatefulWidget {
  const PantallaAutenticacion({
    super.key,
    this.registroInicial = false,
    this.permitirRegistro = true,
    this.avisoInicial,
  });

  final bool registroInicial;

  /// false en la App Web (v2.30): las cuentas se crean solo en el teléfono.
  final bool permitirRegistro;

  /// Aviso que se muestra al abrir (p. ej. por qué se cerró la sesión web).
  final String? avisoInicial;

  @override
  ConsumerState<PantallaAutenticacion> createState() =>
      _PantallaAutenticacionState();
}

class _PantallaAutenticacionState extends ConsumerState<PantallaAutenticacion> {
  _Vista _vista = _Vista.inicio;
  GlobalKey<FormState> _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _contrasena = TextEditingController();
  final _rubroPersonalizado = TextEditingController();
  String? _rubro;
  bool _terminos = false;
  bool _privacidad = false;
  bool _responsable = false;
  bool _cargando = false;
  String? _error;

  /// Refresca cada segundo el tiempo restante del bloqueo.
  Timer? _reloj;
  bool _comprobando = false;

  Future<void> _abrirCodigoSoporte() => _volverConCorreo(
        Navigator.of(context).push<String>(
          MaterialPageRoute(builder: (_) => PantallaCodigoSoporte(correoInicial: _correo.text)),
        ),
      );

  /// v2.27: sin acceso al correo, soporte envía el código por WhatsApp.
  Future<void> _abrirRecuperarWhatsapp() => _volverConCorreo(
        Navigator.of(context).push<String>(
          MaterialPageRoute(builder: (_) => PantallaRecuperarWhatsapp(datoInicial: _correo.text)),
        ),
      );

  /// Tras canjear un código, vuelve al inicio de sesión con ese correo.
  Future<void> _volverConCorreo(Future<String?> ruta) async {
    final correo = await ruta;
    if (!mounted || correo == null) return;
    if (_vista != _Vista.inicio) _cambiar(_Vista.inicio);
    // Contraseña nueva elegida: el bloqueo local ya no tiene sentido.
    await ref.read(proveedorIntentos.notifier).reiniciar();
    if (!mounted) return;
    setState(() {
      _correo.text = correo;
      _contrasena.clear();
      _error = null;
    });
  }

  Textos get _t => context.textos;

  Future<void> _comprobarDesbloqueo() async {
    final correo = _correo.text.trim();
    if (ValidacionAutenticacion.correo(correo) != null) {
      _avisarBreve(_t.authEscribeCorreoDesbloqueo);
      return;
    }
    setState(() => _comprobando = true);
    final r = await ref.read(proveedorIntentos.notifier).comprobarDesbloqueo(correo);
    if (!mounted) return;
    setState(() => _comprobando = false);
    _avisarBreve(switch (r) {
      true => _t.authDesbloqueado,
      false => _t.authSinDesbloqueo,
      null => _t.authNoComprobado,
    });
  }

  void _avisarBreve(String texto) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));

  bool get _registro => _vista == _Vista.registro;
  bool get _recuperacion => _vista == _Vista.recuperacion;
  bool get _aceptaciones => _terminos && _privacidad && _responsable;

  @override
  void initState() {
    super.initState();
    if (widget.registroInicial && widget.permitirRegistro) _vista = _Vista.registro;
    _error = widget.avisoInicial;
  }

  @override
  void dispose() {
    _reloj?.cancel();
    _rubroPersonalizado.dispose();
    for (final campo in [_nombre, _correo, _telefono, _contrasena]) {
      campo.dispose();
    }
    super.dispose();
  }

  void _cambiar(_Vista vista) {
    FocusScope.of(context).unfocus();
    // No conservar los datos al navegar entre formularios.
    for (final campo in [_nombre, _correo, _telefono, _contrasena]) {
      campo.clear();
    }
    _rubroPersonalizado.clear();
    setState(() {
      _rubro = null;
      _vista = vista;
      _formulario = GlobalKey<FormState>();
      _terminos = _privacidad = _responsable = false;
      _error = null;
    });
  }

  /// Mantiene el temporizador solo mientras hay bloqueo.
  void _vigilarBloqueo(bool bloqueado) {
    if (bloqueado && _reloj == null) {
      _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        if (!ref.read(proveedorIntentos.notifier).bloqueado) {
          _reloj?.cancel();
          _reloj = null;
        }
        setState(() {});
      });
    } else if (!bloqueado && _reloj != null) {
      _reloj!.cancel();
      _reloj = null;
    }
  }

  /// Inicio de sesión con el contador de intentos (DERCAS v2.21).
  Future<void> _iniciarSesion(AutenticacionRepositorio repositorio) async {
    final intentos = ref.read(proveedorIntentos.notifier);
    try {
      await repositorio.iniciarSesion(correo: _correo.text, contrasena: _contrasena.text);
      await intentos.reiniciar();
    } on FirebaseAuthException catch (error) {
      if (!ControlIntentos.cuentaComoFallo(error.code)) rethrow;
      await intentos.registrarFallo(_correo.text, forzar: error.code == 'too-many-requests');
      if (!mounted || intentos.bloqueado) return;
      final quedan = ControlIntentos.quedan(ref.read(proveedorIntentos));
      setState(() => _error = quedan <= 2
          ? '${ErroresApp.mensajeFirebase(error)} ${quedan == 1 ? _t.authQuedaUno : _t.authQuedan('$quedan')}'
          : ErroresApp.mensajeFirebase(error));
    }
  }

  Future<void> _enviar() async {
    if (_registro && !_aceptaciones) return;
    if (_vista == _Vista.inicio && ref.read(proveedorIntentos.notifier).bloqueado) return;
    if (!_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _cargando = true;
      _error = null;
    });
    final repositorio = ref.read(proveedorAutenticacionRepositorio);
    try {
      if (_registro) {
        await repositorio.registrar(
          nombre: _nombre.text,
          correo: _correo.text,
          telefono: _telefono.text,
          rubro: SelectorRubro.resolver(_rubro, _rubroPersonalizado),
          contrasena: _contrasena.text,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t.authCuentaCreada)),
        );
        _cambiar(_Vista.inicio);
      } else if (_recuperacion) {
        try {
          await repositorio.recuperarContrasena(_correo.text);
        } on FirebaseAuthException catch (error) {
          // Mismo mensaje exista o no la cuenta (sin enumeración de correos).
          if (error.code != 'user-not-found') rethrow;
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t.authRecuperacionNeutro)),
        );
      } else {
        await _iniciarSesion(repositorio);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = ErroresApp.mensajeFirebase(error));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(proveedorIntentos);
    final intentos = ref.read(proveedorIntentos.notifier);
    final bloqueado = _vista == _Vista.inicio && intentos.bloqueado;
    _vigilarBloqueo(bloqueado);
    final titulo = _registro
        ? context.textos.authCreaCuenta
        : _recuperacion
        ? context.textos.authRecuperaContrasena
        : context.textos.authIniciaSesion;
    return MarcoAutenticacion(
      titulo: titulo,
      descripcion: _registro
          ? context.textos.authDescRegistro
          : _recuperacion
          ? context.textos.authDescRecuperacion
          : widget.permitirRegistro
          ? context.textos.authDescInicio
          : context.textos.authDescWeb,
      child: Form(
        key: _formulario,
        // Validación en vivo: cada campo se revisa en cuanto la persona escribe.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_registro) ...[
              TextFormField(
                key: const ValueKey('nombre'),
                controller: _nombre,
                validator: validadorTraducido(context.textos, ValidacionAutenticacion.nombre),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: decoracionAcceso(
                  etiqueta: context.textos.perfilNombre,
                  icono: Icons.storefront_outlined,
                ),
              ),
              const SizedBox(height: 24),
            ],
            TextFormField(
              key: const ValueKey('correo'),
              controller: _correo,
              validator: validadorTraducido(context.textos, ValidacionAutenticacion.correo),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: _recuperacion
                  ? TextInputAction.done
                  : TextInputAction.next,
              onFieldSubmitted: _recuperacion ? (_) => _enviar() : null,
              decoration: decoracionAcceso(
                etiqueta: context.textos.authCorreo,
                icono: Icons.alternate_email,
              ),
            ),
            if (_registro) ...[
              const SizedBox(height: 24),
              TextFormField(
                key: const ValueKey('telefono'),
                controller: _telefono,
                validator: validadorTraducido(context.textos, ValidacionAutenticacion.telefono),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: decoracionAcceso(
                  etiqueta: context.textos.perfilTelefono,
                  icono: Icons.phone_outlined,
                ),
              ),
              const SizedBox(height: 24),
              SelectorRubro(
                key: ValueKey('selector-rubro-$_vista'),
                opcion: _rubro,
                personalizado: _rubroPersonalizado,
                habilitado: !_cargando,
                alCambiar: (valor) => setState(() => _rubro = valor),
              ),
            ],
            if (!_recuperacion) ...[
              const SizedBox(height: 24),
              CampoContrasena(
                key: ValueKey(_vista),
                controller: _contrasena,
                validator: validadorTraducido(
                  context.textos,
                  _registro ? ValidacionAutenticacion.contrasenaRegistro : ValidacionAutenticacion.contrasena,
                ),
                alEnviar: _vista == _Vista.inicio ? _enviar : null,
              ),
              if (_vista == _Vista.inicio)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey('olvide-contrasena'),
                    onPressed: _cargando
                        ? null
                        : () => _cambiar(_Vista.recuperacion),
                    child: Text(context.textos.authOlvidaste),
                  ),
                ),
              if (_vista == _Vista.inicio)
                // v2.11: soporte público para quien ya no puede recuperar
                // la contraseña por correo.
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey('contactar-soporte'),
                    onPressed: _cargando
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PantallaAyudaAcceso(),
                              ),
                            ),
                    child: Text(
                      context.textos.authContactarSoporte,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ),
              if (_vista == _Vista.inicio)
                // v2.27: canje del código de un solo uso que envía soporte.
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey('codigo-soporte'),
                    onPressed: _cargando ? null : _abrirCodigoSoporte,
                    child: Text(context.textos.authTengoCodigo),
                  ),
                ),
              if (_registro) ...[
                const SizedBox(height: 8),
                Text(context.textos.authAlMenos6),
              ],
            ],
            if (_registro) ...[
              const SizedBox(height: 24),
              ConsentimientosRegistro(
                terminos: _terminos,
                privacidad: _privacidad,
                responsable: _responsable,
                onTerminos: (v) => setState(() => _terminos = v),
                onPrivacidad: (v) => setState(() => _privacidad = v),
                onResponsable: (v) => setState(() => _responsable = v),
              ),
            ],
            if (_recuperacion) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const ValueKey('recuperar-whatsapp'),
                onPressed: _cargando ? null : _abrirRecuperarWhatsapp,
                icon: const Icon(Icons.chat_outlined),
                label: Text(
                  context.textos.authRecuperarWhatsapp,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (bloqueado) ...[
              const SizedBox(height: 16),
              _AvisoError(
                key: const ValueKey('bloqueo-acceso'),
                mensaje: context.textos.authBloqueo(ControlIntentos.textoRestante(intentos.restante)),
              ),
              // v2.27: si soporte ya anuló el bloqueo, se reintenta enseguida.
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: const ValueKey('ya-desbloquearon'),
                  onPressed: _comprobando ? null : _comprobarDesbloqueo,
                  icon: const Icon(Icons.lock_open_outlined),
                  label: Text(context.textos.authYaDesbloquearon),
                ),
              ),
            ] else if (_error != null) ...[
              const SizedBox(height: 16),
              _AvisoError(mensaje: _error!),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              key: const ValueKey('validar'),
              onPressed: (_registro && !_aceptaciones) || _cargando || bloqueado
                  ? null
                  : _enviar,
              child: _cargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _registro
                          ? context.textos.authValidarRegistro
                          : _recuperacion
                          ? context.textos.authValidarCorreo
                          : context.textos.authValidarAcceso,
                    ),
            ),
            if (_vista == _Vista.inicio && !widget.permitirRegistro) ...[
              const SizedBox(height: 16),
              Text(
                context.textos.authSinRegistroWeb,
                key: const ValueKey('sin-registro-web'),
                textAlign: TextAlign.center,
              ),
            ] else if (_vista == _Vista.inicio) ...[
              const SizedBox(height: 16),
              Text(context.textos.authSinCuenta, textAlign: TextAlign.center),
              TextButton(
                onPressed: _cargando ? null : () => _cambiar(_Vista.registro),
                child: Text(context.textos.authCrearCuenta),
              ),
            ] else ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: _cargando ? null : () => _cambiar(_Vista.inicio),
                child: Text(context.textos.authVolverInicio),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error de Firebase dentro de la tarjeta: fondo Coral suave, ícono Coral y
/// texto Azul noche (legibilidad DERCAS 19.3).
class _AvisoError extends StatelessWidget {
  const _AvisoError({super.key, required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ColoresEventa.coral.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ColoresEventa.coral),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, color: ColoresEventa.coral),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mensaje,
                style: const TextStyle(color: ColoresEventa.primario),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
