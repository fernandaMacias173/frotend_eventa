// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Son controles de vista previa, no una aceptacion legal persistida.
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

  void _verProvisional(BuildContext context, String titulo) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: const SingleChildScrollView(
          child: Text(
            'Texto legal provisional. Pendiente de redacción o '
            'validación por el responsable del proyecto. Esta vista previa '
            'no registra una aceptación legal.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Textos legales provisionales · Pendientes de validación. '
          'Las casillas solo permiten revisar el formulario.',
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          key: const ValueKey('terminos'),
          value: terminos,
          onChanged: (v) => onTerminos(v ?? false),
          title: const Text('Acepto los Términos y Condiciones (provisional).'),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        TextButton(
          onPressed: () => _verProvisional(context, 'Términos y Condiciones'),
          child: const Text('Ver Términos y Condiciones'),
        ),
        CheckboxListTile(
          key: const ValueKey('privacidad'),
          value: privacidad,
          onChanged: (v) => onPrivacidad(v ?? false),
          title: const Text(
            'Acepto las Políticas de Privacidad (provisional).',
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        TextButton(
          onPressed: () => _verProvisional(context, 'Políticas de Privacidad'),
          child: const Text('Ver Políticas de Privacidad'),
        ),
        CheckboxListTile(
          key: const ValueKey('responsable'),
          value: responsable,
          onChanged: (v) => onResponsable(v ?? false),
          title: const Text(
            'Acepto ser el Responsable del tratamiento de los '
            'datos de mis clientes (texto provisional).',
          ),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),
        const Text(
          'Marca las tres casillas para habilitar la validación del registro.',
        ),
      ],
    );
  }
}
