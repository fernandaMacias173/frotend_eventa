/// Formato real de una imagen según sus primeros bytes (v2.26). Lógica pura.
///
/// El selector de fotos de Android entrega archivos temporales cuyo nombre
/// no siempre coincide con el contenido: al reducir una foto `.heic`,
/// `.avif` o `.jfif` la guarda como JPG pero conserva el nombre original, o
/// la entrega sin extensión. Por eso se mira el contenido, no el nombre.
enum FormatoImagen {
  jpg('jpg'),
  png('png'),
  webp('webp'),
  heic('heic'),
  avif('avif'),
  desconocido('');

  const FormatoImagen(this.extension);
  final String extension;

  /// Los que Cloudinary devuelve con una extensión que aceptan las reglas
  /// (png, jpg, jpeg o webp): se suben tal cual.
  bool get subible => this == jpg || this == png || this == webp;

  static bool _es(List<int> b, int desde, String texto) {
    if (b.length < desde + texto.length) return false;
    for (var i = 0; i < texto.length; i++) {
      if (b[desde + i] != texto.codeUnitAt(i)) return false;
    }
    return true;
  }

  static FormatoImagen detectar(List<int> b) {
    if (b.length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return jpg;
    if (b.length >= 8 && b[0] == 0x89 && _es(b, 1, 'PNG') && b[4] == 0x0D && b[5] == 0x0A) return png;
    if (_es(b, 0, 'RIFF') && _es(b, 8, 'WEBP')) return webp;
    // ISO-BMFF: "ftyp" en el byte 4 y la marca del formato en el byte 8.
    if (_es(b, 4, 'ftyp')) {
      if (_es(b, 8, 'avif') || _es(b, 8, 'avis')) return avif;
      for (final marca in ['heic', 'heix', 'hevc', 'hevx', 'heim', 'heis', 'mif1', 'msf1']) {
        if (_es(b, 8, marca)) return heic;
      }
    }
    return desconocido;
  }

  /// [nombre] con la extensión que corresponde a su contenido real
  /// ("IMG_1.heic" con bytes JPG → "IMG_1.jpg"; "1000123" → "1000123.jpg").
  static String nombreCon(String nombre, FormatoImagen formato) {
    final base = nombre.trim().isEmpty ? 'foto' : nombre.trim();
    final punto = base.lastIndexOf('.');
    final sinExtension = punto > 0 ? base.substring(0, punto) : base;
    return formato.extension.isEmpty ? sinExtension : '$sinExtension.${formato.extension}';
  }
}
