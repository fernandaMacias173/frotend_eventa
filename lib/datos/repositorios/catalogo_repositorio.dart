import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modelos/item_inventario.dart';

/// Resultado de una escritura: el SDK la guarda en caché local al instante y
/// la sincroniza con el servidor cuando hay red (DERCAS 16).
enum ResultadoEscritura { sincronizado, pendiente }

/// CRUD del catálogo del negocio autenticado (`Negocios/{uid}/Inventario`).
abstract class CatalogoRepositorio {
  Stream<List<ItemInventario>> observar();
  Future<ResultadoEscritura> crear(ItemInventario item);
  Future<ResultadoEscritura> actualizar(ItemInventario item);
  Future<ResultadoEscritura> cambiarActivo(String id, bool activo);
  Future<ResultadoEscritura> eliminar(String id);

  /// Id nuevo sin escribir todavía (sirve para nombrar la foto antes de guardar).
  String nuevoId();
}

class CatalogoRepositorioFirebase implements CatalogoRepositorio {
  CatalogoRepositorioFirebase({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _authInyectado = auth,
      _firestoreInyectado = firestore;

  final FirebaseAuth? _authInyectado;
  final FirebaseFirestore? _firestoreInyectado;
  FirebaseAuth get _auth => _authInyectado ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreInyectado ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _coleccion {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw FirebaseAuthException(code: 'user-token-expired');
    return _firestore.collection('Negocios').doc(uid).collection('Inventario');
  }

  @override
  Stream<List<ItemInventario>> observar() => _coleccion.snapshots().map(
    (consulta) => consulta.docs
        .map((d) => ItemInventario.desdeMapa(d.id, d.data()))
        .toList(),
  );

  @override
  String nuevoId() => _coleccion.doc().id;

  @override
  Future<ResultadoEscritura> crear(ItemInventario item) => _esperar(
    _coleccion.doc(item.id).set({
      ...item.camposEditables(),
      'descuentosVolumen': item.descuentosVolumen,
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<ResultadoEscritura> actualizar(ItemInventario item) => _esperar(
    _coleccion.doc(item.id).update({
      ...item.camposEditables(),
      // Si deja de ser `stock`, se quita stockTotal (las reglas lo exigen así).
      if (item.control != 'stock') 'stockTotal': FieldValue.delete(),
      // Sin fotos extra (o ya no es Combo): se quita el campo (v2.26).
      if (item.fotosExtra.isEmpty) 'fotosExtra': FieldValue.delete(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<ResultadoEscritura> cambiarActivo(String id, bool activo) => _esperar(
    _coleccion.doc(id).update({
      'activo': activo,
      'actualizadoEn': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<ResultadoEscritura> eliminar(String id) =>
      _esperar(_coleccion.doc(id).delete());

  Future<ResultadoEscritura> _esperar(Future<void> escritura) =>
      esperarEscritura(escritura);
}

/// Sin red, el Future del SDK no termina hasta sincronizar; la escritura ya
/// está en caché local, así que tras unos segundos se informa "pendiente".
/// Un rechazo del servidor (reglas) sí llega como error.
Future<ResultadoEscritura> esperarEscritura(Future<void> escritura) async {
  try {
    await escritura.timeout(const Duration(seconds: 8));
    return ResultadoEscritura.sincronizado;
  } on TimeoutException {
    return ResultadoEscritura.pendiente;
  }
}

final proveedorCatalogoRepositorio = Provider<CatalogoRepositorio>(
  (ref) => CatalogoRepositorioFirebase(),
);
