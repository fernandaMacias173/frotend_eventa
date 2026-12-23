part of 'catalogo_pdf.dart';

/// Plantilla 4, Temporada y Festividades (v2.15): portada con una franja
/// Azul noche y motivos de la festividad activa (copos, corazones o flores,
/// DERCAS 19.5) en Lila, Menta y Blanco; páginas en Blanco humo con tarjetas
/// blancas de 2 columnas. Solo la paleta base: Coral y Ámbar no se usan.
/// Bordes y espacios con las medidas uniformes de [Medidas].
class _Temporada {
  const _Temporada(this.d);
  final _Datos d;

  String get _etiqueta => d.temporada?.nombreTraducido(textosActuales) ?? textosActuales.docTemporadaDefecto;
  String get _saludo => d.temporada?.saludoTraducido(textosActuales) ?? textosActuales.docSaludoDefecto;

  pw.Widget _motivo(double x, double y, double tam, PdfColor color) => pw.Positioned(
        left: x,
        top: y,
        child: pw.SvgImage(svg: _Marcadores.motivo(d.temporada), width: tam, height: tam, colorFilter: color),
      );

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
              decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _secundario, width: 1.5))),
              child: pw.Row(children: [
                pw.SvgImage(svg: _Marcadores.motivo(d.temporada), width: 12, height: 12, colorFilter: _secundario),
                pw.SizedBox(width: 6),
                pw.Expanded(child: pw.Text(d.negocio.nombre, style: d.estilo(9, fuente: d.fuentes.semi))),
                pw.Text(d.titulo, style: d.estilo(9)),
              ]),
            ),
      footer: (c) => d.pie(c, texto: _primario, linea: _secundario),
      build: (_) => [
        // Franja Azul noche con motivos de la festividad (19.5); texto Blanco.
        d.encabezado(
          fondo: pw.ClipRRect(
            horizontalRadius: Medidas.radioTarjeta,
            verticalRadius: Medidas.radioTarjeta,
            child: pw.Stack(fit: pw.StackFit.expand, overflow: pw.Overflow.clip, children: [
              pw.Container(color: _primario),
              _motivo(440, 14, 46, _secundario),
              _motivo(488, 84, 20, _terciario),
              _motivo(392, 96, 14, _superficie),
              _motivo(340, 12, 12, _terciario),
            ]),
          ),
          texto: _superficie,
          acento: _secundario,
          bordeLogo: _secundario,
          etiqueta: pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: Medidas.espacioS, vertical: 2),
            decoration: pw.BoxDecoration(color: _terciario, borderRadius: pw.BorderRadius.circular(Medidas.radioChip)),
            child: pw.Text('$_etiqueta  ·  $_saludo', style: d.estilo(7.5, fuente: d.fuentes.semi, espaciado: 0.5)),
          ),
        ),
        ...d.productos(() => d.cuadricula(_tarjeta)),
        ...d.portafolio(acento: _secundario),
      ],
    ));
  }

  pw.Widget _tarjeta(FichaCatalogo f) => d.tarjeta(
        f,
        fondo: _superficie,
        chip: _secundario,
        fondoMarcador: _secundario,
        iconoMarcador: _primario,
      );
}
