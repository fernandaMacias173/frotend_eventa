import '../core/utilidades/dinero.dart';
import '../core/utilidades/fechas.dart';
import 'apariencia.dart';
import 'modalidad_cobro.dart';
import 'portafolio.dart';

/// Plantillas cerradas del catálogo PDF (F10, DERCAS 12.3 v2.13 y v2.15): se
/// eligen, no se editan. Todas usan la paleta oficial y Montserrat.
enum PlantillaCatalogo {
  editorialMenta('Editorial Menta', 'Limpia y moderna: tarjetas en 2 columnas.'),
  galaNocturna('Gala Nocturna', 'Elegante, en Azul noche con bordes finos. Ideal para bodas.'),
  festivaCoral('Festiva Coral', 'Cálida y vibrante. Ideal para pastelería y fiestas.'),
  temporadaFestividades('Temporada y Festividades', 'Motivos de la temporada activa (copos, corazones o flores) en la paleta oficial.');

  const PlantillaCatalogo(this.nombre, this.descripcion);

  final String nombre;
  final String descripcion;
}

/// Lo mínimo de un producto para el catálogo (sin Firebase).
class ProductoCatalogo {
  const ProductoCatalogo({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precioCentavos,
    this.descripcion = '',
    this.reglaCobro = 'unidad',
    this.fotoPath = '',
    this.fotosExtra = const [],
    this.activo = true,
  });

  final String id;
  final String nombre;
  final String categoria;
  final int precioCentavos;
  final String descripcion;
  final String reglaCobro;
  final String fotoPath;

  /// Fotos 2 y 3 de un Combo (v2.26): el PDF las muestra en collage.
  final List<String> fotosExtra;
  final bool activo;

  /// `$15,00 / día`, `$1,50 c/u` (mismo formato que el Cotizador).
  String get precioTexto => '${Dinero.formatear(precioCentavos)}${ModalidadCobro.sufijo(reglaCobro)}';
}

class OpcionesCatalogo {
  const OpcionesCatalogo({
    this.plantilla = PlantillaCatalogo.editorialMenta,
    this.mostrarPrecios = true,
    this.titulo = '',
    this.seleccion,
    this.incluirPortafolio = false,
    this.temporada,
  });

  final PlantillaCatalogo plantilla;
  final bool mostrarPrecios;

  /// Título de portada; vacío usa [CatalogoPdfReglas.tituloPorDefecto].
  final String titulo;

  /// Ids elegidos a mano; null = todo el catálogo activo.
  final Set<String>? seleccion;

  /// v2.15: añade la sección "Trabajos realizados" con fotos del Portafolio.
  final bool incluirPortafolio;

  /// Festividad para la plantilla de temporada; null = motivos generales.
  final Temporada? temporada;
}

class CatalogoPdfReglas {
  CatalogoPdfReglas._();

  static const tituloPorDefecto = 'Catálogo de productos y servicios';
  static const maxTitulo = 60;

  /// Máximo de trabajos del portafolio en el PDF (los primeros = destacados).
  static const maxTrabajos = 12;

  /// Firma discreta de la plataforma en el pie (v2.15); nunca el logo.
  static const firma = 'Creado con EventaFlex';

  /// Productos activos a incluir, agrupados por categoría y por nombre.
  /// Los precios se leen del catálogo al generar (DERCAS 12.3).
  static List<ProductoCatalogo> seleccionar(List<ProductoCatalogo> todos, Set<String>? seleccion) {
    final r = todos.where((p) => p.activo && (seleccion == null || seleccion.contains(p.id))).toList()
      ..sort((a, b) {
        final c = a.categoria.toLowerCase().compareTo(b.categoria.toLowerCase());
        return c != 0 ? c : a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
      });
    return r;
  }

  static String titulo(String escrito) {
    final t = escrito.trim();
    return t.isEmpty ? tituloPorDefecto : t;
  }

  static String? validarTitulo(String? v) =>
      (v ?? '').trim().length > maxTitulo ? 'Máximo $maxTitulo caracteres.' : null;

