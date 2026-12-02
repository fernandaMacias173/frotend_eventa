import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/funciones/perfil/controlador_perfil.dart';
import 'package:eventaflex/logica/validacion_perfil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/perfil_falso.dart';

CambiosPerfil cambios({String nombre = 'Nuevo nombre', int limite = 0}) =>
    CambiosPerfil(
      nombre: nombre,
      telefono: ' 0000000000 ',
      clausulas: [' Primera ', 'Segunda'],
      limiteProduccionDiario: limite,
    );

void main() {
  test(
    'Validación pura: obligatorios, cero válido, solo entero no negativo',
    () {
      expect(ValidacionPerfil.obligatorio('  '), isNotNull);
      expect(ValidacionPerfil.obligatorio('Texto'), isNull);
      for (final valor in ['', '-1', '1.5', 'uno', '1e2', '+1']) {
        expect(ValidacionPerfil.limite(valor), isNotNull);
      }
      for (final valor in ['0', '12', ' 3 ']) {
        expect(ValidacionPerfil.limite(valor), isNull);
      }
      expect(cambios(nombre: '').valido, isFalse);
      expect(cambios(limite: -1).valido, isFalse);
      expect(cambios().valido, isTrue);
    },
  );

  test('Serializador real produce solo cuatro campos más actualizadoEn', () {
    final mapa = camposActualizacionPerfil(cambios());
    expect(mapa.keys.toSet(), {
      'nombre',
      'telefono',
      'clausulas',
      'limiteProduccionDiario',
      'actualizadoEn',
    });
    expect(mapa['nombre'], 'Nuevo nombre');
    expect(mapa['telefono'], '0000000000');
    expect(mapa['clausulas'], ['Primera', 'Segunda']);
    expect(mapa['limiteProduccionDiario'], 0);
    expect(mapa['actualizadoEn'], isA<FieldValue>());
    for (final campo in [
      'estado',
      'logoPath',
      'correo',
      'consentimientos',
      'creadoEn',
      'ultimoAcceso',
      'umbralVip',
    ]) {
      expect(mapa.containsKey(campo), isFalse);
    }
    expect(
      () => camposActualizacionPerfil(cambios(nombre: '')),
      throwsArgumentError,
    );
  });

  test(
    'Contrato: no hay éxito anticipado, error recuperable y datos conservados',
    () async {
      final espera = Completer<void>();
      final repo = PerfilFalso(
        negocio: negocioPrueba(logoPath: 'ruta-que-no-se-modifica'),
        esperaGuardado: espera,
        errorGuardado: FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );
      final controlador = ControladorPerfil(repo);
      addTearDown(controlador.dispose);
      await controlador.cargar();
      final original = controlador.negocio;
      final guardado = controlador.guardar(cambios());
      expect(controlador.guardando, isTrue);
      espera.complete();
      expect(await guardado, isFalse);
      expect(controlador.guardando, isFalse);
      expect(controlador.error, contains('permiso'));
      expect(controlador.negocio, same(original));
      expect(controlador.negocio!.logoPath, 'ruta-que-no-se-modifica');
      repo.errorGuardado = null;
      expect(await controlador.guardar(cambios()), isTrue);
    },
  );

  test('Contrato: inexistente o suspendido no permite guardar', () async {
    for (final negocio in [null, negocioPrueba(estado: 'suspendido')]) {
      final repo = PerfilFalso(negocio: negocio);
      final controlador = ControladorPerfil(repo);
      await controlador.cargar();
      expect(await controlador.guardar(cambios()), isFalse);
      expect(repo.escrituras, 0);
      controlador.dispose();
    }
  });
}
