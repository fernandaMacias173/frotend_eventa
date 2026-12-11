part of 'asistente.dart';

/// Saludo según el rubro y avisos proactivos del asistente (F13, 19.6).
/// Solo lee el contexto: no guarda nada. Usa las mismas reglas de capacidad
/// que la Agenda (DERCAS 14, RN-02): solo cuentan los eventos que bloquean.
class AvisosVoz {
  AvisosVoz._();

  /// Días hacia adelante que se revisan (incluye hoy).
  static const dias = 7;

  /// Máximo de avisos que se muestran juntos.
  static const maximo = 4;

  /// Saludo cercano, con ejemplos del rubro del negocio.
  static String saludo(String rubro) => switch (PerfilRubro.tipoDe(rubro)) {
        TipoRubro.mobiliario =>
          '¡Hola! Soy Flexi, tu asistente. Te ayudo a cotizar mesas y sillas, ver qué tienes libre cada día, '
              'registrar abonos y gastos, y no perderte ninguna entrega.',
        TipoRubro.reposteria =>
          '¡Hola! Soy Flexi, tu asistente. Te ayudo a anotar pedidos de tortas y postres, revisar cuántos pedidos '
              'llevas por día, registrar abonos y gastos de insumos.',
        TipoRubro.catering =>
          '¡Hola! Soy Flexi, tu asistente. Te ayudo a cotizar menús por persona, revisar tus banquetes de la semana, '
              'registrar abonos y los gastos de cocina.',
        TipoRubro.decoracion =>
          '¡Hola! Soy Flexi, tu asistente. Te ayudo a cotizar decoraciones, ver tus montajes de la semana, '
              'registrar abonos y los gastos de cada evento.',
        TipoRubro.otro =>
          '¡Hola! Soy Flexi, tu asistente. Te ayudo a cotizar, revisar tu agenda y tu inventario, '
              'registrar clientes, abonos y gastos.',
      };

  /// Avisos de los próximos [dias]: días llenos o pasados del límite de
  /// producción y artículos con stock agotado o bajo (20 % o menos libre).
  static List<String> proactivos(ContextoVoz ctx) {
    final bloquean = ctx.eventos
        .where((e) => EstadosEvento.bloqueaCapacidad(e.estado))
        .map((e) => e.ocupacion)
        .toList();
    final uso = UsoStock.de(bloquean);
    final avisos = <String>[];
    // Caja del mes (v2.16): solo si las finanzas no están protegidas.
    final caja = ctx.caja;
    if (caja != null && !ctx.finanzasProtegidas && caja.enAlerta) {
      avisos.add(caja.excedido
          ? 'Ojo con la Caja: te pasaste del tope del mes por ${Dinero.formatear(-caja.disponibleCentavos)}.'
          : 'Ojo con la Caja: ya usaste el ${caja.porcentaje} % del tope; te quedan ${Dinero.formatear(caja.disponibleCentavos)} para gastos.');
    }
    for (var i = 0; i < dias && avisos.length < maximo; i++) {
      final dia = Fechas.sumarDias(ctx.hoy, i);
      final cuando = _cuando(dia, ctx.hoy);
      if (ctx.limiteProduccion > 0) {
        final pedidos = bloquean.where((e) => e.fechaClave == dia && e.tieneProduccion).length;
        if (pedidos > ctx.limiteProduccion) {
          avisos.add('$cuando tienes $pedidos pedidos y tu tope es ${ctx.limiteProduccion}: revisa si alcanzas con todos.');
        } else if (pedidos == ctx.limiteProduccion) {
          avisos.add('$cuando ya llegaste a tu tope de ${ctx.limiteProduccion} pedidos.');
        }
      }
      final usados = uso.delDia(dia);
      for (final a in ctx.inventario) {
        if (avisos.length >= maximo) break;
        final total = a.stockTotal ?? 0;
        final usado = usados[a.id] ?? 0;
        if (!a.activo || a.control != 'stock' || total <= 0 || usado == 0) continue;
        final libres = total - usado;
        if (libres <= 0) {
          avisos.add('$cuando no te quedan ${a.nombre} libres (${libres < 0 ? 'reservaste $usado de $total' : 'todo reservado'}).');
        } else if (libres * 5 <= total) {
          avisos.add('$cuando solo te quedan $libres de $total ${a.nombre}.');
        }
      }
    }
    return avisos.take(maximo).toList();
  }

  static String _cuando(String dia, String hoy) {
    if (dia == hoy) return 'Hoy';
    if (dia == Fechas.sumarDias(hoy, 1)) return 'Mañana';
    return 'El ${Fechas.legible(dia)}';
  }
}
