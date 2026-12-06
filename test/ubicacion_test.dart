import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/servicios/ubicacion_gps.dart';
import 'package:eventaflex/funciones/agenda/widgets/ubicacion_entrega.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_cliente.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_clientes.dart';
import 'package:eventaflex/logica/ubicacion.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/clientes_falso.dart';

/// GPS de prueba: devuelve un punto fijo o lanza la falla indicada.
class GpsFalso extends UbicacionGps {
  GpsFalso({this.punto = const Coordenadas(-0.698123, -80.094567), this.falla});

  final Coordenadas punto;
  final FallaUbicacion? falla;
  int lecturas = 0;
  final ajustesAbiertos = <FallaUbicacion>[];

  @override
  Future<Coordenadas> actual() async {
    lecturas++;
    if (falla case final f?) throw ErrorUbicacion(f);
    return punto;
  }

  @override
  Future<void> abrirAjustes(FallaUbicacion falla) async => ajustesAbiertos.add(falla);
}

Evento evento({double? lat, double? lng, String direccion = 'Av. Alajuela y Pichincha'}) => Evento(
  id: 'e1',
  clienteId: 'c1',
  clienteNombre: 'Ana',
  fecha: Timestamp.fromDate(DateTime.utc(2026, 12, 20, 17)),
  fechaClave: '2026-12-20',
  direccionReferencia: direccion,
  latitud: lat,
  longitud: lng,
);

