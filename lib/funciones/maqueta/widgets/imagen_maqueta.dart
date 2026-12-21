import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../datos/servicios/almacen_maqueta.dart';
import '../../../datos/servicios/imagenes_privadas.dart';

/// Imagen de la Maqueta, venga de donde venga (v2.31): archivo del teléfono,
/// PNG privado del Worker (`negocios/...`) o foto que solo vive en esta sesión
/// (`memoria:`). En la web nunca se abre un archivo local.
class ImagenMaqueta extends ConsumerStatefulWidget {
  const ImagenMaqueta({
    super.key,
    required this.ruta,
    this.fit = BoxFit.contain,
    this.cacheWidth,
    this.error,
    this.width,
    this.height,
  });

  final String ruta;
  final BoxFit fit;
  final int? cacheWidth;
  final double? width;
  final double? height;

  /// Lo que se ve si la imagen no carga (por ejemplo, el dibujo del artículo).
  final Widget Function()? error;

  @override
  ConsumerState<ImagenMaqueta> createState() => _ImagenMaquetaState();
}

class _ImagenMaquetaState extends ConsumerState<ImagenMaqueta> {
  Future<Uint8List>? _descarga;
  String? _rutaDescarga;

  Widget _fallo() => widget.error?.call() ?? const SizedBox.shrink();

  Widget _memoria(Uint8List bytes) => Image.memory(
        bytes,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        cacheWidth: widget.cacheWidth,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _fallo(),
      );

  @override
  Widget build(BuildContext context) {
    final ruta = widget.ruta;
    if (ruta.startsWith(ImagenesEnMemoria.prefijo)) {
      final bytes = ImagenesEnMemoria.leer(ruta);
      return bytes == null ? _fallo() : _memoria(bytes);
    }
    if (rutaImagenValida(ruta)) {
      final imagenes = ref.watch(proveedorImagenesPrivadas);
      final enCache = imagenes.enCache(ruta);
      if (enCache != null) return _memoria(enCache);
      if (_rutaDescarga != ruta) {
        _rutaDescarga = ruta;
        _descarga = imagenes.leer(ruta);
      }
      return FutureBuilder<Uint8List>(
        future: _descarga,
        builder: (context, s) {
          if (s.hasData) return _memoria(s.data!);
          if (s.hasError) return _fallo();
          return const Center(child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)));
        },
      );
    }
    if (kIsWeb || ruta.isEmpty) return _fallo();
    return Image.file(
      File(ruta),
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      cacheWidth: widget.cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => _fallo(),
    );
  }
}
