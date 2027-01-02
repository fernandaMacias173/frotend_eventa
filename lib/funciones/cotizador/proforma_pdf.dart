import 'dart:async';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart' show BoxDecoration, Widget;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/tema/colores.dart';
import '../../core/textos_app.dart';
import '../../core/utilidades/dinero.dart';
import '../../core/utilidades/fechas.dart';
import '../../datos/modelos/cliente.dart';
import '../../datos/modelos/evento.dart';
import '../../datos/modelos/negocio.dart';
import '../../logica/catalogo.dart' show iniciales;
import '../catalogo/pdf/catalogo_pdf.dart' show FotosPdf;
import '../../l10n/textos.dart';
import '../agenda/textos_agenda.dart';
import 'textos_cotizador.dart';

/// Aviso de privacidad del pie (DERCAS 13 y 18, v2.19). El negocio emisor es
/// el responsable del tratamiento de los datos de su cliente (LOPDP).
const avisoPrivacidadPdf =
    'Aviso de privacidad: el negocio emisor es responsable de los datos personales de esta '
    'proforma (LOPDP) y los usa únicamente para gestionar su evento, sin compartirlos con '
    'terceros. Puede solicitarle su acceso, actualización o eliminación.';

/// Paleta oficial convertida para el PDF (sin colores sueltos, DERCAS 19.3).
PdfColor _c(int argb) => PdfColor.fromInt(argb);
final _primario = _c(ColoresEventa.primario.toARGB32());
final _secundario = _c(ColoresEventa.secundario.toARGB32());
final _fondo = _c(ColoresEventa.fondo.toARGB32());
final _superficie = _c(ColoresEventa.superficie.toARGB32());

/// Proforma de 2 páginas: cotización + cláusulas (DERCAS 13). Marca blanca:
/// logo del negocio o sus iniciales, nunca el logo de EventaFlex.
class ProformaPdf {
  /// Textos fijos en el idioma del documento (IdiomaActual.enDocumento).
  static Textos get _t => textosActuales;

  ProformaPdf._();

  static pw.ThemeData? _tema;

  static Future<pw.ThemeData> _cargarTema() async => _tema ??= pw.ThemeData.withFont(
    base: pw.Font.ttf(await rootBundle.load('assets/fonts/Montserrat-Regular.ttf')),
    bold: pw.Font.ttf(await rootBundle.load('assets/fonts/Montserrat-Bold.ttf')),
  );

  static Future<Uint8List> generar({
    required Negocio negocio,
    required Evento evento,
    Cliente? cliente,
    Uint8List? logo,
  }) async {
    final tema = await _cargarTema();
    try {
      return await _construir(tema, negocio, evento, cliente, logo);
    } catch (_) {
      // Si la imagen del logo no se puede decodificar, se usan iniciales.
      if (logo == null) rethrow;
      return _construir(tema, negocio, evento, cliente, null);
    }
  }

