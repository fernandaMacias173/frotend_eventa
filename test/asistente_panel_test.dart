import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/datos/servicios/voz_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/asistente/panel_asistente.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/apariencia.dart';
import 'package:eventaflex/logica/cotizacion.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'modulo4_test.dart' show pulsar;

/// Micrófono simulado: entrega frases como si se hubieran dictado.
class VozFalsa implements ServicioVoz {
  VozFalsa({this.estado = EstadoMicrofono.listo});

  EstadoMicrofono estado;
  final frases = <String>[];
  final dichas = <String>[];
  int preparaciones = 0;

  @override
  Future<EstadoMicrofono> preparar() async {
    preparaciones++;
    return estado;
  }

  @override
  Future<void> escuchar({required void Function(String, bool) alTexto, required void Function() alTerminar}) async {
    final frase = frases.removeAt(0);
    alTexto(frase.substring(0, frase.length ~/ 2), false);
    alTexto(frase, true);
    alTerminar();
  }

  @override
  Future<void> detener() async {}

  @override
  Future<void> hablar(String texto) async => dichas.add(texto);

  @override
  Future<void> callar() async {}
}

void main() {
  final hoy = Fechas.ahora();
  late EventosFalso eventos;
  late RecordatoriosFalso recordatorios;
  late GastosFalso gastos;
  late VozFalsa voz;

  Evento evento(String id, String estado, {int total = 50000, int pagado = 20000}) => Evento(
        id: id, clienteId: 'ana', clienteNombre: 'Ana Vera',
        fecha: Timestamp.fromDate(Fechas.instanteEcuador(Fechas.sumarDias(hoy, 3), 12, 0)),
        fechaClave: Fechas.sumarDias(hoy, 3), estado: estado, totalCentavos: total, totalPagadoCentavos: pagado,
      );

  setUp(() {
    eventos = EventosFalso([evento('ev1', EstadosEvento.reservaParcial)]);
    recordatorios = RecordatoriosFalso();
    gastos = GastosFalso();
    voz = VozFalsa();
  });

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [
          ItemInventario(id: 'mesa', nombre: 'Mesa redonda', categoria: 'Tortas', precioCentavos: 1500),
        ])),
        proveedorClientesRepositorio.overrideWithValue(
            ClientesFalso([const Cliente(id: 'ana', nombre: 'Ana Vera', whatsapp: '+593991111111')])),
        proveedorEventosRepositorio.overrideWithValue(eventos),
        proveedorGastosRepositorio.overrideWithValue(gastos),
        proveedorRecordatoriosRepositorio.overrideWithValue(recordatorios),
        proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
        proveedorServicioVoz.overrideWithValue(voz),
        proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
      ],
      child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
    ));
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('abrir-asistente')));
  }

  Future<void> escribir(WidgetTester tester, String frase) async {
    await tester.enterText(find.byKey(const ValueKey('asistente-texto')), frase);
    await pulsar(tester, find.byKey(const ValueKey('asistente-enviar')));
  }

  testWidgets('el micrófono está en Dashboard, Agenda, Cotizador y Clientes, no en Catálogo', (tester) async {
    await abrir(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    for (final (destino, visible) in [(1, true), (2, true), (3, false), (4, true), (0, true)]) {
      await pulsar(tester, find.byKey(ValueKey('destino-$destino')));
      expect(find.byKey(const ValueKey('abrir-asistente')), visible ? findsOneWidget : findsNothing, reason: 'destino $destino');
    }
  });

  testWidgets('RN-07: el recordatorio dictado no se guarda hasta "Confirmar y guardar"', (tester) async {
    await abrir(tester);
    await escribir(tester, 'Recuérdame comprar hielo mañana a las 9 de la mañana');
    expect(find.byKey(const ValueKey('tarjeta-confirmacion')), findsOneWidget);
    expect(find.byKey(const ValueKey('fila-Concepto')), findsOneWidget);
    expect(find.text('Comprar hielo'), findsOneWidget);
    expect(recordatorios.recordatorios, isEmpty);

    await pulsar(tester, find.byKey(const ValueKey('asistente-confirmar')));
    expect(recordatorios.recordatorios.single.titulo, 'Comprar hielo');
    expect(recordatorios.recordatorios.single.fechaHora, Fechas.instanteEcuador(Fechas.sumarDias(hoy, 1), 9, 0));
    expect(find.text('Recordatorio guardado. Te avisaré a la hora indicada.'), findsOneWidget);
    expect(find.byKey(const ValueKey('tarjeta-confirmacion')), findsNothing);
  });

  testWidgets('"Corregir / Cancelar" no guarda nada', (tester) async {
    await abrir(tester);
    await escribir(tester, 'Gasté 20 dólares en hielo para el evento de Ana');
    expect(find.text(r'$20,00'), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('asistente-cancelar')));
    expect(gastos.gastos, isEmpty);
    expect(find.textContaining('no guardé nada'), findsOneWidget);
  });

  testWidgets('por voz: dicta un evento sin fecha, responde la pregunta y confirma diciendo "sí, confirmar"', (tester) async {
    await abrir(tester);
    voz.frases.addAll(['agenda un evento para Ana Vera', 'pasado mañana', 'sí, confirmar']);
    await pulsar(tester, find.byKey(const ValueKey('asistente-microfono')));
    expect(voz.preparaciones, 1);
    expect(find.text('¿Para qué fecha es el evento de Ana Vera?'), findsOneWidget);
    expect(eventos.eventos, hasLength(1));
    await pulsar(tester, find.byKey(const ValueKey('asistente-microfono')));
    expect(find.byKey(const ValueKey('tarjeta-confirmacion')), findsOneWidget);
    expect(eventos.eventos, hasLength(1));
    await pulsar(tester, find.byKey(const ValueKey('asistente-microfono')));
    final nuevo = eventos.eventos.last;
    expect((nuevo.clienteId, nuevo.fechaClave, nuevo.estado), ('ana', Fechas.sumarDias(hoy, 2), 'borrador'));
    expect(nuevo.items, isEmpty);
    expect(find.text('Evento guardado como Borrador en la Agenda.'), findsOneWidget);
  });

  testWidgets('presupuesto rápido y conversión a borrador con el catálogo', (tester) async {
    await abrir(tester);
    await escribir(tester, '4 mesas redondas a 20 dólares para Ana Vera');
    expect(find.text(r'El total es $80,00.'), findsOneWidget);
    expect(eventos.eventos, hasLength(1));
    await pulsar(tester, find.byKey(const ValueKey('asistente-borrador')));
    expect(find.text('¿Para qué fecha es el evento de Ana Vera?'), findsOneWidget);
    await escribir(tester, 'el próximo lunes');
    expect(find.byKey(const ValueKey('tarjeta-confirmacion')), findsOneWidget);
    // Precio del catálogo ($15), no el dictado.
    expect(find.text(r'$60,00'), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('asistente-confirmar')));
    final b = eventos.eventos.last;
    expect((b.items.single.inventarioId, b.items.single.cantidad, b.totalCentavos), ('mesa', 4, 6000));
  });

  testWidgets('consultas leen datos sin escribir; la lectura en voz alta es opcional', (tester) async {
    await abrir(tester);
    await escribir(tester, '¿Cuánto me deben?');
    expect(find.text(r'Tienes $300,00 por cobrar.'), findsOneWidget);
    expect(voz.dichas, isEmpty);
    await pulsar(tester, find.byKey(const ValueKey('asistente-voz')));
    await escribir(tester, '¿Cuánto debe Ana Vera?');
    expect(voz.dichas, [r'Ana Vera te debe $300,00.']);
  });

  testWidgets('"Pon modo oscuro" y "activa las figuras de fondo" se aplican al instante', (tester) async {
    await abrir(tester);
    final contenedor = ProviderScope.containerOf(tester.element(find.byType(PanelAsistente)));
    await escribir(tester, 'Pon modo oscuro');
    expect(contenedor.read(proveedorApariencia).modo, ModoApariencia.oscuro);
    expect(find.text('Listo, activé el modo oscuro.'), findsOneWidget);
    await escribir(tester, 'Quita las figuras de fondo y activa los detalles festivos');
    final a = contenedor.read(proveedorApariencia);
    expect((a.animaciones, a.temporadaActiva), (false, true));
    // Ninguna escritura en los datos del negocio.
    expect(eventos.eventos, hasLength(1));
    expect(find.byKey(const ValueKey('tarjeta-confirmacion')), findsNothing);
  });

  testWidgets('pedido por voz con el catálogo: pide lo que falta y guarda solo al confirmar', (tester) async {
    await abrir(tester);
    await escribir(tester, 'Agrega un pedido para Ana Vera');
    expect(find.textContaining('¿Qué lleva el pedido de Ana Vera?'), findsOneWidget);
    await escribir(tester, '4 mesas');
    await escribir(tester, 'pasado mañana');
    expect(find.byKey(const ValueKey('tarjeta-confirmacion')), findsOneWidget);
    expect(find.text(r'$60,00'), findsOneWidget);
    expect(eventos.eventos, hasLength(1));
    await pulsar(tester, find.byKey(const ValueKey('asistente-confirmar')));
    final p = eventos.eventos.last;
    expect((p.clienteId, p.fechaClave, p.estado, p.totalCentavos), ('ana', Fechas.sumarDias(hoy, 2), 'borrador', 6000));
    expect((p.items.single.inventarioId, p.items.single.cantidad), ('mesa', 4));
  });

  testWidgets('micrófono denegado: explica cómo activarlo y deja escribir', (tester) async {
    voz.estado = EstadoMicrofono.denegado;
    await abrir(tester);
    await pulsar(tester, find.byKey(const ValueKey('asistente-microfono')));
    expect(find.textContaining('Permisos > Micrófono'), findsOneWidget);
    expect(find.byKey(const ValueKey('asistente-texto')), findsOneWidget);
  });
}
