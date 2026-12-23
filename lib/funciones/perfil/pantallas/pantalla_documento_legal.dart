// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constantes/textos_legales.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/textos_app.dart';

/// Términos o Política de Privacidad a pantalla completa (DERCAS 18, v2.19).
/// Se abre desde el registro y desde "Privacidad y cuenta".
class PantallaDocumentoLegal extends StatelessWidget {
  const PantallaDocumentoLegal({super.key, required this.documento});
  final DocumentoLegal documento;

  static Future<void> abrir(BuildContext context, DocumentoLegal documento) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PantallaDocumentoLegal(documento: documento)),
      );

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(documento.titulo)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              key: const ValueKey('documento-legal'),
              padding: const EdgeInsets.all(Medidas.espacioM),
              children: [
                // DERCAS 19.8: el documento sigue en español hasta su revisión legal.
                if (context.textos.legalSoloEspanol.isNotEmpty) ...[
                  Text(
                    context.textos.legalSoloEspanol,
                    key: const ValueKey('documento-solo-espanol'),
                    style: textos.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: Medidas.espacioS),
                ],
                Text(TextosLegales.actualizacion, style: textos.bodySmall),
                const SizedBox(height: Medidas.espacioS),
                Text(documento.introduccion, style: textos.bodyMedium),
                for (final s in documento.secciones) ...[
                  const SizedBox(height: Medidas.espacioM),
                  Semantics(header: true, child: Text(s.titulo, style: textos.titleMedium)),
                  for (final p in s.parrafos) ...[
                    const SizedBox(height: Medidas.espacioXs),
                    Text(p, style: textos.bodyMedium),
                  ],
                ],
                const SizedBox(height: Medidas.espacioL),
                FilledButton(
                  key: const ValueKey('documento-legal-cerrar'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.textos.legalCerrar),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
