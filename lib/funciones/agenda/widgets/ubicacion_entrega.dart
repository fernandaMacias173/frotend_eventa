// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../datos/servicios/ubicacion_gps.dart';
import '../../../logica/ubicacion.dart';
import '../../clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;

/// Captura opcional del GPS para un cliente o evento (F12, DERCAS 14.1).
/// El permiso de ubicación se pide solo al tocar el botón, en primer plano.
class CampoGps extends ConsumerStatefulWidget {
  const CampoGps({super.key, required this.valor, required this.alCambiar});

  final Coordenadas? valor;
  final ValueChanged<Coordenadas?> alCambiar;

  @override
  ConsumerState<CampoGps> createState() => _CampoGpsState();
}

class _CampoGpsState extends ConsumerState<CampoGps> {
  bool _leyendo = false;

  Future<void> _capturar() async {
    setState(() => _leyendo = true);
    final gps = ref.read(proveedorUbicacionGps);
    try {
      final c = await gps.actual();
      if (!mounted) return;
      widget.alCambiar(c);
    } catch (e) {
      if (!mounted) return;
      final falla = e is ErrorUbicacion ? e.falla : FallaUbicacion.sinSenal;
      final ajustes = falla == FallaUbicacion.servicioApagado || falla == FallaUbicacion.permisoBloqueado;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(falla.mensaje),
        action: ajustes
            ? SnackBarAction(label: 'Ajustes', onPressed: () => gps.abrirAjustes(falla).ignore())
            : null,
      ));
    } finally {
      if (mounted) setState(() => _leyendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final valor = widget.valor;
    final textos = Theme.of(context).textTheme;
    if (valor == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            key: const ValueKey('gps-capturar'),
            onPressed: _leyendo ? null : _capturar,
            icon: _leyendo
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location),
            label: Text(_leyendo ? 'Buscando ubicación…' : 'Usar mi ubicación actual (GPS)'),
          ),
          Text(
            'Opcional. Úsalo estando en el lugar de entrega; no se rastrea tu ubicación.',
            style: textos.bodySmall,
          ),
        ],
      );
    }
    return Row(
      children: [
        const Icon(Icons.location_on_outlined),
        const SizedBox(width: 8),
        Expanded(child: Text('GPS: ${valor.texto}', key: const ValueKey('gps-valor'))),
        IconButton(
          key: const ValueKey('gps-actualizar'),
          tooltip: 'Volver a tomar la ubicación',
          onPressed: _leyendo ? null : _capturar,
          icon: const Icon(Icons.my_location),
        ),
        IconButton(
          key: const ValueKey('gps-quitar'),
          tooltip: 'Quitar coordenadas',
          onPressed: () => widget.alCambiar(null),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}

/// Selector "Cómo llegar": abre la ruta en Google Maps o Waze con un enlace
/// universal gratuito. Usa el GPS si existe; si no, busca la dirección.
Future<void> abrirComoLlegar(
  BuildContext context,
  WidgetRef ref, {
  Coordenadas? gps,
  String busqueda = '',
}) async {
  void avisar(String texto) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  if (!Ubicacion.hayDestino(gps, busqueda)) {
    avisar('Agrega una dirección o la ubicación GPS para trazar la ruta.');
    return;
  }
  final app = await showModalBottomSheet<AppMapa>(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Cómo llegar', style: Theme.of(c).textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(gps != null ? 'Ruta al punto GPS guardado.' : 'Ruta buscando: ${busqueda.trim()}'),
          ),
          for (final a in AppMapa.values)
            ListTile(
              key: ValueKey('ruta-${a.name}'),
              leading: Icon(a == AppMapa.waze ? Icons.navigation_outlined : Icons.map_outlined),
              title: Text('Abrir en ${a.nombre}'),
              onTap: () => Navigator.pop(c, a),
            ),
        ],
      ),
    ),
  );
  if (app == null || !context.mounted) return;
  final uri = Ubicacion.enlaceRuta(app, gps: gps, busqueda: busqueda)!;
  final falla = 'No se pudo abrir ${app.nombre}. Revisa que tengas un navegador o la app instalada.';
  try {
    if (!await ref.read(proveedorAbrirEnlace)(uri) && context.mounted) avisar(falla);
  } catch (_) {
    if (context.mounted) avisar(falla);
  }
}

/// Botón "Cómo llegar" para pantallas (hoja de ruta).
class BotonComoLlegar extends ConsumerWidget {
  const BotonComoLlegar({super.key, required this.gps, required this.busqueda});

  final Coordenadas? gps;
  final String busqueda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!Ubicacion.hayDestino(gps, busqueda)) return const SizedBox.shrink();
    return OutlinedButton.icon(
      key: const ValueKey('como-llegar'),
      onPressed: () => abrirComoLlegar(context, ref, gps: gps, busqueda: busqueda),
      icon: const Icon(Icons.directions_outlined),
      label: const Text('Cómo llegar'),
    );
  }
}
