import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_clientes.dart';
import 'package:eventaflex/logica/clientes.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/clientes_falso.dart';
import 'apoyo/perfil_falso.dart';

Cliente cliente(String id, String nombre, String tel, {int eventos = 0}) =>
    Cliente(id: id, nombre: nombre, whatsapp: tel, totalEventos: eventos);

Future<void> pulsar(WidgetTester tester, Finder f) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  group('Reglas de clientes', () {
    test('categoría con umbrales por defecto (1 y 5) y personalizados', () {
      String cat(int n, [int r = 1, int v = 5]) => ReglasClientes.categoria(
        totalEventos: n,
        umbralRecurrente: r,
        umbralVip: v,
      );
      expect(cat(0), 'nuevo');
      expect(cat(1), 'recurrente');
      expect(cat(4), 'recurrente');
      expect(cat(5), 'vip');
      expect(cat(12), 'vip');
      expect(cat(2, 3, 6), 'nuevo');
      expect(cat(3, 3, 6), 'recurrente');
      expect(cat(0, 0, 0), 'nuevo');
      expect(ReglasClientes.etiquetas['nuevo'], 'Normal');
    });

    test('normaliza teléfonos de Ecuador a formato internacional', () {
      expect(ReglasClientes.normalizarWhatsapp('0991234567'), '+593991234567');
      expect(ReglasClientes.normalizarWhatsapp('099 123 4567'), '+593991234567');
      expect(ReglasClientes.normalizarWhatsapp('991234567'), '+593991234567');
      expect(ReglasClientes.normalizarWhatsapp('593991234567'), '+593991234567');
      expect(ReglasClientes.normalizarWhatsapp('+57 300 123 4567'), '+573001234567');
      for (final malo in ['', 'abc', '12345', '099123', '+1234567890123456']) {
        expect(ReglasClientes.normalizarWhatsapp(malo), isNull, reason: malo);
      }
    });

    test('correo y cédula/RUC opcionales', () {
      expect(ReglasClientes.validarCorreo(''), isNull);
      expect(ReglasClientes.validarCorreo('ana@correo.ec'), isNull);
      expect(ReglasClientes.validarCorreo('ana@'), isNotNull);
      expect(ReglasClientes.validarIdentificacion(''), isNull);
      expect(ReglasClientes.validarIdentificacion('1312345678'), isNull);
      expect(ReglasClientes.validarIdentificacion('1312345678001'), isNull);
      expect(ReglasClientes.validarIdentificacion('13123'), isNotNull);
    });

    test('búsqueda por nombre sin tildes o por teléfono con 0 inicial', () {
      bool busca(String q) => ReglasClientes.coincide(
        nombre: 'María Ñúñez',
        whatsapp: '+593991234567',
        busqueda: q,
      );
      expect(busca(''), isTrue);
      expect(busca('maria'), isTrue);
      expect(busca('ÑUÑ'), isTrue);
      expect(busca('0991234'), isTrue);
      expect(busca('1234567'), isTrue);
      expect(busca('pedro'), isFalse);
      expect(busca('0888'), isFalse);
    });

    test('enlaces de WhatsApp y llamada', () {
      expect(
        ReglasClientes.enlaceWhatsapp('+593991234567').toString(),
        'https://wa.me/593991234567',
      );
      expect(
        ReglasClientes.enlaceLlamada('+593991234567').toString(),
        'tel:+593991234567',
      );
    });
  });

  group('Pantalla de clientes', () {
    late List<Uri> abiertos;
    late Cliente? cotizado;

    Widget marco(ClientesFalso repo) => ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(
          PerfilFalso(negocio: negocioPrueba()),
        ),
        proveedorClientesRepositorio.overrideWithValue(repo),
        proveedorAbrirEnlace.overrideWithValue((uri) async {
          abiertos.add(uri);
          return true;
        }),
      ],
      child: MaterialApp(
        theme: TemaEventa.claro,
        home: Scaffold(
          body: PantallaClientes(alCotizar: (c) => cotizado = c),
        ),
      ),
    );

    setUp(() {
      abiertos = [];
      cotizado = null;
    });

    testWidgets('insignias, filtros y búsqueda instantánea', (tester) async {
      await tester.pumpWidget(marco(ClientesFalso([
        cliente('1', 'Ana Vera', '+593991111111'),
        cliente('2', 'Bruno Mora', '+593992222222', eventos: 2),
        cliente('3', 'Carla Ruiz', '+593993333333', eventos: 7),
      ])));
      await tester.pumpAndSettle();
      expect(find.text('Normal'), findsOneWidget);
      expect(find.text('Recurrente'), findsOneWidget);
      expect(find.text('VIP'), findsNWidgets(2)); // chip de filtro + insignia

      await pulsar(tester, find.byKey(const ValueKey('filtro-cliente-vip')));
      expect(find.text('Carla Ruiz'), findsOneWidget);
      expect(find.text('Ana Vera'), findsNothing);
      await pulsar(tester, find.byKey(const ValueKey('filtro-cliente-nuevo')));
      expect(find.text('Ana Vera'), findsOneWidget);
      expect(find.text('Carla Ruiz'), findsNothing);
      await pulsar(tester, find.byKey(const ValueKey('filtro-cliente-todos')));

      await tester.enterText(find.byKey(const ValueKey('buscar-cliente')), '0992');
      await tester.pumpAndSettle();
      expect(find.text('Bruno Mora'), findsOneWidget);
      expect(find.text('Ana Vera'), findsNothing);
      await tester.enterText(find.byKey(const ValueKey('buscar-cliente')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.textContaining('Ningún cliente coincide'), findsOneWidget);
    });

    testWidgets('crear, editar y eliminar con confirmación', (tester) async {
      final repo = ClientesFalso();
      await tester.pumpWidget(marco(repo));
      await tester.pumpAndSettle();
      expect(find.textContaining('Aún no tienes clientes'), findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('nuevo-cliente')));
      await pulsar(tester, find.byKey(const ValueKey('guardar-cliente')));
      expect(find.text('Escribe el nombre del cliente.'), findsOneWidget);
      expect(find.textContaining('Escribe un número válido'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('cliente-nombre')), 'Diana León');
      await tester.enterText(find.byKey(const ValueKey('cliente-whatsapp')), '099 765 4321');
      await tester.enterText(find.byKey(const ValueKey('cliente-identificacion')), '123');
      await pulsar(tester, find.byKey(const ValueKey('guardar-cliente')));
      expect(find.textContaining('cédula tiene 10'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('cliente-identificacion')), '1312345678');
      await tester.enterText(find.byKey(const ValueKey('cliente-direccion')), 'Barrio Centro');
      await pulsar(tester, find.byKey(const ValueKey('guardar-cliente')));

      expect(repo.clientes.single.whatsapp, '+593997654321');
      expect(repo.clientes.single.identificacion, '1312345678');
      expect(find.text('Cliente creado.'), findsOneWidget);
      expect(find.text('Normal'), findsOneWidget);

      await pulsar(tester, find.byTooltip('Editar Diana León'));
      await tester.enterText(find.byKey(const ValueKey('cliente-nombre')), 'Diana León Paz');
      await pulsar(tester, find.byKey(const ValueKey('guardar-cliente')));
      expect(repo.clientes.single.nombre, 'Diana León Paz');
      expect(repo.clientes.single.id, 'c0');

      await pulsar(tester, find.byTooltip('Eliminar Diana León Paz'));
      await pulsar(tester, find.widgetWithText(TextButton, 'Eliminar'));
      expect(repo.clientes, isEmpty);
    });

    testWidgets('acciones rápidas: WhatsApp, llamar y cotizar', (tester) async {
      await tester.pumpWidget(marco(ClientesFalso([
        cliente('1', 'Ana Vera', '+593991111111'),
      ])));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byTooltip('WhatsApp a Ana Vera'));
      await pulsar(tester, find.byTooltip('Llamar a Ana Vera'));
      expect(abiertos.map((u) => u.toString()), [
        'https://wa.me/593991111111',
        'tel:+593991111111',
      ]);
      await pulsar(tester, find.byKey(const ValueKey('cotizar-1')));
      expect(cotizado?.nombre, 'Ana Vera');
    });
  });
}
