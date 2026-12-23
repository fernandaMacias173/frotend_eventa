// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../logica/flyer.dart';
import '../../../logica/portafolio.dart';
import 'miniatura_trabajo.dart';
import '../../../core/textos_app.dart';

/// Fotos candidatas del flyer, en dos grupos (Productos y Portafolio). Cada
/// una muestra su número de orden cuando está elegida (máximo 4).
class SelectorFotosFlyer extends StatelessWidget {
  const SelectorFotosFlyer({
    super.key,
    required this.productos,
    required this.trabajos,
    required this.elegidas,
    required this.alTocar,
  });

  final List<FotoFlyer> productos;
  final List<TrabajoPortafolio> trabajos;

  /// Claves elegidas, en el orden en que salen en el afiche.
  final List<String> elegidas;
  final ValueChanged<FotoFlyer> alTocar;

  static FotoFlyer deTrabajo(TrabajoPortafolio t) =>
      FotoFlyer(id: t.id, titulo: t.titulo, origen: OrigenFoto.portafolio, ruta: t.fotoPath);

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final porId = {for (final t in trabajos) t.id: t};
    Widget grupo(String titulo, List<FotoFlyer> fotos) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo, style: textos.titleSmall),
          const SizedBox(height: Medidas.espacioS),
          Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
            for (final f in fotos)
              _Opcion(
                foto: f,
                puesto: elegidas.indexOf(f.clave),
                alTocar: () => alTocar(f),
                imagen: f.origen == OrigenFoto.portafolio
                    ? MiniaturaTrabajo(trabajo: porId[f.id]!, tam: 84)
                    : _FotoRed(url: f.ruta),
              ),
          ]),
          const SizedBox(height: Medidas.espacioM),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (trabajos.isNotEmpty) grupo(context.textos.grupoPortafolio, [for (final t in trabajos) deTrabajo(t)]),
      if (productos.isNotEmpty) grupo(context.textos.pestanaProductos, productos),
    ]);
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.foto, required this.puesto, required this.alTocar, required this.imagen});

  final FotoFlyer foto;

  /// -1 si no está elegida.
  final int puesto;
  final VoidCallback alTocar;
  final Widget imagen;

  @override
  Widget build(BuildContext context) {
    final elegida = puesto >= 0;
    return Semantics(
      button: true,
      selected: elegida,
      label: foto.titulo,
      child: InkWell(
        key: ValueKey('foto-flyer-${foto.clave}'),
        onTap: alTocar,
        borderRadius: BorderRadius.circular(Medidas.radioControl),
        child: SizedBox(
          width: 84,
          child: Column(children: [
            Stack(children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Medidas.radioControl + 3),
                  border: Border.all(color: elegida ? context.colorTexto : ColoresEventa.fondo.withValues(alpha: 0), width: 3),
                ),
                child: SizedBox.square(dimension: 84, child: imagen),
              ),
              if (elegida)
                Positioned(
                  right: Medidas.espacioXs,
                  top: Medidas.espacioXs,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: ColoresEventa.terciario,
                    child: Text(
                      '${puesto + 1}',
                      style: const TextStyle(color: ColoresEventa.primario, fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: Medidas.espacioXs),
            Text(foto.titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}

/// Miniatura de un producto del catálogo (Cloudinary la entrega pequeña).
class _FotoRed extends StatelessWidget {
  const _FotoRed({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final chica = url.contains('res.cloudinary.com')
        ? url.replaceFirst('/image/upload/', '/image/upload/f_jpg,q_70,w_200,h_200,c_fill/')
        : url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Medidas.radioControl),
      child: Image.network(
        chica,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => ColoredBox(
          color: context.colorSuave,
          child: Icon(Icons.cloud_off_outlined, color: context.colorTexto),
        ),
      ),
    );
  }
}
