import 'dart:io';
import 'dart:typed_data';

import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/servicios/maqueta_local.dart';
import 'package:eventaflex/funciones/maqueta/maqueta_controlador.dart';
import 'package:eventaflex/logica/maqueta/dibujo_sugerido.dart';
import 'package:eventaflex/logica/maqueta/plantilla_maqueta.dart';
import 'package:eventaflex/logica/maqueta/presupuesto_maqueta.dart';
import 'package:eventaflex/logica/maqueta/recorte_maqueta.dart';
import 'package:flutter_test/flutter_test.dart';

/// Maqueta Visual (DERCAS 12.7): reglas puras, almacén local y controlador.
void main() {
  group('Presupuesto', () {
    test('tope, total y semáforo al centavo', () {
      const r = ResumenPresupuesto(presupuesto: 30000, envio: 6000, materiales: 21000);
      expect((r.tope, r.total, r.disponible, r.estado), (24000, 27000, 3000, EstadoPresupuesto.dentro));
      // 90 % del tope (21 600) ya es "cerca".
      expect(const ResumenPresupuesto(presupuesto: 30000, envio: 6000, materiales: 21600).estado, EstadoPresupuesto.cerca);
      expect(const ResumenPresupuesto(presupuesto: 30000, envio: 6000, materiales: 24001).estado, EstadoPresupuesto.excedido);
      expect(const ResumenPresupuesto(presupuesto: 5000, envio: 5000, materiales: 0).estado, EstadoPresupuesto.excedido);
      expect(sumarCentavos([150, 250, 1]), 401);
    });
  });

  group('Dibujo sugerido', () {
    test('primero por el nombre, luego por la categoría, sin tildes', () {
      expect(dibujoSugerido('Silla Tiffany dorada', 'Mobiliario'), Dibujo.silla);
      expect(dibujoSugerido('Tablón 2,40 m', 'Mobiliario'), Dibujo.mesaRectangular);
      expect(dibujoSugerido('Mesa redonda', 'Mobiliario'), Dibujo.mesaRedonda);
      expect(dibujoSugerido('Guirnalda de globos', 'Decoración'), Dibujo.guirnaldaGlobos);
      expect(dibujoSugerido('Columna de globos', 'Decoración'), Dibujo.columnaGlobos);
      expect(dibujoSugerido('Centro de mesa', 'Decoración'), Dibujo.centroMesa);
      expect(dibujoSugerido('Torta de chocolate', 'Tortas'), Dibujo.pastel);
      expect(dibujoSugerido('Combo especial', 'Pastelería'), Dibujo.pastel);
      expect(dibujoSugerido('Parlante', 'Sonido'), isNull);
      for (final d in Dibujo.values) {
        expect(proporcionDibujo[d], isNotNull, reason: '$d sin proporción');
        expect(anchoBaseDibujo[d], isNotNull, reason: '$d sin ancho');
      }
    });
  });

  group('Disponibilidad en la maqueta (DERCAS 14)', () {
    test('stock libre del día menos lo colocado; producción llena; sin control', () {
      expect(disponibleEnMaqueta(control: 'stock', libresDelDia: 5, usados: 2, produccionLlena: false), 3);
      expect(disponibleEnMaqueta(control: 'stock', libresDelDia: 1, usados: 4, produccionLlena: false), 0);
      expect(disponibleEnMaqueta(control: 'stock', libresDelDia: null, usados: 0, produccionLlena: false), 0);
      expect(disponibleEnMaqueta(control: 'produccion', libresDelDia: null, usados: 9, produccionLlena: false), isNull);
      expect(disponibleEnMaqueta(control: 'produccion', libresDelDia: null, usados: 0, produccionLlena: true), 0);
      expect(disponibleEnMaqueta(control: 'ninguno', libresDelDia: null, usados: 99, produccionLlena: true), isNull);
      expect(mensajeAgotado('Silla', 4), 'Stock agotado: no puedes añadir más unidades de Silla (máximo disponible: 4).');
      expect(mensajeProduccionLlena(3, 3), 'Límite de producción alcanzado ese día: ya hay 3 de 3 pedidos.');
    });

    test('la plantilla se guarda y se lee igual', () {
      const p = PlantillaMaqueta(
        nombre: 'Boda jardín',
        presupuestoCentavos: 50000,
        envioCentavos: 8000,
        colocaciones: [Colocacion('silla', 0.25, 0.5, escala: 1.4, rotacion: 0.3)],
      );
      final leida = PlantillaMaqueta.desdeJson(p.aJson());
      final c = leida.colocaciones.single;
      expect((leida.nombre, leida.presupuestoCentavos, leida.envioCentavos), ('Boda jardín', 50000, 8000));
      expect((c.inventarioId, c.x, c.y, c.escala, c.rotacion), ('silla', 0.25, 0.5, 1.4, 0.3));
    });
  });

  group('Recorte con el borrador', () {
    test('borrar y restaurar pintan la máscara', () {
      final m = Uint8List(12 * 12)..fillRange(0, 144, 255);
      aplicarTrazo(m, 12, 12, Trazo(radio: 1.5, restaurar: false)..puntos.addAll([(x: 4.0, y: 4.0), (x: 7.0, y: 4.0)]));
      expect([m[4 * 12 + 4], m[4 * 12 + 5], m[4 * 12 + 7]], [0, 0, 0]);
      expect(m[8 * 12 + 8], 255);
      aplicarTrazo(m, 12, 12, Trazo(radio: 0.5, restaurar: true)..puntos.add((x: 5.0, y: 4.0)));
      expect(m[4 * 12 + 5], 255);
    });

    test('composición premultiplicada y recorte al contenido', () {
      final rgba = Uint8List(12 * 12 * 4);
      final m = Uint8List(12 * 12);
      for (var y = 0; y < 12; y++) {
        for (var x = 0; x < 12; x++) {
          rgba.setAll((y * 12 + x) * 4, [220, 30, 40, 255]);
          if (x >= 3 && x < 9 && y >= 3 && y < 9) m[y * 12 + x] = 255;
        }
      }
      final pre = componerPremultiplicado(rgba, m);
      expect(pre.sublist(0, 4), [0, 0, 0, 0]);
      expect(componerPremultiplicado(Uint8List.fromList([200, 100, 50, 255]), Uint8List.fromList([128])), [100, 50, 25, 128]);
      final r = recortarAlContenido(pre, 12, 12)!;
      expect((r.ancho, r.alto), (10, 10), reason: 'cuadro 6×6 + 2 px de margen por lado');
      expect(recortarAlContenido(Uint8List(16), 2, 2), isNull);
    });
  });

  group('Almacén local por cuenta', () {
    late Directory carpeta;
    setUp(() async => carpeta = await Directory.systemTemp.createTemp('maqueta_'));
    tearDown(() => carpeta.delete(recursive: true));

    test('el recorte queda ligado al artículo y reemplaza al anterior', () async {
      final local = MaquetaLocal(carpeta);
      expect(await local.cargarRecortes(), isEmpty);
      final png = File('${carpeta.path}/tmp.png')..writeAsBytesSync([1, 2, 3]);
      final primero = await local.guardarRecorte('silla', png.path, 0.6);
      final segundo = await local.guardarRecorte('silla', png.path, 0.7);
      expect(File(primero.ruta).existsSync(), isFalse, reason: 'el recorte viejo se borra');
      final leidos = await MaquetaLocal(carpeta).cargarRecortes();
      expect((leidos['silla']!.ruta, leidos['silla']!.proporcion), (segundo.ruta, 0.7));
      await local.quitarRecorte('silla');
      expect(await local.cargarRecortes(), isEmpty);
      expect(File(segundo.ruta).existsSync(), isFalse);
    });

    test('fondos con tope y plantillas; un índice dañado no rompe la lectura', () async {
      final local = MaquetaLocal(carpeta);
      final foto = File('${carpeta.path}/espacio.jpg')..writeAsBytesSync([9]);
      for (var i = 0; i < MaquetaLocal.maxFondos + 2; i++) {
        await local.guardarFondo(foto.path);
      }
      expect((await local.cargarFondos()).length, MaquetaLocal.maxFondos);
      await local.guardarPlantillas(const [PlantillaMaqueta(nombre: 'A', presupuestoCentavos: 100, envioCentavos: 0, colocaciones: [])]);
      expect((await MaquetaLocal(carpeta).cargarPlantillas()).single.nombre, 'A');
      File('${carpeta.path}/plantillas.json').writeAsStringSync('{roto');
      expect(await local.cargarPlantillas(), isEmpty);
    });
  });

  group('Controlador', () {
    const silla = ItemInventario(
      id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200,
      control: 'stock', stockTotal: 10,
      descuentosVolumen: [{'desdeCantidad': 3, 'porcentaje': 10}],
    );
    const torta = ItemInventario(id: 'torta', nombre: 'Torta', categoria: 'Tortas', precioCentavos: 2500, control: 'produccion');
    const arco = ItemInventario(id: 'arco', nombre: 'Arco de flores', categoria: 'Decoración', precioCentavos: 4000);
    const inactivo = ItemInventario(id: 'x', nombre: 'Viejo', categoria: 'Decoración', precioCentavos: 1, activo: false);

    MaquetaControlador nuevo({Map<String, int> libres = const {'silla': 2}, bool lleno = false}) =>
        MaquetaControlador()..actualizarDatos(items: const [silla, torta, arco, inactivo], libres: libres, produccionLlena: lleno);

    test('solo artículos activos; el stock del día limita lo que se coloca', () {
      final c = nuevo();
      expect(c.articulos.map((a) => a.id), ['silla', 'torta', 'arco']);
      final s = c.buscar('silla')!;
      expect(c.agregar(s), isTrue);
      expect(c.duplicarSeleccionado(), isTrue);
      expect(c.disponible(s), 0);
      expect(c.agregar(s), isFalse);
      expect(c.duplicarSeleccionado(), isFalse);
      c.eliminarSeleccionado();
      expect(c.disponible(s), 1, reason: 'eliminar devuelve la unidad');
      expect(c.agregar(c.buscar('arco')!), isTrue, reason: 'sin control: ilimitado');
    });

    test('producción llena bloquea; materiales con descuento por volumen como el Cotizador', () {
      expect(nuevo(lleno: true).agregar(nuevo(lleno: true).buscar('torta')!), isFalse);
      final c = nuevo(libres: const {'silla': 5});
      for (var i = 0; i < 3; i++) {
        c.agregar(c.buscar('silla')!);
      }
      c.agregar(c.buscar('torta')!);
      // 3 × $2,00 = $6,00 − 10 % = $5,40, más la torta $25,00.
      expect(c.materiales, 540 + 2500);
      expect(c.cantidades, {'silla': 3, 'torta': 1});
      expect(c.resultado.envioCentavos, 6000);
    });

    test('plantilla omite lo borrado o agotado; el catálogo nuevo quita lo desactivado', () {
      final c = nuevo();
      const p = PlantillaMaqueta(nombre: 'P', presupuestoCentavos: 40000, envioCentavos: 1000, colocaciones: [
        Colocacion('silla', .2, .5), Colocacion('silla', .3, .5), Colocacion('silla', .4, .5),
        Colocacion('borrado', .5, .5), Colocacion('arco', .6, .5),
      ]);
      expect(c.usarPlantilla(p), 2);
      expect(c.cantidades, {'silla': 2, 'arco': 1});
      expect((c.presupuesto, c.envio), (40000, 1000));
      c.actualizarDatos(items: const [silla, torta], libres: const {'silla': 2});
      expect(c.cantidades, {'silla': 2}, reason: 'el arco ya no está en el catálogo');
    });

    test('recorte guardado manda sobre la foto; el modo rápido usa el dibujo', () {
      final c = nuevo();
      final a = c.buscar('silla')!;
      expect(a.dibujo, Dibujo.silla);
      expect(a.proporcion(modoRapido: false), proporcionDibujo[Dibujo.silla], reason: 'sin foto ni recorte: dibujo');
      c.ponerRecorte('silla', const RecorteArticulo('/r.png', 0.5));
      expect(c.buscar('silla')!.proporcion(modoRapido: false), 0.5);
      expect(c.buscar('silla')!.proporcion(modoRapido: true), proporcionDibujo[Dibujo.silla]);
    });
  });
}
