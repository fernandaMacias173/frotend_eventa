// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/textos_app.dart';
import '../../../core/constantes/constantes.dart';
import '../../../core/tema/colores.dart';

/// Contenedor Mobile First del acceso: cabecera Azul noche con el logo en un
/// medallón blanco (el logo oficial no se recolorea) y la tarjeta del
/// formulario montada sobre el borde curvo de la cabecera.
class MarcoAutenticacion extends StatefulWidget {
  const MarcoAutenticacion({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.child,
  });

  final String titulo;
  final String descripcion;
  final Widget child;

  @override
  State<MarcoAutenticacion> createState() => _MarcoAutenticacionState();
}

class _MarcoAutenticacionState extends State<MarcoAutenticacion>
    with SingleTickerProviderStateMixin {
  // Una sola entrada orquestada al abrir la pantalla; no se repite al cambiar
  // entre inicio, registro y recuperación.
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _curva = CurvedAnimation(
    parent: _entrada,
    curve: Curves.easeOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrada.isDismissed) {
      // Respeta "reducir movimiento" del sistema.
      if (MediaQuery.of(context).disableAnimations) {
        _entrada.value = 1;
      } else {
        _entrada.forward();
      }
    }
  }

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, limites) {
          final angosta = limites.maxWidth < 400;
          final margen = limites.maxWidth < 600 ? 16.0 : 40.0;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Stack(
              children: [
                const _Cabecera(),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(margen, 0, margen, 32),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 24),
                            const _Marca(),
                            const SizedBox(height: 28),
                            AnimatedBuilder(
                              animation: _curva,
                              builder: (context, hijo) => Opacity(
                                opacity: _curva.value,
                                child: Transform.translate(
                                  offset: Offset(0, 24 * (1 - _curva.value)),
                                  child: hijo,
                                ),
                              ),
                              child: _Tarjeta(
                                relleno: angosta ? 20 : 28,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        widget.titulo,
                                        style: texto.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      widget.descripcion,
                                      style: texto.bodyLarge,
                                    ),
                                    const SizedBox(height: 28),
                                    widget.child,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Pie discreto de autoría (v2.16).
                            Text(
                              InfoApp.pieAcceso,
                              key: const ValueKey('pie-autoria'),
                              textAlign: TextAlign.center,
                              style: texto.bodySmall?.copyWith(
                                color: ColoresEventa.primario.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Banda Azul noche con borde inferior curvo detrás del logo y la tarjeta.
class _Cabecera extends StatelessWidget {
  const _Cabecera();

  @override
  Widget build(BuildContext context) {
    final alto = 300 + MediaQuery.of(context).padding.top;
    return SizedBox(
      height: alto,
      width: double.infinity,
      child: const DecoratedBox(
        decoration: BoxDecoration(
          color: ColoresEventa.primario,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
        ),
      ),
    );
  }
}

/// Logo oficial dentro de un medallón blanco y la promesa del producto.
class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ColoresEventa.superficie,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: ColoresEventa.secundario, width: 3),
          ),
          child: SvgPicture.asset(
            'assets/logo/logo_eventaflex.svg',
            width: 112,
            height: 96,
            semanticsLabel: 'EventaFlex',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.textos.authLema,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: ColoresEventa.superficie,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.relleno, required this.child});

  final double relleno;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColoresEventa.superficie,
      elevation: 6,
      shadowColor: ColoresEventa.primario.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(28),
      child: Padding(padding: EdgeInsets.all(relleno), child: child),
    );
  }
}
