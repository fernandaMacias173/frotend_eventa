// ignore_for_file: deprecated_member_use
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/tema/tema_app.dart';

/// Punto de entrada de la app EventaFlex.
///
/// La configuracion de Firebase se completa con `flutterfire configure`,
/// que genera `lib/firebase_options.dart`. Mientras no exista ese archivo,
/// se intenta la inicializacion por defecto (google-services.json en Android).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO (F0): cuando exista firebase_options.dart, usar:
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  await Firebase.initializeApp();

  runApp(const EventaFlexApp());
}

class EventaFlexApp extends StatelessWidget {
  const EventaFlexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventaFlex',
      debugShowCheckedModeBanner: false,
      theme: TemaEventa.claro,
      home: const PantallaInicio(),
    );
  }
}

/// Pantalla inicial temporal hasta implementar la navegacion (F2).
class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('EventaFlex'),
      ),
    );
  }
}
