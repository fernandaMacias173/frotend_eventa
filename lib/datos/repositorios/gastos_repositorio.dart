import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modelos/gasto.dart';
import 'catalogo_repositorio.dart' show ResultadoEscritura, esperarEscritura;

/// Gastos y ayudantes de cada evento (DERCAS 11). Alta y anulación (v2.35):
/// un gasto mal escrito no se borra ni se edita; se anula con su motivo y, si
/// hace falta, se registra el gasto corregido enlazado.
abstract class GastosRepositorio {
  Stream<List<Gasto>> observar(String eventoId);

  /// Gastos de varios eventos a la vez (Dashboard). Las reglas niegan
  /// consultas collectionGroup, así que se escucha cada evento por separado.
  Stream<Map<String, List<Gasto>>> observarVarios(List<String> eventoIds);

  String nuevoId(String eventoId);
  Future<ResultadoEscritura> crear(String eventoId, Gasto gasto);

  /// Anula [gastoId] con [motivo]. Con [reemplazo], lo crea en la misma
  /// escritura (lote) como gasto corregido: las reglas exigen los dos lados
  /// del enlace (`reemplazadoPor` y `corrigeA`).
  Future<ResultadoEscritura> anular(String eventoId, String gastoId, String motivo, {Gasto? reemplazo});
}

class GastosRepositorioFirebase implements GastosRepositorio {
  GastosRepositorioFirebase({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authInyectado = auth,
        _firestoreInyectado = firestore;

  final FirebaseAuth? _authInyectado;
  final FirebaseFirestore? _firestoreInyectado;
  FirebaseAuth get _auth => _authInyectado ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore => _firestoreInyectado ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _coleccion(String eventoId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw FirebaseAuthException(code: 'user-token-expired');
    return _firestore.collection('Negocios').doc(uid).collection('Eventos').doc(eventoId).collection('Gastos');
  }

  @override
  Stream<List<Gasto>> observar(String eventoId) => _coleccion(eventoId).snapshots().map(
        (c) => c.docs.map((d) => Gasto.desdeMapa(d.id, d.data())).toList()
          ..sort((a, b) => a.fecha.compareTo(b.fecha)),
      );

  @override
  Stream<Map<String, List<Gasto>>> observarVarios(List<String> eventoIds) =>
      combinarGastos(eventoIds, observar);

  @override
  String nuevoId(String eventoId) => _coleccion(eventoId).doc().id;

  @override
  Future<ResultadoEscritura> crear(String eventoId, Gasto gasto) => esperarEscritura(
        _coleccion(eventoId).doc(gasto.id).set({
          ...gasto.aMapa(),
          'creadoEn': FieldValue.serverTimestamp(),
          'actualizadoEn': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<ResultadoEscritura> anular(String eventoId, String gastoId, String motivo, {Gasto? reemplazo}) {
    final coleccion = _coleccion(eventoId);
    final nuevo = reemplazo?.comoCorreccionDe(reemplazo.id, gastoId);
    final lote = _firestore.batch()
      ..update(coleccion.doc(gastoId), {
        'anulado': true,
        // Las reglas exigen la hora del servidor (request.time).
        'anuladoEn': FieldValue.serverTimestamp(),
        'motivoAnulacion': motivo.trim(),
        if (nuevo != null) 'reemplazadoPor': nuevo.id,
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
    if (nuevo != null) {
      lote.set(coleccion.doc(nuevo.id), {
        ...nuevo.aMapa(),
        'creadoEn': FieldValue.serverTimestamp(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
    }
    return esperarEscritura(lote.commit());
  }
}

/// Combina un stream por evento en un mapa id → gastos. Emite cuando todos
/// respondieron al menos una vez y en cada cambio posterior.
Stream<Map<String, List<Gasto>>> combinarGastos(
  List<String> ids,
  Stream<List<Gasto>> Function(String id) observar,
) {
  if (ids.isEmpty) return Stream.value(const {});
  late final StreamController<Map<String, List<Gasto>>> salida;
  final subs = <StreamSubscription<List<Gasto>>>[];
  final valores = <String, List<Gasto>>{};
  salida = StreamController<Map<String, List<Gasto>>>(
    onListen: () {
      for (final id in ids) {
        subs.add(observar(id).listen(
          (g) {
            valores[id] = g;
            if (valores.length == ids.length) salida.add(Map.of(valores));
          },
          onError: salida.addError,
        ));
      }
    },
    onCancel: () async {
      for (final s in subs) {
        await s.cancel();
      }
    },
  );
  return salida.stream;
}

final proveedorGastosRepositorio = Provider<GastosRepositorio>(
  (ref) => GastosRepositorioFirebase(),
);
