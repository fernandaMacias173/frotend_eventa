// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../datos/servicios/soporte_remoto_servicio.dart';
import '../../../logica/soporte_remoto.dart';
import '../../../logica/validacion_autenticacion.dart';
import '../widgets/marco_autenticacion.dart';

/// "Tengo un código de soporte" (DERCAS v2.27): el dueño que no puede abrir
/// su correo canjea el código que le envió soporte y elige SU contraseña
/// nueva. Soporte nunca la conoce. Sin sesión.
class PantallaCodigoSoporte extends ConsumerStatefulWidget {
  const PantallaCodigoSoporte({super.key, this.correoInicial = ''});

  final String correoInicial;

  @override
  ConsumerState<PantallaCodigoSoporte> createState() => _PantallaCodigoSoporteState();
}

class _PantallaCodigoSoporteState extends ConsumerState<PantallaCodigoSoporte> {
  final _form = GlobalKey<FormState>();
  late final _correo = TextEditingController(text: widget.correoInicial.trim());
  final _codigo = TextEditingController();
  final _clave = TextEditingController();
  final _confirmacion = TextEditingController();
  bool _oculta = true;
  bool _enviando = false;
  bool _listo = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_correo, _codigo, _clave, _confirmacion]) {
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
    final r = await ref.read(proveedorSoporteRemotoApp).canjear(
          correo: _correo.text,
          codigo: _codigo.text,
          clave: _clave.text,
        );
    if (!mounted) return;
    setState(() {
      _enviando = false;
      _listo = r == ResultadoCanje.actualizada;
      _error = switch (r) {
        ResultadoCanje.actualizada => null,
        ResultadoCanje.codigoInvalido => 'El correo o el código no son válidos, o el código ya venció. '
            'Revísalos o pide uno nuevo a soporte.',
        ResultadoCanje.demasiados => 'Hiciste muchos intentos seguidos. Espera un minuto e inténtalo de nuevo.',
        ResultadoCanje.sinConexion => 'Sin conexión a internet. Conéctate e inténtalo de nuevo.',
        ResultadoCanje.noDisponible => 'El servicio de soporte no está disponible ahora. Inténtalo más tarde.',
      };
    });
  }

  InputDecoration _decoracion(String etiqueta, {String? ayuda}) => InputDecoration(labelText: etiqueta, helperText: ayuda);

  @override
  Widget build(BuildContext context) {
    return MarcoAutenticacion(
      titulo: 'Código de soporte',
      descripcion: _listo
          ? 'Listo: ya puedes entrar con tu contraseña nueva.'
          : 'Escribe el código que te envió soporte y elige una contraseña nueva.',
      child: _listo ? _exito(context) : _formulario(context),
    );
  }

  Widget _exito(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const ValueKey('codigo-exito'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: ColoresEventa.terciario, borderRadius: BorderRadius.circular(14)),
            child: const Text(
              'Tu contraseña cambió. Por seguridad cerramos las sesiones abiertas en otros teléfonos. '
              'El código ya no se puede volver a usar.',
              style: TextStyle(color: ColoresEventa.primario),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            key: const ValueKey('codigo-volver-login'),
            onPressed: () => Navigator.pop(context, _correo.text.trim()),
            child: const Text('Ir a iniciar sesión'),
          ),
        ],
      );

  Widget _formulario(BuildContext context) => Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const ValueKey('codigo-correo'),
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: _decoracion('Correo de tu cuenta'),
              validator: ValidacionAutenticacion.correo,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('codigo-codigo'),
              controller: _codigo,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              decoration: _decoracion('Código de soporte', ayuda: 'Vence 30 minutos después de enviado. Sirve una vez.'),
              validator: CodigoSoporte.validar,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('codigo-clave'),
              controller: _clave,
              obscureText: _oculta,
              autocorrect: false,
              enableSuggestions: false,
              decoration: _decoracion('Contraseña nueva', ayuda: 'Al menos 6 caracteres. Solo tú la conocerás.').copyWith(
                suffixIcon: IconButton(
                  tooltip: _oculta ? 'Mostrar contraseña' : 'Ocultar contraseña',
                  onPressed: () => setState(() => _oculta = !_oculta),
                  icon: Icon(_oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
              validator: ValidacionAutenticacion.contrasenaRegistro,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('codigo-confirmacion'),
              controller: _confirmacion,
              obscureText: _oculta,
              autocorrect: false,
              enableSuggestions: false,
              decoration: _decoracion('Repite la contraseña nueva'),
              validator: (v) => CodigoSoporte.confirmar(v, _clave.text),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Container(
                  key: const ValueKey('codigo-error'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ColoresEventa.coral.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ColoresEventa.coral),
                  ),
                  child: Text(_error!, style: const TextStyle(color: ColoresEventa.primario)),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              key: const ValueKey('codigo-enviar'),
              onPressed: _enviando ? null : _enviar,
              child: _enviando
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Cambiar contraseña'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _enviando ? null : () => Navigator.pop(context),
              child: const Text('Volver a iniciar sesión'),
            ),
          ],
        ),
      );
}
