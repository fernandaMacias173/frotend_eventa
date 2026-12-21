// v2.31: Portafolio y Maqueta sincronizados, cliente del Worker de imágenes y
// migración segura de la copia local (DERCAS 12.2, 12.7, 22.1 y 22.2).
import 'dart:io';
import 'dart:typed_data';

import 'package:eventaflex/core/plataforma.dart';
import 'package:eventaflex/datos/repositorios/portafolio_repositorio.dart';
import 'package:eventaflex/datos/repositorios/portafolio_sincronizado.dart';
import 'package:eventaflex/datos/servicios/almacen_maqueta.dart';
import 'package:eventaflex/datos/servicios/imagenes_privadas.dart';
import 'package:eventaflex/datos/servicios/maqueta_local.dart';
import 'package:eventaflex/datos/servicios/maqueta_sincronizada.dart';
import 'package:eventaflex/datos/servicios/migracion_sincronizacion.dart';
import 'package:eventaflex/logica/maqueta/plantilla_maqueta.dart';
import 'package:eventaflex/logica/portafolio.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const uid = 'negocioA';

/// Worker falso: guarda los bytes por ruta y puede fallar a pedido.
class ImagenesFalsas implements ImagenesPrivadas {
  final guardadas = <String, Uint8List>{};
  final borradas = <String>[];
  bool fallarSubida = false;

  @override
  Uint8List? enCache(String ruta) => guardadas[ruta];
  @override
  Future<Uint8List> leer(String ruta) async => guardadas[ruta] ?? (throw const ErrorImagenPrivada('no existe'));
  @override
  Future<void> subir(String ruta, Uint8List bytes) async {
    if (fallarSubida) throw const ErrorImagenPrivada('Sin conexión a internet.');
    expect(rutaImagenValida(ruta), isTrue, reason: ruta);
    guardadas[ruta] = bytes;
  }

  @override
  Future<void> borrar(String ruta) async {
    borradas.add(ruta);
    guardadas.remove(ruta);
  }
}

class MarcasFalsas implements MarcasMigracion {
  final hechas = <String>{};
  @override
  Future<bool> hecha(String clave) async => hechas.contains(clave);
  @override
  Future<void> marcar(String clave) async => hechas.add(clave);
}

/// Portafolio del teléfono en memoria.
class PortafolioEnMemoria implements PortafolioRepositorio {
  PortafolioEnMemoria(this.trabajos, this.fotos);
  final List<TrabajoPortafolio> trabajos;
  final Map<String, Uint8List> fotos;
  @override
  Stream<List<TrabajoPortafolio>> observar() => Stream.value(PortafolioReglas.ordenar(trabajos));
  @override
  Future<Uint8List?> foto(TrabajoPortafolio t) async => fotos[t.id];
  @override
  Future<void> agregar({required Uint8List foto, required String titulo, required String categoria, String fechaClave = ''}) =>
      throw UnimplementedError();
  @override
  Future<void> actualizar(TrabajoPortafolio trabajo, {Uint8List? foto}) => throw UnimplementedError();
  @override
  Future<void> eliminar(String id) => throw UnimplementedError();
  @override
  Future<void> reordenar(List<TrabajoPortafolio> enOrden) => throw UnimplementedError();
}

Uint8List b(List<int> v) => Uint8List.fromList(v);

/// Foto del Portafolio con cabecera JPEG (FF D8 FF), como exige el Worker.
Uint8List jpg(int n) => b([0xFF, 0xD8, 0xFF, n]);

