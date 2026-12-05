part of 'catalogo_pdf.dart';

/// Plantilla 4, Temporada y Festividades (v2.15): portada con una franja
/// Azul noche y motivos de la festividad activa (copos, corazones o flores,
/// DERCAS 19.5) en Lila, Menta y Blanco; páginas en Blanco humo con tarjetas
/// blancas de 2 columnas. Solo la paleta base: Coral y Ámbar no se usan.
/// Bordes y espacios con las medidas uniformes de [Medidas].
class _Temporada {
  const _Temporada(this.d);
  final _Datos d;

  static const _franja = 340.0;

  String get _etiqueta => d.temporada?.nombre ?? 'Temporada de celebraciones';
  String get _saludo => d.temporada?.saludo ?? '¡Celebremos juntos!';

  pw.Widget _motivo(double x, double y, double tam, PdfColor color) => pw.Positioned(
        left: x,
        top: y,
        child: pw.SvgImage(svg: _Marcadores.motivo(d.temporada), width: tam, height: tam, colorFilter: color),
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
            pw.Positioned(left: 0, right: 0, top: 0, child: pw.Container(height: _franja, color: _primario)),
            // Motivos dispersos sobre la franja (decorativos, sin texto).
            _motivo(430, 30, 64, _secundario),
            _motivo(500, 140, 26, _terciario),
            _motivo(40, 40, 22, _superficie),
            _motivo(330, 240, 18, _superficie),
            _motivo(470, 260, 40, _terciario),
            _motivo(90, 270, 14, _secundario),
            // Y unos pocos, suaves, sobre el Blanco humo.
            _motivo(470, 600, 34, _secundario),
            _motivo(510, 690, 16, _terciario),
          ]),
        ),
      ),
      build: (c) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        // Todo lo que va sobre la franja Azul noche cabe en su alto.
        pw.SizedBox(
          height: _franja,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.SizedBox(height: 56),
            d.logoNegocio(104, borde: _secundario),
            pw.SizedBox(height: Medidas.espacioL),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: Medidas.espacioS + 2, vertical: Medidas.espacioXs),
              decoration: pw.BoxDecoration(color: _terciario, borderRadius: pw.BorderRadius.circular(Medidas.radioChip)),
              child: pw.Text(_etiqueta, style: d.estilo(9, fuente: d.fuentes.semi, espaciado: 1)),
            ),
            pw.SizedBox(height: Medidas.espacioS),
            // Sobre Azul noche el texto siempre es Blanco (DERCAS 19.3).
            pw.Text(d.titulo, style: d.estilo(26, color: _superficie, fuente: d.fuentes.bold), maxLines: 2),
          ]),
        ),
        pw.SizedBox(height: Medidas.espacioL),
        pw.Text(_saludo, style: d.estilo(18, fuente: d.fuentes.bold)),
        pw.SizedBox(height: Medidas.espacioS),
        pw.Text(d.negocio.nombre, style: d.estilo(13, fuente: d.fuentes.semi)),
        if (d.negocio.rubro.isNotEmpty) ...[
          pw.SizedBox(height: Medidas.espacioXs),
          pw.Text(d.negocio.rubro, style: d.estilo(10)),
        ],
        pw.SizedBox(height: Medidas.espacioM),
        pw.Container(width: 64, height: 4, color: _secundario),
        if (d.vigencia != null) ...[pw.SizedBox(height: Medidas.espacioM), pw.Text(d.vigencia!, style: d.estilo(10))],
        pw.Spacer(),
        d.pie(c, texto: _primario, linea: _secundario),
      ]),
    ));
    doc.addPage(pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 26),
        buildBackground: (_) => pw.FullPage(ignoreMargins: true, child: pw.Container(color: _fondo)),
      ),
      header: (_) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: Medidas.espacioM),
        padding: const pw.EdgeInsets.only(bottom: 6),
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
        ...d.productos(() => d.cuadricula(_tarjeta, separacion: Medidas.espacioM)),
        ...d.portafolio(acento: _secundario),
      ],
    ));
  }

  pw.Widget _tarjeta(FichaCatalogo f) => pw.Container(
        decoration: pw.BoxDecoration(color: _superficie, borderRadius: pw.BorderRadius.circular(Medidas.radioControl)),
        padding: const pw.EdgeInsets.all(Medidas.espacioS),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.ClipRRect(
            horizontalRadius: Medidas.espacioS,
            verticalRadius: Medidas.espacioS,
            child: d.foto(f, alto: 132, fondo: _secundario, icono: _primario),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(Medidas.espacioXs, Medidas.espacioS, Medidas.espacioXs, Medidas.espacioXs),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Row(children: [
                pw.SvgImage(svg: _Marcadores.motivo(d.temporada), width: 9, height: 9, colorFilter: _terciario),
                pw.SizedBox(width: Medidas.espacioXs),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: pw.BoxDecoration(color: _secundario, borderRadius: pw.BorderRadius.circular(Medidas.radioChip)),
                  child: pw.Text(f.categoria, style: d.estilo(7, fuente: d.fuentes.semi), maxLines: 1),
                ),
              ]),
              pw.SizedBox(height: 6),
              pw.Text(f.nombre, style: d.estilo(12, fuente: d.fuentes.bold), maxLines: 2),
              if (f.descripcion.isNotEmpty) ...[
                pw.SizedBox(height: Medidas.espacioXs),
                pw.Text(f.descripcion, style: d.estilo(8.5), maxLines: 3),
              ],
              if (f.precio != null) ...[
                pw.SizedBox(height: Medidas.espacioS),
                pw.Text(f.precio!, style: d.estilo(14, fuente: d.fuentes.bold)),
              ],
            ]),
          ),
        ]),
      );
}
