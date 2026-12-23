// Textos del Catálogo y Portafolio en el idioma elegido (DERCAS 19.8, v2.32).
// La lógica conserva sus textos en español (voz, PDF, imágenes y pruebas);
// aquí se muestran los de los .arb. El PDF del catálogo, el flyer y las
// tarjetas para Estados se traducen en el paso 4.
import '../../l10n/textos.dart';
import '../../logica/catalogo.dart';
import '../../logica/catalogo_pdf.dart';
import '../../logica/flyer.dart';
import '../../logica/tarjetas_estado.dart';

/// Cómo se controla la capacidad de un artículo (Catalogo.controles).
String controlCapacidad(Textos t, String clave) => switch (clave) {
      'stock' => t.controlStock,
      'produccion' => t.controlProduccion,
      _ => t.controlNinguno,
    };

String nombrePlantillaCatalogo(Textos t, PlantillaCatalogo p) => switch (p) {
      PlantillaCatalogo.editorialMenta => t.plantillaMenta,
      PlantillaCatalogo.galaNocturna => t.plantillaGala,
      PlantillaCatalogo.festivaCoral => t.plantillaFestiva,
      PlantillaCatalogo.temporadaFestividades => t.plantillaTemporada,
    };

String detallePlantillaCatalogo(Textos t, PlantillaCatalogo p) => switch (p) {
      PlantillaCatalogo.editorialMenta => t.plantillaMentaDetalle,
      PlantillaCatalogo.galaNocturna => t.plantillaGalaDetalle,
      PlantillaCatalogo.festivaCoral => t.plantillaFestivaDetalle,
      PlantillaCatalogo.temporadaFestividades => t.plantillaTemporadaDetalle,
    };

String tipoAnuncio(Textos t, TipoAnuncio a) => switch (a) {
      TipoAnuncio.agendaAbierta => t.anuncioAgenda,
      TipoAnuncio.promocion => t.anuncioPromocion,
      TipoAnuncio.aviso => t.anuncioAviso,
    };

/// Estilo del flyer; la plantilla de temporada lleva el nombre de la
/// temporada activa, que se pasa ya traducido.
String plantillaFlyer(Textos t, PlantillaFlyer p, {String temporada = ''}) => switch (p) {
      PlantillaFlyer.dulce => t.estiloDulce,
      PlantillaFlyer.ritmo => t.estiloRitmo,
      PlantillaFlyer.floral => t.estiloFloral,
      PlantillaFlyer.geometrico => t.estiloGeometrico,
      PlantillaFlyer.calido => t.estiloCalido,
      PlantillaFlyer.temporada => temporada,
    };

String tipoTarjeta(Textos t, TipoTarjeta k) => switch (k) {
      TipoTarjeta.noDisponible => t.tarjetaNoDisponible,
      TipoTarjeta.ultimosCupos => t.tarjetaUltimosCupos,
      TipoTarjeta.semana => t.tarjetaSemana,
    };

String plantillaTarjeta(Textos t, PlantillaTarjeta p) => switch (p) {
      PlantillaTarjeta.menta => t.plantillaMentaCorta,
      PlantillaTarjeta.noche => t.plantillaNoche,
      PlantillaTarjeta.lila => t.plantillaLila,
    };

// ------------------------------------------------ Validaciones (mismas reglas)

String? validarNombreArticulo(Textos t, String? v) => switch (Catalogo.validarNombre(v)) {
      null => null,
      _ when (v ?? '').trim().isEmpty => t.articuloSinNombre,
      _ => t.maximoCaracteres('${Catalogo.maxNombre}'),
    };

String? validarDescripcionArticulo(Textos t, String? v) =>
    Catalogo.validarDescripcion(v) == null ? null : t.maximoCaracteres('${Catalogo.maxDescripcion}');

String? validarStockArticulo(Textos t, String? v) => Catalogo.validarStock(v) == null ? null : t.stockInvalido;

String? validarEslogan(Textos t, String? v) =>
    Flyers.validarEslogan(v) == null ? null : t.recordatorioMaximo('${Flyers.maxEslogan}');

/// Mismas reglas que Flyers.problema.
String? problemaFlyer(
  Textos t, {
  required int fotos,
  required TipoAnuncio tipo,
  required String eslogan,
  String desde = '',
  String hasta = '',
}) {
  if (Flyers.problema(fotos: fotos, tipo: tipo, eslogan: eslogan, desde: desde, hasta: hasta) == null) return null;
  if (fotos < Flyers.minFotos) return t.eligeUnaFoto;
  if (fotos > Flyers.maxFotos) return t.maxFotosFlyer('${Flyers.maxFotos}');
  if (validarEslogan(t, eslogan) case final e?) return e;
  if (desde.isEmpty || hasta.isEmpty) return t.eligeFechasAviso;
  return t.fechaFinalAnterior;
}

/// Mismas reglas que TarjetasEstado.problema.
String? problemaTarjeta(Textos t, TipoTarjeta tipo, {required int rangos, required int dias, required int items}) =>
    TarjetasEstado.problema(tipo, rangos: rangos, dias: dias, items: items) == null
        ? null
        : switch (tipo) {
            TipoTarjeta.noDisponible => t.sinFechasBloqueadas('${TarjetasEstado.diasBloqueados}'),
            TipoTarjeta.ultimosCupos => t.sinFechasCasiLlenas('${TarjetasEstado.diasCupos}'),
            TipoTarjeta.semana => t.eligeUnProducto,
          };

/// Capacidad visible en la tarjeta del artículo (como Catalogo.capacidad).
String capacidadArticulo(Textos t, String control, int? stockTotal) => switch (control) {
      'stock' => t.capacidadStock('${stockTotal ?? 0}'),
      'produccion' => t.capacidadProduccion,
      _ => t.controlNinguno,
    };
