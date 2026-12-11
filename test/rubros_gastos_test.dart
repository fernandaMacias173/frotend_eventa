import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/gasto.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/modelos/negocio.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/servicios/operacion_local.dart';
import 'package:eventaflex/funciones/catalogo/widgets/filtro_categorias.dart';
import 'package:eventaflex/funciones/catalogo/widgets/icono_categoria.dart';
import 'package:eventaflex/funciones/catalogo/widgets/tarjeta_item.dart';
import 'package:eventaflex/funciones/clientes_finanzas/widgets/formulario_gasto.dart';
import 'package:eventaflex/funciones/cotizador/datos_operacion.dart';
import 'package:eventaflex/funciones/cotizador/widgets/lista_articulos.dart';
import 'package:eventaflex/funciones/dashboard/widgets/entregas_retiros.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/finanzas.dart';
import 'package:eventaflex/logica/hoja_ruta.dart';
import 'package:eventaflex/logica/perfil_rubro.dart';
import 'package:eventaflex/logica/catalogo.dart';
import 'package:eventaflex/logica/rubros.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const mobiliario = 'Eventos y Alquiler de Mobiliario';
const reposteria = 'Repostería y Postres';
const catering = 'Catering y Banquetes';
const decoracion = 'Decoración';

class _Usuario extends Fake implements User {
  @override
  String get uid => 'uid-a';
}

class _ConSesion extends AutenticacionRepositorioFalso {
  @override
  User? get usuarioActual => _Usuario();
}

class _Almacen implements AlmacenOperacionLocal {
  final hojas = <String, HojaRuta>{};
  @override
  Future<int> leerTope(String uid) async => 0;
  @override
  Future<void> guardarTope(String uid, int c) async {}
  @override
  Future<HojaRuta> leerHoja(String uid, String id) async => hojas['$uid/$id'] ?? const HojaRuta();
  @override
  Future<void> guardarHoja(String uid, String id, HojaRuta h) async => hojas['$uid/$id'] = h;
  @override
  Future<PreferenciasSeguridad> leerSeguridad(String uid) async => const PreferenciasSeguridad();
  @override
  Future<void> guardarSeguridad(String uid, PreferenciasSeguridad p) async {}
}

const sillas = LineaCotizacion(
    inventarioId: 'sillas', nombre: 'Sillas Tiffany', precioUnitarioCentavos: 150, cantidad: 40, control: 'stock');

Evento evento(String id, String dia, String estado, {List<LineaCotizacion> items = const [sillas]}) => Evento(
      id: id, clienteId: 'k1', clienteNombre: 'Ana Vera', fecha: Timestamp.now(), fechaClave: dia, estado: estado,
      totalCentavos: 6000, totalPagadoCentavos: 3000, items: items,
    );

