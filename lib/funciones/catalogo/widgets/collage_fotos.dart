// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Collage limpio de un Combo (v2.26): 2 fotos lado a lado; 3 fotos con una
/// grande a la izquierda y dos apiladas a la derecha. Separación blanca fina.
class CollageFotos extends StatelessWidget {
  const CollageFotos({super.key, required this.urls, required this.alFallar});
  final List<String> urls;

  /// Lo que se muestra si una foto no carga (el ícono de la categoría).
  final Widget alFallar;

  Widget _foto(String url) => Image.network(
    url,
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (_, _, _) => Center(child: alFallar),
  );

  @override
  Widget build(BuildContext context) {
    const separacion = 2.0;
    final fotos = urls.take(3).toList();
    if (fotos.length == 1) return _foto(fotos.first);
    return Row(
      key: const ValueKey('collage-combo'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _foto(fotos[0])),
        const SizedBox(width: separacion),
        Expanded(
          child: fotos.length == 2
              ? _foto(fotos[1])
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _foto(fotos[1])),
                    const SizedBox(height: separacion),
                    Expanded(child: _foto(fotos[2])),
                  ],
                ),
        ),
      ],
    );
  }
}
