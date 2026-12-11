part of 'catalogo_pdf.dart';

/// Plantilla 1, Editorial Menta: limpia y moderna. Encabezado con un bloque
/// Menta y el logo en la primera hoja; tarjetas blancas compactas de 2
/// columnas sobre Blanco humo (v2.26).
class _Menta {
  const _Menta(this.d);
  final _Datos d;

  void agregar(pw.Document doc) {
    doc.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 30, 36, 24),
        buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: pw.Container(color: _fondo)),
      ),
      header: (c) => c.pageNumber == 1
          ? pw.SizedBox()
          : pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 12),
              padding: const pw.EdgeInsets.only(bottom: 5),
              decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _terciario, width: 1.5))),
              child: pw.Row(children: [
                pw.Expanded(child: pw.Text(d.negocio.nombre, style: d.estilo(9, fuente: d.fuentes.semi))),
                pw.Text(d.titulo, style: d.estilo(9)),
              ]),
            ),
      footer: (c) => d.pie(c, texto: _primario, linea: _terciario),
      build: (_) => [
        d.encabezado(
          fondo: pw.Container(
            decoration: pw.BoxDecoration(color: _terciario, borderRadius: pw.BorderRadius.circular(Medidas.radioTarjeta)),
          ),
          texto: _primario,
          acento: _superficie,
        ),
        ...d.productos(() => d.cuadricula(_tarjeta)),
        ...d.portafolio(acento: _terciario),
      ],
    ));
  }

  pw.Widget _tarjeta(FichaCatalogo f) => d.tarjeta(
        f,
        fondo: _superficie,
        chip: _terciario,
        fondoMarcador: _terciario,
        iconoMarcador: _primario,
      );
}
