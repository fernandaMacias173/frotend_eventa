// Plano / ficha de la Maqueta en PDF A4 (DERCAS 12.7, v2.37). Marca blanca:
// logo y nombre del negocio arriba; "Creado con EventaFlex" (solo texto) abajo
// únicamente si el negocio no tiene `accesoWeb`.

import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../l10n/textos.dart';
import '../../../logica/catalogo.dart' show iniciales;
import '../../../logica/maqueta/ficha_maqueta.dart';
import '../../../logica/maqueta/presupuesto_maqueta.dart';
import 'filas_plano.dart';

PdfColor _c(int argb) => PdfColor.fromInt(argb);
final _primario = _c(ColoresEventa.primario.toARGB32());
final _secundario = _c(ColoresEventa.secundario.toARGB32());
final _fondo = _c(ColoresEventa.fondo.toARGB32());
final _ambar = _c(ColoresEventa.ambar.toARGB32());

class PlanoMaquetaPdf {
  PlanoMaquetaPdf._();

  static pw.ThemeData? _tema;

  static Future<pw.ThemeData> _cargarTema() async => _tema ??= pw.ThemeData.withFont(
        base: pw.Font.ttf(await rootBundle.load('assets/fonts/Montserrat-Regular.ttf')),
        bold: pw.Font.ttf(await rootBundle.load('assets/fonts/Montserrat-Bold.ttf')),
      );

  /// Textos del pie: la firma solo sin `accesoWeb` (nunca el logo de EventaFlex).
  static List<String> textosPie(Negocio n) => [if (llevaFirmaEventaFlex(accesoWeb: n.accesoWeb)) firmaEventaFlex];

  static Future<Uint8List> generar({
    required Textos t,
    required Negocio negocio,
    required Uint8List imagen,
    required ({List<FilaPlano> espacio, List<FilaPlano> adornos}) filas,
    required ResumenPresupuesto resumen,
    MedidasEspacio medidas = const MedidasEspacio(),
    Uint8List? logo,
  }) async {
    final tema = await _cargarTema();
    try {
      return await _construir(t, tema, negocio, imagen, filas, resumen, medidas, logo);
    } catch (_) {
      // Logo que no se puede decodificar: se usan las iniciales.
      if (logo == null) rethrow;
      return _construir(t, tema, negocio, imagen, filas, resumen, medidas, null);
    }
  }