  static Future<Uint8List> _construir(
    pw.ThemeData tema,
    Negocio negocio,
    Evento evento,
    Cliente? cliente,
    Uint8List? logo,
  ) async {
    final doc = pw.Document(title: _t.pdfTituloDocumento(negocio.nombre), author: negocio.nombre);
    final pie = _pie();
    doc.addPage(
      pw.MultiPage(
        theme: tema,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (_) => pie,
        build: (_) => [
          _cabecera(negocio, logo),
          pw.SizedBox(height: 16),
          _titulo(evento),
          pw.SizedBox(height: 12),
          _datos(evento, cliente),
          pw.SizedBox(height: 16),
          _tabla(evento),
          pw.SizedBox(height: 12),
          _totales(evento),
          if (evento.notas.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(_t.pdfNotas(evento.notas), style: const pw.TextStyle(fontSize: 9)),
          ],
        ],
      ),
    );
    doc.addPage(
      pw.Page(
        theme: tema,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _cabecera(negocio, logo),
            pw.SizedBox(height: 20),
            pw.Text(
              _t.pdfClausulasTitulo,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: _primario),
            ),
            pw.SizedBox(height: 8),
            if (negocio.clausulas.isEmpty)
              pw.Text(_t.pdfSinClausulas)
            else
              for (final (i, c) in negocio.clausulas.indexed)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 6),
                  child: pw.Text('${i + 1}. $c', style: const pw.TextStyle(fontSize: 10)),
                ),
            pw.Spacer(),
            pie,
          ],
        ),
      ),
    );
    return doc.save();
  }

  static pw.Widget _cabecera(Negocio n, Uint8List? logo) => pw.Container(
    padding: const pw.EdgeInsets.only(bottom: 10),
    decoration: pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _secundario, width: 2)),
    ),
    child: pw.Row(
      children: [
        if (logo != null)
          pw.SizedBox(width: 64, height: 64, child: pw.Image(pw.MemoryImage(logo), fit: pw.BoxFit.contain))
        else
          pw.Container(
            width: 64,
            height: 64,
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(color: _secundario, shape: pw.BoxShape.circle),
            child: pw.Text(
              iniciales(n.nombre),
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _primario),
            ),
          ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(n.nombre, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _primario)),
              if (n.rubro.isNotEmpty) pw.Text(n.rubro, style: const pw.TextStyle(fontSize: 9)),
              pw.Text('${_t.pdfTelefono(n.telefono)}   ·   ${n.correo}', style: const pw.TextStyle(fontSize: 9)),
            ],
          ),
        ),
      ],
    ),
  );

  static pw.Widget _titulo(Evento e) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(_t.pdfProforma, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _primario)),
      pw.Text(
        '${_t.pdfNumero(e.id.length > 6 ? e.id.substring(0, 6).toUpperCase() : e.id.toUpperCase())}'
        '   ·   ${estadoEvento(_t, e.estado)}',
        style: const pw.TextStyle(fontSize: 10),
      ),
    ],
  );

  static pw.Widget _campo(String etiqueta, String valor) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 2),
    child: pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(text: '$etiqueta: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.TextSpan(text: valor),
        ],
        style: const pw.TextStyle(fontSize: 10),
      ),
    ),
  );

  static pw.Widget _datos(Evento e, Cliente? c) => pw.Container(
    padding: const pw.EdgeInsets.all(10),
    color: _fondo,
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _campo(_t.pdfCliente, e.clienteNombre),
              if (c != null) _campo('WhatsApp', c.whatsapp),
              if (c != null && c.identificacion.isNotEmpty) _campo(_t.pdfIdentificacion, c.identificacion),
              if (c != null && c.correo.isNotEmpty) _campo(_t.pdfCorreo, c.correo),
            ],
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _campo(_t.fechaEvento, Fechas.larga(e.fechaClave)),
              if (e.direccionReferencia.isNotEmpty) _campo(_t.pdfDireccion, e.direccionReferencia),
              _campo(_t.pdfEmitida, Fechas.legible(Fechas.ahora())),
            ],
          ),
        ),
      ],
    ),
  );

  static pw.Widget _tabla(Evento e) => pw.TableHelper.fromTextArray(
    headers: [_t.pdfCantidad, _t.pdfDescripcion, _t.pdfPrecioUnitario, _t.pdfSubtotal],
    data: [
      for (final l in e.items)
        [
          '${l.cantidad}',
          // "Carpas × 2 días" y precio "$15,00 / día" (DERCAS v2.9).
          [
            l.usaDuracion
                ? '${l.nombre} × ${duracionLinea(_t, l.reglaCobro, l.duracion)}'
                : l.nombre,
            if (l.subtotalCentavos < l.brutoCentavos) _t.pdfDescuentoVolumen,
            // Adorno de la Maqueta sin precio confirmado (12.7, v2.36).
            if (l.estimado) '(${_t.precioEstimadoEtiqueta})',
          ].join(' '),
          '${Dinero.formatear(l.precioUnitarioCentavos)}'
              '${l.usaDuracion ? sufijoPrecio(_t, l.reglaCobro) : ''}',
          Dinero.formatear(l.subtotalCentavos),
        ],
    ],
    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: _primario, fontSize: 10),
    headerDecoration: pw.BoxDecoration(color: _secundario),
    cellStyle: const pw.TextStyle(fontSize: 10),
    cellAlignments: {
      0: pw.Alignment.center,
      1: pw.Alignment.centerLeft,
      2: pw.Alignment.centerRight,
      3: pw.Alignment.centerRight,
    },
    columnWidths: {
      0: const pw.FixedColumnWidth(40),
      1: const pw.FlexColumnWidth(),
      2: const pw.FixedColumnWidth(96),
      3: const pw.FixedColumnWidth(80),
    },
    border: pw.TableBorder(horizontalInside: pw.BorderSide(color: _fondo)),
  );

  /// Totales de la proforma: solo lo que se cobra al cliente. Los gastos
  /// operativos del evento (Gastos, DERCAS 11) nunca aparecen aquí.
  static pw.Widget _totales(Evento e) {
    final subtotal = e.items.fold<int>(0, (s, l) => s + l.subtotalCentavos);
    pw.Widget fila(String t, int v, {bool fuerte = false, PdfColor? fondo, PdfColor? texto}) => pw.Container(
      width: 250,
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: fondo == null ? null : pw.BoxDecoration(color: fondo, borderRadius: pw.BorderRadius.circular(6)),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(t, style: pw.TextStyle(fontWeight: fuerte ? pw.FontWeight.bold : null, color: texto)),
          ),
          pw.Text(
            Dinero.formatear(v),
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(fontWeight: fuerte ? pw.FontWeight.bold : null, color: texto ?? (fuerte ? _primario : null)),
          ),
        ],
      ),
    );
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        fila(_t.pdfSubtotalProductos, subtotal),
        if (e.descuentoCentavos > 0) fila(_t.pdfDescuento, -e.descuentoCentavos),
        // Transporte cobrado al cliente o de cortesía (v2.23).
        if (e.envio.gratis)
          fila(_t.pdfEnvioGratis, 0)
        else if (e.envio.cobrado)
          fila('${_t.pdfTransporte}${e.envio.concepto.isEmpty ? '' : ' (${conceptoEnvio(_t, e.envio.concepto)})'}', e.envio.costoCentavos),
        pw.SizedBox(height: 4),
        // Texto blanco solo sobre Azul noche; sobre Lila, Azul noche (19.3).
        fila(_t.pdfTotalPagar, e.totalCentavos, fuerte: true, fondo: _primario, texto: _superficie),
        pw.SizedBox(height: 4),
        fila(_t.pdfAnticipo, e.totalPagadoCentavos),
        // Método de pago de lo abonado (v2.23): "Efectivo $20,00 · Transferencia $30,00".
        if (_porMetodo(e) case final detalle?)
          pw.Container(
            width: 250,
            padding: const pw.EdgeInsets.symmetric(horizontal: 10),
            child: pw.Text(detalle, textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 8)),
          ),
        pw.SizedBox(height: 2),
        fila(_t.pdfSaldo, e.saldoCentavos, fuerte: true, fondo: _secundario, texto: _primario),
      ],
    );
  }

  /// Suma de pagos por método, o null si no hay pagos.
  static String? _porMetodo(Evento e) {
    final suma = <String, int>{};
    for (final p in e.pagos) {
      suma.update(metodoPago(_t, p.metodoPago), (v) => v + p.montoCentavos, ifAbsent: () => p.montoCentavos);
    }
    if (suma.isEmpty) return null;
    return [for (final MapEntry(:key, :value) in suma.entries) '$key ${Dinero.formatear(value)}'].join(' · ');
  }

  static pw.Widget _pie() => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Divider(color: _secundario),
      pw.Text(avisoPrivacidadPdf, style: const pw.TextStyle(fontSize: 7)),
      pw.SizedBox(height: 2),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text('Generado con EventaFlex', style: const pw.TextStyle(fontSize: 6)),
      ),
    ],
  );
}

