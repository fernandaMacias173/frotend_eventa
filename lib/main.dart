import 'package:firebase_core/firebase_core.dart';
// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema/tema_app.dart';
import 'datos/repositorios/autenticacion_repositorio.dart';
import 'firebase_options.dart';
import 'funciones/autenticacion/pantallas/pantalla_autenticacion.dart';
import 'funciones/autenticacion/pantallas/pantalla_sesion_activa.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Se continua sin Firebase; la UI usa el repositorio falso.
  }
  runApp(const ProviderScope(child: EventaFlexApp()));
}

class EventaFlexApp extends StatelessWidget {
  const EventaFlexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: _EventaFlexAppInterno());
  }
}

class _EventaFlexAppInterno extends ConsumerWidget {
  const _EventaFlexAppInterno();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repositorio = ref.watch(proveedorAutenticacionRepositorio);
    return MaterialApp(
      title: 'EventaFlex',
      debugShowCheckedModeBanner: false,
      theme: TemaEventa.claro,
      home: StreamBuilder(
        stream: repositorio.cambiosEstado,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.data != null) {
            return const PantallaSesionActiva();
          }
          return const PantallaAutenticacion();
        },
      ),
    );
  }
}
