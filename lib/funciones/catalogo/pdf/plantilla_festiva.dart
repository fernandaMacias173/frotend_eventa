part of 'catalogo_pdf.dart';

/// Plantilla 3, Festiva Coral: cálida y vibrante, para pastelería y fiestas.
/// Confeti de círculos Coral, Ámbar y Lila sobre Blanco humo; tarjetas con
/// franja Coral y precio en pastilla Coral (texto Azul noche, DERCAS 19.3).
class _Festiva {
  const _Festiva(this.d);
  final _Datos d;

  pw.Widget _circulo(double x, double y, double tam, PdfColor color) => pw.Positioned(
        left: x,
        top: y,
        child: pw.Container(width: tam, height: tam, decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle)),
      );

  void agregar(pw.Document doc) {
    doc.addPage(pw.Page(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(52, 0, 52, 28),
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Stack(fit: pw.StackFit.expand, overflow: pw.Overflow.clip, children: [
            pw.Container(color: _fondo),
            _circulo(380, -90, 300, _coral),
            _circulo(330, 190, 46, _ambar),
            _circulo(-70, 560, 200, _ambar),
            _circulo(150, 640, 18, _coral),
            _circulo(470, 470, 26, _secundario),
            _circulo(90, 90, 14, _secundario),
          ]),
        ),
      ),
      build: (c) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.SizedBox(height: 150),
        d.logoNegocio(116, borde: _coral),
        pw.SizedBox(height: 28),
        pw.Text(d.titulo, style: d.estilo(32, fuente: d.fuentes.bold)),
        pw.SizedBox(height: 10),
        pw.Text(d.negocio.nombre, style: d.estilo(14, fuente: d.fuentes.semi)),
        pw.SizedBox(height: 16),
        pw.Row(children: [
          for (final color in [_coral, _ambar, _secundario])
            pw.Container(
              width: 10,
              height: 10,
              margin: const pw.EdgeInsets.only(right: 6),
              decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle),
            ),
        ]),
        if (d.vigencia != null) ...[pw.SizedBox(height: 16), pw.Text(d.vigencia!, style: d.estilo(10))],
        pw.Spacer(),
        d.pie(c, texto: _primario, linea: _coral),
      ]),
    ));
    doc.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 34, 36, 26),
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Stack(fit: pw.StackFit.expand, overflow: pw.Overflow.clip, children: [
            pw.Container(color: _fondo),
            // En las esquinas, fuera del encabezado y del pie.
            _circulo(552, -44, 72, _coral),
            _circulo(-42, 808, 56, _ambar),
          ]),
        ),
      ),
      header: (_) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 16),
        child: pw.Row(children: [
          pw.Container(
            width: 6,
            height: 20,
            decoration: pw.BoxDecoration(color: _coral, borderRadius: pw.BorderRadius.circular(3)),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Text(d.titulo, style: d.estilo(12, fuente: d.fuentes.bold))),
          pw.Text(d.negocio.nombre, style: d.estilo(9)),
        ]),
      ),
      footer: (c) => d.pie(c, texto: _primario, linea: _coral),
      build: (_) => [...d.productos(() => d.cuadricula(_tarjeta, separacion: 16)), ...d.portafolio(acento: _coral)],
    ));
  }

  pw.Widget _tarjeta(FichaCatalogo f) => pw.ClipRRect(
        horizontalRadius: 16,
        verticalRadius: 16,
        child: pw.Container(
          color: _superficie,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
            pw.Container(height: 6, color: _coral),
            pw.Padding(
              padding: const pw.EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: pw.ClipRRect(
                horizontalRadius: 10,
                verticalRadius: 10,
                child: d.foto(f, alto: 128, fondo: _fondo, icono: _coral),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: pw.BoxDecoration(color: _ambar, borderRadius: pw.BorderRadius.circular(6)),
                  child: pw.Text(f.categoria, style: d.estilo(7, fuente: d.fuentes.semi), maxLines: 1),
                ),
                pw.SizedBox(height: 6),
                pw.Text(f.nombre, style: d.estilo(12, fuente: d.fuentes.bold), maxLines: 2),
                if (f.descripcion.isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(f.descripcion, style: d.estilo(8.5), maxLines: 3),
                ],
                if (f.precio != null) ...[
                  pw.SizedBox(height: 10),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: pw.BoxDecoration(color: _coral, borderRadius: pw.BorderRadius.circular(12)),
                    child: pw.Text(f.precio!, style: d.estilo(12, fuente: d.fuentes.bold)),
                  ),
                ],
              ]),
            ),
          ]),
        ),
      );
}
