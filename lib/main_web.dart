import 'package:firebase_core/firebase_core.dart';
// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema/tema_app.dart';
import 'firebase_options.dart';
import 'funciones/web/pantallas/app_web.dart';

/// Entrada de la App Web de clientes (DERCAS 5.1, v2.30), separada de la app
/// móvil (`main.dart`). Se compila con
/// `flutter build web -t lib/main_web.dart --dart-define=EVENTAFLEX_WORKER_URL=...`.
/// App Check en la web queda para la publicación (DERCAS 24.3).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (_) {
    runApp(MaterialApp(
      theme: TemaEventa.claro,
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('No se pudo conectar con EventaFlex. Recarga la página en unos minutos.'),
          ),
        ),
      ),
    ));
    return;
  }
  runApp(const ProviderScope(child: EventaFlexWeb()));
}
