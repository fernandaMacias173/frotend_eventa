// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../core/constantes/textos_legales.dart';
import '../../perfil/pantallas/pantalla_documento_legal.dart';

/// Casillas legales del registro (DERCAS 18, v2.19): separadas y desmarcadas
/// por defecto; el registro no avanza sin las tres. La aceptación se guarda con
/// la hora del servidor al crear la cuenta.
class ConsentimientosRegistro extends StatelessWidget {
  const ConsentimientosRegistro({
    super.key,
    required this.terminos,
    required this.privacidad,
    required this.responsable,
    required this.onTerminos,
    required this.onPrivacidad,
    required this.onResponsable,
  });

  final bool terminos;
  final bool privacidad;
  final bool responsable;
  final ValueChanged<bool> onTerminos;
  final ValueChanged<bool> onPrivacidad;
  final ValueChanged<bool> onResponsable;

  void _ver(BuildContext context, DocumentoLegal documento) =>
      PantallaDocumentoLegal.abrir(context, documento);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.textos.authLeeAcepta),
        const SizedBox(height: 8),
        CheckboxListTile(
          key: const ValueKey('terminos'),
          value: terminos,
          onChanged: (v) => onTerminos(v ?? false),
          title: Text(context.textos.authAceptoTerminos),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        TextButton(
          onPressed: () => _ver(context, TextosLegales.terminos),
          child: Text(context.textos.authVerTerminos),
        ),
        CheckboxListTile(
          key: const ValueKey('privacidad'),
          value: privacidad,
          onChanged: (v) => onPrivacidad(v ?? false),
          title: Text(context.textos.authAceptoPrivacidad),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        TextButton(
          onPressed: () => _ver(context, TextosLegales.privacidad),
          child: Text(context.textos.authVerPrivacidad),
        ),
        CheckboxListTile(
          key: const ValueKey('responsable'),
          value: responsable,
          onChanged: (v) => onResponsable(v ?? false),
          title: Text(context.textos.authAceptoResponsable),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),
        Text(context.textos.authMarcaTres),
        // Mientras no haya revisión legal, los documentos se ven en español.
        if (context.textos.legalSoloEspanol.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            context.textos.legalSoloEspanol,
            key: const ValueKey('legal-solo-espanol-registro'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
