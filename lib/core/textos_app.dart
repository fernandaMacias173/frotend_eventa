// Acceso a los textos de la interfaz (DERCAS 19.8, v2.32).
import 'package:flutter/widgets.dart';

import '../l10n/textos.dart';
import 'idioma.dart';

/// Textos del idioma vigente para código sin BuildContext (servicios,
/// repositorios y utilidades). Las pantallas usan `context.textos`.
Textos get textosActuales => lookupTextos(Locale(IdiomaActual.codigo));

extension TextosContexto on BuildContext {
  /// Textos del idioma elegido. Si la pantalla se muestra fuera de una app
  /// con idiomas configurados (pruebas, vistas sueltas), usa el idioma
  /// vigente, español por defecto, en lugar de fallar.
  Textos get textos => Localizations.of<Textos>(this, Textos) ?? lookupTextos(Locale(IdiomaActual.codigo));
}
