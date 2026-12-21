// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/acceso_web.dart';
import '../../../logica/soporte_remoto.dart';
import '../../autenticacion/widgets/marco_autenticacion.dart';
import '../../clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;

/// Página que ve el dueño cuando la App Web no le abre (DERCAS 5.1, v2.30).
/// La sesión ya está cerrada: aquí no se carga ningún dato del negocio.
class PantallaSinAccesoWeb extends ConsumerWidget {
  const PantallaSinAccesoWeb({
    super.key,
    required this.motivo,
    required this.correo,
    required this.alVolver,
    this.whatsapp,
  });

  final MotivoAccesoWeb motivo;
  final String correo;
  final String? whatsapp;
  final VoidCallback alVolver;

  Future<void> _escribir(BuildContext context, WidgetRef ref) async {
    final enlace = RecuperacionWhatsapp.enlace(whatsapp!, TextosAccesoWeb.mensajeWhatsapp(motivo, correo));
    final ok = await ref.read(proveedorAbrirEnlace)(enlace);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir WhatsApp. Inténtalo desde tu teléfono.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pago = motivo == MotivoAccesoWeb.sinAccesoWeb;
    final texto = Theme.of(context).textTheme;
    return MarcoAutenticacion(
      key: const ValueKey('sin-acceso-web'),
      titulo: TextosAccesoWeb.titulo(motivo),
      descripcion: TextosAccesoWeb.mensaje(motivo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pago)
            // Lo que sí sigue igual: tranquiliza antes de pedir el contacto.
            Container(
              key: const ValueKey('telefono-sigue-igual'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ColoresEventa.terciario.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.phone_iphone, color: ColoresEventa.primario),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tus datos están a salvo y la app del teléfono no cambia.',
                      style: texto.bodyMedium?.copyWith(color: ColoresEventa.primario),
                    ),
                  ),
                ],
              ),
            ),
          if (pago) const SizedBox(height: 20),
          if (whatsapp != null) ...[
            ElevatedButton.icon(
              key: const ValueKey('whatsapp-acceso-web'),
              onPressed: () => _escribir(context, ref),
              icon: const Icon(Icons.chat_outlined),
              label: Text(pago ? 'Pedir el acceso web por WhatsApp' : 'Escribir a soporte por WhatsApp'),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton(
            key: const ValueKey('volver-inicio-web'),
            onPressed: alVolver,
            child: const Text('Volver al inicio de sesión'),
          ),
          const SizedBox(height: 16),
          Text(
            'Cerramos la sesión en este navegador por tu seguridad.',
            textAlign: TextAlign.center,
            style: texto.bodySmall?.copyWith(color: ColoresEventa.primario.withValues(alpha: 0.75)),
          ),
        ],
      ),
    );
  }
}
