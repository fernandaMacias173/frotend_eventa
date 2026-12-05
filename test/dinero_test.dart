import 'package:eventaflex/core/utilidades/dinero.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Dinero.formatear (DERCAS 22.2: coma decimal)', () {
    test('formatea centavos con coma decimal', () {
      expect(Dinero.formatear(2550), r'$25,50');
      expect(Dinero.formatear(0), r'$0,00');
      expect(Dinero.formatear(5), r'$0,05');
      expect(Dinero.formatear(99), r'$0,99');
      expect(Dinero.formatear(100), r'$1,00');
    });

    test('separa miles con punto', () {
      expect(Dinero.formatear(99999), r'$999,99');
      expect(Dinero.formatear(100000), r'$1.000,00');
      expect(Dinero.formatear(123456), r'$1.234,56');
      expect(Dinero.formatear(123456789), r'$1.234.567,89');
    });

    test('aCentavos: formato Ecuador a centavos enteros, sin double', () {
      expect(Dinero.aCentavos('25'), 2500);
      expect(Dinero.aCentavos('25,5'), 2550);
      expect(Dinero.aCentavos('25,50'), 2550);
      expect(Dinero.aCentavos('0,05'), 5);
      expect(Dinero.aCentavos('1.234,56'), 123456);
      expect(Dinero.aCentavos(r'$ 1.234.567,89'), 123456789);
      expect(Dinero.aCentavos('1234,56'), 123456);
      for (final malo in ['', 'abc', '-5', '25,555', '1.23,45', '25.50', ',5', '1,2,3']) {
        expect(Dinero.aCentavos(malo), isNull, reason: malo);
      }
      expect(Dinero.aTextoEditable(123456), '1.234,56');
      expect(Dinero.aCentavos(Dinero.aTextoEditable(98765)), 98765);
    });

    test('maneja negativos (ajustes de pagos, RN-06)', () {
      expect(Dinero.formatear(-2550), r'-$25,50');
      expect(Dinero.formatear(-123456), r'-$1.234,56');
    });
  });
}
