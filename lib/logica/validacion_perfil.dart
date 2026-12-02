/// Datos editables del perfil; no contienen identidad ni campos protegidos.
class CambiosPerfil {
  CambiosPerfil({
    required this.nombre,
    required this.telefono,
    required List<String> clausulas,
    required this.limiteProduccionDiario,
  }) : clausulas = List.unmodifiable(clausulas);

  final String nombre;
  final String telefono;
  final List<String> clausulas;
  final int limiteProduccionDiario;

  bool get valido =>
      nombre.trim().isNotEmpty &&
      telefono.trim().isNotEmpty &&
      limiteProduccionDiario >= 0 &&
      clausulas.every((texto) => texto.trim().isNotEmpty);
}

class ValidacionPerfil {
  ValidacionPerfil._();

  static String? obligatorio(String? valor) =>
      (valor ?? '').trim().isEmpty ? 'Completa este campo.' : null;

  static String? limite(String? valor) {
    final texto = (valor ?? '').trim();
    final numero = int.tryParse(texto);
    return !RegExp(r'^\d+$').hasMatch(texto) || numero == null || numero < 0
        ? 'Escribe un número entero mayor o igual a 0.'
        : null;
  }
}
