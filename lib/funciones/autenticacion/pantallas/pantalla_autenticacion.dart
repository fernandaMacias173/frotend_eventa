// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  Future<void> _comprobarDesbloqueo() async {
    final correo = _correo.text.trim();
    if (ValidacionAutenticacion.correo(correo) != null) {
      _avisarBreve('Escribe tu correo para comprobar el desbloqueo.');
      return;
    }
    setState(() => _comprobando = true);
    final r = await ref.read(proveedorIntentos.notifier).comprobarDesbloqueo(correo);
    if (!mounted) return;
    setState(() => _comprobando = false);
    _avisarBreve(switch (r) {
      true => 'Soporte desbloqueó tu acceso. Ya puedes intentarlo de nuevo.',
      false => 'Aún no hay un desbloqueo para este correo. Si ya hablaste con soporte, espera un momento.',
      null => 'No pudimos comprobarlo. Revisa tu conexión e inténtalo de nuevo.',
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
          ? '${ErroresApp.mensajeFirebase(error)} Te ${quedan == 1 ? 'queda 1 intento' : 'quedan $quedan intentos'} '
              'antes de un bloqueo de 15 minutos.'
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
          const SnackBar(content: Text('Cuenta creada. Inicia sesión.')),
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
          const SnackBar(content: Text(mensajeRecuperacionNeutro)),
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
        ? 'Crea tu cuenta'
        : _recuperacion
        ? 'Recupera tu contraseña'
        : 'Inicia sesión';
    return MarcoAutenticacion(
      titulo: titulo,
      descripcion: _registro
          ? 'Comienza con los datos de tu negocio.'
          : _recuperacion
          ? 'Ingresa el correo asociado a tu cuenta.'
          : widget.permitirRegistro
          ? 'Ingresa con el correo de tu negocio.'
          : 'Entra con la misma cuenta que usas en tu teléfono.',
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
                validator: ValidacionAutenticacion.nombre,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: decoracionAcceso(
                  etiqueta: 'Nombre del negocio',
                  icono: Icons.storefront_outlined,
                ),
              ),
              const SizedBox(height: 24),
            ],
            TextFormField(
              key: const ValueKey('correo'),
              controller: _correo,
              validator: ValidacionAutenticacion.correo,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: _recuperacion
                  ? TextInputAction.done
                  : TextInputAction.next,
              onFieldSubmitted: _recuperacion ? (_) => _enviar() : null,
              decoration: decoracionAcceso(
                etiqueta: 'Correo electrónico',
                icono: Icons.alternate_email,
              ),
            ),
            if (_registro) ...[
              const SizedBox(height: 24),
              TextFormField(
                key: const ValueKey('telefono'),
                controller: _telefono,
                validator: ValidacionAutenticacion.telefono,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: decoracionAcceso(
                  etiqueta: 'Teléfono del negocio',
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
                validator: _registro
                    ? ValidacionAutenticacion.contrasenaRegistro
                    : ValidacionAutenticacion.contrasena,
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
                    child: const Text('¿Olvidaste tu contraseña?'),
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
                    child: const Text(
                      '¿Perdiste acceso a tu correo o cuenta? Contactar soporte',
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
                    child: const Text('Tengo un código de soporte'),
                  ),
                ),
              if (_registro) ...[
                const SizedBox(height: 8),
                const Text('Al menos 6 caracteres.'),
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
                label: const Text(
                  'No tengo acceso a mi correo (Recuperar por WhatsApp)',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (bloqueado) ...[
              const SizedBox(height: 16),
              _AvisoError(
                key: const ValueKey('bloqueo-acceso'),
                mensaje: 'Por tu seguridad bloqueamos el ingreso tras varios intentos fallidos. '
                    'Podrás intentarlo de nuevo en ${ControlIntentos.textoRestante(intentos.restante)}. '
                    'Si olvidaste tu contraseña, puedes recuperarla.',
              ),
              // v2.27: si soporte ya anuló el bloqueo, se reintenta enseguida.
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: const ValueKey('ya-desbloquearon'),
                  onPressed: _comprobando ? null : _comprobarDesbloqueo,
                  icon: const Icon(Icons.lock_open_outlined),
                  label: const Text('Ya me desbloquearon'),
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
                          ? 'Validar registro'
                          : _recuperacion
                          ? 'Validar correo'
                          : 'Validar acceso',
                    ),
            ),
            if (_vista == _Vista.inicio && !widget.permitirRegistro) ...[
              const SizedBox(height: 16),
              const Text(
                '¿Aún no tienes cuenta? Créala en la app EventaFlex de tu teléfono.',
                key: ValueKey('sin-registro-web'),
                textAlign: TextAlign.center,
              ),
            ] else if (_vista == _Vista.inicio) ...[
              const SizedBox(height: 16),
              const Text('¿Aún no tienes cuenta?', textAlign: TextAlign.center),
              TextButton(
                onPressed: _cargando ? null : () => _cambiar(_Vista.registro),
                child: const Text('Crear cuenta'),
              ),
            ] else ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: _cargando ? null : () => _cambiar(_Vista.inicio),
                child: const Text('Volver a iniciar sesión'),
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
