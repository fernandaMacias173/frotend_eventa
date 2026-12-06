import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/servicios/salida_imagen.dart';
import 'package:eventaflex/datos/servicios/tarjetas_local.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_tarjetas_estado.dart';
import 'package:eventaflex/funciones/catalogo/widgets/lienzo_tarjeta_estado.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/ocupacion_dia.dart';
import 'package:eventaflex/logica/tarjetas_estado.dart';
import 'package:firebase_auth/firebase_auth.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/portafolio_falso.dart';

OcupacionDia dia(String clave, NivelDia nivel) => OcupacionDia(
  fechaClave: clave,
  nivel: nivel,
  porcentaje: nivel == NivelDia.rojo ? 100 : 85,
  pedidosProduccion: 0,
  limiteProduccion: 0,
  eventosActivos: 1,
  conflicto: false,
);

Map<String, OcupacionDia> mapa(List<OcupacionDia> l) => {for (final o in l) o.fechaClave: o};

class RegistroFalso implements RegistroTarjetas {
  RegistroFalso([this.fecha]);
  String? fecha;

  @override
  Future<String?> ultima(String uid) async => fecha;

  @override
  Future<void> marcar(String uid, String fechaClave) async => fecha = fechaClave;
}

class _Usuario extends Fake implements User {
  @override
  String get uid => 'uid-a';
}

class _AuthConUid extends AutenticacionRepositorioFalso {
  @override
  User? get usuarioActual => _Usuario();
}

