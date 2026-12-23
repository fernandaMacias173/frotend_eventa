// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../../core/textos_app.dart';

class EstadoPerfil extends StatelessWidget {
  const EstadoPerfil({super.key, required this.mensaje, this.reintentar});
  final String mensaje;
  final VoidCallback? reintentar;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.info_outline, size: 48),
          const SizedBox(height: 16),
          Text(mensaje, textAlign: TextAlign.center),
          if (reintentar != null) ...[
            const SizedBox(height: 16),
            TextButton(onPressed: reintentar, child: Text(context.textos.botonReintentar)),
          ],
        ],
      ),
    ),
  );
}
