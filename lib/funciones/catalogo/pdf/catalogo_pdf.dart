import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show Color;
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/tema/colores.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/textos_app.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../logica/apariencia.dart' show Temporada;
import '../../../logica/catalogo.dart' show iniciales;
import '../../../logica/catalogo_pdf.dart';
import '../../apariencia/widgets/textos_apariencia.dart';

part 'marcadores_pdf.dart';
part 'plantilla_festiva.dart';
part 'plantilla_gala.dart';
part 'plantilla_menta.dart';
part 'plantilla_temporada.dart';

/// Paleta oficial para el PDF (DERCAS 19.3). Coral y Ámbar solo como acento
/// decorativo de la plantilla Festiva (excepción v2.13).
PdfColor _c(Color c) => PdfColor.fromInt(c.toARGB32());
final _primario = _c(ColoresEventa.primario);
final _secundario = _c(ColoresEventa.secundario);
final _terciario = _c(ColoresEventa.terciario);
final _fondo = _c(ColoresEventa.fondo);
final _superficie = _c(ColoresEventa.superficie);
final _coral = _c(ColoresEventa.coral);
final _ambar = _c(ColoresEventa.ambar);

class _Fuentes {
  const _Fuentes(this.regular, this.semi, this.bold);
  final pw.Font regular;
  final pw.Font semi;
  final pw.Font bold;
}

/// Lo que comparten las cuatro plantillas.
class _Datos {
  _Datos({
    this.trabajos = const [],
    this.fotosTrabajos = const {},
    this.temporada,
    required this.negocio,
    required this.titulo,
    required this.fichas,
    required this.vigencia,
    required this.fuentes,
    required this.logo,
    required this.fotos,
  });

  final Negocio negocio;
  final String titulo;
  final List<FichaCatalogo> fichas;
  final String? vigencia;
  final _Fuentes fuentes;
  final pw.ImageProvider? logo;
  final Map<String, pw.ImageProvider> fotos;

  /// v2.15: trabajos del Portafolio (vacío si no se incluyen).
  final List<TrabajoPdf> trabajos;
  final Map<String, pw.ImageProvider> fotosTrabajos;
  final Temporada? temporada;

  /// Sin productos ni trabajos que mostrar.
  bool get vacio => fichas.isEmpty && trabajos.isEmpty;

  String get contacto => [
        negocio.nombre,
        if (negocio.telefono.isNotEmpty) 'WhatsApp ${negocio.telefono}',
      ].join('  ·  ');

  pw.TextStyle estilo(double tam, {PdfColor? color, pw.Font? fuente, double espaciado = 0}) =>
      pw.TextStyle(fontSize: tam, color: color ?? _primario, font: fuente ?? fuentes.regular, letterSpacing: espaciado);

