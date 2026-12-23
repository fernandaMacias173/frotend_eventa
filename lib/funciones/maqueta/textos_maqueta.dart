// Textos de la Maqueta visual en el idioma elegido (DERCAS 19.8, v2.32).
//
// La lógica (logica/maqueta) sigue devolviendo sus mensajes en español y es
// la que decide si hay un error; aquí solo se elige el texto que se muestra.

import '../../l10n/textos.dart';
import '../../logica/maqueta/pieza_maqueta.dart';

/// "Stock agotado: no puedes añadir más unidades de …".
String agotadoMaqueta(Textos t, String nombre, int maximo) => t.maquetaAgotado(nombre, '$maximo');

/// "Límite de producción alcanzado ese día: …".
String produccionLlenaMaqueta(Textos t, int pedidos, int limite) =>
    t.maquetaProduccionLlena('$pedidos', '$limite');

String? validarNombrePiezaTraducido(Textos t, String nombre) {
  if (validarNombrePieza(nombre) == null) return null;
  return nombre.trim().isEmpty ? t.maquetaNombrePiezaVacio : t.maquetaNombrePiezaLargo('$maxNombrePieza');
}

String? validarCategoriaPiezaTraducido(Textos t, String categoria) =>
    validarCategoriaPieza(categoria) == null ? null : t.maquetaCategoriaPieza;

String? validarPrecioPiezaTraducido(Textos t, int? centavos) =>
    validarPrecioPieza(centavos) == null ? null : t.maquetaPrecioPieza;

/// Error del tope escrito (vacío = sin límite), o null.
String? errorTopePieza(Textos t, String texto) =>
    leerTopePieza(texto).error == null ? null : t.maquetaTopePieza('$maxTopePieza');