void main() {
  group('Datos reales de las tarjetas (DERCAS 12.4)', () {
    const hoy = '2026-12-06';

    test('rangos bloqueados: une días Rojos seguidos e ignora pasados y lejanos', () {
      final o = mapa([
        dia('2026-12-05', NivelDia.rojo), // ayer
        dia('2026-12-20', NivelDia.rojo),
        dia('2026-12-21', NivelDia.rojo),
        dia('2026-12-22', NivelDia.rojo),
        dia('2026-12-24', NivelDia.rojo),
        dia('2026-12-25', NivelDia.amarillo),
        dia('2027-03-01', NivelDia.rojo), // fuera de 60 días
      ]);
      final r = TarjetasEstado.rangosBloqueados(o, hoy: hoy);
      expect(r, const [RangoDias('2026-12-20', '2026-12-22'), RangoDias('2026-12-24', '2026-12-24')]);
      expect(r.first.texto, 'Del 20 al 22 de diciembre');
      expect(r.last.texto, 'El 24 de diciembre');
      // Cruce de mes.
      final c = TarjetasEstado.rangosBloqueados(
        mapa([dia('2026-12-31', NivelDia.rojo), dia('2027-01-01', NivelDia.rojo)]),
        hoy: hoy,
      );
      expect(c.single.texto, 'Del 31 de diciembre al 1 de enero');
    });

    test('últimos cupos: Amarillos y Rojos en orden; sin Amarillo no hay tarjeta', () {
      final o = mapa([
        dia('2026-12-12', NivelDia.amarillo),
        dia('2026-12-10', NivelDia.rojo),
        dia('2026-12-11', NivelDia.verde),
        dia('2027-02-01', NivelDia.amarillo), // fuera de 30 días
      ]);
      final d = TarjetasEstado.ultimosCupos(o, hoy: hoy);
      expect(d.map((x) => x.fechaClave), ['2026-12-10', '2026-12-12']);
      expect(d.map((x) => x.etiqueta), ['Agotado', 'Últimos cupos']);
      expect(TarjetasEstado.ultimosCupos(mapa([dia('2026-12-10', NivelDia.rojo)]), hoy: hoy), isEmpty);
      expect(TarjetasEstado.diaCorto('2026-12-12'), 'Sáb 12 dic');
    });

    test('máximos, problemas, aviso del mismo día y nombre de archivo', () {
      var sel = <String>[];
      for (var i = 0; i < TarjetasEstado.maxItems; i++) {
        sel = TarjetasEstado.alternar(sel, 'i$i')!;
      }
      expect(TarjetasEstado.alternar(sel, 'otro'), isNull);
      expect(TarjetasEstado.alternar(sel, 'i0'), hasLength(TarjetasEstado.maxItems - 1));

      expect(TarjetasEstado.problema(TipoTarjeta.noDisponible, rangos: 0, dias: 3, items: 3), contains('fechas bloqueadas'));
      expect(TarjetasEstado.problema(TipoTarjeta.ultimosCupos, rangos: 1, dias: 0, items: 3), contains('casi llenas'));
      expect(TarjetasEstado.problema(TipoTarjeta.semana, rangos: 1, dias: 1, items: 0), isNotNull);
      expect(TarjetasEstado.problema(TipoTarjeta.semana, rangos: 0, dias: 0, items: 1), isNull);

      expect(TarjetasEstado.yaGeneradaHoy(hoy, hoy), isTrue);
      expect(TarjetasEstado.yaGeneradaHoy('2026-12-05', hoy), isFalse);
      expect(TarjetasEstado.yaGeneradaHoy(null, hoy), isFalse);
      expect(TarjetasEstado.nombreArchivo('Dulces Ána & Co', TipoTarjeta.ultimosCupos), 'estado_ultimos_cupos_dulces_ana_co.png');
    });
  });

  group('Lienzo', () {
    testWidgets('las 3 plantillas × 3 casos se dibujan a 360 × 360 sin desbordes', (tester) async {
      for (final p in PlantillaTarjeta.values) {
        for (final t in TipoTarjeta.values) {
          await tester.pumpWidget(MaterialApp(
            home: Center(
              child: LienzoTarjetaEstado(
                plantilla: p,
                tipo: t,
                nombreNegocio: 'Fiestas Chone con un nombre muy largo para probar',
                telefono: '+593991111111',
                rubro: 'Alquiler de mobiliario',
                rangos: const [RangoDias('2026-12-20', '2026-12-22'), RangoDias('2026-12-24', '2026-12-24'),
                  RangoDias('2026-12-28', '2026-12-31'), RangoDias('2027-01-02', '2027-01-02')],
                dias: [for (var i = 10; i < 16; i++) DiaCupo('2026-12-$i', i.isEven ? NivelDia.rojo : NivelDia.amarillo)],
                items: [
                  for (var i = 0; i < 6; i++)
                    ItemInventario(id: '$i', nombre: 'Paquete número $i completo', categoria: 'Sillas', precioCentavos: 12550),
                ],
              ),
            ),
          ));
          expect(tester.getSize(find.byType(LienzoTarjetaEstado)), const Size(360, 360));
          expect(tester.takeException(), isNull, reason: 'sin desbordes en ${p.name}/${t.name}');
          expect(find.text('Creado con EventaFlex'), findsOneWidget);
        }
      }
    });
  });

  group('Pantalla', () {
    late SalidaImagenFalsa salida;
    late RegistroFalso registro;

    Evento evento(String id, String fecha, int sillas) => Evento(
      id: id,
      clienteId: 'c1',
      clienteNombre: 'Ana',
      fecha: Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
      fechaClave: fecha,
      estado: EstadosEvento.confirmado,
      items: [
        LineaCotizacion(inventarioId: 's', nombre: 'Silla', precioUnitarioCentavos: 100, cantidad: sillas, control: 'stock'),
      ],
      totalCentavos: 100 * sillas,
      totalPagadoCentavos: 100 * sillas,
    );

    Future<void> abrir(WidgetTester tester, {String? ultima}) async {
      salida = SalidaImagenFalsa();
      registro = RegistroFalso(ultima);
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.reset);
      final hoy = Fechas.ahora();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
          proveedorEventosRepositorio.overrideWithValue(EventosFalso([
            evento('e1', Fechas.sumarDias(hoy, 3), 10), // Rojo
            evento('e2', Fechas.sumarDias(hoy, 4), 10), // Rojo
            evento('e3', Fechas.sumarDias(hoy, 6), 9), // Amarillo
          ])),
          proveedorClientesRepositorio.overrideWithValue(ClientesFalso()),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [
            ItemInventario(id: 's', nombre: 'Silla', categoria: 'Tortas', precioCentavos: 100, control: 'stock', stockTotal: 10),
            ItemInventario(id: 'p', nombre: 'Combo cumpleaños', categoria: 'Tortas', precioCentavos: 4500, reglaCobro: 'paquete'),
            ItemInventario(id: 'x', nombre: 'Inactivo', categoria: 'Tortas', precioCentavos: 1, activo: false),
          ])),
          proveedorAutenticacionRepositorio.overrideWithValue(_AuthConUid()),
          proveedorSalidaImagen.overrideWithValue(salida),
          proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
          proveedorRegistroTarjetas.overrideWithValue(registro),
        ],
        child: MaterialApp(theme: TemaEventa.claro, home: const PantallaTarjetasEstado()),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> tocar(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// La captura PNG es asíncrona real: se espera fuera del reloj falso.
    Future<void> compartir(WidgetTester tester, {Finder? boton, int esperados = 1}) async {
      final f = boton ?? find.byKey(const ValueKey('tarjeta-compartir'));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(f);
        for (var i = 0; i < 50 && salida.compartidos.length < esperados; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
    }

    testWidgets('los tres casos usan datos reales y se comparte un PNG 1:1', (tester) async {
      await abrir(tester);
      final hoy = Fechas.ahora();
      // Últimos cupos: un Amarillo y dos Rojos de la Agenda.
      expect(find.text('Últimos cupos'), findsWidgets);
      expect(find.text('Agotado'), findsNWidgets(2));
      expect(find.text(TarjetasEstado.diaCorto(Fechas.sumarDias(hoy, 6))), findsOneWidget);

      await tocar(tester, find.byKey(const ValueKey('tarjeta-tipo-noDisponible')));
      final rango = RangoDias(Fechas.sumarDias(hoy, 3), Fechas.sumarDias(hoy, 4)).texto;
      expect(find.text(rango), findsOneWidget);

      await tocar(tester, find.byKey(const ValueKey('tarjeta-tipo-semana')));
      expect(find.text('Combo cumpleaños'), findsNWidgets(2), reason: 'en la tarjeta y en la lista');
      expect(find.text('Inactivo'), findsNothing);
      await tocar(tester, find.byKey(const ValueKey('tarjeta-plantilla-noche')));

      await compartir(tester);
      final (nombre, bytes, tipo) = salida.compartidos.single;
      expect(nombre, 'estado_semana_negocio_de_prueba.png');
      expect(tipo, 'image/png');
      expect(bytes.sublist(1, 4), 'PNG'.codeUnits);
      expect(registro.fecha, hoy);
    });

    testWidgets('si ya se generó una hoy, avisa y no bloquea', (tester) async {
      await abrir(tester, ultima: Fechas.ahora());
      await tocar(tester, find.byKey(const ValueKey('tarjeta-compartir')));
      expect(find.text('Ya generaste una tarjeta hoy'), findsOneWidget);
      await tocar(tester, find.text('Mejor después'));
      expect(salida.compartidos, isEmpty);

      await tocar(tester, find.byKey(const ValueKey('tarjeta-compartir')));
      await compartir(tester, boton: find.byKey(const ValueKey('tarjeta-compartir-igual')));
      expect(salida.compartidos, hasLength(1));
    });

    testWidgets('sin productos elegidos no deja compartir y lo explica', (tester) async {
      await abrir(tester);
      await tocar(tester, find.byKey(const ValueKey('tarjeta-tipo-semana')));
      await tocar(tester, find.byKey(const ValueKey('tarjeta-item-p')));
      await tocar(tester, find.byKey(const ValueKey('tarjeta-item-s')));
      expect(find.byKey(const ValueKey('tarjeta-problema')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const ValueKey('tarjeta-compartir'))).onPressed, isNull);
    });
  });
}