  /// Pie de todas las hojas: negocio, WhatsApp, número de página y, muy
  /// discreta, la firma "Creado con EventaFlex" (texto, nunca el logo).
  pw.Widget pie(pw.Context c, {required PdfColor texto, required PdfColor linea}) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 12),
        padding: const pw.EdgeInsets.only(top: 6),
        decoration: pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: linea, width: 0.6))),
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(contacto, style: estilo(8, color: texto))),
          pw.Opacity(
            opacity: 0.5,
            child: pw.Text(CatalogoPdfReglas.firma, style: estilo(6.5, color: texto)),
          ),
          pw.SizedBox(width: 12),
          pw.Text(textosActuales.docPagina('${c.pageNumber}', '${c.pagesCount}'), style: estilo(8, color: texto)),
        ]),
      );

  /// Logo del negocio en un círculo blanco; sin logo, sus iniciales.
  /// Nunca el logo de EventaFlex (marca blanca, DERCAS 12.3).
  pw.Widget logoNegocio(double tam, {PdfColor? borde}) => pw.Container(
        width: tam,
        height: tam,
        padding: pw.EdgeInsets.all(tam * 0.14),
        alignment: pw.Alignment.center,
        decoration: pw.BoxDecoration(
          color: _superficie,
          shape: pw.BoxShape.circle,
          border: borde == null ? null : pw.Border.all(color: borde, width: 3),
        ),
        child: logo != null
            ? pw.Image(logo!, fit: pw.BoxFit.contain)
            : pw.Text(iniciales(negocio.nombre), style: estilo(tam * 0.3, fuente: fuentes.bold)),
      );

  /// Foto del producto o un marcador con el ícono de su categoría.
  pw.Widget foto(FichaCatalogo f, {required double alto, required PdfColor fondo, required PdfColor icono, bool conTexto = true}) {
    final img = fotos[f.id];
    if (img != null) {
      final extras = [
        for (var n = 1; n <= f.fotosExtra.length; n++) ?fotos[FichaCatalogo.claveExtra(f.id, n)],
      ];
      if (extras.isNotEmpty) return collage([img, ...extras], alto: alto);
      return pw.SizedBox(height: alto, width: double.infinity, child: pw.Image(img, fit: pw.BoxFit.cover));
    }
    final tamIcono = alto * (conTexto ? 0.28 : 0.42);
    return pw.Container(
      height: alto,
      color: fondo,
      alignment: pw.Alignment.center,
      child: pw.Column(mainAxisSize: pw.MainAxisSize.min, children: [
        pw.SvgImage(svg: _Marcadores.svg(f.marcador), width: tamIcono, height: tamIcono, colorFilter: icono),
        if (conTexto) ...[
          pw.SizedBox(height: 6),
          pw.Text(f.categoria, style: estilo(8, color: icono, fuente: fuentes.semi), maxLines: 1),
        ],
      ]),
    );
  }

  /// Collage de un Combo (v2.26), igual que en la app: 2 fotos lado a lado;
  /// 3 con una grande a la izquierda y dos apiladas a la derecha.
  pw.Widget collage(List<pw.ImageProvider> imgs, {required double alto}) {
    const sep = 2.0;
    pw.Widget img(pw.ImageProvider i, double h) =>
        pw.SizedBox(height: h, width: double.infinity, child: pw.Image(i, fit: pw.BoxFit.cover));
    final mitad = (alto - sep) / 2;
    return pw.SizedBox(
      height: alto,
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(child: img(imgs[0], alto)),
        pw.SizedBox(width: sep),
        pw.Expanded(
          child: imgs.length == 2
              ? img(imgs[1], alto)
              : pw.Column(children: [img(imgs[1], mitad), pw.SizedBox(height: sep), img(imgs[2], mitad)]),
        ),
      ]),
    );
  }

  // ------------------------------------------------ Diseño compacto (v2.26)
  // Tarjetas de alto fijo en 2 columnas: 3 filas (6 productos) por hoja,
  // también en la primera, que además lleva el encabezado del negocio. Cada fila es
  // un bloque indivisible: nunca queda una tarjeta cortada entre dos hojas.

  static const altoFoto = 112.0;
  static const altoTexto = 92.0;
  static const altoEncabezado = 104.0;

  /// Tarjeta compacta: foto (o collage del Combo) a todo el ancho arriba y,
  /// debajo, nombre en negrita, categoría discreta, descripción de 2 líneas
  /// y el precio destacado.
  pw.Widget tarjeta(
    FichaCatalogo f, {
    required PdfColor fondo,
    required PdfColor chip,
    required PdfColor fondoMarcador,
    required PdfColor iconoMarcador,
    PdfColor? borde,
    PdfColor? pildora,
    PdfColor? franja,
    double radio = Medidas.radioControl,
  }) {
    final cuerpo = pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
      if (franja != null) pw.Container(height: 4, color: franja),
      // La franja sale del alto de la foto: todas las tarjetas miden lo mismo.
      foto(f, alto: altoFoto - (franja == null ? 0 : 4), fondo: fondoMarcador, icono: iconoMarcador),
      pw.Container(
        height: altoTexto,
        padding: const pw.EdgeInsets.fromLTRB(10, 7, 10, 8),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(f.nombre, style: estilo(11.5, fuente: fuentes.bold), maxLines: 2),
          pw.SizedBox(height: 4),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
            decoration: pw.BoxDecoration(color: chip, borderRadius: pw.BorderRadius.circular(5)),
            child: pw.Text(f.categoria.toUpperCase(), style: estilo(6.5, fuente: fuentes.semi, espaciado: 0.6), maxLines: 1),
          ),
          if (f.descripcion.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(f.descripcion, style: estilo(8), maxLines: 2),
          ],
          pw.Spacer(),
          if (f.precio != null)
            pildora == null
                ? pw.Text(f.precio!, style: estilo(13.5, fuente: fuentes.bold))
                : pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: pw.BoxDecoration(color: pildora, borderRadius: pw.BorderRadius.circular(10)),
                    child: pw.Text(f.precio!, style: estilo(12, fuente: fuentes.bold)),
                  ),
        ]),
      ),
    ]);
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: fondo,
        borderRadius: pw.BorderRadius.circular(radio),
        border: borde == null ? null : pw.Border.all(color: borde, width: 0.6),
      ),
      child: pw.ClipRRect(horizontalRadius: radio, verticalRadius: radio, child: cuerpo),
    );
  }

  /// Encabezado del negocio en la primera hoja (la portada compacta, 12.3):
  /// logo, nombre, título y vigencia en una franja, sin hoja aparte.
  pw.Widget encabezado({
    required pw.Widget fondo,
    required PdfColor texto,
    required PdfColor acento,
    PdfColor? bordeLogo,
    pw.Widget? etiqueta,
  }) {
    final detalle = [
      if (negocio.rubro.isNotEmpty) negocio.rubro,
      ?vigencia,
    ].join('  ·  ');
    return pw.Container(
      height: altoEncabezado,
      margin: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Stack(fit: pw.StackFit.expand, overflow: pw.Overflow.clip, children: [
        fondo,
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: pw.Row(children: [
            logoNegocio(72, borde: bordeLogo),
            pw.SizedBox(width: 18),
            pw.Expanded(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (etiqueta != null) ...[etiqueta, pw.SizedBox(height: 6)],
                  pw.Text(negocio.nombre, style: estilo(10, color: texto, fuente: fuentes.semi, espaciado: 1.5), maxLines: 1),
                  pw.SizedBox(height: 4),
                  pw.Text(titulo, style: estilo(19, color: texto, fuente: fuentes.bold), maxLines: 2),
                  pw.SizedBox(height: 7),
                  pw.Container(width: 40, height: 3, color: acento),
                  if (detalle.isNotEmpty) ...[
                    pw.SizedBox(height: 7),
                    pw.Text(detalle, style: estilo(8.5, color: texto), maxLines: 1),
                  ],
                ],
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  /// Contenido en filas de dos tarjetas.
  List<pw.Widget> cuadricula(pw.Widget Function(FichaCatalogo) tarjeta, {double separacion = 10, List<FichaCatalogo>? lista}) {
    final fichas = lista ?? this.fichas;
    return [
        for (var i = 0; i < fichas.length; i += 2)
          pw.Padding(
            padding: pw.EdgeInsets.only(bottom: separacion),
            child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Expanded(child: tarjeta(fichas[i])),
              pw.SizedBox(width: separacion),
              pw.Expanded(child: i + 1 < fichas.length ? tarjeta(fichas[i + 1]) : pw.SizedBox()),
            ]),
          ),
      ];
  }

  pw.Widget sinProductos() => pw.Text(textosActuales.docSinProductos, style: estilo(11));

  /// Productos de la plantilla o, si no hay ninguno ni trabajos, el aviso.
  List<pw.Widget> productos(List<pw.Widget> Function() contenido) =>
      vacio ? [sinProductos()] : (fichas.isEmpty ? const [] : contenido());

  /// v2.15: sección "Trabajos realizados" del Portafolio, en 2 columnas y
  /// con los bordes y espacios uniformes de [Medidas]. Sin precios.
  List<pw.Widget> portafolio({
    required PdfColor acento,
    PdfColor? tituloColor,
    PdfColor? tarjeta,
    PdfColor? borde,
  }) {
    if (trabajos.isEmpty) return const [];
    pw.Widget ficha(TrabajoPdf t) {
      final img = fotosTrabajos[t.id];
      return pw.Container(
        decoration: pw.BoxDecoration(
          color: tarjeta ?? _superficie,
          borderRadius: pw.BorderRadius.circular(Medidas.radioControl),
          border: borde == null ? null : pw.Border.all(color: borde, width: 0.6),
        ),
        padding: const pw.EdgeInsets.all(Medidas.espacioS),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.ClipRRect(
            horizontalRadius: Medidas.espacioS,
            verticalRadius: Medidas.espacioS,
            child: img != null
                ? pw.SizedBox(height: 150, child: pw.Image(img, fit: pw.BoxFit.cover))
                : pw.Container(
                    height: 150,
                    color: _fondo,
                    alignment: pw.Alignment.center,
                    child: pw.SvgImage(svg: _Marcadores.svg(TipoMarcador.foto), width: 40, height: 40, colorFilter: _primario),
                  ),
          ),
          pw.SizedBox(height: Medidas.espacioS),
          pw.Text(t.titulo, style: estilo(11, fuente: fuentes.bold), maxLines: 2),
          if (t.detalle.isNotEmpty) ...[
            pw.SizedBox(height: Medidas.espacioXs),
            pw.Text(t.detalle, style: estilo(8.5), maxLines: 1),
          ],
        ]),
      );
    }

    return [
      pw.Container(
        margin: const pw.EdgeInsets.only(top: Medidas.espacioM, bottom: Medidas.espacioM),
        padding: const pw.EdgeInsets.only(bottom: Medidas.espacioXs),
        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: acento, width: 1.5))),
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(textosActuales.docTrabajos, style: estilo(16, color: tituloColor, fuente: fuentes.bold))),
          pw.Text(textosActuales.docPortafolio, style: estilo(9, color: tituloColor)),
        ]),
      ),
      for (var i = 0; i < trabajos.length; i += 2)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: Medidas.espacioM),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(child: ficha(trabajos[i])),
            pw.SizedBox(width: Medidas.espacioM),
            pw.Expanded(child: i + 1 < trabajos.length ? ficha(trabajos[i + 1]) : pw.SizedBox()),
          ]),
        ),
    ];
  }
}