void main() {
  group('Capacidades', () {
    test('la web muestra Maqueta y Portafolio solo con la sincronización', () {
      expect(const Capacidades(web: false).maquetaYPortafolio, isTrue);
      expect(const Capacidades(web: true, sincronizacion: false).maquetaYPortafolio, isFalse);
      expect(const Capacidades(web: true, sincronizacion: true).maquetaYPortafolio, isTrue);
      expect(sincronizacionActiva, isFalse, reason: 'apagada por defecto hasta publicar reglas y Worker');
    });
  });

  group('Cliente del Worker de imágenes', () {
    test('envía el token, usa la ruta exacta y guarda en caché', () async {
      final pedidos = <http.Request>[];
      final w = ImagenesWorker(
        urlBase: 'https://worker.ejemplo.dev/',
        token: () async => 'tok',
        cliente: MockClient((r) async {
          pedidos.add(r);
          return switch (r.method) {
            'PUT' => http.Response('{"fotoPath":"x"}', 200),
            'GET' => http.Response.bytes([7, 8], 200),
            _ => http.Response('', 204),
          };
        }),
      );
      const ruta = 'negocios/negocioA/maqueta/pieza_1.png';
      await w.subir(ruta, b([1, 2]));
      expect(pedidos.single.url.toString(), 'https://worker.ejemplo.dev/$ruta');
      expect(pedidos.single.headers['Authorization'], 'Bearer tok');
      expect(pedidos.single.headers['Content-Type'], 'image/png');
      expect(await w.leer(ruta), [1, 2], reason: 'lo recién subido sale de la caché');
      expect(pedidos, hasLength(1));
      await w.borrar(ruta);
      expect(w.enCache(ruta), isNull);
      expect(await w.leer(ruta), [7, 8]);
      expect(pedidos.map((p) => p.method), ['PUT', 'DELETE', 'GET']);
    });

    test('rechaza rutas fuera del contrato y traduce los errores', () async {
      final w = ImagenesWorker(
        urlBase: 'https://worker.ejemplo.dev',
        token: () async => 'tok',
        cliente: MockClient((r) async => http.Response('', 409)),
      );
      for (final mala in ['negocios/a/portafolio/x.png', 'negocios/a/fondos/x.jpg', '../x.jpg', 'https://otro/x.jpg']) {
        expect(rutaImagenValida(mala), isFalse, reason: mala);
        await expectLater(w.leer(mala), throwsA(isA<ErrorImagenPrivada>()));
      }
      await expectLater(
        w.subir('negocios/a/portafolio/x.jpg', b([1])),
        throwsA(isA<ErrorImagenPrivada>().having((e) => e.mensaje, 'mensaje', contains('eliminando'))),
      );
      final sinSesion = ImagenesWorker(urlBase: 'https://worker.ejemplo.dev', token: () async => null, cliente: MockClient((_) async => http.Response('', 200)));
      await expectLater(sinSesion.leer('negocios/a/portafolio/x.jpg'), throwsA(isA<ErrorImagenPrivada>()));
      final sinHttps = ImagenesWorker(urlBase: 'http://worker.ejemplo.dev', token: () async => 't', cliente: MockClient((_) async => http.Response('', 200)));
      await expectLater(sinHttps.leer('negocios/a/portafolio/x.jpg'), throwsA(isA<ErrorImagenPrivada>()));
    });
  });

  group('Portafolio sincronizado', () {
    late FakeFirebaseFirestore db;
    late ImagenesFalsas img;
    late PortafolioSincronizado repo;
    setUp(() {
      db = FakeFirebaseFirestore();
      img = ImagenesFalsas();
      repo = PortafolioSincronizado(uid: uid, firestore: db, imagenes: img);
    });

    test('sube la foto y guarda el contrato de 22.1', () async {
      await repo.agregar(foto: jpg(1), titulo: ' Boda ', categoria: 'Bodas', fechaClave: '2026-12-15');
      final doc = (await db.collection('Negocios/$uid/Portafolio').get()).docs.single;
      expect(doc.data()['titulo'], 'Boda');
      expect(doc.data()['fotoPath'], 'negocios/$uid/portafolio/${doc.id}.jpg');
      expect((doc.data()['orden'], doc.data()['fechaClave']), (0, '2026-12-15'));
      expect(doc.data().containsKey('creadoEn'), isTrue);
      final lista = await repo.observar().first;
      expect(await repo.foto(lista.single), jpg(1));
    });

    test('si la subida falla no queda un trabajo sin foto', () async {
      img.fallarSubida = true;
      await expectLater(repo.agregar(foto: jpg(1), titulo: 'A', categoria: 'B'), throwsA(isA<ErrorImagenPrivada>()));
      expect((await db.collection('Negocios/$uid/Portafolio').get()).docs, isEmpty);
    });

    test('tope de 60, reordenar y eliminar con su foto', () async {
      for (var i = 0; i < PortafolioReglas.maxTrabajos; i++) {
        await db.doc('Negocios/$uid/Portafolio/t$i').set({'titulo': 'T$i', 'categoria': 'C', 'orden': i, 'fechaClave': '', 'fotoPath': 'negocios/$uid/portafolio/t$i.jpg'});
      }
      await expectLater(repo.agregar(foto: jpg(1), titulo: 'A', categoria: 'B'), throwsA(isA<StateError>()));
      expect(img.guardadas, isEmpty, reason: 'no se sube nada si no cabe');
      final lista = await repo.observar().first;
      await repo.reordenar(lista.reversed.toList());
      expect((await repo.observar().first).first.id, 't59');
      await repo.eliminar('t0');
      expect(img.borradas, ['negocios/$uid/portafolio/t0.jpg']);
      expect((await repo.observar().first), hasLength(59));
    });
  });

  group('Maqueta sincronizada', () {
    late FakeFirebaseFirestore db;
    late ImagenesFalsas img;
    late MaquetaSincronizada nube;
    setUp(() {
      db = FakeFirebaseFirestore();
      img = ImagenesFalsas();
      nube = MaquetaSincronizada(uid: uid, firestore: db, imagenes: img);
    });

    test('recortes y piezas con su PNG privado; una pieza de catálogo no lleva tope', () async {
      final r = await nube.guardarRecorte('silla', b([1]), 0.5);
      expect(r.ruta, 'negocios/$uid/maqueta/recorte_silla.png');
      await nube.guardarRecorte('silla', b([2]), 0.7);
      expect((await nube.cargarRecortes())['silla']!.proporcion, 0.7);
      final p = await nube.crearPieza(inventarioId: 'silla', tope: 4, nombre: ' Dorada ', precioCentavos: 350, png: b([3]), proporcion: 1);
      final doc = (await db.doc('Negocios/$uid/Maqueta/${p.id}').get()).data()!;
      expect((doc['tipo'], doc['nombre'], doc.containsKey('tope')), ('pieza', 'Dorada', false));
      await nube.actualizarPieza(p.con(inventarioId: null, categoria: 'Sillas', nombre: 'Libre', precioCentavos: 500, tope: 2));
      final libre = (await nube.cargarPiezas()).single;
      expect((libre.inventarioId, libre.tope, libre.categoria), (null, 2, 'Sillas'));
      await nube.quitarPieza(libre);
      await nube.quitarRecorte('silla');
      expect(img.guardadas, isEmpty);
      expect((await db.collection('Negocios/$uid/Maqueta').get()).docs, isEmpty);
    });

    test('tope de 150 imágenes entre piezas y recortes', () async {
      for (var i = 0; i < TopesMaqueta.imagenes; i++) {
        await db.doc('Negocios/$uid/Maqueta/recorte_a$i').set({'tipo': 'recorte', 'inventarioId': 'a$i', 'proporcion': 1, 'fotoPath': 'negocios/$uid/maqueta/recorte_a$i.png'});
      }
      await expectLater(nube.crearPieza(inventarioId: null, nombre: 'X', precioCentavos: 1, png: b([1]), proporcion: 1), throwsA(isA<StateError>()));
      // Reemplazar un recorte existente sí se permite.
      await nube.guardarRecorte('a0', b([1]), 1);
      expect(img.guardadas, hasLength(1));
    });

    test('plantillas: crea, actualiza y borra; tope de 30', () async {
      const silla = Colocacion('silla', .5, .5);
      await nube.guardarPlantillas(const [PlantillaMaqueta(nombre: 'Boda', presupuestoCentavos: 100, envioCentavos: 10, colocaciones: [silla])]);
      final guardada = (await nube.cargarPlantillas()).single;
      expect((guardada.nombre, guardada.colocaciones.single.inventarioId), ('Boda', 'silla'));
      expect(guardada.id, isNotNull);
      final doc = (await db.doc('Negocios/$uid/Maqueta/${guardada.id}').get()).data()!;
      expect((doc['tipo'], doc['presupuestoCentavos'], doc['envioCentavos']), ('plantilla', 100, 10));
      expect(doc.keys, isNot(contains('fondo')), reason: 'la foto del espacio nunca viaja');
      await nube.guardarPlantillas([guardada, const PlantillaMaqueta(nombre: 'XV', presupuestoCentavos: 0, envioCentavos: 0, colocaciones: [])]);
      expect((await nube.cargarPlantillas()).map((p) => p.nombre).toSet(), {'Boda', 'XV'});
      await nube.guardarPlantillas([guardada]);
      expect((await nube.cargarPlantillas()).single.id, guardada.id);
      await expectLater(
        nube.guardarPlantillas([for (var i = 0; i <= TopesMaqueta.plantillas; i++) PlantillaMaqueta(nombre: '$i', presupuestoCentavos: 0, envioCentavos: 0, colocaciones: const [])]),
        throwsA(isA<StateError>()),
      );
    });

    test('las fotos del espacio no se suben: en la web viven solo en memoria', () async {
      final ruta = await nube.guardarFondo(b([9]));
      expect(ruta, startsWith(ImagenesEnMemoria.prefijo));
      expect(ImagenesEnMemoria.leer(ruta), [9]);
      expect(await nube.cargarFondos(), [ruta]);
      expect(img.guardadas, isEmpty);
      expect((await db.collection('Negocios/$uid/Maqueta').get()).docs, isEmpty);
    });
  });

  group('Migración segura', () {
    late Directory carpeta;
    setUp(() async => carpeta = await Directory.systemTemp.createTemp('migracion_'));
    tearDown(() => carpeta.delete(recursive: true));

    test('Portafolio: sube lo que falta con su id, sin borrar la copia local', () async {
      final db = FakeFirebaseFirestore();
      final img = ImagenesFalsas();
      final nube = PortafolioSincronizado(uid: uid, firestore: db, imagenes: img);
      final local = PortafolioEnMemoria([
        const TrabajoPortafolio(id: 'loc1', titulo: 'Boda', categoria: 'Bodas', fotoPath: 'loc1.jpg', orden: 0),
        const TrabajoPortafolio(id: 'loc2', titulo: 'XV', categoria: 'XV', fotoPath: 'loc2.jpg', orden: 1),
      ], {'loc1': jpg(1), 'loc2': jpg(2)});
      final marcas = MarcasFalsas();
      final m = MigracionSincronizacion(uid: uid, marcas: marcas);

      img.fallarSubida = true;
      await expectLater(m.portafolio(local, nube), throwsA(isA<ErrorImagenPrivada>()));
      expect(marcas.hechas, isEmpty, reason: 'sin subida confirmada no se marca');

      img.fallarSubida = false;
      expect(await m.portafolio(local, nube), (subidos: 2, omitidos: 0));
      expect((await nube.leerTodos()).map((t) => t.id), ['loc1', 'loc2']);
      expect(img.guardadas['negocios/$uid/portafolio/loc2.jpg'], jpg(2));
      expect(local.trabajos, hasLength(2), reason: 'la copia local se conserva');
      expect(marcas.hechas, {m.clavePortafolio});
      expect(await m.portafolio(local, nube), (subidos: 0, omitidos: 0));
    });

    test('Portafolio: migra al abrir el repositorio y reintenta tras un fallo sin duplicar', () async {
      final db = FakeFirebaseFirestore();
      final img = ImagenesFalsas()..fallarSubida = true;
      final local = PortafolioEnMemoria([const TrabajoPortafolio(id: 'loc1', titulo: 'Boda', categoria: 'B', fotoPath: 'f', orden: 0)], {'loc1': jpg(1)});
      final marcas = MarcasFalsas();
      final nube = PortafolioSincronizado(
        uid: uid,
        firestore: db,
        imagenes: img,
        migrar: (n) => MigracionSincronizacion(uid: uid, marcas: marcas).portafolio(local, n),
      );
      expect(await nube.observar().first, isEmpty, reason: 'un fallo no bloquea la lista');
      img.fallarSubida = false;
      expect((await nube.observar().first).single.id, 'loc1');
      expect((await nube.observar().first), hasLength(1));
    });

    test('Maqueta: recortes, piezas con el mismo id y plantillas; la copia local queda', () async {
      final local = MaquetaLocal(carpeta);
      await local.guardarRecorte('silla', b([1]), 0.5);
      final pieza = await local.crearPieza(inventarioId: null, categoria: 'Sillas', tope: 3, nombre: 'Dorada', precioCentavos: 900, png: b([2]), proporcion: 1);
      await local.guardarPlantillas([
        PlantillaMaqueta(nombre: 'Boda', presupuestoCentavos: 0, envioCentavos: 0, colocaciones: [Colocacion(pieza.clave, .5, .5)]),
      ]);
      await local.guardarFondo(b([9]));
      final db = FakeFirebaseFirestore();
      final img = ImagenesFalsas();
      final nube = MaquetaSincronizada(uid: uid, firestore: db, imagenes: img, fondos: local);
      final marcas = MarcasFalsas();
      final m = MigracionSincronizacion(uid: uid, marcas: marcas);

      expect(await m.maqueta(local, nube), (subidos: 3, omitidos: 0));
      expect((await nube.cargarPiezas()).single.id, pieza.id);
      expect(img.guardadas['negocios/$uid/maqueta/${pieza.id}.png'], [2]);
      expect((await nube.cargarPlantillas()).single.colocaciones.single.inventarioId, pieza.clave);
      expect(img.guardadas.keys.where((k) => !k.contains('/maqueta/')), isEmpty, reason: 'el fondo no se sube');
      expect(img.guardadas, hasLength(2));
      expect(await local.cargarPiezas(), hasLength(1), reason: 'la copia local se conserva');
      expect(File(local.rutaPieza(pieza)).existsSync(), isTrue);
      expect(marcas.hechas, {m.claveMaqueta});

      // Sin la marca (por ejemplo, otro teléfono) no se duplica nada.
      expect(await MigracionSincronizacion(uid: uid, marcas: MarcasFalsas()).maqueta(local, nube), (subidos: 0, omitidos: 0));
      expect((await db.collection('Negocios/$uid/Maqueta').get()).docs, hasLength(3));
    });
  });
}
