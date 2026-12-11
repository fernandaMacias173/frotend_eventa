part of 'catalogo_pdf.dart';

/// Plantilla 2, Gala Nocturna: elegante, para bodas y eventos formales.
/// Encabezado Azul noche con marco fino Lila; tarjetas blancas con borde
/// Lila en 2 columnas, agrupadas bajo barras oscuras por categoría (v2.26).
class _Gala {
  const _Gala(this.d);
  final _Datos d;

  pw.Widget _marco(double margen, double grosor, PdfColor color) => pw.Container(
        margin: pw.EdgeInsets.all(margen),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: color, width: grosor)),
      );

  void agregar(pw.Document doc) {
    doc.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 30),
        buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: _marco(18, 0.5, _primario)),
      ),
      header: (c) => c.pageNumber == 1
          ? pw.SizedBox()
          : pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 8),
              padding: const pw.EdgeInsets.only(bottom: 5),
              decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _secundario, width: 0.5))),
              child: pw.Row(children: [
                pw.Expanded(child: pw.Text(d.negocio.nombre, style: d.estilo(9, fuente: d.fuentes.semi, espaciado: 2))),
                pw.Text(d.titulo, style: d.estilo(9)),
              ]),
            ),
      footer: (c) => d.pie(c, texto: _primario, linea: _secundario),
      build: (_) => [
        // Sobre Azul noche el texto siempre es blanco (DERCAS 19.3).
        d.encabezado(
          fondo: pw.Stack(fit: pw.StackFit.expand, children: [
            pw.Container(color: _primario),
            _marco(6, 0.6, _secundario),
          ]),
          texto: _superficie,
          acento: _secundario,
          bordeLogo: _secundario,
        ),
        ...d.productos(_contenido),
        ...d.portafolio(acento: _secundario, borde: _secundario),
      ],
    ));
  }

  /// Barra de categoría y, debajo, sus productos en 2 columnas.
  List<pw.Widget> _contenido() {
    final r = <pw.Widget>[];
    final grupos = <String, List<FichaCatalogo>>{};
    for (final f in d.fichas) {
      (grupos[f.categoria] ??= []).add(f);
    }
    for (final MapEntry(key: categoria, value: lista) in grupos.entries) {
      final filas = d.cuadricula(_tarjeta, lista: lista);
      // La barra va pegada a su primera fila: nunca queda sola al pie de una hoja.
      r
        ..add(pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [_encabezado(categoria), filas.first]))
        ..addAll(filas.skip(1));
    }
    return r;
  }

  pw.Widget _encabezado(String categoria) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 2, bottom: 8),
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        color: _primario,
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(categoria, style: d.estilo(10.5, color: _superficie, fuente: d.fuentes.bold, espaciado: 2))),
          pw.Container(width: 30, height: 0.8, color: _secundario),
        ]),
      );

  pw.Widget _tarjeta(FichaCatalogo f) => d.tarjeta(
        f,
        fondo: _superficie,
        borde: _secundario,
        chip: _secundario,
        fondoMarcador: _primario,
        iconoMarcador: _superficie,
        radio: 4,
      );
}
