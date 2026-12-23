// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/medidas.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../datos/servicios/seguridad_servicio.dart';
import '../../../core/textos_app.dart';

/// Perfil > Seguridad (DERCAS 24.1, v2.16): bloqueo opcional con huella o
/// PIN del teléfono para abrir la app o ver las finanzas. Se guarda solo en
/// este teléfono y para esta cuenta.
class PantallaSeguridad extends ConsumerStatefulWidget {
  const PantallaSeguridad({super.key});

  @override
  ConsumerState<PantallaSeguridad> createState() => _PantallaSeguridadState();
}

class _PantallaSeguridadState extends ConsumerState<PantallaSeguridad> {
  bool? _disponible;
  bool _cambiando = false;

  @override
  void initState() {
    super.initState();
    ref.read(proveedorServicioBiometrico).disponible().then((v) {
      if (mounted) setState(() => _disponible = v);
    });
  }

  Future<void> _cambiar(String uid, {bool? app, bool? finanzas}) async {
    setState(() => _cambiando = true);
    final error = await ref.read(proveedorSeguridad(uid).notifier).cambiar(bloqueoApp: app, bloqueoFinanzas: finanzas);
    if (!mounted) return;
    setState(() => _cambiando = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? context.textos.seguridadGuardada)));
  }

  @override
  Widget build(BuildContext context) {
    final uid = uidSesion(ref);
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.textos.menuSeguridad)),
      body: uid == null
          ? Center(child: Text(context.textos.seguridadSinSesion))
          : Builder(builder: (context) {
              final estado = ref.watch(proveedorSeguridad(uid));
              final p = estado.preferencias;
              final habilitado = estado.cargado && _disponible == true && !_cambiando;
              return ListView(
                padding: const EdgeInsets.all(Medidas.espacioM),
                children: [
                  Text(context.textos.seguridadTitulo, style: textos.titleLarge),
                  const SizedBox(height: Medidas.espacioS),
                  Text(
                    context.textos.seguridadAyuda,
                  ),
                  const SizedBox(height: Medidas.espacioM),
                  if (_disponible == null)
                    const LinearProgressIndicator()
                  else if (_disponible == false)
                    Card(
                      key: const ValueKey('seguridad-no-disponible'),
                      child: Padding(
                        padding: const EdgeInsets.all(Medidas.espacioM),
                        child: Row(children: [
                          const Icon(Icons.info_outline),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(context.textos.seguridadNoDisponible),
                          ),
                        ]),
                      ),
                    ),
                  Card(
                    child: Column(children: [
                      SwitchListTile(
                        key: const ValueKey('seguridad-app'),
                        secondary: const Icon(Icons.phonelink_lock_outlined),
                        title: Text(context.textos.seguridadBloquearApp),
                        subtitle: Text(context.textos.seguridadBloquearAppAyuda),
                        value: p.bloqueoApp,
                        onChanged: habilitado ? (v) => _cambiar(uid, app: v) : null,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const ValueKey('seguridad-finanzas'),
                        secondary: const Icon(Icons.account_balance_wallet_outlined),
                        title: Text(context.textos.seguridadFinanzas),
                        subtitle: Text(context.textos.seguridadFinanzasAyuda),
                        value: p.bloqueoFinanzas,
                        onChanged: habilitado ? (v) => _cambiar(uid, finanzas: v) : null,
                      ),
                    ]),
                  ),
                  const SizedBox(height: Medidas.espacioM),
                  Text(
                    context.textos.seguridadNota,
                    style: textos.bodySmall,
                  ),
                ],
              );
            }),
    );
  }
}
