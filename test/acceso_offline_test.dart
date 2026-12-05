import 'package:eventaflex/logica/acceso_offline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('accesoPermitidoDesdeCache (DERCAS 16)', () {
    test('caché con último estado activo habilita el acceso', () {
      expect(accesoPermitidoDesdeCache(desdeCache: true, estado: 'activo'), isTrue);
    });

    test('caché suspendida, vacía o desconocida no habilita el acceso', () {
      expect(accesoPermitidoDesdeCache(desdeCache: true, estado: 'suspendido'), isFalse);
      expect(accesoPermitidoDesdeCache(desdeCache: true, estado: null), isFalse);
      expect(accesoPermitidoDesdeCache(desdeCache: true, estado: ''), isFalse);
    });

    test('datos del servidor siempre se entregan (para bloquear si suspendido)', () {
      expect(accesoPermitidoDesdeCache(desdeCache: false, estado: 'suspendido'), isTrue);
      expect(accesoPermitidoDesdeCache(desdeCache: false, estado: null), isTrue);
    });
  });
}
