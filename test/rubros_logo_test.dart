import 'package:eventaflex/logica/logo_negocio.dart';
import 'package:eventaflex/logica/rubros.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Rubros', () {
    test('sugerencias por rubro y "Otro personalizado" al final', () {
      expect(Rubros.opciones.last, Rubros.otro);
      // v2.18: 5 categorías por rubro, cada una con su ícono propio.
      expect(Rubros.categoriasSugeridas('Eventos y Alquiler de Mobiliario'),
          ['Sillas', 'Mesas', 'Mantelería', 'Carpas', 'Combos']);
      expect(Rubros.categoriasSugeridas('Repostería y Postres'),
          ['Tortas', 'Bocadillos', 'Postres', 'Bebidas', 'Combos dulces']);
      expect(Rubros.categoriasSugeridas('Catering y Banquetes'),
          ['Menús', 'Entradas', 'Bebidas', 'Postres', 'Paquetes', 'Combos']);
      expect(Rubros.categoriasSugeridas('Decoración'), ['Temáticas', 'Globos', 'Flores', 'Mobiliario', 'Paquetes', 'Combos']);
      // Otro personalizado: salones y quintas; si suena a comida, repostería.
      expect(Rubros.categoriasSugeridas('Quinta Los Almendros'), ['Salones', 'Estadía', 'Piscina', 'Comida', 'Paquetes', 'Combos']);
      expect(Rubros.categoriasSugeridas(Rubros.otro), Rubros.sugerenciasOtro);
      expect(Rubros.categoriasSugeridas('Bocaditos de Ana'), Rubros.categoriasSugeridas('Repostería y Postres'));
    });

    test('opcionDe: rubro guardado libre se muestra como personalizado', () {
      expect(Rubros.opcionDe(''), isNull);
      expect(Rubros.opcionDe('Decoración'), 'Decoración');
      expect(Rubros.opcionDe('Floristería'), Rubros.otro);
    });

    test('validarRubro: obligatorio y máximo 60 caracteres', () {
      expect(Rubros.validarRubro('  '), isNotNull);
      expect(Rubros.validarRubro('a' * 61), isNotNull);
      expect(Rubros.validarRubro('Floristería'), isNull);
    });

    test('anadir: sin vacías, sin duplicados (mayúsculas) y con límite', () {
      final lista = <String>['Tortas'];
      expect(Rubros.anadir(lista, '  '), isNotNull);
      expect(Rubros.anadir(lista, 'tortas'), 'Esa categoría ya existe.');
      expect(Rubros.anadir(lista, ' Cupcakes '), isNull);
      expect(lista, ['Tortas', 'Cupcakes']);
      final llena = List.generate(Rubros.maxCategorias, (i) => 'C$i');
      expect(Rubros.anadir(llena, 'Otra'), isNotNull);
      expect(Rubros.categoriasValidas(['A', 'a']), isFalse);
      expect(Rubros.categoriasValidas(['A', 'B']), isTrue);
    });
  });

  group('LogoNegocio', () {
    const uid = 'abcDEF123';
    test('acepta secure_url de esta cuenta con archivo del propio uid', () {
      for (final url in [
        'https://res.cloudinary.com/gfbufvrk/image/upload/v1733/eventaflex/logos/${uid}_1733.png',
        'https://res.cloudinary.com/gfbufvrk/image/upload/${uid}_1.jpg',
        'https://res.cloudinary.com/gfbufvrk/image/upload/v2/eventaflex/logos/${uid}_x-y.webp',
      ]) {
        expect(LogoNegocio.urlValida(url, uid), isTrue, reason: url);
      }
    });

    test('rechaza otra cuenta, otro uid, http, consultas y otros formatos', () {
      for (final url in [
        'http://res.cloudinary.com/gfbufvrk/image/upload/v1/${uid}_1.png',
        'https://res.cloudinary.com/otra/image/upload/v1/${uid}_1.png',
        'https://res.cloudinary.com/gfbufvrk/image/upload/v1/otro_1.png',
        'https://res.cloudinary.com/gfbufvrk/image/upload/v1/${uid}_1.png?x=1',
        'https://res.cloudinary.com/gfbufvrk/image/upload/v1/${uid}_1.svg',
        'https://res.cloudinary.com/gfbufvrk/raw/upload/v1/${uid}_1.png',
        'https://evil.com/res.cloudinary.com/gfbufvrk/image/upload/${uid}_1.png',
      ]) {
        expect(LogoNegocio.urlValida(url, uid), isFalse, reason: url);
      }
    });

    test('archivo: formato y límite decimal de 500 000 bytes', () {
      expect(LogoNegocio.validarArchivo(bytes: 500000, nombre: 'a.PNG'), isNull);
      expect(LogoNegocio.validarArchivo(bytes: 500001, nombre: 'a.png'), isNotNull);
      expect(LogoNegocio.validarArchivo(bytes: 10, nombre: 'a.svg'), isNotNull);
      expect(LogoNegocio.validarArchivo(bytes: 10, nombre: 'sin_extension'), isNotNull);
      expect(LogoNegocio.validarArchivo(bytes: 0, nombre: 'a.jpg'), isNotNull);
    });

    test('public_id empieza por el uid', () {
      expect(
        LogoNegocio.publicId(uid, DateTime.fromMillisecondsSinceEpoch(5)),
        '${uid}_5',
      );
    });
  });
}