/// Descarga el logo comercial como PNG (Cloudinary convierte con `f_png`,
/// porque el motor PDF no lee WEBP). Copia en memoria para reutilizarlo.
class LogoPdf {
  LogoPdf._();
  static final _cache = <String, Uint8List>{};

  static Future<Uint8List?> obtener(String url) async {
    if (url.isEmpty) return null;
    final enCache = _cache[url];
    if (enCache != null) return enCache;
    final png = url.contains('res.cloudinary.com')
        ? url.replaceFirst('/image/upload/', '/image/upload/f_png,w_300/')
        : url;
    try {
      final r = await http.get(Uri.parse(png)).timeout(const Duration(seconds: 4));
      if (r.statusCode != 200 || r.bodyBytes.isEmpty) return null;
      return _cache[url] = r.bodyBytes;
    } catch (_) {
      return null; // Sin red: el PDF sale con las iniciales.
    }
  }
}

/// Acciones del sistema sobre el PDF; reemplazables en pruebas.
class SalidaPdf {
  const SalidaPdf();

  Future<Uint8List?> logo(String url) => LogoPdf.obtener(url);

  /// Foto de un producto para el catálogo PDF (F10); null sin red.
  Future<Uint8List?> foto(String url) => FotosPdf.obtener(url);

  /// Vista previa dentro de la app, sin acciones propias del paquete.
  Widget vista(Uint8List bytes) => PdfPreview(
        build: (_) async => bytes,
        useActions: false,
        canDebug: false,
        canChangeOrientation: false,
        canChangePageFormat: false,
        allowPrinting: false,
        allowSharing: false,
        pdfPreviewPageDecoration: const BoxDecoration(color: ColoresEventa.superficie),
      );

  /// Menú nativo de compartir (Android) o descarga (Web).
  Future<void> compartir(Uint8List bytes, String nombre) =>
      Printing.sharePdf(bytes: bytes, filename: nombre);

  /// Menú nativo de compartir con un texto para el cliente (Maqueta, v2.37).
  Future<void> compartirArchivo(Uint8List bytes, String nombre, String tipo, String texto) =>
      SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(bytes, mimeType: tipo, name: nombre)],
        fileNameOverrides: [nombre],
        text: texto,
      ));

  /// Vista previa / impresión del sistema.
  Future<void> previsualizar(Uint8List bytes, String nombre) =>
      Printing.layoutPdf(onLayout: (_) async => bytes, name: nombre);
}

final proveedorSalidaPdf = Provider<SalidaPdf>((ref) => const SalidaPdf());
