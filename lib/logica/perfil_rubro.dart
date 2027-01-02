import 'finanzas.dart';
import 'modalidad_cobro.dart';
import 'rubros.dart';

/// Los 5 rubros del registro (DERCAS 22.1 `rubro`).
enum TipoRubro { mobiliario, reposteria, catering, decoracion, otro }

/// Categoría de gasto de un rubro. Se guarda sobre un `tipo` existente de
/// `Gastos` (DERCAS 22.1) y su nombre va al inicio del concepto (v2.18):
/// "Bebidas / Hielo · 3 fundas". No cambia el contrato de Firestore.
class CategoriaGasto {
  const CategoriaGasto(this.etiqueta, this.tipo);

  final String etiqueta;
  final String tipo;

  bool get esPersonal => tipo == TiposGasto.ayudante;
}

/// Adaptación de la interfaz al rubro del negocio (DERCAS v2.18). Sin
/// Flutter ni Firebase. Las modalidades son **etiquetas** sobre los valores
/// de `reglaCobro` que aceptan las reglas (`unidad`, `hora`, `dia`, `paquete`).
class PerfilRubro {
  PerfilRubro._();

  static const separador = ' · ';

  static TipoRubro tipoDe(String rubro) => switch (rubro.trim()) {
        'Eventos y Alquiler de Mobiliario' => TipoRubro.mobiliario,
        'Repostería y Postres' => TipoRubro.reposteria,
        'Catering y Banquetes' => TipoRubro.catering,
        'Decoración' => TipoRubro.decoracion,
        _ => TipoRubro.otro,
      };

  /// "Otro personalizado" cuyo texto suena a comida (bocaditos, pastelería…).
  /// También decide que la Maqueta quede oculta (12.7, v2.36).
  static bool esOtroDeConsumo(String rubro) =>
      tipoDe(rubro) == TipoRubro.otro &&
      rubro.trim().isNotEmpty &&
      rubro.trim() != Rubros.otro &&
      ModalidadCobro.perfilDe(rubro) == PerfilCobro.consumo;

  // ---------------------------------------------------------------- Cobro

  /// Modalidades que ofrece el catálogo, en orden de uso. Se conserva la
  /// regla actual del ítem aunque el rubro no la sugiera.
  static List<String> modalidades(String rubro, {String? actual}) {
    final base = switch (tipoDe(rubro)) {
      TipoRubro.mobiliario => const ['unidad', 'dia', 'hora'],
      TipoRubro.reposteria || TipoRubro.catering => const ['unidad', 'paquete'],
      TipoRubro.decoracion => const ['paquete', 'unidad'],
      TipoRubro.otro => esOtroDeConsumo(rubro) ? const ['unidad', 'paquete'] : const ['dia', 'hora', 'paquete', 'unidad'],
    };
    return [...base, if (actual != null && !base.contains(actual)) actual];
  }

  /// Nombre de la modalidad según el rubro.
  static String etiquetaModalidad(String regla, String rubro) {
    final tipo = tipoDe(rubro);
    final consumoOtro = esOtroDeConsumo(rubro);
    return switch ((tipo, regla)) {
      (TipoRubro.mobiliario, 'unidad') => 'Por evento',
      (TipoRubro.mobiliario, 'dia') => 'Por día / noche',
      (TipoRubro.reposteria, 'unidad') => 'Por unidad / porción',
      (TipoRubro.catering, 'unidad') => 'Por persona / platillo',
      (TipoRubro.decoracion, 'paquete') => 'Paquete temático',
      (TipoRubro.decoracion, 'unidad') => 'Por evento / unidad',
      (TipoRubro.otro, 'dia') => 'Por jornada / noche',
      (TipoRubro.otro, 'paquete') when !consumoOtro => 'Paquete (comida, piscina…)',
      (TipoRubro.otro, 'unidad') => consumoOtro ? 'Por unidad' : 'Por evento',
      (_, 'dia') => 'Por día',
      (_, 'hora') => 'Por horas',
      (_, 'paquete') => 'Por paquete',
      _ => ModalidadCobro.perfilDe(rubro) == PerfilCobro.alquiler ? 'Por evento' : 'Por unidad',
    };
  }

  /// Rubros de inventario: muestran el stock libre del día en el Cotizador.
  static bool muestraStock(String rubro) => switch (tipoDe(rubro)) {
        TipoRubro.mobiliario || TipoRubro.decoracion => true,
        TipoRubro.otro => !esOtroDeConsumo(rubro),
        _ => false,
      };

  /// Nombre y ayuda del "Límite de producción diario" (DERCAS 14) según el
  /// rubro. Siempre cuenta **pedidos por día** (los que tienen artículos con
  /// control por producción); solo cambia cómo se le llama en cada negocio.
  static ({String etiqueta, String ayuda}) limiteProduccion(String rubro) => switch (tipoDe(rubro)) {
        TipoRubro.mobiliario => (
            etiqueta: 'Máximo de montajes por día',
            ayuda: 'Eventos que tu equipo puede montar y entregar el mismo día.',
          ),
        TipoRubro.decoracion => (
            etiqueta: 'Máximo de montajes por día',
            ayuda: 'Decoraciones que puedes montar en sitio el mismo día.',
          ),
        TipoRubro.reposteria => (
            etiqueta: 'Máximo de pedidos por día',
            ayuda: 'Pedidos (tortas, postres, mesas dulces) que tu cocina puede preparar el mismo día.',
          ),
        TipoRubro.catering => (
            etiqueta: 'Máximo de banquetes por día',
            ayuda: 'Eventos que tu cocina y tu personal pueden atender el mismo día.',
          ),
        TipoRubro.otro => (
            etiqueta: 'Máximo de pedidos o servicios por día',
            ayuda: 'Trabajos que puedes atender el mismo día.',
          ),
      };

