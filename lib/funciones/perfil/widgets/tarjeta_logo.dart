// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';

/// Logo comercial del negocio (marca blanca). No es el logo de EventaFlex.
class TarjetaLogo extends StatelessWidget {
  const TarjetaLogo({
    super.key,
    required this.logoPath,
    required this.subiendo,
    required this.alElegir,
    this.error,
  });

  final String logoPath;
  final bool subiendo;
  final VoidCallback? alElegir;
  final String? error;

  bool get _tieneLogo => logoPath.startsWith('https://');

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Logo de tu negocio', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Aparecerá en tu perfil, tu catálogo y tus proformas. '
            'PNG, JPG o WEBP de hasta 500 KB.',
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: ColoresEventa.fondo,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: subiendo
                  ? const Center(child: CircularProgressIndicator())
                  : _tieneLogo
                  ? Image.network(
                      logoPath,
                      key: ValueKey(logoPath),
                      fit: BoxFit.contain,
                      semanticLabel: 'Logo del negocio',
                      errorBuilder: (_, _, _) => const _SinLogo(
                        texto: 'No se pudo mostrar el logo.',
                      ),
                    )
                  : const _SinLogo(texto: 'Sin logo comercial.'),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: ColoresEventa.primario),
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const ValueKey('elegir-logo'),
            onPressed: subiendo ? null : alElegir,
            icon: const Icon(Icons.upload_outlined),
            label: Text(
              subiendo
                  ? 'Subiendo logo…'
                  : _tieneLogo
                  ? 'Cambiar logo'
                  : 'Elegir logo',
            ),
          ),
        ],
      ),
    ),
  );
}

class _SinLogo extends StatelessWidget {
  const _SinLogo({required this.texto});
  final String texto;

  // FittedBox: con texto del sistema grande (2x) el contenido se reduce
  // dentro de la caja fija en lugar de desbordarse.
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8),
    child: FittedBox(
      child: SizedBox(
        width: 104,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storefront_outlined, size: 32),
            const SizedBox(height: 4),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
  );
}
