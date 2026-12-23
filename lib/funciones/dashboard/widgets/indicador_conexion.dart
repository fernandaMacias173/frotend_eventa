import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/textos_app.dart';
import '../../../datos/servicios/conexion_servicio.dart';
import '../../../logica/conexion.dart';
import 'textos_dashboard.dart';

/// Franja de conexión sobre las pestañas (DERCAS 16, v2.19 · F8): avisa sin
/// red, muestra la sincronización al volver y se oculta cuando todo se envió.
/// Texto Azul noche sobre Lila suave o Menta (19.3); nunca solo color.
class IndicadorConexion extends ConsumerStatefulWidget {
  const IndicadorConexion({super.key});

  /// Tiempo que se muestra "Todo sincronizado" antes de ocultarse.
  static const duracionListo = Duration(seconds: 3);

  @override
  ConsumerState<IndicadorConexion> createState() => _IndicadorConexionState();
}

class _IndicadorConexionState extends ConsumerState<IndicadorConexion> {
  var _estado = EstadoConexion.enLinea;
  StreamSubscription<bool>? _sub;
  Timer? _ocultar;

  @override
  void initState() {
    super.initState();
    _sub = ref.read(proveedorConexion).hayRed().listen(_alCambiarRed);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ocultar?.cancel();
    super.dispose();
  }

  Future<void> _alCambiarRed(bool hayRed) async {
    final nuevo = TransicionConexion.alCambiarRed(_estado, hayRed: hayRed);
    if (nuevo == _estado) return;
    _ocultar?.cancel();
    setState(() => _estado = nuevo);
    if (nuevo != EstadoConexion.sincronizando) return;
    final exito = await ref.read(proveedorConexion).esperarSincronizacion();
    if (!mounted) return;
    final fin = TransicionConexion.alTerminarSincronizacion(_estado, exito: exito);
    setState(() => _estado = fin);
    if (fin == EstadoConexion.sincronizado) {
      _ocultar = Timer(IndicadorConexion.duracionListo, () {
        if (mounted && _estado == EstadoConexion.sincronizado) {
          setState(() => _estado = EstadoConexion.enLinea);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _estado;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: !e.visible
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              child: Container(
                key: const ValueKey('indicador-conexion'),
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioS, Medidas.espacioM, 0),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: e == EstadoConexion.sincronizado ? ColoresEventa.terciario : ColoresEventa.secundario,
                  borderRadius: BorderRadius.circular(Medidas.radioControl),
                ),
                child: Row(children: [
                  if (e == EstadoConexion.sincronizando)
                    const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: ColoresEventa.primario),
                    )
                  else
                    Icon(
                      switch (e) {
                        EstadoConexion.sincronizado => Icons.cloud_done_outlined,
                        EstadoConexion.pendiente => Icons.cloud_upload_outlined,
                        _ => Icons.cloud_off_outlined,
                      },
                      size: 20,
                      color: ColoresEventa.primario,
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      mensajeConexion(context.textos, e),
                      key: const ValueKey('indicador-conexion-texto'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: ColoresEventa.primario,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ]),
              ),
            ),
    );
  }
}
