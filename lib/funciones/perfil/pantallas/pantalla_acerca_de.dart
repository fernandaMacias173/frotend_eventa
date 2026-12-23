// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constantes/constantes.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/textos_app.dart';

/// Perfil > Acerca de EventaFlex (v2.16): versión, autoría y derechos.
class PantallaAcercaDe extends StatelessWidget {
  const PantallaAcercaDe({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    Widget fila(String etiqueta, String valor, String clave) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Medidas.espacioXs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 96, child: Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.w600))),
              Expanded(child: Text(valor, key: ValueKey(clave))),
            ],
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(context.textos.menuAcercaDe)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Medidas.espacioM),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              key: const ValueKey('tarjeta-acerca-de'),
              child: Padding(
                padding: const EdgeInsets.all(Medidas.espacioL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo oficial tal cual, sobre una placa blanca (también en modo oscuro).
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ColoresEventa.superficie,
                          borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
                        ),
                        child: SvgPicture.asset('assets/logo/logo_eventaflex.svg', width: 112, height: 96, semanticsLabel: 'EventaFlex'),
                      ),
                    ),
                    const SizedBox(height: Medidas.espacioM),
                    Text(ConstantesApp.nombreApp, style: textos.headlineSmall, textAlign: TextAlign.center),
                    const SizedBox(height: Medidas.espacioXs),
                    Text(
                      context.textos.acercaLema,
                      style: textos.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const Divider(height: Medidas.espacioL * 2),
                    fila(context.textos.acercaVersion, InfoApp.version, 'acerca-version'),
                    fila(context.textos.acercaAutoria, InfoApp.autora, 'acerca-autora'),
                    fila(context.textos.acercaAnio, '${InfoApp.anio}', 'acerca-anio'),
                    const Divider(height: Medidas.espacioL * 2),
                    Text(context.textos.acercaDerechos('${InfoApp.anio}'), key: const ValueKey('acerca-derechos'), style: textos.bodySmall, textAlign: TextAlign.center),
                    const SizedBox(height: Medidas.espacioS),
                    Text(
                      context.textos.acercaLicencias,
                      style: textos.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Medidas.espacioS),
                    Center(
                      child: TextButton(
                        key: const ValueKey('acerca-licencias'),
                        onPressed: () => showLicensePage(
                          context: context,
                          applicationName: ConstantesApp.nombreApp,
                          applicationVersion: InfoApp.version,
                          applicationLegalese: context.textos.acercaDerechos('${InfoApp.anio}'),
                        ),
                        child: Text(context.textos.acercaVerLicencias),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
