// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/textos_app.dart';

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
          Text(context.textos.logoTitulo, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            context.textos.logoAyuda,
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: context.colorSuave,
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
                      semanticLabel: context.textos.logoDelNegocio,
                      errorBuilder: (_, _, _) => _SinLogo(
                        texto: context.textos.logoNoSeMuestra,
                      ),
                    )
                  : _SinLogo(texto: context.textos.logoSinLogo),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colorTexto),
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
                  ? context.textos.logoSubiendo
                  : _tieneLogo
                  ? context.textos.logoCambiar
                  : context.textos.logoElegir,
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
