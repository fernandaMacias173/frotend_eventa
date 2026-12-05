import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../datos/repositorios/portafolio_repositorio.dart';
import '../../../logica/portafolio.dart';

/// Foto de un trabajo del portafolio leída del teléfono. Mientras carga o
/// si el archivo falta, muestra un marcador con ícono (nunca un error rojo).
class MiniaturaTrabajo extends ConsumerStatefulWidget {
  const MiniaturaTrabajo({super.key, required this.trabajo, this.tam = 72});

  final TrabajoPortafolio trabajo;
  final double tam;

  @override
  ConsumerState<MiniaturaTrabajo> createState() => _MiniaturaTrabajoState();
}

class _MiniaturaTrabajoState extends ConsumerState<MiniaturaTrabajo> {
  late Future<Uint8List?> _foto = _cargar();

  Future<Uint8List?> _cargar() =>
      ref.read(proveedorPortafolioRepositorio).foto(widget.trabajo).catchError((Object _) => null);

  @override
  void didUpdateWidget(MiniaturaTrabajo anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.trabajo.fotoPath != widget.trabajo.fotoPath) _foto = _cargar();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(Medidas.radioControl),
        child: SizedBox.square(
          dimension: widget.tam,
          child: FutureBuilder<Uint8List?>(
            future: _foto,
            builder: (context, f) {
              final bytes = f.data;
              if (bytes != null) {
                return Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  cacheWidth: (widget.tam * 3).round(),
                  errorBuilder: (_, _, _) => _marcador(context),
                );
              }
              return _marcador(context);
            },
          ),
        ),
      );

  Widget _marcador(BuildContext context) => ColoredBox(
        color: context.colorSuave,
        child: Icon(Icons.photo_outlined, color: context.colorTexto),
      );
}
