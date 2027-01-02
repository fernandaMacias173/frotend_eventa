// Imagen de la Maqueta para WhatsApp (DERCAS 12.7, v2.37): JPEG de 1080 px de
// ancho con la cabecera del negocio (marca blanca) y, solo sin `accesoWeb`,
// la firma de texto "Creado con EventaFlex" al pie.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/painting.dart';
import 'package:image/image.dart' as im;

import '../../../core/tema/colores.dart';
import '../../../logica/catalogo.dart' show iniciales;
import '../../../logica/maqueta/ficha_maqueta.dart';

/// Alturas de la composición para una maqueta de [ancho] × [alto] px.
({int cabecera, int maqueta, int pie, int total}) disenoJpeg(int ancho, int alto, {required bool firma}) {
  const cabecera = 150;
  final maqueta = (anchoJpegWhatsapp * alto / ancho).round();
  final pie = firma ? 56 : 0;
  return (cabecera: cabecera, maqueta: maqueta, pie: pie, total: cabecera + maqueta + pie);
}

/// Compone y codifica el JPEG. [logo] son los bytes del logo del negocio
/// (null o dañado: se dibujan sus iniciales).
Future<Uint8List> imagenWhatsapp({
  required ui.Image maqueta,
  required String nombre,
  String rubro = '',
  Uint8List? logo,
  required bool accesoWeb,
}) async {
  final firma = llevaFirmaEventaFlex(accesoWeb: accesoWeb);
  final d = disenoJpeg(maqueta.width, maqueta.height, firma: firma);
  const w = anchoJpegWhatsapp;
  final grabadora = ui.PictureRecorder();
  final c = Canvas(grabadora);
  c.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), d.total.toDouble()), Paint()..color = ColoresEventa.superficie);

  // Cabecera: logo (o iniciales) y nombre del negocio.
  const lado = 104.0, margen = 36.0;
  final cajaLogo = Rect.fromLTWH(margen, (d.cabecera - lado) / 2, lado, lado);
  final imagenLogo = await _decodificar(logo);
  if (imagenLogo != null) {
    paintImage(canvas: c, rect: cajaLogo, image: imagenLogo, fit: BoxFit.contain, filterQuality: FilterQuality.high);
    imagenLogo.dispose();
  } else {
    c.drawCircle(cajaLogo.center, lado / 2, Paint()..color = ColoresEventa.secundario);
    _texto(c, iniciales(nombre), 40, FontWeight.w700, cajaLogo.width, centrado: true)
        .paintCentrado(c, cajaLogo.center);
  }
  final anchoTexto = w - lado - margen * 3;
  final titulo = _texto(c, nombre, 40, FontWeight.w700, anchoTexto);
  final sub = rubro.isEmpty ? null : _texto(c, rubro, 24, FontWeight.w500, anchoTexto);
  final altoTextos = titulo.height + (sub?.height ?? 0) + (sub == null ? 0 : 4);
  var y = (d.cabecera - altoTextos) / 2;
  titulo.paint(c, Offset(margen * 2 + lado, y));
  sub?.paint(c, Offset(margen * 2 + lado, y += titulo.height + 4));
  c.drawRect(Rect.fromLTWH(0, d.cabecera - 6.0, w.toDouble(), 6), Paint()..color = ColoresEventa.secundario);

  // La maqueta completa del espacio, con sus adornos encima tal como se ven.
  paintImage(
    canvas: c,
    rect: Rect.fromLTWH(0, d.cabecera.toDouble(), w.toDouble(), d.maqueta.toDouble()),
    image: maqueta,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.high,
  );

  if (firma) {
    _texto(c, firmaEventaFlex, 22, FontWeight.w500, w.toDouble(), centrado: true)
        .paintCentrado(c, Offset(w / 2, d.cabecera + d.maqueta + d.pie / 2));
  }

  final imagen = await grabadora.endRecording().toImage(w, d.total);
  try {
    final rgba = await imagen.toByteData(format: ui.ImageByteFormat.rawRgba);
    return await compute(_codificar, (rgba!.buffer.asUint8List(), w, d.total));
  } finally {
    imagen.dispose();
  }
}

Uint8List _codificar((Uint8List, int, int) datos) {
  final (bytes, ancho, alto) = datos;
  final i = im.Image.fromBytes(
    width: ancho,
    height: alto,
    bytes: bytes.buffer,
    bytesOffset: bytes.offsetInBytes,
    numChannels: 4,
    order: im.ChannelOrder.rgba,
  );
  return im.encodeJpg(i, quality: calidadJpegWhatsapp);
}

Future<ui.Image?> _decodificar(Uint8List? bytes) async {
  if (bytes == null || bytes.isEmpty) return null;
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 208);
    return (await codec.getNextFrame()).image;
  } catch (_) {
    return null;
  }
}

TextPainter _texto(Canvas c, String s, double tam, FontWeight peso, double ancho, {bool centrado = false}) =>
    TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(fontFamily: 'Montserrat', fontSize: tam, fontWeight: peso, color: ColoresEventa.primario),
      ),
      textAlign: centrado ? TextAlign.center : TextAlign.left,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: ancho);

extension on TextPainter {
  void paintCentrado(Canvas c, Offset centro) => paint(c, centro - Offset(width / 2, height / 2));
}
