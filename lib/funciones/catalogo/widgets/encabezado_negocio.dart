// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/catalogo.dart';
import '../../../core/textos_app.dart';

/// Identidad del negocio sobre su catálogo (marca blanca): su logo comercial
/// o, si no tiene, sus iniciales. El logo de EventaFlex sigue en la barra.
class EncabezadoNegocio extends StatelessWidget {
  const EncabezadoNegocio({
    super.key,
    required this.nombre,
    required this.logoPath,
    this.rubro = '',
  });

  final String nombre;
  final String logoPath;
  final String rubro;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final inicialesNegocio = CircleAvatar(
      radius: 28,
      backgroundColor: ColoresEventa.secundario,
      foregroundColor: ColoresEventa.primario,
      child: Text(iniciales(nombre), style: textos.titleMedium),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 56,
              child: logoPath.startsWith('https://')
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        logoPath,
                        fit: BoxFit.contain,
                        semanticLabel: context.textos.logoDe(nombre),
                        errorBuilder: (_, _, _) => inicialesNegocio,
                      ),
                    )
                  : inicialesNegocio,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: textos.titleLarge),
                  if (rubro.isNotEmpty) Text(rubro, style: textos.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