/// Catálogo PDF de varias páginas con plantillas cerradas (F10, DERCAS 12.3
/// v2.13). Se genera en el dispositivo; las fotos se pasan ya descargadas.
class CatalogoPdf {
  CatalogoPdf._();

  static _Fuentes? _cache;

  static Future<_Fuentes> _fuentes() async => _cache ??= _Fuentes(
        pw.Font.ttf(await rootBundle.load('assets/fonts/Montserrat-Regular.ttf')),
        pw.Font.ttf(await rootBundle.load('assets/fonts/Montserrat-SemiBold.ttf')),
        pw.Font.ttf(await rootBundle.load('assets/fonts/Montserrat-Bold.ttf')),
      );

  static Future<Uint8List> generar({
    required Negocio negocio,
    required List<FichaCatalogo> fichas,
    required OpcionesCatalogo opciones,
    required String hoy,
    Uint8List? logo,
    Map<String, Uint8List> fotos = const {},
    List<TrabajoPdf> trabajos = const [],
    Map<String, Uint8List> fotosTrabajos = const {},
  }) async {
    // Una imagen dañada no impide el catálogo: primero se quitan las fotos
    // (quedan los marcadores) y, si aún falla, también el logo (iniciales).
    final hayFotos = fotos.isNotEmpty || fotosTrabajos.isNotEmpty;
    try {
      return await _construir(negocio, fichas, opciones, hoy, logo, fotos, trabajos, fotosTrabajos);
    } catch (_) {
      if (logo == null && !hayFotos) rethrow;
    }
    if (hayFotos) {
      try {
        return await _construir(negocio, fichas, opciones, hoy, logo, const {}, trabajos, const {});
      } catch (_) {
        if (logo == null) rethrow;
      }
    }
    return _construir(negocio, fichas, opciones, hoy, null, const {}, trabajos, const {});
  }

