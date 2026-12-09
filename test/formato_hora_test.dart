import 'package:eventaflex/core/utilidades/formato_hora.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hora de llegada con dos puntos automáticos (Hoja de ruta).
void main() {
  test('formatea mientras se escribe', () {
    expect(FormatoHora.formatear('1'), '1');
    expect(FormatoHora.formatear('15'), '15');
    expect(FormatoHora.formatear('153'), '15:3');
    expect(FormatoHora.formatear('1530'), '15:30');
    expect(FormatoHora.formatear('15:30'), '15:30');
    expect(FormatoHora.formatear('15305'), '15:30');
    expect(FormatoHora.formatear('a1b5:3x0'), '15:30');
  });

  test('el formateador deja el cursor al final', () {
    final v = const FormatoHora().formatEditUpdate(
      const TextEditingValue(text: '153'),
      const TextEditingValue(text: '1530'),
    );
    expect((v.text, v.selection.baseOffset), ('15:30', 5));
  });

  test('lee y arma HH:mm', () {
    expect(FormatoHora.de(9, 5), '09:05');
    expect(FormatoHora.leer('17:00'), (17, 0));
    expect(FormatoHora.leer('9:30'), (9, 30));
    expect(FormatoHora.leer('24:00'), isNull);
    expect(FormatoHora.leer('15'), isNull);
  });
}
