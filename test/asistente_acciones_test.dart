import 'package:eventaflex/logica/apariencia.dart';
import 'package:eventaflex/logica/asistente/apariencia_voz.dart';
import 'package:eventaflex/logica/asistente/asistente.dart';
import 'package:eventaflex/logica/asistente/intenciones.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/finanzas.dart';
import 'package:flutter_test/flutter_test.dart';

import 'asistente_test.dart' show ahora, contexto, hoy, i;

/// Acciones del asistente: apariencia, pedidos con el catálogo, consultas
/// del negocio y ayuda (F13, DERCAS 19.6 y 19.7).
void main() {
  group('Apariencia por voz o texto (se aplica al instante, sin Firestore)', () {
    test('entiende modo, figuras de fondo y detalles festivos', () {
      final casos = <String, CambioApariencia>{
        'Pon modo oscuro': const CambioApariencia(modo: ModoApariencia.oscuro),
        'Cambia a modo claro': const CambioApariencia(modo: ModoApariencia.claro),
        'Desactiva el modo oscuro': const CambioApariencia(modo: ModoApariencia.claro),
        'Usa el modo automático': const CambioApariencia(modo: ModoApariencia.sistema),
        'Activa las figuras de fondo': const CambioApariencia(animaciones: true),
        'Quita las figuras': const CambioApariencia(animaciones: false),
        'Activa detalles festivos': const CambioApariencia(temporadaActiva: true),
        'Apaga los detalles festivos': const CambioApariencia(temporadaActiva: false),
        'Pon el modo oscuro y quita las figuras': const CambioApariencia(modo: ModoApariencia.oscuro, animaciones: false),
      };
      for (final MapEntry(key: frase, value: esperado) in casos.entries) {
        final intencion = i(frase);
        expect(intencion.tipo, TipoIntencion.cambiarApariencia, reason: frase);
        final c = intencion.apariencia!;
        expect((c.modo, c.animaciones, c.temporadaActiva), (esperado.modo, esperado.animaciones, esperado.temporadaActiva),
            reason: frase);
      }
    });

    test('responde con el cambio listo para aplicar y no deja nada pendiente', () {
      final a = Asistente(contexto);
      final r = a.procesar('pon modo oscuro');
      expect(r, isA<RespuestaApariencia>());
      expect(r.texto, 'Listo, activé el modo oscuro.');
      expect(a.pendiente, isNull);
      final aplicada = (r as RespuestaApariencia).cambio.sobre(const Apariencia(animaciones: false));
      expect((aplicada.modo, aplicada.animaciones), (ModoApariencia.oscuro, false));

      // En diciembre la festividad vigente es Navidad (19.5).
      expect(a.procesar('activa los detalles festivos').texto, contains('Navidad y fin de año'));
      expect(a.procesar('pon modo claro y activa las figuras de fondo').texto,
          startsWith('Listo, activé el modo claro y activé las figuras de fondo.'));
    });
  });

  group('Pedidos con precios del catálogo (RN-07)', () {
    late Asistente asistente;
    setUp(() => asistente = Asistente(contexto));

    NuevoEvento tarjeta(RespuestaAsistente r) {
      expect(r, isA<RespuestaConfirmacion>(), reason: r.texto);
      return (r as RespuestaConfirmacion).accion as NuevoEvento;
    }

    test('clasifica los pedidos sin romper los otros flujos', () {
      for (final frase in [
        'Crea un pedido para Ana de 20 sillas y 2 mesas para el sábado',
        'Agrega un pedido para Carlos',
        'Nueva cotización para Luis Mora',
        'Hazme una proforma de 10 platos para Ana',
      ]) {
        expect(i(frase).tipo, TipoIntencion.crearPedido, reason: frase);
      }
      expect(i('Cotiza 20 sillas para Ana').tipo, TipoIntencion.presupuesto);
      expect(i('Agenda un evento para Ana el sábado').tipo, TipoIntencion.agendarEvento);
      expect(i('Gasté 20 dólares en hielo para el pedido de Ana').tipo, TipoIntencion.registrarGasto);
    });

    test('extrae cliente, productos y fecha en cualquier orden', () {
      final a = i('crea un pedido para Ana Vera de 20 platos y 2 mesas para el sábado');
      expect((a.sujeto, a.fecha.fechaClave), ('ana vera', hoy));
      expect([for (final l in a.lineas) (l.cantidad, l.producto)], [(20, 'platos'), (2, 'mesas')]);

      final b = i('agrega un pedido de 5 sillas tiffany para Luis el 15 de diciembre');
      expect((b.sujeto, b.fecha.fechaClave), ('luis', '2026-12-15'));
      expect([for (final l in b.lineas) (l.cantidad, l.producto)], [(5, 'sillas tiffany')]);
    });

    test('pedido completo: precios del catálogo, tarjeta y nada guardado hasta confirmar', () {
      final e = tarjeta(asistente.procesar('Crea un pedido para Ana Vera de 20 platos y 2 mesas para el sábado'));
      expect((e.clienteId, e.fechaClave), ('ana', hoy));
      expect([for (final l in e.lineas) (l.inventarioId, l.cantidad, l.precioUnitarioCentavos)],
          [('platos', 20, 100), ('mesa', 2, 1500)]);
      expect(e.totalCentavos, 5000);
      expect(e.accion, 'Crear borrador de cotización');
      expect(asistente.procesar('sí, confirmar'), isA<RespuestaEjecutar>());
    });

    test('pide solo lo que falta: productos y fecha', () {
      expect(asistente.procesar('Agrega un pedido para Luis Mora').texto, startsWith('¿Qué lleva el pedido de Luis Mora?'));
      expect(asistente.procesar('3 sillas tiffany').texto, '¿Para qué fecha es el evento de Luis Mora?');
      final e = tarjeta(asistente.procesar('el 15'));
      expect((e.clienteId, e.fechaClave, e.totalCentavos), ('luis', '2026-12-15', 900));
    });

    test('producto ambiguo se elige de la lista; sin cliente lo pregunta', () {
      final eleccion = asistente.procesar('crea un pedido de 10 sillas el 20');
      expect(eleccion, isA<RespuestaEleccion>());
      expect((eleccion as RespuestaEleccion).opciones.map((o) => o.id), ['silla', 'silla2']);
      expect(asistente.elegir('silla2').texto, '¿Para qué cliente es el pedido?');
      final e = tarjeta(asistente.procesar('Ana Vera'));
      expect((e.lineas.single.inventarioId, e.lineas.single.cantidad, e.totalCentavos), ('silla2', 10, 1500));
    });

    test('producto fuera del catálogo: pregunta su nombre o se quita', () {
      final r = asistente.procesar('crea un pedido para Ana Vera de 10 globos y 2 mesas el 20');
      expect(r.texto, startsWith('No encontré "globos" en tu catálogo.'));
      // Nunca entra un precio inventado: solo productos del catálogo (v2.12).
      final e = tarjeta(asistente.procesar('quitar'));
      expect([for (final l in e.lineas) l.inventarioId], ['mesa']);

      asistente.procesar('crea un pedido para Ana Vera de 10 globos el 20');
      final otro = tarjeta(asistente.procesar('platos de porcelana'));
      expect((otro.lineas.single.inventarioId, otro.lineas.single.cantidad), ('platos', 10));
    });

    test('"sin productos" crea el pedido vacío para completarlo en el Cotizador', () {
      asistente.procesar('nuevo pedido para Ana Vera el 20');
      final e = tarjeta(asistente.procesar('sin productos'));
      expect(e.lineas, isEmpty);
    });

    test('catálogo vacío: lo explica y no arma tarjeta', () {
      final vacio = Asistente(() => ContextoVoz(hoy: hoy, ahora: ahora, clientes: contexto().clientes));
      final r = vacio.procesar('crea un pedido para Ana Vera de 10 sillas el 20');
      expect(r.texto, startsWith('Tu catálogo está vacío.'));
      expect(vacio.pendiente, isNull);
    });
  });

  group('Consultas del negocio y ayuda', () {
    test('cliente más fiel: eventos Confirmados o Finalizados (como el CRM)', () {
      expect(Asistente(contexto).procesar('¿Quién es mi cliente más fiel?').texto,
          r'Tu cliente más fiel es Luis Mora, con 1 evento · $300,00. ¡Cuídalo mucho!');

      ContextoVoz conHistorial({bool protegidas = false}) => ContextoVoz(
            hoy: hoy,
            ahora: ahora,
            finanzasProtegidas: protegidas,
            eventos: const [
              EventoVoz(id: 'a1', clienteId: 'ana', clienteNombre: 'Ana Vera', fechaClave: '2026-10-01', estado: EstadosEvento.finalizado, totalCentavos: 10000),
              EventoVoz(id: 'a2', clienteId: 'ana', clienteNombre: 'Ana Vera', fechaClave: '2026-11-01', estado: EstadosEvento.finalizado, totalCentavos: 10000),
              EventoVoz(id: 'l1', clienteId: 'luis', clienteNombre: 'Luis Mora', fechaClave: '2026-12-08', estado: EstadosEvento.confirmado, totalCentavos: 90000),
              // Borradores y cancelados no cuentan.
              EventoVoz(id: 'l2', clienteId: 'luis', clienteNombre: 'Luis Mora', fechaClave: '2026-12-09', estado: EstadosEvento.borrador),
              EventoVoz(id: 'l3', clienteId: 'luis', clienteNombre: 'Luis Mora', fechaClave: '2026-12-10', estado: EstadosEvento.cancelado),
            ],
          );
      final r = Asistente(conHistorial).procesar('¿cuál es mi cliente más frecuente?') as RespuestaInfo;
      expect(r.texto, startsWith('Tu cliente más fiel es Ana Vera, con 2 eventos'));
      expect(r.lineas, [r'1. Ana Vera: 2 eventos · $200,00', r'2. Luis Mora: 1 evento · $900,00']);
      // Con "Proteger Finanzas" no se muestran montos.
      final p = Asistente(() => conHistorial(protegidas: true)).procesar('mejor cliente') as RespuestaInfo;
      expect(p.lineas, ['1. Ana Vera: 2 eventos', '2. Luis Mora: 1 evento']);

      expect(Asistente(() => ContextoVoz(hoy: hoy, ahora: ahora)).procesar('cliente más fiel').texto,
          startsWith('Aún no tienes eventos Confirmados o Finalizados.'));
    });

    test('resumen del negocio', () {
      final r = Asistente(() => contexto(resumen: const ResumenMes(cobradoCentavos: 70000, gastosCentavos: 2550, eventos: 2, porCobrarCentavos: 30000)))
          .procesar('Dame un resumen del negocio') as RespuestaInfo;
      expect(r.texto, 'Así va tu negocio. Tu próximo evento es el Martes 8 de diciembre con Luis Mora.');
      expect(r.lineas, [
        'Eventos en los próximos 7 días: 2',
        'Cotizaciones en Borrador o Enviadas por cerrar: 1',
        r'Por cobrar: $300,00',
        r'Ganancia neta de diciembre: $674,50',
        'Clientes: 3',
        'Productos activos en el catálogo: 4',
      ]);
      expect(i('¿Cómo va mi negocio?').tipo, TipoIntencion.resumenNegocio);
    });

    test('guía rápida de cada pestaña', () {
      final casos = {
        '¿Cómo uso la Agenda?': 'Agenda: Verde: hay espacio.',
        '¿Para qué sirve el Cotizador?': 'Cotizador: Elige cliente y fecha',
        'Qué hago en el catálogo': 'Catálogo y Portafolio: Crea tus artículos',
        'Explícame el Inicio': 'Inicio: Aquí ves lo urgente del día',
      };
      for (final MapEntry(key: frase, value: inicio) in casos.entries) {
        final r = Asistente(contexto).procesar(frase) as RespuestaInfo;
        expect(r.texto, startsWith(inicio), reason: frase);
        expect(r.lineas.single, startsWith('Pídeme:'), reason: frase);
      }
      // "¿Qué hay en mi agenda?" sigue siendo la consulta de eventos.
      expect(i('¿Qué hay en mi agenda?').tipo, TipoIntencion.consultarProximos);
    });

    test('saludo, gracias y una orientación amable cuando no entiende', () {
      final a = Asistente(contexto);
      expect(a.procesar('Hola').texto, startsWith('¡Hola!'));
      expect(a.procesar('Muchas gracias').texto, startsWith('¡Con gusto!'));
      final r = a.procesar('qué tal el clima') as RespuestaInfo;
      expect(r.texto, isNot(contains('No entendí')));
      expect(r.texto, contains('crear pedidos'));
      expect(r.lineas.last, 'O di "ayuda" para ver todo lo que sé hacer.');
      final ayuda = a.procesar('ayuda') as RespuestaInfo;
      expect(ayuda.lineas, contains('"Pon modo oscuro", "Activa las figuras de fondo", "Activa los detalles festivos"'));
    });
  });
}
