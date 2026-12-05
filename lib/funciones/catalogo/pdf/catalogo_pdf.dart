import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show Color;
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../logica/catalogo.dart' show iniciales;
import '../../../logica/catalogo_pdf.dart';

part 'marcadores_pdf.dart';
part 'plantilla_festiva.dart';
part 'plantilla_gala.dart';
part 'plantilla_menta.dart';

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

/// Lo que comparten las tres plantillas.
class _Datos {
  _Datos({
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

  String get contacto => [
        negocio.nombre,
        if (negocio.telefono.isNotEmpty) 'WhatsApp ${negocio.telefono}',
      ].join('  ·  ');

  pw.TextStyle estilo(double tam, {PdfColor? color, pw.Font? fuente, double espaciado = 0}) =>
      pw.TextStyle(fontSize: tam, color: color ?? _primario, font: fuente ?? fuentes.regular, letterSpacing: espaciado);

  /// Pie de todas las hojas: negocio, WhatsApp y número de página.
  pw.Widget pie(pw.Context c, {required PdfColor texto, required PdfColor linea}) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 12),
        padding: const pw.EdgeInsets.only(top: 6),
        decoration: pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: linea, width: 0.6))),
        child: pw.Row(children: [
          pw.Expanded(child: pw.Text(contacto, style: estilo(8, color: texto))),
          pw.Text('Página ${c.pageNumber} de ${c.pagesCount}', style: estilo(8, color: texto)),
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

  /// Contenido en filas de dos tarjetas (Menta y Festiva).
  List<pw.Widget> cuadricula(pw.Widget Function(FichaCatalogo) tarjeta, {double separacion = 14}) => [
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

  pw.Widget sinProductos() => pw.Text('No hay productos seleccionados.', style: estilo(11));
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
  }) async {
    // Una imagen dañada no impide el catálogo: primero se quitan las fotos
    // (quedan los marcadores) y, si aún falla, también el logo (iniciales).
    try {
      return await _construir(negocio, fichas, opciones, hoy, logo, fotos);
    } catch (_) {
      if (logo == null && fotos.isEmpty) rethrow;
    }
    if (fotos.isNotEmpty) {
      try {
        return await _construir(negocio, fichas, opciones, hoy, logo, const {});
      } catch (_) {
        if (logo == null) rethrow;
      }
    }
    return _construir(negocio, fichas, opciones, hoy, null, const {});
  }

  static Future<Uint8List> _construir(
    Negocio negocio,
    List<FichaCatalogo> fichas,
    OpcionesCatalogo opciones,
    String hoy,
    Uint8List? logo,
    Map<String, Uint8List> fotos,
  ) async {
    final f = await _fuentes();
    final d = _Datos(
      negocio: negocio,
      titulo: CatalogoPdfReglas.titulo(opciones.titulo),
      fichas: fichas,
      vigencia: opciones.mostrarPrecios ? 'Precios vigentes al ${Fechas.larga(hoy)}' : null,
      fuentes: f,
      logo: _imagen(logo),
      fotos: {
        for (final e in fotos.entries)
          e.key: ?_imagen(e.value),
      },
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

  static Future<Uint8List?> obtener(String url) async {
    if (url.isEmpty) return null;
    final enCache = _cache[url];
    if (enCache != null) return enCache;
    final jpg = url.contains('res.cloudinary.com')
        ? url.replaceFirst('/image/upload/', '/image/upload/f_jpg,q_75,w_480,h_360,c_fill/')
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
