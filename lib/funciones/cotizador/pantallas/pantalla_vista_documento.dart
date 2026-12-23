import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/idioma.dart';
import '../../../core/textos_app.dart';
import '../proforma_pdf.dart';

/// Vista previa de un documento para el cliente con el selector de idioma
/// (DERCAS 19.8): arranca en el idioma de la app, se puede cambiar entre
/// Español e English antes de compartir y la elección no se guarda.
class PantallaVistaDocumento extends ConsumerStatefulWidget {
  const PantallaVistaDocumento({
    super.key,
    required this.generar,
    required this.nombreArchivo,
    this.inicial,
  });

  /// Genera el documento con sus textos fijos en `es` o `en`.
  final Future<Uint8List> Function(String idioma) generar;
  final String nombreArchivo;

  /// Documento ya generado en el idioma de la app (evita generarlo dos veces).
  final Uint8List? inicial;

  @override
  ConsumerState<PantallaVistaDocumento> createState() => _PantallaVistaDocumentoState();
}

class _PantallaVistaDocumentoState extends ConsumerState<PantallaVistaDocumento> {
  late String _idioma = IdiomaActual.codigo;
  late Future<Uint8List> _bytes =
      widget.inicial == null ? widget.generar(_idioma) : Future.value(widget.inicial!);

  void _cambiar(String idioma) {
    if (idioma == _idioma) return;
    setState(() {
      _idioma = idioma;
      _bytes = widget.generar(idioma);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final salida = ref.read(proveedorSalidaPdf);
    return Scaffold(
      appBar: AppBar(title: Text(t.vistaPrevia)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              Expanded(child: Text(t.documentoIdioma, style: Theme.of(context).textTheme.titleSmall)),
              SegmentedButton<String>(
                key: const ValueKey('idioma-documento'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'es', label: Text(t.documentoEspanol, key: const ValueKey('idioma-documento-es'))),
                  ButtonSegment(value: 'en', label: Text(t.documentoIngles, key: const ValueKey('idioma-documento-en'))),
                ],
                selected: {_idioma},
                onSelectionChanged: (s) => _cambiar(s.first),
              ),
            ]),
          ),
          Expanded(
            child: FutureBuilder<Uint8List>(
              future: _bytes,
              builder: (context, s) => switch (s) {
                AsyncSnapshot(hasError: true) => Center(
                    child: Padding(padding: const EdgeInsets.all(24), child: Text(t.pdfNoGenerado, textAlign: TextAlign.center)),
                  ),
                AsyncSnapshot(:final data?) when s.connectionState == ConnectionState.done => salida.vista(data),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FutureBuilder<Uint8List>(
            future: _bytes,
            builder: (context, s) => FilledButton.icon(
              key: const ValueKey('compartir-desde-vista'),
              // Abre el menú nativo de compartir; WhatsApp es una de sus opciones.
              onPressed: s.connectionState == ConnectionState.done && s.hasData
                  ? () => salida.compartir(s.data!, widget.nombreArchivo)
                  : null,
              icon: const Icon(Icons.share_outlined),
              label: Text(t.compartirWhatsappOtra),
            ),
          ),
        ),
      ),
    );
  }
}
