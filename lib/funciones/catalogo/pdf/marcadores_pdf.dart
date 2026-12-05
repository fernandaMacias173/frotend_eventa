part of 'catalogo_pdf.dart';

/// Íconos vectoriales simples para productos sin foto. Se dibujan dentro del
/// PDF (sin descargas) y toman el color de la plantilla.
class _Marcadores {
  _Marcadores._();

  static String svg(TipoMarcador t) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#000">${_formas(t)}</svg>';

  /// Motivo de la plantilla Temporada y Festividades (v2.15): copo para
  /// Navidad, corazón para San Valentín, flor para el Día de la Madre y
  /// estrella si no hay festividad.
  static String motivo(Temporada? t) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#000">${switch (t) {
        Temporada.navidad =>
          '<g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round">'
              '<path d="M12 2 L12 22 M3.3 7 L20.7 17 M3.3 17 L20.7 7"/>'
              '<path d="M9.5 3.5 L12 6 L14.5 3.5 M9.5 20.5 L12 18 L14.5 20.5"/></g>',
        Temporada.sanValentin =>
          '<path d="M12 21 C5 15 2 11.5 2 8 C2 5 4.5 3 7 3 C9 3 11 4.5 12 6 C13 4.5 15 3 17 3 C19.5 3 22 5 22 8 C22 11.5 19 15 12 21 Z"/>',
        Temporada.diaMadre =>
          '<circle cx="12" cy="6.4" r="3.6"/><circle cx="17.3" cy="10.3" r="3.6"/><circle cx="15.3" cy="16.6" r="3.6"/>'
              '<circle cx="8.7" cy="16.6" r="3.6"/><circle cx="6.7" cy="10.3" r="3.6"/>',
        null => _formas(TipoMarcador.fiesta),
      }}</svg>';

  static String _formas(TipoMarcador t) => switch (t) {
        TipoMarcador.pastel =>
          '<rect x="3" y="14" width="18" height="7" rx="1.5"/><rect x="5" y="9" width="14" height="4" rx="1"/>'
              '<rect x="11.2" y="4.5" width="1.6" height="4"/><circle cx="12" cy="3" r="1.3"/>',
        TipoMarcador.decoracion =>
          '<ellipse cx="12" cy="9" rx="6" ry="7.5"/><path d="M10.8 16.3 L13.2 16.3 L12 18 Z"/>'
              '<path d="M12 18 C 10 20 14 21 12 23" fill="none" stroke="#000" stroke-width="1"/>',
        TipoMarcador.mobiliario =>
          '<rect x="2" y="7" width="20" height="3" rx="1"/><rect x="4" y="10" width="2" height="11"/>'
              '<rect x="18" y="10" width="2" height="11"/><rect x="6" y="14" width="12" height="1.4"/>',
        TipoMarcador.musica =>
          '<circle cx="7" cy="18" r="3"/><circle cx="17" cy="16" r="3"/><rect x="8.6" y="5" width="1.6" height="13"/>'
              '<rect x="18.6" y="3" width="1.6" height="13"/><path d="M8.6 5 L20.2 3 L20.2 6 L8.6 8 Z"/>',
        TipoMarcador.comida =>
          '<circle cx="12" cy="12" r="7" fill="none" stroke="#000" stroke-width="1.6"/><circle cx="12" cy="12" r="3.6"/>'
              '<rect x="1.6" y="4" width="1.5" height="16" rx="0.7"/><rect x="20.9" y="4" width="1.5" height="16" rx="0.7"/>',
        TipoMarcador.foto =>
          '<rect x="2" y="6" width="20" height="14" rx="2" fill="none" stroke="#000" stroke-width="1.6"/>'
              '<rect x="8" y="3" width="8" height="3.5" rx="1"/><circle cx="12" cy="13" r="3.8" fill="none" stroke="#000" stroke-width="1.6"/>',
        TipoMarcador.fiesta =>
          '<path d="M12 2 L14.9 8.6 L22 9.3 L16.6 14 L18.2 21 L12 17.3 L5.8 21 L7.4 14 L2 9.3 L9.1 8.6 Z"/>',
      };
}
