// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constantes/constantes.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/medidas.dart';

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
      appBar: AppBar(title: const Text('Acerca de EventaFlex')),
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
                      'Cotiza, agenda y cobra tus eventos en un solo lugar.',
                      style: textos.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const Divider(height: Medidas.espacioL * 2),
                    fila('Versión', InfoApp.version, 'acerca-version'),
                    fila('Autoría', InfoApp.autora, 'acerca-autora'),
                    fila('Año', '${InfoApp.anio}', 'acerca-anio'),
                    const Divider(height: Medidas.espacioL * 2),
                    Text(InfoApp.derechos, key: const ValueKey('acerca-derechos'), style: textos.bodySmall, textAlign: TextAlign.center),
                    const SizedBox(height: Medidas.espacioS),
                    Text(
                      'Montserrat se distribuye con licencia SIL Open Font License. '
                      'Las librerías de código abierto conservan sus propias licencias.',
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
                          applicationLegalese: InfoApp.derechos,
                        ),
                        child: const Text('Ver licencias de terceros'),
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
