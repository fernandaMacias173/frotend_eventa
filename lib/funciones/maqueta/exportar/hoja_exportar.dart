// Hoja "Exportar" de la Maqueta (DERCAS 12.7, v2.37): imagen para WhatsApp
// o plano en PDF A4 con medidas opcionales del espacio.

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../logica/maqueta/ficha_maqueta.dart';

typedef PedidoExportacion = ({bool pdf, MedidasEspacio medidas});

Future<PedidoExportacion?> pedirExportacion(BuildContext context) => showModalBottomSheet<PedidoExportacion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _HojaExportar(),
    );

class _HojaExportar extends StatefulWidget {
  const _HojaExportar();
  @override
  State<_HojaExportar> createState() => _HojaExportarState();
}

class _HojaExportarState extends State<_HojaExportar> {
  final _ancho = TextEditingController();
  final _fondo = TextEditingController();
  bool _pdf = false;
  String? _error;

  @override
  void dispose() {
    _ancho.dispose();
    _fondo.dispose();
    super.dispose();
  }

  void _generarPdf() {
    try {
      final medidas = MedidasEspacio(
        anchoCm: MedidasEspacio.leerMetros(_ancho.text),
        fondoCm: MedidasEspacio.leerMetros(_fondo.text),
      );
      Navigator.pop(context, (pdf: true, medidas: medidas));
    } on FormatException {
      setState(() => _error = context.textos.exportarMedidaInvalida);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    Widget campo(Key key, TextEditingController c, String etiqueta) => Expanded(
          child: TextField(
            key: key,
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: etiqueta, suffixText: 'm'),
            onChanged: (_) => setState(() => _error = null),
          ),
        );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(
            key: const ValueKey('hoja-exportar'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.exportarTitulo, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ListTile(
                key: const ValueKey('exportar-jpeg'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.image_outlined),
                title: Text(t.exportarJpeg),
                subtitle: Text(t.exportarJpegAyuda),
                onTap: () => Navigator.pop(context, (pdf: false, medidas: const MedidasEspacio())),
              ),
              ListTile(
                key: const ValueKey('exportar-pdf'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: Text(t.exportarPdf),
                subtitle: Text(t.exportarPdfAyuda),
                selected: _pdf,
                onTap: () => setState(() => _pdf = true),
              ),
              if (_pdf) ...[
                Text(t.exportarMedidasAyuda, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Row(children: [
                  campo(const ValueKey('medida-ancho'), _ancho, t.exportarAncho),
                  const SizedBox(width: 12),
                  campo(const ValueKey('medida-fondo'), _fondo, t.exportarFondo),
                ]),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _error!,
                      key: const ValueKey('medida-error'),
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('exportar-pdf-generar'),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(t.exportarGenerarPdf),
                  onPressed: _generarPdf,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