  static Future<Uint8List> _construir(
    Textos t,
    pw.ThemeData tema,
    Negocio n,
    Uint8List imagen,
    ({List<FilaPlano> espacio, List<FilaPlano> adornos}) filas,
    ResumenPresupuesto resumen,
    MedidasEspacio medidas,
    Uint8List? logo,
  ) {
    final doc = pw.Document(title: t.planoTituloDocumento(n.nombre), author: n.nombre);
    final pie = textosPie(n);
    final hayEstimados = [...filas.espacio, ...filas.adornos].any((f) => f.estimado);
    doc.addPage(pw.MultiPage(
      theme: tema,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (_) => _cabecera(n, logo),
      footer: (ctx) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(pie.join(), style: pw.TextStyle(fontSize: 8, color: _primario)),
          pw.Text('${ctx.pageNumber}/${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
      build: (_) => [
        pw.Text(t.planoTitulo, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _primario)),
        pw.SizedBox(height: 10),
        pw.Center(
          child: pw.ConstrainedBox(
            constraints: const pw.BoxConstraints(maxHeight: 330),
            child: pw.Image(pw.MemoryImage(imagen), fit: pw.BoxFit.contain),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(_lineaMedidas(t, medidas), style: const pw.TextStyle(fontSize: 9)),
        pw.SizedBox(height: 12),
        _seccion(t.planoEspacioTitulo),
        if (filas.espacio.isEmpty)
          pw.Text(t.planoSinEspacio, style: const pw.TextStyle(fontSize: 9))
        else
          _tabla(t, filas.espacio),
        if (filas.adornos.isNotEmpty) ...[
          pw.SizedBox(height: 12),
          _seccion(t.planoAdornosTitulo),
          _tabla(t, filas.adornos),
        ],
        pw.SizedBox(height: 12),
        _totales(t, resumen),
        if (hayEstimados) ...[
          pw.SizedBox(height: 6),
          pw.Text(t.planoNotaEstimado(t.precioEstimadoEtiqueta), style: const pw.TextStyle(fontSize: 9)),
        ],
      ],
    ));
    return doc.save();
  }

  static String _lineaMedidas(Textos t, MedidasEspacio m) {
    if (!m.conAncho && !m.conFondo) return t.planoSinMedidas;
    final partes = [
      if (m.anchoCm != null) t.planoAnchoEspacio(metros(t, m.anchoCm!)),
      if (m.fondoCm != null) t.planoFondoEspacio(metros(t, m.fondoCm!)),
    ];
    return t.planoMedidas(partes.join(' × '));
  }

  static pw.Widget _cabecera(Negocio n, Uint8List? logo) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 14),
        padding: const pw.EdgeInsets.only(bottom: 10),
        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _secundario, width: 2))),
        child: pw.Row(children: [
          if (logo != null)
            pw.SizedBox(width: 56, height: 56, child: pw.Image(pw.MemoryImage(logo), fit: pw.BoxFit.contain))
          else
            pw.Container(
              width: 56,
              height: 56,
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(color: _secundario, shape: pw.BoxShape.circle),
              child: pw.Text(iniciales(n.nombre),
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: _primario)),
            ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(n.nombre, style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold, color: _primario)),
              if (n.rubro.isNotEmpty) pw.Text(n.rubro, style: const pw.TextStyle(fontSize: 9)),
              pw.Text([n.telefono, n.correo].where((s) => s.isNotEmpty).join('   ·   '),
                  style: const pw.TextStyle(fontSize: 9)),
            ]),
          ),
        ]),
      );

  static pw.Widget _seccion(String titulo) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(titulo, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: _primario)),
      );

  static pw.Widget _tabla(Textos t, List<FilaPlano> filas) {
    const estilo = pw.TextStyle(fontSize: 8.5);
    final cabecera = pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: _primario);
    pw.Widget celda(String s, {pw.TextStyle? style, bool derecha = false}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: pw.Text(s, style: style ?? estilo, textAlign: derecha ? pw.TextAlign.right : pw.TextAlign.left),
        );
    return pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(2.2),
        1: pw.FixedColumnWidth(34),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(1.3),
        4: pw.FlexColumnWidth(2.6),
        5: pw.FlexColumnWidth(1.4),
      },
      border: pw.TableBorder(horizontalInside: pw.BorderSide(color: _fondo, width: 1)),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: _fondo),
          children: [
            for (final (i, c) in [
              t.planoColElemento,
              t.planoColCantidad,
              t.planoColAcabado,
              t.planoColMedida,
              t.planoColUbicacion,
              t.planoColSubtotal,
            ].indexed)
              celda(c, style: cabecera, derecha: i == 5),
          ],
        ),
        for (final f in filas)
          pw.TableRow(children: [
            celda(f.nombre),
            celda('${f.cantidad}'),
            celda(f.acabado),
            celda(f.medida),
            celda(f.ubicacion),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                pw.Text(f.precio, style: estilo, textAlign: pw.TextAlign.right),
                if (f.estimado)
                  pw.Container(
                    margin: const pw.EdgeInsets.only(top: 2),
                    padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                    color: _ambar,
                    child: pw.Text('(${t.precioEstimadoEtiqueta})',
                        style: pw.TextStyle(fontSize: 7, color: _primario)),
                  ),
              ]),
            ),
          ]),
      ],
    );
  }

  static pw.Widget _totales(Textos t, ResumenPresupuesto r) {
    pw.Widget fila(String a, int c, {bool fuerte = false}) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.SizedBox(width: 140, child: pw.Text(a, style: const pw.TextStyle(fontSize: 9))),
            pw.SizedBox(
              width: 80,
              child: pw.Text(Dinero.formatear(c),
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(fontSize: fuerte ? 11 : 9, fontWeight: fuerte ? pw.FontWeight.bold : null, color: _primario)),
            ),
          ],
        );
    return pw.Column(children: [
      fila(t.planoArticulos, r.materiales),
      fila(t.planoEnvio, r.envio),
      fila(t.planoTotal, r.total, fuerte: true),
      fila(t.planoPresupuesto, r.presupuesto),
    ]);
  }
}
