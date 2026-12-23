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
import '../../../core/textos_app.dart';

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
        title: Text(c.textos.eliminarPregunta),
        content: Text(
          c.textos.eliminarDetalle,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.textos.botonCancelar)),
          TextButton(
            key: const ValueKey('eliminar-continuar'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.textos.botonContinuar),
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
    // Se toma antes: al terminar ya no hay sesión ni esta pantalla.
    final hecho = context.textos.eliminarHecho;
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
        SnackBar(content: Text(hecho)),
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
          title: Text(c.textos.eliminarPorCorreo),
          content: SelectableText(
            c.textos.eliminarPorCorreoDetalle(TextosLegales.correo),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(c.textos.guiaEntendido))],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final t = context.textos;
    return Scaffold(
      appBar: AppBar(title: Text(t.menuPrivacidad)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Medidas.espacioM),
          children: [
            Text(t.legalDocumentos, style: textos.titleMedium),
            // Mientras el inglés no tenga revisión legal, los textos se ven en español (19.8).
            if (t.legalSoloEspanol.isNotEmpty) ...[
              const SizedBox(height: Medidas.espacioXs),
              Text(t.legalSoloEspanol, key: const ValueKey('legal-solo-espanol'), style: textos.bodySmall),
            ],
            const SizedBox(height: Medidas.espacioS),
            Card(
              child: Column(children: [
                ListTile(
                  key: const ValueKey('ver-terminos'),
                  leading: const Icon(Icons.description_outlined),
                  title: Text(t.legalTerminos),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => PantallaDocumentoLegal.abrir(context, TextosLegales.terminos),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('ver-privacidad'),
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(t.legalPrivacidad),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => PantallaDocumentoLegal.abrir(context, TextosLegales.privacidad),
                ),
              ]),
            ),
            const SizedBox(height: Medidas.espacioS),
            Text(
              t.legalDerechos(TextosLegales.correo),
              style: textos.bodySmall,
            ),
            const SizedBox(height: Medidas.espacioL),
            Text(t.eliminarTitulo, style: textos.titleMedium),
            const SizedBox(height: Medidas.espacioS),
            if (!ref.watch(proveedorCapacidades).eliminarCuenta)
              // App Web (v2.30): el borrado total solo se hace desde el teléfono.
              Text(
                t.eliminarSoloTelefono,
                key: const ValueKey('eliminar-solo-telefono'),
                style: textos.bodyMedium,
              )
            else ...[
            Text(
              t.eliminarAyuda,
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
              label: Text(t.eliminarBoton),
            ),
            if (_procesando) ...[
              const SizedBox(height: Medidas.espacioS),
              Text(
                t.eliminarEnCurso,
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
        title: Text(context.textos.eliminarConfirmacion),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.textos.eliminarEscribePalabra(PantallaPrivacidadCuenta.palabraConfirmacion)),
            const SizedBox(height: Medidas.espacioM),
            TextField(
              key: const ValueKey('eliminar-palabra'),
              controller: _palabra,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: context.textos.eliminarPalabra),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Medidas.espacioS),
            TextField(
              key: const ValueKey('eliminar-contrasena'),
              controller: _contrasena,
              obscureText: true,
              decoration: InputDecoration(labelText: context.textos.contrasena),
              onChanged: (_) => setState(() {}),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.textos.botonCancelar)),
          TextButton(
            key: const ValueKey('eliminar-confirmar'),
            onPressed: _listo ? () => Navigator.pop(context, _contrasena.text) : null,
            child: Text(context.textos.eliminarDefinitivo),
          ),
        ],
      );
}