  /// Nombre del archivo: `catalogo_dulces_ana.pdf` (sin tildes ni espacios).
  static String nombreArchivo(String negocio) {
    const tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
    final limpio = negocio
        .toLowerCase()
        .split('')
        .map((c) => tildes[c] ?? c)
        .join()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'catalogo_${limpio.isEmpty ? 'negocio' : limpio}.pdf';
  }

  /// Ícono del marcador sin foto según palabras de la categoría.
  static TipoMarcador marcador(String categoria) {
    const tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
    final c = categoria.toLowerCase().split('').map((l) => tildes[l] ?? l).join();
    if (RegExp(r'pastel|torta|postre|cupcake|dulce|reposter|galleta').hasMatch(c)) return TipoMarcador.pastel;
    if (RegExp(r'flor|arreglo|decora|globo').hasMatch(c)) return TipoMarcador.decoracion;
    if (RegExp(r'mesa|silla|mobiliario|carpa|mantel|vajilla|alquiler').hasMatch(c)) return TipoMarcador.mobiliario;
    if (RegExp(r'sonido|musica|dj|luces|ilumina').hasMatch(c)) return TipoMarcador.musica;
    if (RegExp(r'comida|catering|bocadit|bebida|buffet|menu|banquete').hasMatch(c)) return TipoMarcador.comida;
    if (RegExp(r'foto|video').hasMatch(c)) return TipoMarcador.foto;
    return TipoMarcador.fiesta;
  }
}

enum TipoMarcador { pastel, decoracion, mobiliario, musica, comida, foto, fiesta }

/// Lo que se imprime de cada producto. Sin precios, [precio] es null.
class FichaCatalogo {
  const FichaCatalogo({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.descripcion,
    required this.precio,
    required this.fotoPath,
    this.fotosExtra = const [],
    required this.marcador,
  });

  final String id;
  final String nombre;
  final String categoria;
  final String descripcion;
  final String? precio;
  final String fotoPath;
  final List<String> fotosExtra;
  final TipoMarcador marcador;

  /// Clave de la foto extra [n] (1 o 2) en el mapa de fotos descargadas.
  static String claveExtra(String id, int n) => '$id#$n';
}

class FichasCatalogo {
  FichasCatalogo._();

  static const maxDescripcion = 110;

  /// Descripción breve: corta en una palabra y añade "…".
  static String breve(String texto) {
    final t = texto.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.length <= maxDescripcion) return t;
    final corte = t.substring(0, maxDescripcion);
    final espacio = corte.lastIndexOf(' ');
    return '${(espacio > 60 ? corte.substring(0, espacio) : corte).trimRight()}…';
  }

  /// [precio] permite dar el precio en el idioma del documento (DERCAS 19.8).
  static List<FichaCatalogo> fichas(List<ProductoCatalogo> todos, OpcionesCatalogo o,
          {String Function(ProductoCatalogo)? precio}) =>
      [
        for (final p in CatalogoPdfReglas.seleccionar(todos, o.seleccion))
          FichaCatalogo(
            id: p.id,
            nombre: p.nombre.trim(),
            categoria: p.categoria,
            descripcion: breve(p.descripcion),
            precio: o.mostrarPrecios ? (precio?.call(p) ?? p.precioTexto) : null,
            fotoPath: p.fotoPath,
            fotosExtra: p.fotoPath.isEmpty ? const [] : p.fotosExtra.take(2).toList(),
            marcador: CatalogoPdfReglas.marcador(p.categoria),
          ),
      ];
}

/// Lo que se imprime de un trabajo del portafolio (sin precio).
class TrabajoPdf {
  const TrabajoPdf({required this.id, required this.titulo, required this.detalle});

  final String id;
  final String titulo;

  /// `Bodas · 15 de marzo de 2026` (la fecha solo si existe).
  final String detalle;

  /// Los primeros [CatalogoPdfReglas.maxTrabajos] en el orden del dueño.
  static List<TrabajoPdf> de(List<TrabajoPortafolio> trabajos) => [
        for (final t in PortafolioReglas.ordenar(trabajos).take(CatalogoPdfReglas.maxTrabajos))
          TrabajoPdf(
            id: t.id,
            titulo: t.titulo.trim(),
            detalle: [t.categoria.trim(), if (t.fechaClave.isNotEmpty) Fechas.larga(t.fechaClave)].join(' · '),
          ),
      ];
}
