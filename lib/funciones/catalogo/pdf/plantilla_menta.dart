part of 'catalogo_pdf.dart';

/// Plantilla 1, Editorial Menta: limpia y moderna. Portada con un gran bloque
/// Menta y el logo; páginas en Blanco humo con tarjetas blancas de 2 columnas.
class _Menta {
  const _Menta(this.d);
  final _Datos d;

  void agregar(pw.Document doc) {
    doc.addPage(pw.Page(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: pw.Container(color: _fondo)),
      ),
      build: (c) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Container(height: 330, color: _terciario, alignment: pw.Alignment.center, child: d.logoNegocio(128)),
        pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(52, 44, 52, 0),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(d.negocio.nombre, style: d.estilo(13, fuente: d.fuentes.semi, espaciado: 1)),
            pw.SizedBox(height: 12),
            pw.Text(d.titulo, style: d.estilo(34, fuente: d.fuentes.bold)),
            pw.SizedBox(height: 20),
            pw.Container(width: 64, height: 4, color: _terciario),
            pw.SizedBox(height: 20),
            if (d.negocio.rubro.isNotEmpty) pw.Text(d.negocio.rubro, style: d.estilo(11)),
            if (d.vigencia != null) ...[pw.SizedBox(height: 4), pw.Text(d.vigencia!, style: d.estilo(10))],
          ]),
        ),
        pw.Spacer(),
        pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(52, 0, 52, 28),
          child: d.pie(c, texto: _primario, linea: _terciario),
        ),
      ]),
    ));
    doc.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 26),
        buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: pw.Container(color: _fondo)),
      ),
      header: (_) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 16),
        padding: const pw.EdgeInsets.only(bottom: 6),
        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _terciario, width: 1.5))),
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(d.negocio.nombre, style: d.estilo(9, fuente: d.fuentes.semi))),
          pw.Text(d.titulo, style: d.estilo(9)),
        ]),
      ),
      footer: (c) => d.pie(c, texto: _primario, linea: _terciario),
      build: (_) => [...d.productos(() => d.cuadricula(_tarjeta)), ...d.portafolio(acento: _terciario)],
    ));
  }

  pw.Widget _tarjeta(FichaCatalogo f) => pw.Container(
        decoration: pw.BoxDecoration(color: _superficie, borderRadius: pw.BorderRadius.circular(12)),
        padding: const pw.EdgeInsets.all(8),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.ClipRRect(
            horizontalRadius: 8,
            verticalRadius: 8,
            child: d.foto(f, alto: 132, fondo: _terciario, icono: _primario),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(4, 10, 4, 4),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: pw.BoxDecoration(color: _terciario, borderRadius: pw.BorderRadius.circular(6)),
                child: pw.Text(f.categoria, style: d.estilo(7, fuente: d.fuentes.semi), maxLines: 1),
              ),
              pw.SizedBox(height: 6),
              pw.Text(f.nombre, style: d.estilo(12, fuente: d.fuentes.bold), maxLines: 2),
              if (f.descripcion.isNotEmpty) ...[
                pw.SizedBox(height: 4),
                pw.Text(f.descripcion, style: d.estilo(8.5), maxLines: 3),
              ],
              if (f.precio != null) ...[
                pw.SizedBox(height: 8),
                pw.Text(f.precio!, style: d.estilo(14, fuente: d.fuentes.bold)),
              ],
            ]),
          ),
        ]),
      );
}
