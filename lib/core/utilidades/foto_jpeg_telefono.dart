import 'dart:typed_data';

/// En el teléfono el selector ya comprime la foto; no se convierte aquí.
Future<Uint8List> aJpeg(Uint8List bytes, int maxLado) async => bytes;
