import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cotizador/proforma_pdf.dart';
import '../../../core/textos_app.dart';

/// Vista previa del catálogo antes de enviarlo (F10).
class PantallaVistaCatalogo extends ConsumerWidget {
  const PantallaVistaCatalogo({super.key, required this.bytes, required this.nombreArchivo});

  final Uint8List bytes;
  final String nombreArchivo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salida = ref.read(proveedorSalidaPdf);
    return Scaffold(
      appBar: AppBar(title: Text(context.textos.vistaPrevia)),
      body: salida.vista(bytes),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            key: const ValueKey('compartir-desde-vista'),
            // Abre el menú nativo de compartir; WhatsApp es una de sus opciones.
            onPressed: () => salida.compartir(bytes, nombreArchivo),
            icon: const Icon(Icons.share_outlined),
            label: Text(context.textos.compartirWhatsappOtra),
          ),
        ),
      ),
    );
  }
}