void main() {
  group('Enlaces de ruta (DERCAS 14.1)', () {
    const gps = Coordenadas(-0.698123, -80.094567);

    test('con GPS usan el punto exacto en Google Maps y Waze', () {
      expect(
        Ubicacion.enlaceRuta(AppMapa.googleMaps, gps: gps, busqueda: 'ignorada').toString(),
        'https://www.google.com/maps/dir/?api=1&destination=-0.698123%2C-80.094567',
      );
      expect(
        Ubicacion.enlaceRuta(AppMapa.waze, gps: gps).toString(),
        'https://waze.com/ul?ll=-0.698123%2C-80.094567&navigate=yes',
      );
    });

    test('sin GPS buscan la dirección como texto, con tildes y ñ codificadas', () {
      final g = Ubicacion.enlaceRuta(AppMapa.googleMaps, busqueda: 'Calle Peña, Chone')!;
      expect(g.host, 'www.google.com');
      expect(g.queryParameters, {'api': '1', 'destination': 'Calle Peña, Chone'});
      final w = Ubicacion.enlaceRuta(AppMapa.waze, busqueda: 'Salón Los Ángeles')!;
      expect(w.queryParameters, {'q': 'Salón Los Ángeles', 'navigate': 'yes'});
      expect(w.toString(), isNot(contains(' ')));
    });

    test('sin GPS ni dirección no hay enlace', () {
      expect(Ubicacion.enlaceRuta(AppMapa.waze, busqueda: '   '), isNull);
      expect(Ubicacion.hayDestino(null, ''), isFalse);
      expect(Ubicacion.hayDestino(gps, ''), isTrue);
      expect(Ubicacion.busqueda(' Av. 1 ', 'Quinta Real'), 'Av. 1, Quinta Real');
      expect(Ubicacion.busqueda('', 'Quinta Real'), 'Quinta Real');
    });
  });

  group('Coordenadas', () {
    test('rangos iguales a firestore.rules y redondeo a 6 decimales', () {
      expect(Coordenadas.desde(-2.17, -79.92), const Coordenadas(-2.17, -79.92));
      expect(Coordenadas.desde(90, 180), isNotNull);
      expect(Coordenadas.desde(91, 0), isNull);
      expect(Coordenadas.desde(0, -180.5), isNull);
      expect(Coordenadas.desde(null, 1), isNull);
      expect(Coordenadas.desde(double.nan, 1), isNull);
      final r = Coordenadas.redondeadas(-0.69812345678, -80.0945671234);
      expect(r, const Coordenadas(-0.698123, -80.094567));
      expect(r.texto, '-0.69812, -80.09457');
    });

    test('Cliente y Evento guardan latitud/longitud solo si existen', () {
      final sin = Cliente(id: 'c', nombre: 'Ana', whatsapp: '+593991111111');
      expect(sin.camposEditables().containsKey('latitud'), isFalse);
      final con = Cliente(id: 'c', nombre: 'Ana', whatsapp: '+593991111111', latitud: -2.1, longitud: -79.9);
      expect(con.camposEditables()['latitud'], -2.1);
      expect(con.camposEditables()['longitud'], -79.9);
      expect(con.conEventos(2, 'recurrente').gps, con.gps);

      final leido = Cliente.desdeMapa('c', {'nombre': 'Ana', 'latitud': -2, 'longitud': -79});
      expect(leido.gps, const Coordenadas(-2, -79));
      expect(Cliente.desdeMapa('c', {'latitud': 95, 'longitud': 0}).gps, isNull);

      expect(evento().aMapa().containsKey('longitud'), isFalse);
      final e = evento(lat: -0.7, lng: -80.1);
      expect(e.aMapa()['latitud'], -0.7);
      expect(e.copiar(estado: 'confirmado').gps, const Coordenadas(-0.7, -80.1));
      expect(Evento.desdeMapa('e1', e.aMapa()).gps, e.gps);
    });
  });

  group('Pantallas', () {
    late List<Uri> abiertos;
    setUp(() => abiertos = []);

    Widget marco(Widget hijo, {GpsFalso? gps, ClientesFalso? clientes}) => ProviderScope(
      overrides: [
        proveedorUbicacionGps.overrideWithValue(gps ?? GpsFalso()),
        proveedorClientesRepositorio.overrideWithValue(clientes ?? ClientesFalso()),
        proveedorAbrirEnlace.overrideWithValue((uri) async {
          abiertos.add(uri);
          return true;
        }),
      ],
      child: MaterialApp(theme: TemaEventa.claro, home: hijo),
    );

    Future<void> tocar(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('cliente: captura el GPS al tocar el botón, lo guarda y se puede quitar', (tester) async {
      final gps = GpsFalso();
      final repo = ClientesFalso();
      await tester.pumpWidget(marco(const PantallaCliente(), gps: gps, clientes: repo));
      await tester.pumpAndSettle();
      expect(gps.lecturas, 0, reason: 'no se lee la ubicación sin que el dueño la pida');

      await tester.enterText(find.byKey(const ValueKey('cliente-nombre')), 'Diana León');
      await tester.enterText(find.byKey(const ValueKey('cliente-whatsapp')), '0997654321');
      await tocar(tester, find.byKey(const ValueKey('gps-capturar')));
      expect(gps.lecturas, 1);
      expect(find.text('GPS: -0.69812, -80.09457'), findsOneWidget);

      await tocar(tester, find.byKey(const ValueKey('gps-quitar')));
      expect(find.byKey(const ValueKey('gps-valor')), findsNothing);
      await tocar(tester, find.byKey(const ValueKey('gps-capturar')));
      await tocar(tester, find.byKey(const ValueKey('guardar-cliente')));
      expect(repo.clientes.single.gps, const Coordenadas(-0.698123, -80.094567));
    });

    testWidgets('permiso bloqueado: mensaje claro y acceso a Ajustes, sin coordenadas', (tester) async {
      final gps = GpsFalso(falla: FallaUbicacion.permisoBloqueado);
      await tester.pumpWidget(marco(
        Scaffold(body: CampoGps(valor: null, alCambiar: (_) => fail('no debe guardar'))),
        gps: gps,
      ));
      await tocar(tester, find.byKey(const ValueKey('gps-capturar')));
      expect(find.text(FallaUbicacion.permisoBloqueado.mensaje), findsOneWidget);
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(gps.ajustesAbiertos, [FallaUbicacion.permisoBloqueado]);
    });

    testWidgets('Cómo llegar: elige Waze o Google Maps y abre el enlace universal', (tester) async {
      await tester.pumpWidget(marco(const Scaffold(
        body: BotonComoLlegar(gps: Coordenadas(-0.7, -80.1), busqueda: 'Av. Alajuela'),
      )));
      await tocar(tester, find.byKey(const ValueKey('como-llegar')));
      expect(find.text('Abrir en Google Maps'), findsOneWidget);
      await tocar(tester, find.byKey(const ValueKey('ruta-waze')));
      expect(abiertos.single.toString(), 'https://waze.com/ul?ll=-0.7%2C-80.1&navigate=yes');

      await tocar(tester, find.byKey(const ValueKey('como-llegar')));
      await tocar(tester, find.byKey(const ValueKey('ruta-googleMaps')));
      expect(abiertos.last.host, 'www.google.com');
    });

    testWidgets('Cómo llegar sin GPS busca la dirección; sin destino no se muestra', (tester) async {
      await tester.pumpWidget(marco(const Scaffold(
        body: Column(children: [
          BotonComoLlegar(gps: null, busqueda: 'Av. Alajuela, Chone'),
          BotonComoLlegar(gps: null, busqueda: ''),
        ]),
      )));
      expect(find.byKey(const ValueKey('como-llegar')), findsOneWidget);
      await tocar(tester, find.byKey(const ValueKey('como-llegar')));
      expect(find.text('Ruta buscando: Av. Alajuela, Chone'), findsOneWidget);
      await tocar(tester, find.byKey(const ValueKey('ruta-googleMaps')));
      expect(abiertos.single.queryParameters['destination'], 'Av. Alajuela, Chone');
    });
  });
}
