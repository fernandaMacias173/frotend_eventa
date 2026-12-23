import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/textos_app.dart';

/// Alterna exclusivamente los dos originales oficiales, sin transformarlos.
class LogoInteractivo extends StatefulWidget {
  const LogoInteractivo({super.key});

  @override
  State<LogoInteractivo> createState() => _LogoInteractivoState();
}

class _LogoInteractivoState extends State<LogoInteractivo> {
  bool _explotado = false;
  Timer? _retorno;

  void _activar() {
    _retorno?.cancel();
    setState(() => _explotado = true);
    _retorno = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _explotado = false);
    });
  }

  @override
  void dispose() {
    _retorno?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Con movimiento reducido no hay transición; el cambio de asset es directo.
    final reducido = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: context.textos.authLogoSemantica,
      button: true,
      child: TextButton(
        key: const ValueKey('activar-logo'),
        onPressed: _activar,
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: reducido ? 0 : 120),
          child: SvgPicture.asset(
            _explotado
                ? 'assets/logo/logo_eventaflex_explotado.svg'
                : 'assets/logo/logo_eventaflex.svg',
            key: ValueKey(_explotado ? 'logo-explotado' : 'logo-normal'),
            width: 240,
            height: 204,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
