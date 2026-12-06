// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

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
        const Text('Lee y acepta los documentos para crear tu cuenta.'),
        const SizedBox(height: 8),
        CheckboxListTile(
          key: const ValueKey('terminos'),
          value: terminos,
          onChanged: (v) => onTerminos(v ?? false),
          title: const Text('Acepto los Términos y Condiciones.'),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        TextButton(
          onPressed: () => _ver(context, TextosLegales.terminos),
          child: const Text('Ver Términos y Condiciones'),
        ),
        CheckboxListTile(
          key: const ValueKey('privacidad'),
          value: privacidad,
          onChanged: (v) => onPrivacidad(v ?? false),
          title: const Text('Acepto la Política de Privacidad.'),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        TextButton(
          onPressed: () => _ver(context, TextosLegales.privacidad),
          child: const Text('Ver Política de Privacidad'),
        ),
        CheckboxListTile(
          key: const ValueKey('responsable'),
          value: responsable,
          onChanged: (v) => onResponsable(v ?? false),
          title: const Text(
            'Acepto ser el Responsable del tratamiento de los '
            'datos de mis clientes (LOPDP).',
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),
        const Text(
          'Marca las tres casillas para continuar con el registro.',
        ),
      ],
    );
  }
}