  /// Diseño "vitrina" (v2.18): tarjetas en 2 columnas con la foto como
  /// protagonista en Catálogo y Cotizador. Mobiliario mantiene la lista
  /// enfocada en inventario y logística.
  static bool esVitrina(String rubro) => tipoDe(rubro) != TipoRubro.mobiliario;

  /// Lo alquilado (mobiliario, decoración) se recoge; lo demás se cierra.
  static bool _seRecoge(String rubro) =>
      tipoDe(rubro) == TipoRubro.mobiliario || tipoDe(rubro) == TipoRubro.decoracion;

  /// Catering controla la hora de servicio en la cotización (v2.18).
  static bool usaHoraServicio(String rubro) => tipoDe(rubro) == TipoRubro.catering;

  /// Texto del cierre rápido (14.4).
  /// El rubro alquila (se recoge al terminar) o presta un servicio (se cierra).
  static bool seRecoge(String rubro) => _seRecoge(rubro);

  static String accionCierre(String rubro) => _seRecoge(rubro) ? 'Marcar recogido' : 'Marcar cerrado';

  static String estadoCierre(String rubro) => _seRecoge(rubro) ? 'Recogido' : 'Cerrado';

  // --------------------------------------------------------------- Gastos

  static const _gastos = <TipoRubro, List<CategoriaGasto>>{
    TipoRubro.mobiliario: [
      CategoriaGasto('Flete / Transporte', TiposGasto.transporte),
      CategoriaGasto('Personal / Montaje', TiposGasto.ayudante),
      CategoriaGasto('Daños / Reposición', TiposGasto.dano),
      CategoriaGasto('Lavandería / Limpieza', TiposGasto.otro),
      CategoriaGasto('Otros', TiposGasto.otro),
    ],
    TipoRubro.reposteria: [
      CategoriaGasto('Harina e ingredientes', TiposGasto.insumo),
      CategoriaGasto('Empaques / Cajas', TiposGasto.insumo),
      CategoriaGasto('Gas / Servicios', TiposGasto.otro),
      CategoriaGasto('Delivery / Pasaje', TiposGasto.transporte),
      CategoriaGasto('Ayudantes', TiposGasto.ayudante),
      CategoriaGasto('Otros', TiposGasto.otro),
    ],
    TipoRubro.catering: [
      CategoriaGasto('Insumos / Alimentos', TiposGasto.insumo),
      CategoriaGasto('Bebidas / Hielo', TiposGasto.insumo),
      CategoriaGasto('Menaje / Desechables', TiposGasto.insumo),
      CategoriaGasto('Personal / Meseros', TiposGasto.ayudante),
      CategoriaGasto('Transporte', TiposGasto.transporte),
      CategoriaGasto('Otros', TiposGasto.otro),
    ],
    TipoRubro.decoracion: [
      CategoriaGasto('Globos / Flores / Insumos', TiposGasto.insumo),
      CategoriaGasto('Transporte', TiposGasto.transporte),
      CategoriaGasto('Personal de montaje', TiposGasto.ayudante),
      CategoriaGasto('Reposición', TiposGasto.dano),
      CategoriaGasto('Otros', TiposGasto.otro),
    ],
    TipoRubro.otro: [
      CategoriaGasto('Limpieza / Mantenimiento', TiposGasto.otro),
      CategoriaGasto('Servicios / Piscina', TiposGasto.otro),
      CategoriaGasto('Insumos / Comida', TiposGasto.insumo),
      CategoriaGasto('Personal / Seguridad', TiposGasto.ayudante),
      CategoriaGasto('Otros', TiposGasto.otro),
    ],
  };

  static List<CategoriaGasto> categoriasGasto(String rubro) => _gastos[tipoDe(rubro)]!;

  /// Concepto a guardar: "Categoría · concepto" ("Otros" no se antepone).
  static String conceptoConCategoria(CategoriaGasto c, String concepto) {
    final t = concepto.trim();
    return c.etiqueta == 'Otros' ? t : '${c.etiqueta}$separador$t';
  }

  /// Error si el concepto con su categoría supera el máximo de Firestore.
  static String? validarConcepto(CategoriaGasto c, String concepto) {
    final base = ValidacionGasto.concepto(concepto);
    if (base != null) return base;
    final total = conceptoConCategoria(c, concepto).length;
    if (total > ValidacionGasto.maxConcepto) {
      final libre = ValidacionGasto.maxConcepto - (total - concepto.trim().length);
      return 'Con la categoría, el concepto admite $libre caracteres.';
    }
    return null;
  }

  /// Separa la categoría guardada al inicio del concepto. Los gastos
  /// anteriores a v2.18 (o de otro rubro) usan el nombre de su `tipo`.
  static ({String categoria, String concepto}) leerConcepto(String concepto, String tipo) {
    final i = concepto.indexOf(separador);
    if (i > 0) {
      final posible = concepto.substring(0, i);
      final conocida = _gastos.values.expand((l) => l).any((c) => c.etiqueta == posible);
      if (conocida) return (categoria: posible, concepto: concepto.substring(i + separador.length));
    }
    return (categoria: TiposGasto.etiquetas[tipo] ?? 'Otro', concepto: concepto);
  }
}
