// Maqueta Visual (DERCAS 12.7): qué dibujo vectorial representa a un artículo
// que no tiene foto ni recorte, o a todos en el modo rápido.

/// Dibujos vectoriales incluidos en la app (sin descargar imágenes).
enum Dibujo {
  silla,
  mesaRedonda,
  mesaRectangular,
  mantel,
  arco,
  panelFondo,
  centroMesa,
  arregloFloral,
  guirnaldaFloral,
  columnaGlobos,
  racimoGlobos,
  guirnaldaGlobos,
  serieLuces,
  farol,
  velas,
  pastel,

  /// Lazo o moño (v2.36, adornos rápidos).
  lazo,
}

/// Ancho / alto natural de cada dibujo.
const proporcionDibujo = <Dibujo, double>{
  Dibujo.silla: 0.62,
  Dibujo.mesaRedonda: 1.3,
  Dibujo.mesaRectangular: 1.6,
  Dibujo.mantel: 1.3,
  Dibujo.arco: 0.95,
  Dibujo.panelFondo: 0.85,
  Dibujo.centroMesa: 0.9,
  Dibujo.arregloFloral: 0.85,
  Dibujo.guirnaldaFloral: 2.6,
  Dibujo.columnaGlobos: 0.42,
  Dibujo.racimoGlobos: 0.62,
  Dibujo.guirnaldaGlobos: 2.2,
  Dibujo.serieLuces: 2.4,
  Dibujo.farol: 0.6,
  Dibujo.velas: 1.1,
  Dibujo.pastel: 0.9,
  Dibujo.lazo: 1.4,
};

/// Ancho inicial en el lienzo, como fracción de su ancho.
const anchoBaseDibujo = <Dibujo, double>{
  Dibujo.silla: 0.11,
  Dibujo.mesaRedonda: 0.24,
  Dibujo.mesaRectangular: 0.3,
  Dibujo.mantel: 0.24,
  Dibujo.arco: 0.46,
  Dibujo.panelFondo: 0.4,
  Dibujo.centroMesa: 0.1,
  Dibujo.arregloFloral: 0.16,
  Dibujo.guirnaldaFloral: 0.5,
  Dibujo.columnaGlobos: 0.12,
  Dibujo.racimoGlobos: 0.14,
  Dibujo.guirnaldaGlobos: 0.5,
  Dibujo.serieLuces: 0.6,
  Dibujo.farol: 0.08,
  Dibujo.velas: 0.12,
  Dibujo.pastel: 0.18,
  Dibujo.lazo: 0.12,
};

String _normalizar(String texto) {
  const tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
  final minusculas = texto.toLowerCase();
  return [for (final c in minusculas.split('')) tildes[c] ?? c].join();
}

/// Reglas en orden: la primera que coincide gana (lo más específico primero,
/// por ejemplo "guirnalda de globos" antes que "globo").
const _reglas = <(List<String>, Dibujo)>[
  (['guirnalda de globo', 'guirnalda organica', 'arco de globo'], Dibujo.guirnaldaGlobos),
  (['columna'], Dibujo.columnaGlobos),
  (['globo'], Dibujo.racimoGlobos),
  (['lazo'], Dibujo.lazo),
  (['guirnalda', 'enredadera', 'follaje'], Dibujo.guirnaldaFloral),
  (['centro de mesa', 'centro mesa', 'centros de mesa'], Dibujo.centroMesa),
  (['arreglo', 'flor', 'ramo', 'floral'], Dibujo.arregloFloral),
  (['arco'], Dibujo.arco),
  (['panel', 'backdrop', 'fondo', 'telon', 'muro'], Dibujo.panelFondo),
  (['mantel', 'camino de mesa', 'manteleria', 'cubre'], Dibujo.mantel),
  (['rectangular', 'tablon', 'imperial', 'mesa larga'], Dibujo.mesaRectangular),
  (['mesa'], Dibujo.mesaRedonda),
  (['silla', 'banca', 'butaca', 'taburete'], Dibujo.silla),
  (['luces', 'luz', 'serie', 'foco', 'iluminacion'], Dibujo.serieLuces),
  (['farol', 'lampara', 'linterna'], Dibujo.farol),
  (['vela', 'candelabro'], Dibujo.velas),
  (['pastel', 'torta', 'tarta', 'cake', 'cupcake', 'postre', 'dulce', 'bocadillo'], Dibujo.pastel),
];

/// Dibujo para un artículo según su nombre y, si no hay coincidencia, su
/// categoría. Null si nada coincide (se usa el ícono de la categoría).
Dibujo? dibujoSugerido(String nombre, String categoria) {
  for (final texto in [nombre, categoria]) {
    final t = _normalizar(texto);
    for (final (claves, dibujo) in _reglas) {
      if (claves.any(t.contains)) return dibujo;
    }
  }
  return null;
}
