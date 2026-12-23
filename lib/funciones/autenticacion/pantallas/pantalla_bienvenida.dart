// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../widgets/logo_interactivo.dart';
import 'pantalla_autenticacion.dart';

class PantallaBienvenida extends StatefulWidget {
  const PantallaBienvenida({super.key});

  @override
  State<PantallaBienvenida> createState() => _PantallaBienvenidaState();
}

class _PantallaBienvenidaState extends State<PantallaBienvenida> {
  bool _acceso = false;
  bool _registro = false;

  @override
  Widget build(BuildContext context) {
    if (_acceso) return PantallaAutenticacion(registroInicial: _registro);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: LogoInteractivo()),
                  const SizedBox(height: 32),
                  Text(
                    context.textos.authBienvenido,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.textos.authBienvenidaDesc,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => setState(() => _acceso = true),
                    child: Text(context.textos.authIniciarSesion),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => setState(() {
                      _registro = true;
                      _acceso = true;
                    }),
                    child: Text(context.textos.authCrearCuenta),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