  static Future<Uint8List> _construir(
    Negocio negocio,
    List<FichaCatalogo> fichas,
    OpcionesCatalogo opciones,
    String hoy,
    Uint8List? logo,
    Map<String, Uint8List> fotos,
    List<TrabajoPdf> trabajos,
    Map<String, Uint8List> fotosTrabajos,
  ) async {
    final f = await _fuentes();
    final d = _Datos(
      negocio: negocio,
      titulo: opciones.titulo.trim().isEmpty ? textosActuales.docTituloCatalogo : CatalogoPdfReglas.titulo(opciones.titulo),
      fichas: fichas,
      vigencia: opciones.mostrarPrecios ? textosActuales.docVigencia(Fechas.larga(hoy)) : null,
      fuentes: f,
      logo: _imagen(logo),
      fotos: {
        for (final e in fotos.entries)
          e.key: ?_imagen(e.value),
      },
      trabajos: opciones.incluirPortafolio ? trabajos : const [],
      fotosTrabajos: {
        for (final e in fotosTrabajos.entries)
          e.key: ?_imagen(e.value),
      },
      temporada: opciones.temporada,
    );
    final doc = pw.Document(
      title: d.titulo,
      author: negocio.nombre,
      creator: negocio.nombre,
      theme: pw.ThemeData.withFont(base: f.regular, bold: f.bold),
    );
    switch (opciones.plantilla) {
      case PlantillaCatalogo.editorialMenta:
        _Menta(d).agregar(doc);
      case PlantillaCatalogo.galaNocturna:
        _Gala(d).agregar(doc);
      case PlantillaCatalogo.festivaCoral:
        _Festiva(d).agregar(doc);
      case PlantillaCatalogo.temporadaFestividades:
        _Temporada(d).agregar(doc);
    }
    return doc.save();
  }

