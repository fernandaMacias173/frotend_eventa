// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../datos/servicios/soporte_remoto_servicio.dart';
import '../../../logica/soporte_remoto.dart';
import '../../clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;
import '../widgets/marco_autenticacion.dart';
import 'pantalla_codigo_soporte.dart';

/// "No tengo acceso a mi correo (Recuperar por WhatsApp)" (DERCAS v2.27).
/// El número de soporte no está en la app: el Worker lo entrega solo si el
/// correo o teléfono pertenece a un negocio registrado y activo, y en ese
/// caso registra la solicitud en la bandeja de Soporte del panel.
class PantallaRecuperarWhatsapp extends ConsumerStatefulWidget {
  const PantallaRecuperarWhatsapp({super.key, this.datoInicial = ''});

  final String datoInicial;

  @override
  ConsumerState<PantallaRecuperarWhatsapp> createState() => _PantallaRecuperarWhatsappState();
}

class _PantallaRecuperarWhatsappState extends ConsumerState<PantallaRecuperarWhatsapp> {
  final _form = GlobalKey<FormState>();
  late final _dato = TextEditingController(text: widget.datoInicial.trim());
  bool _consultando = false;
  String? _error;
  Uri? _enlace;

  @override
  void dispose() {
    _dato.dispose();
    super.dispose();
  }

  Future<void> _verificar() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _consultando = true;
      _error = null;
    });
    final dato = _dato.text.trim();
    final r = await ref.read(proveedorSoporteRemotoApp).verificarNegocio(dato);
    if (!mounted) return;
    if (r.estado == EstadoVerificacion.existe) {
      final enlace = RecuperacionWhatsapp.enlace(r.whatsapp!, RecuperacionWhatsapp.mensaje(dato));
      setState(() {
        _consultando = false;
        _enlace = enlace;
      });
      await _abrir(enlace);
      return;
    }
    setState(() {
      _consultando = false;
      _error = switch (r.estado) {
        EstadoVerificacion.noExiste => 'No hay ningún negocio activo registrado con esos datos. '
            'Revisa que sea el correo o teléfono con que creaste tu cuenta.',
        EstadoVerificacion.demasiados => 'Hiciste muchas consultas seguidas. Espera un minuto e inténtalo de nuevo.',
        EstadoVerificacion.sinConexion => 'Sin conexión a internet. Conéctate e inténtalo de nuevo.',
        _ => 'El servicio de soporte no está disponible ahora. Inténtalo más tarde.',
      };
    });
  }

  Future<void> _abrir(Uri enlace) async {
    final ok = await ref.read(proveedorAbrirEnlace)(enlace);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('No se pudo abrir WhatsApp. ¿Está instalado en tu teléfono?')));
    }
  }

  @override
  Widget build(BuildContext context) => MarcoAutenticacion(
        titulo: 'Recuperar por WhatsApp',
        descripcion: _enlace == null
            ? 'Si ya no puedes abrir tu correo, soporte te enviará un código para que elijas una contraseña nueva.'
            : 'Tu solicitud quedó registrada. Escríbenos por WhatsApp y te enviaremos tu código.',
        child: _enlace == null ? _formulario() : _enviado(_enlace!),
      );

  Widget _formulario() => Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const ValueKey('whatsapp-dato'),
              controller: _dato,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Correo o teléfono del negocio',
                helperText: 'El que usaste al registrar tu negocio.',
              ),
              validator: RecuperacionWhatsapp.validar,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Container(
                  key: const ValueKey('whatsapp-error'),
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
            ElevatedButton.icon(
              key: const ValueKey('whatsapp-verificar'),
              onPressed: _consultando ? null : _verificar,
              icon: _consultando
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.chat_outlined),
              label: const Text('Verificar y abrir WhatsApp'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _consultando ? null : () => Navigator.pop(context),
              child: const Text('Volver'),
            ),
          ],
        ),
      );

  Widget _enviado(Uri enlace) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const ValueKey('whatsapp-enviado'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: ColoresEventa.terciario, borderRadius: BorderRadius.circular(14)),
            child: const Text(
              'Soporte confirmará tu identidad por WhatsApp y te enviará un código de 8 caracteres. '
              'Vence en 30 minutos y sirve una sola vez.',
              style: TextStyle(color: ColoresEventa.primario),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            key: const ValueKey('whatsapp-ya-tengo-codigo'),
            onPressed: () async {
              final correo = await Navigator.of(context).push<String>(
                MaterialPageRoute(builder: (_) => PantallaCodigoSoporte(
                  correoInicial: _dato.text.contains('@') ? _dato.text : '',
                )),
              );
              if (correo != null && mounted) Navigator.of(context).pop(correo);
            },
            child: const Text('Ya tengo mi código'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('whatsapp-abrir-otra-vez'),
            onPressed: () => _abrir(enlace),
            icon: const Icon(Icons.chat_outlined),
            label: const Text('Abrir WhatsApp otra vez'),
          ),
        ],
      );
}
