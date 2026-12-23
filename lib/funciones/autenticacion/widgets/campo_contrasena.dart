// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import 'decoracion_acceso.dart';

class CampoContrasena extends StatefulWidget {
  const CampoContrasena({
    super.key,
    required this.controller,
    required this.validator,
    this.alEnviar,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;

  /// Envía el formulario desde la tecla "Listo" del teclado.
  final VoidCallback? alEnviar;

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const ValueKey('contrasena'),
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _oculta,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: widget.alEnviar == null ? null : TextInputAction.done,
      onFieldSubmitted: widget.alEnviar == null
          ? null
          : (_) => widget.alEnviar!(),
      decoration: decoracionAcceso(
        etiqueta: context.textos.contrasena,
        icono: Icons.lock_outline,
        sufijo: IconButton(
          tooltip: _oculta ? context.textos.authMostrarContrasena : context.textos.authOcultarContrasena,
          onPressed: () => setState(() => _oculta = !_oculta),
          icon: Icon(
            _oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
    );
  }
}