  /// Solo JPEG o PNG, que el motor PDF sabe leer.
  static pw.ImageProvider? _imagen(Uint8List? b) {
    if (b == null || b.length < 8) return null;
    final jpeg = b[0] == 0xFF && b[1] == 0xD8;
    final png = b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47;
    return jpeg || png ? pw.MemoryImage(b) : null;
  }
}

/// Descarga la foto de un producto como JPEG liviano (Cloudinary recorta y
/// comprime). Sin red, devuelve null y el PDF usa el marcador de categoría.
class FotosPdf {
  FotosPdf._();
  static final _cache = <String, Uint8List>{};

  /// v2.27: la orden de soporte de re-sincronizar vacía esta caché.
  static void limpiar() => _cache.clear();

  static Future<Uint8List?> obtener(String url) async {
    if (url.isEmpty) return null;
    final enCache = _cache[url];
    if (enCache != null) return enCache;
    // v2.26: proporción 2:1 de la foto de las tarjetas compactas.
    final jpg = url.contains('res.cloudinary.com')
        ? url.replaceFirst('/image/upload/', '/image/upload/f_jpg,q_75,w_640,h_320,c_fill/')
        : url;
    try {
      final r = await http.get(Uri.parse(jpg)).timeout(const Duration(seconds: 5));
      if (r.statusCode != 200 || r.bodyBytes.isEmpty) return null;
      return _cache[url] = r.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}
