import 'package:firebase_core/firebase_core.dart';
// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema/tema_app.dart';
import 'datos/repositorios/autenticacion_repositorio.dart';
import 'datos/servicios/apariencia_servicio.dart';
import 'logica/apariencia.dart';
import 'firebase_options.dart';
import 'funciones/autenticacion/pantallas/acceso_negocio.dart';
import 'funciones/autenticacion/pantallas/pantalla_bienvenida.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    runApp(
      MaterialApp(
        theme: TemaEventa.claro,
        home: const Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No se pudo conectar con Firebase. Revisa la configuración y vuelve a abrir la aplicación.',
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
  runApp(const ProviderScope(child: EventaFlexApp()));
}

class EventaFlexApp extends ConsumerStatefulWidget {
  const EventaFlexApp({super.key});

  @override
  ConsumerState<EventaFlexApp> createState() => _EventaFlexAppState();
}

class _EventaFlexAppState extends ConsumerState<EventaFlexApp> {
  late final _sesion = ref
      .read(proveedorAutenticacionRepositorio)
      .cambiosEstado;

  @override
  Widget build(BuildContext context) {
    final modo = switch (ref.watch(proveedorApariencia).modo) {
      ModoApariencia.claro => ThemeMode.light,
      ModoApariencia.oscuro => ThemeMode.dark,
      ModoApariencia.sistema => ThemeMode.system,
    };
    return StreamBuilder(
      stream: _sesion,
      builder: (context, snapshot) => MaterialApp(
        title: 'EventaFlex',
        debugShowCheckedModeBanner: false,
        theme: TemaEventa.claro,
        darkTheme: TemaEventa.oscuro,
        // Bienvenida y acceso conservan la tarjeta blanca de la marca:
        // el modo oscuro aplica solo con la sesión iniciada.
        themeMode: snapshot.data == null ? ThemeMode.light : modo,
        home: Builder(builder: (context) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'No se pudo verificar tu sesión. Vuelve a abrir la aplicación.',
                ),
              ),
            );
          }
          if (snapshot.data != null) {
            return AccesoNegocio(key: ValueKey(snapshot.data!.uid));
          }
          return const PantallaBienvenida();
        }),
      ),
    );
  }
}
