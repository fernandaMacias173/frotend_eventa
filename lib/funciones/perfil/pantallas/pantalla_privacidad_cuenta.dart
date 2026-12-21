// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constantes/textos_legales.dart';
import '../../../core/plataforma.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';
import '../../../datos/servicios/eliminacion_cuenta.dart';
import 'pantalla_documento_legal.dart';

/// "Privacidad y cuenta" (DERCAS 18, v2.19 · F8): textos legales y
/// "Eliminar mi cuenta y datos" con doble confirmación y contraseña.
class PantallaPrivacidadCuenta extends ConsumerStatefulWidget {
  const PantallaPrivacidadCuenta({super.key});

  /// Palabra que el dueño escribe en la segunda confirmación.
  static const palabraConfirmacion = 'ELIMINAR';

  @override
  ConsumerState<PantallaPrivacidadCuenta> createState() => _PantallaPrivacidadCuentaState();
}

class _PantallaPrivacidadCuentaState extends ConsumerState<PantallaPrivacidadCuenta> {
  var _procesando = false;

  void _aviso(String texto) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _eliminar() async {
    // Primera confirmación: qué se borra y que no se puede deshacer.
    final seguir = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Eliminar tu cuenta y datos?'),
        content: const Text(
          'Se borrarán para siempre tu negocio, catálogo, clientes, eventos, pagos anotados, gastos, '
          'solicitudes de soporte, imágenes y tu usuario. No se puede deshacer.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          TextButton(
            key: const ValueKey('eliminar-continuar'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (seguir != true || !mounted) return;

    // Segunda confirmación: escribir la palabra y la contraseña.
    final contrasena = await showDialog<String>(context: context, builder: (_) => const _SegundaConfirmacion());
    if (contrasena == null || !mounted) return;

    setState(() => _procesando = true);
    final mensajero = ScaffoldMessenger.of(context);
    final navegador = Navigator.of(context);
    var porCorreo = false;
    var eliminada = false;
    try {
      final auth = ref.read(proveedorAutenticacionRepositorio);
      await auth.reautenticar(contrasena);
      final servicio = ref.read(proveedorEliminacionCuenta);
      if (servicio.disponible) {
        // B4: el Worker borra todo por lotes y Auth al final.
        await servicio.solicitar();
        eliminada = true;
        await auth.cerrarSesion();
      } else {
        porCorreo = true;
      }
    } on ErrorEliminacion catch (error) {
      if (mounted) _aviso(error.mensaje);
    } catch (error) {
      // Si la cuenta ya se borró, cerrar sesión no debe impedir salir.
      if (!eliminada && mounted) _aviso(ErroresApp.mensajeFirebase(error));
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
    if (eliminada) {
      // Sin sesión, la raíz muestra el acceso: se cierran las pantallas abiertas.
      navegador.popUntil((ruta) => ruta.isFirst);
      mensajero.showSnackBar(
        const SnackBar(content: Text('Tu cuenta y todos tus datos se eliminaron.')),
      );
      return;
    }
    if (porCorreo && mounted) await _solicitudPorCorreo();
  }

  /// Sin la URL del Worker configurada no se promete un borrado automático.
  Future<void> _solicitudPorCorreo() => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          key: const ValueKey('eliminar-por-correo'),
          title: const Text('Solicitud por correo'),
          content: const SelectableText(
            'El borrado automático desde la app todavía no está habilitado. Para eliminar tu cuenta y '
            'todos tus datos, escribe desde el correo de tu cuenta a ${TextosLegales.correo} con el asunto '
            '"Eliminar mi cuenta". Tus datos no se han borrado todavía.',
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Entendido'))],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacidad y cuenta')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Medidas.espacioM),
          children: [
            Text('Documentos legales', style: textos.titleMedium),
            const SizedBox(height: Medidas.espacioS),
            Card(
              child: Column(children: [
                ListTile(
                  key: const ValueKey('ver-terminos'),
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Términos y Condiciones'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => PantallaDocumentoLegal.abrir(context, TextosLegales.terminos),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('ver-privacidad'),
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Política de Privacidad'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => PantallaDocumentoLegal.abrir(context, TextosLegales.privacidad),
                ),
              ]),
            ),
            const SizedBox(height: Medidas.espacioS),
            Text(
              'Para ejercer tus derechos (LOPDP) escribe a ${TextosLegales.correo}.',
              style: textos.bodySmall,
            ),
            const SizedBox(height: Medidas.espacioL),
            Text('Eliminar cuenta', style: textos.titleMedium),
            const SizedBox(height: Medidas.espacioS),
            if (!ref.watch(proveedorCapacidades).eliminarCuenta)
              // App Web (v2.30): el borrado total solo se hace desde el teléfono.
              Text(
                'Para eliminar tu cuenta y todos tus datos, usa la app EventaFlex de tu teléfono: '
                'ahí te pediremos confirmar dos veces y tu contraseña.',
                key: const ValueKey('eliminar-solo-telefono'),
                style: textos.bodyMedium,
              )
            else ...[
            Text(
              'Borra tu negocio y todos tus datos de forma permanente. Te pediremos confirmar dos veces y tu contraseña.',
              style: textos.bodyMedium,
            ),
            const SizedBox(height: Medidas.espacioM),
            FilledButton.icon(
              key: const ValueKey('eliminar-cuenta'),
              style: FilledButton.styleFrom(
                backgroundColor: ColoresEventa.coral,
                foregroundColor: ColoresEventa.primario,
              ),
              onPressed: _procesando ? null : _eliminar,
              icon: _procesando
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: ColoresEventa.primario),
                    )
                  : const Icon(Icons.delete_forever_outlined),
              label: const Text('Eliminar mi cuenta y datos'),
            ),
            if (_procesando) ...[
              const SizedBox(height: Medidas.espacioS),
              Text(
                'Eliminando tus datos. No cierres la app hasta que termine.',
                key: const ValueKey('eliminando'),
                style: textos.bodySmall,
              ),
            ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SegundaConfirmacion extends StatefulWidget {
  const _SegundaConfirmacion();

  @override
  State<_SegundaConfirmacion> createState() => _SegundaConfirmacionState();
}

class _SegundaConfirmacionState extends State<_SegundaConfirmacion> {
  final _palabra = TextEditingController();
  final _contrasena = TextEditingController();

  @override
  void dispose() {
    _palabra.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  bool get _listo =>
      _palabra.text.trim().toUpperCase() == PantallaPrivacidadCuenta.palabraConfirmacion &&
      _contrasena.text.isNotEmpty;

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Confirmación final'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Escribe ${PantallaPrivacidadCuenta.palabraConfirmacion} y tu contraseña para confirmar.'),
            const SizedBox(height: Medidas.espacioM),
            TextField(
              key: const ValueKey('eliminar-palabra'),
              controller: _palabra,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Palabra de confirmación'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Medidas.espacioS),
            TextField(
              key: const ValueKey('eliminar-contrasena'),
              controller: _contrasena,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña'),
              onChanged: (_) => setState(() {}),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            key: const ValueKey('eliminar-confirmar'),
            onPressed: _listo ? () => Navigator.pop(context, _contrasena.text) : null,
            child: const Text('Eliminar definitivamente'),
          ),
        ],
      );
}
