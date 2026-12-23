import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import 'core/tema/tema_app.dart';
import 'datos/repositorios/autenticacion_repositorio.dart';
import 'datos/servicios/apariencia_servicio.dart';
import 'datos/servicios/resincronizacion_servicio.dart';
import 'logica/apariencia.dart';
import 'firebase_options.dart';
import 'funciones/autenticacion/pantallas/acceso_negocio.dart';
import 'funciones/autenticacion/pantallas/pantalla_bienvenida.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Combos con varias fotos (v2.26): el selector de fotos de Android sí
  // respeta la selección múltiple; la galería de Samsung solo deja una.
  final selector = ImagePickerPlatform.instance;
  if (selector is ImagePickerAndroid) selector.useAndroidPhotoPicker = true;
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
  // v2.27: si soporte pidió limpiar la caché, se hace antes de usar Firestore.
  await Resincronizacion.limpiarSiCorresponde(FirebaseFirestore.instance);
  await activarAppCheck();
  runApp(const ProviderScope(child: EventaFlexApp()));
}

/// App Check (DERCAS v2.19): protege Auth y Firestore contra bots y abuso.
/// En *debug* usa el proveedor de depuración para que el emulador funcione
/// (su token se registra una vez en la consola de Firebase); en *release*,
/// Play Integrity. Si falla, la app sigue: la aplicación obligatoria se
/// activa en la consola solo después de revisar las métricas.
Future<void> activarAppCheck() async {
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode ? const AppleDebugProvider() : const AppleDeviceCheckProvider(),
    );
  } catch (e) {
    debugPrint('App Check no disponible: $e');
  }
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
        // v2.32 (19.8): español por defecto o inglés, elegido en Apariencia.
        locale: ref.watch(proveedorIdioma),
        localizationsDelegates: delegadosIdioma,
        supportedLocales: idiomasSoportados,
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
