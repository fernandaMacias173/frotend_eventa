// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/medidas.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../datos/servicios/seguridad_servicio.dart';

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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Preferencia de seguridad guardada.')));
  }

  @override
  Widget build(BuildContext context) {
    final uid = uidSesion(ref);
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Seguridad')),
      body: uid == null
          ? const Center(child: Text('Inicia sesión para configurar la seguridad.'))
          : Builder(builder: (context) {
              final estado = ref.watch(proveedorSeguridad(uid));
              final p = estado.preferencias;
              final habilitado = estado.cargado && _disponible == true && !_cambiando;
              return ListView(
                padding: const EdgeInsets.all(Medidas.espacioM),
                children: [
                  Text('Bloqueo con huella o PIN', style: textos.titleLarge),
                  const SizedBox(height: Medidas.espacioS),
                  const Text(
                    'Usa la huella, el rostro o el PIN/patrón que ya tiene tu teléfono. '
                    'EventaFlex no guarda ni ve tu huella ni tu PIN.',
                  ),
                  const SizedBox(height: Medidas.espacioM),
                  if (_disponible == null)
                    const LinearProgressIndicator()
                  else if (_disponible == false)
                    Card(
                      key: const ValueKey('seguridad-no-disponible'),
                      child: const Padding(
                        padding: EdgeInsets.all(Medidas.espacioM),
                        child: Row(children: [
                          Icon(Icons.info_outline),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text('Este teléfono no tiene huella ni PIN configurado. Actívalo en los ajustes del teléfono para usar el bloqueo.'),
                          ),
                        ]),
                      ),
                    ),
                  Card(
                    child: Column(children: [
                      SwitchListTile(
                        key: const ValueKey('seguridad-app'),
                        secondary: const Icon(Icons.phonelink_lock_outlined),
                        title: const Text('Bloquear al abrir la app'),
                        subtitle: const Text('Pide tu huella o PIN al entrar y tras 2 minutos fuera de la app.'),
                        value: p.bloqueoApp,
                        onChanged: habilitado ? (v) => _cambiar(uid, app: v) : null,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const ValueKey('seguridad-finanzas'),
                        secondary: const Icon(Icons.account_balance_wallet_outlined),
                        title: const Text('Proteger Finanzas'),
                        subtitle: const Text('Oculta ganancias y la Caja del mes hasta confirmar tu identidad.'),
                        value: p.bloqueoFinanzas,
                        onChanged: habilitado ? (v) => _cambiar(uid, finanzas: v) : null,
                      ),
                    ]),
                  ),
                  const SizedBox(height: Medidas.espacioM),
                  Text(
                    'Si el sensor falla, puedes cerrar sesión desde el candado y volver a entrar con tu contraseña. '
                    'Esta preferencia es solo de este teléfono.',
                    style: textos.bodySmall,
                  ),
                ],
              );
            }),
    );
  }
}
