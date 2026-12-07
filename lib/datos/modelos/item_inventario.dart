/// Ítem del catálogo en `Negocios/{uid}/Inventario/{id}` (DERCAS 22.1).
class ItemInventario {
  const ItemInventario({
    required this.id,
    required this.nombre,
    this.descripcion = '',
    required this.categoria,
    required this.precioCentavos,
    this.reglaCobro = 'unidad',
    this.control = 'ninguno',
    this.stockTotal,
    this.descuentosVolumen = const <Map<String, dynamic>>[],
    this.fotoPath = '',
    this.activo = true,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final String categoria;
  final int precioCentavos;
  final String reglaCobro;
  final String control;
  final int? stockTotal;
  final List<Map<String, dynamic>> descuentosVolumen;
  final String fotoPath;
  final bool activo;

  /// Campos editables; `stockTotal` solo existe si el control es `stock`.
  Map<String, Object> camposEditables() => {
    'nombre': nombre.trim(),
    'descripcion': descripcion.trim(),
    'categoria': categoria,
    'precioCentavos': precioCentavos,
    'reglaCobro': reglaCobro,
    'control': control,
    'fotoPath': fotoPath,
    'activo': activo,
    if (control == 'stock') 'stockTotal': stockTotal ?? 0,
  };

  factory ItemInventario.desdeMapa(String id, Map<String, dynamic> mapa) =>
      ItemInventario(
        id: id,
        nombre: mapa['nombre'] as String? ?? '',
        descripcion: mapa['descripcion'] as String? ?? '',
        categoria: mapa['categoria'] as String? ?? '',
        precioCentavos: (mapa['precioCentavos'] as num?)?.toInt() ?? 0,
        reglaCobro: mapa['reglaCobro'] as String? ?? 'unidad',
        control: mapa['control'] as String? ?? 'ninguno',
        stockTotal: (mapa['stockTotal'] as num?)?.toInt(),
        descuentosVolumen:
            ((mapa['descuentosVolumen'] as List?) ?? const [])
                .whereType<Map>()
                .map((m) => Map<String, dynamic>.from(m))
                .toList(),
        fotoPath: mapa['fotoPath'] as String? ?? '',
        activo: mapa['activo'] as bool? ?? true,
      );

  /// Mismo artículo con otro stock total (ajuste desde el asistente, v2.22).
  ItemInventario conStock(int total) => ItemInventario(
    id: id,
    nombre: nombre,
    descripcion: descripcion,
    categoria: categoria,
    precioCentavos: precioCentavos,
    reglaCobro: reglaCobro,
    control: control,
    stockTotal: total,
    descuentosVolumen: descuentosVolumen,
    fotoPath: fotoPath,
    activo: activo,
  );

  ItemInventario copiar({bool? activo}) => ItemInventario(
    id: id,
    nombre: nombre,
    descripcion: descripcion,
    categoria: categoria,
    precioCentavos: precioCentavos,
    reglaCobro: reglaCobro,
    control: control,
    stockTotal: stockTotal,
    descuentosVolumen: descuentosVolumen,
    fotoPath: fotoPath,
    activo: activo ?? this.activo,
  );
}
