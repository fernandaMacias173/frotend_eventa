// Nombres traducidos de las opciones de Apariencia (DERCAS 19.8, v2.32). La
// lógica (logica/apariencia.dart) es Dart puro y conserva sus nombres en
// español; la interfaz los muestra en el idioma elegido.
import '../../../l10n/textos.dart';
import '../../../logica/apariencia.dart';

extension TextoModoApariencia on ModoApariencia {
  String etiquetaTraducida(Textos t) => switch (this) {
        ModoApariencia.claro => t.modoClaro,
        ModoApariencia.oscuro => t.modoOscuro,
        ModoApariencia.sistema => t.modoAutomatico,
      };
}

extension TextoEstiloRubro on EstiloRubro {
  String nombreTraducido(Textos t) => switch (this) {
        EstiloRubro.dulce => t.estiloDulce,
        EstiloRubro.ritmo => t.estiloRitmo,
        EstiloRubro.floral => t.estiloFloral,
        EstiloRubro.geometrico => t.estiloGeometrico,
        EstiloRubro.calido => t.estiloCalido,
      };

  String descripcionTraducida(Textos t) => switch (this) {
        EstiloRubro.dulce => t.estiloDulceDescripcion,
        EstiloRubro.ritmo => t.estiloRitmoDescripcion,
        EstiloRubro.floral => t.estiloFloralDescripcion,
        EstiloRubro.geometrico => t.estiloGeometricoDescripcion,
        EstiloRubro.calido => t.estiloCalidoDescripcion,
      };
}

extension TextoTemporada on Temporada {
  String nombreTraducido(Textos t) => switch (this) {
        Temporada.navidad => t.temporadaNavidad,
        Temporada.sanValentin => t.temporadaSanValentin,
        Temporada.diaMadre => t.temporadaDiaMadre,
      };

  /// Saludo de la cabecera de Inicio.
  String saludoTraducido(Textos t) => switch (this) {
        Temporada.navidad => t.saludoNavidad,
        Temporada.sanValentin => t.saludoSanValentin,
        Temporada.diaMadre => t.saludoDiaMadre,
      };
}

extension TextoIdioma on IdiomaApp {
  String etiquetaTraducida(Textos t) => switch (this) {
        IdiomaApp.es => t.idiomaEspanol,
        IdiomaApp.en => t.idiomaIngles,
        IdiomaApp.sistema => t.idiomaSistema,
      };
}
