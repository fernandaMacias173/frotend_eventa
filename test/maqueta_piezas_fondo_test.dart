import 'dart:io';
import 'dart:typed_data';

import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/servicios/maqueta_local.dart';
import 'package:eventaflex/funciones/maqueta/maqueta_controlador.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/maqueta/fondo_liso.dart';
import 'package:eventaflex/logica/maqueta/pieza_maqueta.dart';
import 'package:flutter_test/flutter_test.dart';

/// Imagen RGBA [ancho]×[alto] pintada por [color] (x, y) → [r, g, b].
Uint8List imagen(int ancho, int alto, List<int> Function(int x, int y) color) {
  final rgba = Uint8List(ancho * alto * 4);
  for (var y = 0; y < alto; y++) {
    for (var x = 0; x < ancho; x++) {
      rgba.setAll((y * ancho + x) * 4, [...color(x, y), 255]);
    }
  }
  return rgba;
}

bool dentro(int x, int y, int x0, int y0, int x1, int y1) => x >= x0 && x < x1 && y >= y0 && y < y1;

/// Maqueta v2.29 (DERCAS 12.7): fondo automático local y piezas con precio propio.
void main() {
  group('Quitar fondo automático (fondo liso)', () {
    test('fondo blanco liso: se quita y el objeto queda, con contorno suave', () {
      final rgba = imagen(40, 40, (x, y) => dentro(x, y, 12, 12, 28, 28) ? [220, 40, 60] : [250, 250, 248]);
      final r = quitarFondoLiso(rgba, 40, 40);
      expect(r.encontrado, isTrue);
      expect(r.mascara[0], 0, reason: 'esquina = fondo');
      expect(r.mascara[20 * 40 + 20], 255, reason: 'centro del objeto');
      expect(r.mascara[12 * 40 + 20], 170, reason: 'contorno suavizado');
      expect(r.fraccionQuitada, closeTo((1600 - 256) / 1600, 0.001));
    });

    test('fondo de dos tonos (pared y piso) y un objeto que toca el borde', () {
      // Pared arriba, piso abajo; una columna azul toca el borde izquierdo.
      final rgba = imagen(50, 50, (x, y) {
        if (dentro(x, y, 0, 20, 3, 30)) return [30, 60, 200];
        if (dentro(x, y, 18, 18, 32, 32)) return [200, 160, 40];
        return y < 25 ? [240, 236, 230] : [150, 150, 150];
      });
      final r = quitarFondoLiso(rgba, 50, 50);
      expect(r.mascara[5 * 50 + 5], 0, reason: 'pared');
      expect(r.mascara[45 * 50 + 45], 0, reason: 'piso');
      expect(r.mascara[25 * 50 + 1], greaterThan(0), reason: 'la columna que toca el borde no se borra');
      expect(r.mascara[25 * 50 + 25], 255);
    });

    test('degradado suave: la tolerancia decide; fondo recargado: no lo encuentra', () {
      // Fondo que se aclara 3 niveles por columna; objeto oscuro al centro.
      final rgba = imagen(40, 40, (x, y) => dentro(x, y, 15, 15, 25, 25) ? [20, 20, 20] : [120 + x * 3, 120 + x * 3, 120 + x * 3]);
      // Cada píxel se compara con el píxel del borde donde empezó: los bordes
      // de arriba y abajo cubren todas las columnas del degradado.
      final estricta = quitarFondoLiso(rgba, 40, 40, tolerancia: 0);
      expect(estricta.mascara[20 * 40 + 5], 0);
      expect(estricta.mascara[20 * 40 + 20], 255, reason: 'el objeto oscuro queda');
      expect(umbralColor(0), 8);
      expect(umbralColor(100), 158);
      // Fondo de cuadros de colores muy distintos (no es liso).
      final ruidoso = imagen(30, 30, (x, y) => [(x * 97 + y * 31) % 256, (x * 13 + y * 151) % 256, (x * 211 + y * 7) % 256]);
      expect(quitarFondoLiso(ruidoso, 30, 30, tolerancia: 0).encontrado, isFalse);
      expect(quitarFondoLiso(Uint8List(0), 0, 0).encontrado, isFalse);
    });
  });

  group('Cotizador con líneas del mismo artículo', () {
    const silla = LineaCotizacion(inventarioId: 'silla', nombre: 'Silla Tiffany', precioUnitarioCentavos: 200, control: 'stock');

    test('el stock se valida con la suma de las líneas del artículo', () {
      final pieza = silla.con(cantidad: 3);
      final r = Capacidad.validar(
        fechaClave: '2026-12-20',
        lineas: [silla.con(cantidad: 4), LineaCotizacion(inventarioId: 'silla', nombre: 'Silla dorada', precioUnitarioCentavos: 350, control: 'stock', cantidad: pieza.cantidad)],
        eventos: const [],
        stockTotales: const {'silla': 6},
        limiteProduccionDiario: 0,
      );
      expect(r.faltantesStock, {'Silla Tiffany': 6}, reason: '4 + 3 > 6');
      final ok = Capacidad.validar(
        fechaClave: '2026-12-20',
        lineas: [silla.con(cantidad: 4), silla.con(cantidad: 2)],
        eventos: const [],
        stockTotales: const {'silla': 6},
        limiteProduccionDiario: 0,
      );
      expect(ok.faltantesStock, isEmpty);
    });

    test('al reabrir, la línea con el nombre del catálogo usa el inventarioId', () {
      const dorada = LineaCotizacion(inventarioId: 'silla', nombre: 'Silla dorada', precioUnitarioCentavos: 350);
      const mesa = LineaCotizacion(inventarioId: 'mesa', nombre: 'Mesa', precioUnitarioCentavos: 900);
      final claves = ClavesLinea.desdeGuardadas([dorada, silla, mesa], {'silla': 'Silla Tiffany', 'mesa': 'Mesa'});
      expect(claves.keys, ['linea:0', 'silla', 'mesa']);
      expect(claves['linea:0']!.nombre, 'Silla dorada');
      expect(ClavesLinea.esPrincipal('silla', silla), isTrue);
      expect(ClavesLinea.esPrincipal('pieza:1', silla), isFalse);
      // Artículo borrado del catálogo: la primera toma la clave.
      expect(ClavesLinea.desdeGuardadas([dorada, dorada], const {}).keys, ['silla', 'linea:1']);
      // Pieza nueva (libre): nunca es la línea principal de un artículo.
      const empanadas = LineaCotizacion(inventarioId: 'pieza:9', nombre: 'Empanadas', precioUnitarioCentavos: 150);
      expect(ClavesLinea.desdeGuardadas([empanadas], const {}).keys, ['linea:0']);
      expect(ClavesLinea.esPrincipal('pieza:9', empanadas), isFalse);
    });
  });

  group('Piezas con precio propio', () {
    const pieza = PiezaMaqueta(id: '7', inventarioId: 'silla', nombre: 'Silla dorada', precioCentavos: 350, archivo: 'pieza_7.png', proporcion: 0.6);

    test('JSON, clave y validaciones', () {
      final leida = PiezaMaqueta.desdeJson(pieza.aJson());
      expect((leida.id, leida.inventarioId, leida.nombre, leida.precioCentavos, leida.proporcion), ('7', 'silla', 'Silla dorada', 350, 0.6));
      expect(pieza.clave, 'pieza:7');
      expect(validarPrecioPieza(0), 'Escribe el precio de la pieza (mayor que 0).');
      expect(validarPrecioPieza(null), isNotNull);
      expect(validarPrecioPieza(1), isNull);
      expect(validarNombrePieza('  '), 'Escribe el nombre de la pieza.');
      expect(validarNombrePieza('x' * 61), contains('60'));
      expect(() => PiezaMaqueta.desdeJson(const {'id': 1}), throwsA(isA<TypeError>()));
      // Pieza nueva (libre): sin inventarioId, con categoría.
      const libre = PiezaMaqueta(id: '9', categoria: 'Bocaditos', nombre: 'Empanadas', precioCentavos: 150, archivo: 'p.png', proporcion: 1);
      final j = libre.aJson();
      expect(j.containsKey('inventarioId'), isFalse);
      final leidaLibre = PiezaMaqueta.desdeJson(j);
      expect((leidaLibre.esLibre, leidaLibre.categoria), (true, 'Bocaditos'));
      expect(pieza.esLibre, isFalse);
      expect(esIdDePiezaLibre('pieza:9'), isTrue);
      expect(esIdDePiezaLibre('silla'), isFalse);
      expect(validarCategoriaPieza(''), 'Elige la categoría de la pieza.');
    });

    test('se guardan, editan y borran en el teléfono', () async {
      final carpeta = await Directory.systemTemp.createTemp('piezas_');
      addTearDown(() => carpeta.delete(recursive: true));
      final local = MaquetaLocal(carpeta);
      final png = File('${carpeta.path}/tmp.png')..writeAsBytesSync([1, 2, 3]);
      final p = await local.crearPieza(inventarioId: 'silla', nombre: ' Silla dorada ', precioCentavos: 350, rutaPng: png.path, proporcion: 0.6);
      expect(p.nombre, 'Silla dorada');
      expect(File(local.rutaPieza(p)).readAsBytesSync(), [1, 2, 3]);
      await local.actualizarPieza(p.con(inventarioId: 'silla', categoria: '', nombre: p.nombre, precioCentavos: 400));
      expect((await MaquetaLocal(carpeta).cargarPiezas()).single.precioCentavos, 400);
      await local.quitarPieza(p);
      expect(await local.cargarPiezas(), isEmpty);
      expect(File(local.rutaPieza(p)).existsSync(), isFalse);
    });

    test('en la maqueta: comparte el stock, usa su precio sin descuento y sale como línea aparte', () {
      const item = ItemInventario(
        id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200,
        control: 'stock', stockTotal: 10, descuentosVolumen: [{'desdeCantidad': 2, 'porcentaje': 50}],
      );
      final c = MaquetaControlador()
        ..actualizarDatos(items: const [item], libres: const {'silla': 3})
        ..cargarGuardado(recortes: const {}, plantillas: const [], piezas: const [pieza], rutaPieza: (p) => '/piezas/${p.archivo}');
      final normal = c.buscar('silla')!, dorada = c.buscar('pieza:7')!;
      expect((dorada.nombre, dorada.precioCentavos, dorada.recorte!.ruta), ('Silla dorada', 350, '/piezas/pieza_7.png'));
      expect(c.deCategoria(MaquetaControlador.categoriaPiezas).single.id, 'pieza:7');
      expect(c.deCategoria('Mobiliario').map((a) => a.id), ['silla']);
      expect(c.delCatalogo.map((a) => a.id), ['silla']);

      expect(c.agregar(normal), isTrue);
      expect(c.agregar(normal), isTrue);
      expect(c.agregar(dorada), isTrue);
      expect(c.disponible(dorada), 0, reason: '2 sillas + 1 pieza = 3 libres');
      expect(c.agregar(dorada), isFalse);
      expect(c.agregar(normal), isFalse);

      // 2 sillas con 50 % = $2,00; la pieza $3,50 sin descuento.
      expect(c.materiales, 200 + 350);
      final lineas = c.resultado.lineas;
      expect(lineas.keys, ['silla', 'pieza:7']);
      expect((lineas['pieza:7']!.inventarioId, lineas['pieza:7']!.nombre, lineas['pieza:7']!.cantidad), ('silla', 'Silla dorada', 1));

      // Artículo desactivado: sus piezas salen de la barra y del lienzo.
      c.actualizarDatos(items: const [], libres: const {});
      expect(c.piezas, isEmpty);
      expect(c.elementos, isEmpty);
    });

    test('pieza nueva por categoría: sin stock, su precio y un inventarioId propio', () {
      const libre = PiezaMaqueta(id: '9', categoria: 'Bocaditos', nombre: 'Empanadas', precioCentavos: 150, archivo: 'p.png', proporcion: 1);
      final c = MaquetaControlador()
        ..actualizarDatos(items: const [], libres: const {})
        ..cargarGuardado(recortes: const {}, plantillas: const [], piezas: const [libre], rutaPieza: (p) => p.archivo);
      final a = c.buscar('pieza:9')!;
      expect((a.nombre, a.item.categoria, a.esPieza, c.disponible(a)), ('Empanadas', 'Bocaditos', true, null));
      expect(c.delCatalogo, isEmpty, reason: 'no es un artículo del Inventario');
      for (var i = 0; i < 12; i++) {
        expect(c.agregar(a), isTrue, reason: 'sin control de stock');
      }
      final l = c.resultado.lineas['pieza:9']!;
      expect((l.inventarioId, l.nombre, l.cantidad, l.control, l.subtotalCentavos), ('pieza:9', 'Empanadas', 12, 'ninguno', 1800));
      expect(c.categoriasUsadas, {'Bocaditos'});
    });

    test('pieza nueva con tope: Disp y Agotado en la maqueta, sin ocupar stock en la agenda', () {
      expect(leerTopePieza(''), (tope: null, error: null));
      expect(leerTopePieza(' 50 '), (tope: 50, error: null));
      for (final malo in ['0', '-3', '2,5', 'diez', '10000']) {
        expect(leerTopePieza(malo).error, 'Escribe una cantidad entera de 1 a 9999, o déjalo vacío.', reason: malo);
      }
      const conTope = PiezaMaqueta(id: '9', categoria: 'Bocaditos', tope: 3, nombre: 'Empanadas', precioCentavos: 150, archivo: 'p.png', proporcion: 1);
      expect(PiezaMaqueta.desdeJson(conTope.aJson()).tope, 3);
      expect(conTope.con(inventarioId: 'silla', categoria: '', nombre: 'x', precioCentavos: 1, tope: 3).tope, isNull,
          reason: 'basada en un artículo usa su stock, no un tope propio');

      final c = MaquetaControlador()
        ..actualizarDatos(items: const [], libres: const {})
        ..cargarGuardado(recortes: const {}, plantillas: const [], piezas: const [conTope], rutaPieza: (p) => p.archivo);
      final a = c.buscar('pieza:9')!;
      expect(c.disponible(a), 3);
      for (var i = 0; i < 3; i++) {
        expect(c.agregar(a), isTrue);
      }
      expect(c.disponible(a), 0);
      expect(c.agregar(a), isFalse);
      expect(c.maximo(a), 3);
      final l = c.resultado.lineas['pieza:9']!;
      expect((l.cantidad, l.control), (3, 'ninguno'), reason: 'el tope es local: la agenda no lo valida');
      expect(c.resultado.topes, {'pieza:9': 3});
    });
  });
}
