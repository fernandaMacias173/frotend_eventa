part of 'catalogo_pdf.dart';

/// Plantilla 3, Festiva Coral: cálida y vibrante, para pastelería y fiestas (v2.26: compacta).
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
    doc.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 30, 36, 24),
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
      header: (c) => c.pageNumber == 1
          ? pw.SizedBox()
          : pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 12),
              child: pw.Row(children: [
                pw.Container(
                  width: 6,
                  height: 18,
                  decoration: pw.BoxDecoration(color: _coral, borderRadius: pw.BorderRadius.circular(3)),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(child: pw.Text(d.titulo, style: d.estilo(11, fuente: d.fuentes.bold))),
                pw.Text(d.negocio.nombre, style: d.estilo(9)),
              ]),
            ),
      footer: (c) => d.pie(c, texto: _primario, linea: _coral),
      build: (_) => [
        // Confeti Coral, Ámbar y Lila sobre una franja blanca; texto Azul noche.
        d.encabezado(
          fondo: pw.ClipRRect(
            horizontalRadius: Medidas.radioTarjeta,
            verticalRadius: Medidas.radioTarjeta,
            child: pw.Stack(fit: pw.StackFit.expand, overflow: pw.Overflow.clip, children: [
              pw.Container(color: _superficie),
              _circulo(400, -70, 170, _coral),
              _circulo(370, 92, 26, _ambar),
              _circulo(300, 14, 12, _secundario),
              _circulo(470, 104, 16, _secundario),
            ]),
          ),
          texto: _primario,
          acento: _coral,
          bordeLogo: _coral,
        ),
        ...d.productos(() => d.cuadricula(_tarjeta)),
        ...d.portafolio(acento: _coral),
      ],
    ));
  }

  pw.Widget _tarjeta(FichaCatalogo f) => d.tarjeta(
        f,
        fondo: _superficie,
        franja: _coral,
        chip: _ambar,
        pildora: _coral,
        fondoMarcador: _fondo,
        iconoMarcador: _coral,
        radio: Medidas.radioTarjeta,
      );
}
