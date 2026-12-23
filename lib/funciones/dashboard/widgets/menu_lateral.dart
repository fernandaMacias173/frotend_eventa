// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/escritorio.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/textos_app.dart';
import '../../../core/tema/medidas.dart';
import 'barra_destinos.dart';
import 'textos_dashboard.dart';

/// Opción de la cuenta en el menú lateral; [valor] es el mismo del menú de
/// perfil del teléfono, así las dos vistas abren las mismas pantallas.
typedef OpcionCuenta = ({String valor, String etiqueta, IconData icono});

/// Menú lateral fijo de la App Web en pantallas anchas (DERCAS 5.1, etapa 6):
/// las 5 secciones arriba y las opciones de la cuenta abajo. Mismos nombres,
/// íconos y colores que la barra inferior del teléfono (19.2 y 19.3).
class MenuLateral extends StatelessWidget {
  const MenuLateral({
    super.key,
    required this.indice,
    required this.perfilAbierto,
    required this.seleccionar,
    required this.opciones,
    required this.alElegirOpcion,
    this.habilitado = true,
  });

  /// Sección activa; no se resalta mientras el Perfil está abierto.
  final int indice;
  final bool perfilAbierto;
  final ValueChanged<int> seleccionar;
  final List<OpcionCuenta> opciones;
  final ValueChanged<String> alElegirOpcion;

  /// Falso mientras se cierra la sesión.
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Container(
      width: Escritorio.anchoMenu,
      decoration: BoxDecoration(
        color: context.colorTarjeta,
        border: Border(right: BorderSide(color: context.colorBorde)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Medidas.espacioL, Medidas.espacioL, Medidas.espacioL, Medidas.espacioM),
            child: Row(children: [
              // El logo se usa tal cual: en modo oscuro va sobre una placa blanca.
              Container(
                padding: EdgeInsets.all(context.modoOscuro ? 4 : 0),
                decoration: BoxDecoration(
                  color: context.modoOscuro ? ColoresEventa.superficie : null,
                  borderRadius: BorderRadius.circular(Medidas.radioControl),
                ),
                child: SvgPicture.asset('assets/logo/logo_eventaflex.svg', width: 40, height: 40, semanticsLabel: 'EventaFlex'),
              ),
              const SizedBox(width: Medidas.espacioS + Medidas.espacioXs),
              Flexible(
                child: Text(
                  'EventaFlex',
                  overflow: TextOverflow.ellipsis,
                  style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.colorTexto),
                ),
              ),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: Medidas.espacioM - Medidas.espacioXs),
              children: [
                for (final (i, titulo) in titulosDestinos(context.textos).indexed)
                  _Entrada(
                    clave: ValueKey('lateral-$i'),
                    icono: !perfilAbierto && i == indice ? iconosDestinosActivos[i] : iconosDestinos[i],
                    etiqueta: titulo,
                    activa: !perfilAbierto && i == indice,
                    alTocar: habilitado ? () => seleccionar(i) : null,
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Medidas.espacioS + Medidas.espacioXs, Medidas.espacioL, 0, Medidas.espacioS),
                  child: Text(context.textos.menuTuCuenta, style: textos.labelMedium?.copyWith(color: context.colorTexto.withValues(alpha: .7))),
                ),
                for (final o in opciones)
                  _Entrada(
                    clave: ValueKey('lateral-${o.valor}'),
                    icono: o.icono,
                    etiqueta: o.etiqueta,
                    activa: o.valor == 'perfil' && perfilAbierto,
                    alTocar: habilitado ? () => alElegirOpcion(o.valor) : null,
                  ),
                const SizedBox(height: Medidas.espacioM),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Entrada extends StatelessWidget {
  const _Entrada({required this.clave, required this.icono, required this.etiqueta, required this.activa, required this.alTocar});

  final Key clave;
  final IconData icono;
  final String etiqueta;
  final bool activa;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    // Activa: píldora Lila suave con texto Azul noche (regla de legibilidad 19.3).
    final color = activa ? ColoresEventa.primario : context.colorTexto;
    return Padding(
      padding: const EdgeInsets.only(bottom: Medidas.espacioXs),
      child: Semantics(
        selected: activa,
        button: true,
        child: Material(
          type: activa ? MaterialType.canvas : MaterialType.transparency,
          color: activa ? ColoresEventa.secundario : null,
          borderRadius: BorderRadius.circular(Medidas.radioControl),
          child: InkWell(
            key: clave,
            borderRadius: BorderRadius.circular(Medidas.radioControl),
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Medidas.espacioS + Medidas.espacioXs, vertical: Medidas.espacioS + 2),
              child: Row(children: [
                Icon(icono, size: 22, color: color),
                const SizedBox(width: Medidas.espacioS + Medidas.espacioXs),
                Expanded(
                  child: Text(
                    etiqueta,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: color,
                          fontWeight: activa ? FontWeight.w700 : FontWeight.w500,
                        ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
