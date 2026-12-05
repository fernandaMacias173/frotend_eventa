/// Modalidades de cobro según el rubro del negocio (DERCAS v2.9, 12.1 y 13).
/// Sin Flutter ni Firebase.
library;

import 'cotizacion.dart';

/// Cómo cobra el negocio: por lo que produce o por el tiempo que alquila.
enum PerfilCobro {
  /// Repostería, catering, bocaditos: precio fijo por unidad o paquete.
  consumo,

  /// Mobiliario, decoración, sonido, carpas, locales, foto: por evento,
  /// por día o por hora.
  alquiler,
}

class ModalidadCobro {
  ModalidadCobro._();

  static const _consumo = {'Repostería y Postres', 'Catering y Banquetes'};
  static const _alquiler = {'Eventos y Alquiler de Mobiliario', 'Decoración'};

  // Para "Otro personalizado" se busca en el texto libre del rubro.
  static final _pistasConsumo = RegExp(
    r'bocad|pastel|reposter|torta|postre|dulce|catering|banquete|comida|'
    r'bebida|panader|cocina|cupcake|chocolate|helad|snack|pasaboca',
    caseSensitive: false,
  );

  /// Perfil del rubro. Un rubro vacío o desconocido se trata como alquiler
  /// para no esconder opciones que el negocio pueda necesitar.
  static PerfilCobro perfilDe(String rubro) {
    final r = rubro.trim();
    if (_consumo.contains(r)) return PerfilCobro.consumo;
    if (_alquiler.contains(r)) return PerfilCobro.alquiler;
    return _pistasConsumo.hasMatch(r) ? PerfilCobro.consumo : PerfilCobro.alquiler;
  }

  /// Reglas que se ofrecen en el formulario del catálogo. Se conserva
  /// siempre la regla actual del ítem aunque el rubro no la sugiera.
  static List<String> opciones(PerfilCobro perfil, {String? actual}) {
    final base = perfil == PerfilCobro.consumo
        ? const ['unidad', 'paquete']
        : const ['unidad', 'dia', 'hora'];
    return [
      ...base,
      if (actual != null && !base.contains(actual)) actual,
    ];
  }

  /// Regla por defecto de un ítem nuevo.
  static const porDefecto = 'unidad';

  /// Etiqueta del selector. En alquiler, `unidad` se lee "Por evento".
  static String etiqueta(String regla, PerfilCobro perfil) => switch (regla) {
    'dia' => 'Por día',
    'hora' => 'Por hora',
    'paquete' => 'Por paquete',
    _ => perfil == PerfilCobro.alquiler ? 'Por evento' : 'Por unidad',
  };

  /// Sufijo del precio: `$15,00 / día`, `$25,00 / hora`, `$1,50 c/u`.
  static String sufijo(String regla) => switch (regla) {
    'dia' => ' / día',
    'hora' => ' / hora',
    'paquete' => ' / paquete',
    _ => ' c/u',
  };

  /// `1 día`, `2 días`, `3 horas`.
  static String duracion(String regla, int n) => regla == 'dia'
      ? '$n ${n == 1 ? 'día' : 'días'}'
      : '$n ${n == 1 ? 'hora' : 'horas'}';

  /// Desglose de la línea: `50 Bocadillos variados` o `5 Carpas × 2 días`.
  static String desglose(LineaCotizacion l) {
    final base = '${l.cantidad} ${l.nombre}';
    return l.usaDuracion ? '$base × ${duracion(l.reglaCobro, l.duracion)}' : base;
  }
}
