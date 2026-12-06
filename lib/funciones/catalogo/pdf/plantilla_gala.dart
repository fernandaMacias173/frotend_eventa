part of 'catalogo_pdf.dart';

/// Plantilla 2, Gala Nocturna: elegante, para bodas y eventos formales.
/// Portada en Azul noche con doble marco fino Lila; páginas blancas con
/// encabezados de categoría oscuros y una fila por producto.
class _Gala {
  const _Gala(this.d);
  final _Datos d;

  pw.Widget _marco(double margen, double grosor, PdfColor color) => pw.Container(
        margin: pw.EdgeInsets.all(margen),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: color, width: grosor)),
      );

  void agregar(pw.Document doc) {
    doc.addPage(pw.Page(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(56, 0, 56, 40),
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Stack(fit: pw.StackFit.expand, children: [
            pw.Container(color: _primario),
            _marco(20, 0.8, _secundario),
            _marco(26, 0.3, _secundario),
          ]),
        ),
      ),
      // Sobre Azul noche el texto siempre es blanco (DERCAS 19.3).
      build: (c) => pw.Column(children: [
        pw.Spacer(flex: 3),
        d.logoNegocio(112),
        pw.SizedBox(height: 34),
        pw.Text(d.negocio.nombre, textAlign: pw.TextAlign.center, style: d.estilo(12, color: _superficie, fuente: d.fuentes.semi, espaciado: 4)),
        pw.SizedBox(height: 16),
        pw.Container(width: 44, height: 0.8, color: _secundario),
        pw.SizedBox(height: 16),
        pw.Text(d.titulo, textAlign: pw.TextAlign.center, style: d.estilo(30, color: _superficie, fuente: d.fuentes.bold)),
        if (d.vigencia != null) ...[
          pw.SizedBox(height: 18),
          pw.Text(d.vigencia!, style: d.estilo(9, color: _superficie, espaciado: 1)),
        ],
        pw.Spacer(flex: 4),
        d.pie(c, texto: _superficie, linea: _secundario),
      ]),
    ));
    doc.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(44, 40, 44, 34),
        buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: _marco(20, 0.5, _primario)),
      ),
      header: (_) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 8),
        padding: const pw.EdgeInsets.only(bottom: 6),
        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _secundario, width: 0.5))),
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(d.negocio.nombre, style: d.estilo(9, fuente: d.fuentes.semi, espaciado: 2))),
          pw.Text(d.titulo, style: d.estilo(9)),
        ]),
      ),
      footer: (c) => d.pie(c, texto: _primario, linea: _secundario),
      build: (_) => [...d.productos(_contenido), ...d.portafolio(acento: _secundario, borde: _secundario)],
    ));
  }

  List<pw.Widget> _contenido() {
    final r = <pw.Widget>[];
    String? categoria;
    for (final f in d.fichas) {
      if (f.categoria != categoria) {
        categoria = f.categoria;
        r.add(_encabezado(f.categoria));
      }
      r.add(_fila(f));
    }
    return r;
  }

  pw.Widget _encabezado(String categoria) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 14, bottom: 4),
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        color: _primario,
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(categoria, style: d.estilo(11, color: _superficie, fuente: d.fuentes.bold, espaciado: 2))),
          pw.Container(width: 30, height: 0.8, color: _secundario),
        ]),
      );

  pw.Widget _fila(FichaCatalogo f) => pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 10),
        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _secundario, width: 0.5))),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Container(
            width: 80,
            padding: const pw.EdgeInsets.all(2),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: _secundario, width: 0.6)),
            child: d.foto(f, alto: 74, fondo: _primario, icono: _superficie, conTexto: false),
          ),
          pw.SizedBox(width: 16),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(f.nombre, style: d.estilo(13, fuente: d.fuentes.bold)),
              if (f.descripcion.isNotEmpty) ...[
                pw.SizedBox(height: 5),
                pw.Text(f.descripcion, style: d.estilo(9), maxLines: 3),
              ],
            ]),
          ),
          if (f.precio != null) ...[
            pw.SizedBox(width: 12),
            pw.Text(f.precio!, style: d.estilo(12, fuente: d.fuentes.semi)),
          ],
        ]),
      );
}