DatosOperacion datosCon(List<Evento> eventos, String rubro) => DatosOperacion(
      negocio: Negocio(
        nombre: 'Negocio de prueba', correo: 'a@b.ec', telefono: '0990000000', rubro: rubro,
        ultimoAcceso: Timestamp.now(), consentimientos: const {}, creadoEn: Timestamp.now(), actualizadoEn: Timestamp.now(),
      ),
      eventos: eventos,
      clientes: const [Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991234567')],
      items: const [],
    );

void main() {
  group('PerfilRubro: modalidades (v2.18)', () {
    test('cada rubro ofrece sus modalidades con nombres propios', () {
      expect(PerfilRubro.modalidades(mobiliario), ['unidad', 'dia', 'hora']);
      expect(PerfilRubro.etiquetaModalidad('dia', mobiliario), 'Por día / noche');
      expect(PerfilRubro.etiquetaModalidad('unidad', mobiliario), 'Por evento');
      expect(PerfilRubro.modalidades(reposteria), ['unidad', 'paquete']);
      expect(PerfilRubro.etiquetaModalidad('unidad', reposteria), 'Por unidad / porción');
      expect(PerfilRubro.etiquetaModalidad('unidad', catering), 'Por persona / platillo');
      expect(PerfilRubro.etiquetaModalidad('paquete', decoracion), 'Paquete temático');
      expect(PerfilRubro.modalidades('Quinta Los Almendros'), ['dia', 'hora', 'paquete', 'unidad']);
      expect(PerfilRubro.etiquetaModalidad('dia', 'Quinta Los Almendros'), 'Por jornada / noche');
      expect(PerfilRubro.etiquetaModalidad('paquete', 'Quinta Los Almendros'), 'Paquete (comida, piscina…)');
      // "Otro" que suena a comida se comporta como consumo.
      expect(PerfilRubro.modalidades('Bocaditos de Ana'), ['unidad', 'paquete']);
    });

    test('solo usa los valores de reglaCobro que aceptan las reglas de BACK', () {
      for (final r in [mobiliario, reposteria, catering, decoracion, 'Salón', 'Bocaditos', '']) {
        expect(PerfilRubro.modalidades(r).toSet().difference({'unidad', 'hora', 'dia', 'paquete'}), isEmpty);
      }
      // Conserva la regla actual del ítem aunque el rubro no la sugiera.
      expect(PerfilRubro.modalidades(reposteria, actual: 'dia'), contains('dia'));
    });

    test('stock, vitrina, hora de servicio y texto del cierre', () {
      expect(PerfilRubro.muestraStock(mobiliario), isTrue);
      expect(PerfilRubro.muestraStock(reposteria), isFalse);
      expect(PerfilRubro.esVitrina(reposteria), isTrue);
      expect(PerfilRubro.usaHoraServicio(catering), isTrue);
      expect(PerfilRubro.usaHoraServicio(mobiliario), isFalse);
      expect(PerfilRubro.accionCierre(mobiliario), 'Marcar recogido');
      expect(PerfilRubro.accionCierre(decoracion), 'Marcar recogido');
      expect(PerfilRubro.accionCierre(reposteria), 'Marcar cerrado');
      expect(PerfilRubro.accionCierre(catering), 'Marcar cerrado');
      expect(PerfilRubro.accionCierre('Quinta Los Almendros'), 'Marcar cerrado');
      // Vitrina en todos menos mobiliario (inventario y logística).
      expect([for (final r in [mobiliario, reposteria, catering, decoracion, 'Salón']) PerfilRubro.esVitrina(r)],
          [false, true, true, true, true]);
      expect(PerfilRubro.modalidades(decoracion), ['paquete', 'unidad']);
      expect(PerfilRubro.etiquetaModalidad('unidad', decoracion), 'Por evento / unidad');
      expect(PerfilRubro.etiquetaModalidad('unidad', 'Quinta Los Almendros'), 'Por evento');
    });
  });

  group('Categorías e íconos de los 5 rubros (v2.18)', () {
    const iconos = {
      mobiliario: [Icons.chair_outlined, Icons.table_restaurant_outlined, Icons.texture_outlined, Icons.festival_outlined, Icons.inventory_2_outlined],
      reposteria: [Icons.cake_outlined, Icons.bakery_dining_outlined, Icons.icecream_outlined, Icons.local_drink_outlined, Icons.cookie_outlined],
      catering: [Icons.restaurant_outlined, Icons.room_service_outlined, Icons.wine_bar_outlined, Icons.icecream_outlined, Icons.dinner_dining_outlined, Icons.inventory_2_outlined],
      decoracion: [Icons.celebration_outlined, Icons.bubble_chart_outlined, Icons.local_florist_outlined, Icons.chair_alt_outlined, Icons.emoji_objects_outlined, Icons.inventory_2_outlined],
      Rubros.otro: [Icons.apartment_outlined, Icons.bed_outlined, Icons.pool_outlined, Icons.restaurant_outlined, Icons.card_giftcard_outlined, Icons.inventory_2_outlined],
    };
    for (final MapEntry(key: rubro, value: esperados) in iconos.entries) {
      test('$rubro: cada categoría sugerida tiene su ícono propio', () {
        final cats = Rubros.categoriasSugeridas(rubro);
        // v2.26: "Combos" en todos los rubros (Mobiliario y Repostería ya la tenían).
        expect(cats, hasLength(esperados.length));
        expect(cats.any(Catalogo.esCombo), isTrue);
        expect([for (final c in cats) iconoSugerido(c, rubro)], esperados);
        expect({for (final c in cats) iconoCategoria(c, rubro: rubro)}, hasLength(cats.length));
      });
    }

    test('"Bebidas" cambia de ícono según el rubro', () {
      expect(iconoCategoria('Bebidas', rubro: reposteria), Icons.local_drink_outlined);
      expect(iconoCategoria('Bebidas', rubro: catering), Icons.wine_bar_outlined);
    });

    test('al cambiar de rubro se aplican sus categorías y se conservan las propias y las usadas', () {
      final actuales = ['Sillas', 'Mesas', 'Mantelería', 'Carpas', 'Combos', 'Vajilla propia'];
      expect(Rubros.alCambiarRubro(actuales, reposteria),
          ['Tortas', 'Bocadillos', 'Postres', 'Bebidas', 'Combos dulces', 'Vajilla propia']);
      // "Sillas" aún la usan artículos del catálogo: no se pierde.
      expect(Rubros.alCambiarRubro(actuales, reposteria, enUso: {'Sillas'}),
          ['Tortas', 'Bocadillos', 'Postres', 'Bebidas', 'Combos dulces', 'Sillas', 'Vajilla propia']);
      // Sin duplicados al compartir nombres (Postres, Bebidas, Paquetes).
      expect(Rubros.alCambiarRubro(Rubros.categoriasSugeridas(reposteria), catering),
          ['Menús', 'Entradas', 'Bebidas', 'Postres', 'Paquetes', 'Combos']);
      // Las sugeridas antes de v2.18 también se reconocen.
      expect(Rubros.alCambiarRubro(['Arcos', 'Temáticos'], decoracion), Rubros.categoriasSugeridas(decoracion));
    });
  });

  group('PerfilRubro: categorías de gasto', () {
    test('cada categoría cae en un tipo válido de Gastos (DERCAS 22.1)', () {
      final validos = {...TiposGasto.operativos, TiposGasto.ayudante};
      for (final r in [mobiliario, reposteria, catering, decoracion, 'Salón']) {
        final cats = PerfilRubro.categoriasGasto(r);
        expect(cats.map((c) => c.tipo).toSet().difference(validos), isEmpty, reason: r);
        expect(cats.last.etiqueta, 'Otros');
      }
      expect(PerfilRubro.categoriasGasto(catering).map((c) => c.etiqueta),
          ['Insumos / Alimentos', 'Bebidas / Hielo', 'Menaje / Desechables', 'Personal / Meseros', 'Transporte', 'Otros']);
    });

    test('la categoría va al inicio del concepto y se puede leer de vuelta', () {
      const hielo = CategoriaGasto('Bebidas / Hielo', TiposGasto.insumo);
      const otros = CategoriaGasto('Otros', TiposGasto.otro);
      final c = PerfilRubro.conceptoConCategoria(hielo, ' 3 fundas ');
      expect(c, 'Bebidas / Hielo · 3 fundas');
      expect(PerfilRubro.leerConcepto(c, TiposGasto.insumo), (categoria: 'Bebidas / Hielo', concepto: '3 fundas'));
      expect(PerfilRubro.conceptoConCategoria(otros, 'Varios'), 'Varios');
      // Gasto anterior a v2.18: usa el nombre de su tipo.
      expect(PerfilRubro.leerConcepto('Harina', TiposGasto.insumo), (categoria: 'Insumos', concepto: 'Harina'));
      expect(PerfilRubro.leerConcepto('Ana · algo', TiposGasto.otro).concepto, 'Ana · algo');
    });

    test('el concepto con categoría no supera los 80 caracteres de las reglas', () {
      const hielo = CategoriaGasto('Bebidas / Hielo', TiposGasto.insumo);
      expect(PerfilRubro.validarConcepto(hielo, 'a' * 62), isNull);
      expect(PerfilRubro.validarConcepto(hielo, 'a' * 63), 'Con la categoría, el concepto admite 62 caracteres.');
      expect(PerfilRubro.validarConcepto(hielo, '  '), 'Escribe el concepto del gasto.');
    });
  });

  group('Hoja de ruta, hora de servicio y stock libre', () {
    test('el cierre local se guarda en la hoja y se ignora si está dañado', () {
      final h = const HojaRuta().copiar(cerradoEn: '2026-12-05T18:00:00.000');
      expect(HojaRuta.desdeJson(h.aJson()).cerrado, isTrue);
      expect(HojaRuta.desdeJson(h.copiar(cerradoEn: '').aJson()).cerrado, isFalse);
      expect(HojaRuta.desdeJson('{"tareas":[],"cerradoEn":"ayer"}').cerrado, isFalse);
    });

    test('la hora de servicio se escribe, reemplaza y quita en las notas', () {
      final a = ValidacionHojaRuta.conHora('Sin gluten', '13:30');
      expect(a, 'Hora: 13:30\nSin gluten');
      expect(ValidacionHojaRuta.horaDeNotas(a), '13:30');
      final b = ValidacionHojaRuta.conHora(a, '19:00');
      expect(b, 'Hora: 19:00\nSin gluten');
      expect(ValidacionHojaRuta.conHora(b, ''), 'Sin gluten');
      expect(ValidacionHojaRuta.conHora('', '08:05'), 'Hora: 08:05');
    });

    test('stock libre: solo restan los eventos que bloquean capacidad', () {
      final libres = Capacidad.libres(
        fechaClave: '2026-12-05',
        eventos: [
          evento('a', '2026-12-05', EstadosEvento.confirmado).ocupacion,
          evento('b', '2026-12-05', EstadosEvento.borrador).ocupacion,
          evento('c', '2026-12-05', EstadosEvento.reservaParcial).ocupacion,
        ],
        stockTotales: const {'sillas': 100},
        excluirId: 'c',
      );
      expect(libres, {'sillas': 60});
    });
  });

  group('Widgets v2.18', () {
    testWidgets('gasto de catering: categoría del rubro sobre un tipo existente', (tester) async {
      Gasto? resultado;
      await tester.pumpWidget(MaterialApp(
        theme: TemaEventa.claro,
        home: Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () async => resultado = await pedirGasto(c, ayudante: false, fechaEvento: '2026-12-05', rubro: catering),
              child: const Text('abrir'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Menaje / Desechables'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('gasto-categoria-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('gasto-concepto')), '3 fundas');
      await tester.enterText(find.byKey(const ValueKey('gasto-monto')), '4,50');
      await tester.ensureVisible(find.byKey(const ValueKey('gasto-guardar')));
      await tester.tap(find.byKey(const ValueKey('gasto-guardar')));
      await tester.pumpAndSettle();
      expect((resultado!.tipo, resultado!.concepto, resultado!.montoCentavos),
          (TiposGasto.insumo, 'Bebidas / Hielo · 3 fundas', 450));
    });

    testWidgets('categoría de personal pide el nombre y se guarda como ayudante', (tester) async {
      Gasto? resultado;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () async => resultado = await pedirGasto(c, ayudante: false, fechaEvento: '2026-12-05', rubro: catering),
              child: const Text('abrir'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('gasto-nombre-ayudante')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('gasto-categoria-3')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('gasto-nombre-ayudante')), 'Luis Mera');
      await tester.enterText(find.byKey(const ValueKey('gasto-concepto')), 'Mesero');
      await tester.enterText(find.byKey(const ValueKey('gasto-monto')), '20');
      await tester.ensureVisible(find.byKey(const ValueKey('gasto-guardar')));
      await tester.tap(find.byKey(const ValueKey('gasto-guardar')));
      await tester.pumpAndSettle();
      expect((resultado!.tipo, resultado!.nombreAyudante, resultado!.concepto),
          (TiposGasto.ayudante, 'Luis Mera', 'Personal / Meseros · Mesero'));
    });

    for (final (rubro, accion, estado) in [(mobiliario, 'Marcar recogido', 'Recogido'), (reposteria, 'Marcar cerrado', 'Cerrado')]) {
      testWidgets('"Hoy y mañana": $accion se guarda en el teléfono', (tester) async {
        final almacen = _Almacen();
        await tester.pumpWidget(ProviderScope(
          overrides: [
            proveedorAlmacenOperacion.overrideWithValue(almacen),
            proveedorAutenticacionRepositorio.overrideWithValue(_ConSesion()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: EntregasRetiros(datos: datosCon([evento('e1', '2026-12-05', EstadosEvento.confirmado)], rubro), hoy: '2026-12-05'),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(find.text(accion), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('cerrar-e1')));
        await tester.pumpAndSettle();
        expect(almacen.hojas['uid-a/e1']!.cerrado, isTrue);
        expect(find.byKey(const ValueKey('reabrir-e1')), findsOneWidget);
        expect(find.text('$estado · Deshacer'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('reabrir-e1')));
        await tester.pumpAndSettle();
        expect(almacen.hojas['uid-a/e1']!.cerrado, isFalse);
      });
    }

    testWidgets('sin sesión no se ofrece el cierre', (tester) async {
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: EntregasRetiros(datos: datosCon([evento('e1', '2026-12-05', EstadosEvento.confirmado)], mobiliario), hoy: '2026-12-05'),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('cerrar-e1')), findsNothing);
    });

    testWidgets('el Cotizador muestra al instante las categorías del rubro nuevo', (tester) async {
      var rubro = mobiliario;
      var categorias = Rubros.categoriasSugeridas(mobiliario);
      late StateSetter cambiar;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(builder: (context, setState) {
            cambiar = setState;
            return FiltroCategorias(categorias: categorias, rubro: rubro, seleccionada: null, alSeleccionar: (_) {});
          }),
        ),
      ));
      expect(find.byKey(const ValueKey('filtro-Sillas')), findsOneWidget);
      expect(find.byIcon(Icons.chair_outlined), findsOneWidget);
      cambiar(() {
        rubro = reposteria;
        categorias = Rubros.alCambiarRubro(categorias, reposteria);
      });
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('filtro-Sillas')), findsNothing);
      for (final c in ['Tortas', 'Bocadillos', 'Postres', 'Bebidas', 'Combos dulces']) {
        expect(find.byKey(ValueKey('filtro-$c')), findsOneWidget);
      }
      expect(find.byIcon(Icons.cake_outlined), findsOneWidget);
      expect(find.byIcon(Icons.local_drink_outlined), findsOneWidget);
    });

    for (final oscuro in [false, true]) {
      testWidgets('vitrina del Catálogo en 2 columnas a 360 dp sin desbordes (${oscuro ? 'oscuro' : 'claro'})', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // El marco sin foto lee el estilo del rubro (19.7): va con Riverpod.
        await tester.pumpWidget(ProviderScope(child: MaterialApp(
          theme: oscuro ? TemaEventa.oscuro : TemaEventa.claro,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final id in ['a', 'b']) ...[
                    if (id == 'b') const SizedBox(width: 8),
                    Expanded(
                      child: TarjetaItem(
                        key: ValueKey('item-$id'),
                        item: ItemInventario(
                          id: id, nombre: 'Torta tres leches de chocolate', categoria: 'Tortas',
                          precioCentavos: 2500, reglaCobro: 'paquete', control: 'produccion',
                        ),
                        rubro: reposteria,
                        vitrina: true,
                        alEditar: () {},
                        alCambiarActivo: (_) {},
                        alEliminar: () {},
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        )));
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.cake_outlined), findsNWidgets(2));
        expect(tester.getTopLeft(find.byKey(const ValueKey('item-b'))).dx, greaterThan(170));
      });
    }

    testWidgets('categorías circulares, insignia de stock, + animado y vista previa', (tester) async {
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const items = [
        ItemInventario(id: 's', nombre: 'Silla Tiffany', categoria: 'Sillas', precioCentavos: 150, control: 'stock', stockTotal: 100),
        ItemInventario(id: 'p', nombre: 'Silla plegable', categoria: 'Sillas', precioCentavos: 100, control: 'stock', stockTotal: 2),
      ];
      final lineas = <String, LineaCotizacion>{};
      String? elegida;
      await tester.pumpWidget(MaterialApp(
        theme: TemaEventa.claro,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: Column(children: [
                FiltroCategorias(categorias: const ['Sillas'], seleccionada: elegida, alSeleccionar: (c) => setState(() => elegida = c)),
                ListaArticulos(
                  items: items,
                  rubro: mobiliario,
                  libres: const {'s': 60, 'p': 0},
                  lineas: lineas,
                  alCambiar: (i, l) => setState(() => l == null ? lineas.remove(i.id) : lineas[i.id] = l),
                ),
              ]),
            ),
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('filtro-Sillas')));
      await tester.pumpAndSettle();
      expect(elegida, 'Sillas');
      expect(find.text('60 libres ese día'), findsOneWidget);
      expect(find.text('Sin stock ese día'), findsOneWidget);
      expect(tester.getSize(find.byKey(const ValueKey('agregar-s'))).height, greaterThanOrEqualTo(48));
      await tester.tap(find.byKey(const ValueKey('agregar-s')));
      await tester.pumpAndSettle();
      expect(lineas['s']!.cantidad, 1);
      expect(find.byKey(const ValueKey('valor-s')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ver-s')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('vista-previa')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('miniatura-p')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const ValueKey('vista-previa-nombre'))).data, 'Silla plegable');
    });
  });
}
