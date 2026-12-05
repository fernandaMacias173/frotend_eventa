import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modelos/recordatorio.dart';
import 'catalogo_repositorio.dart' show ResultadoEscritura, esperarEscritura;

/// Recordatorios del negocio autenticado (DERCAS 9).
abstract class RecordatoriosRepositorio {
  Stream<List<Recordatorio>> observar();
  String nuevoId();
  Future<ResultadoEscritura> crear(Recordatorio r);
  Future<ResultadoEscritura> completar(String id, bool completado);
  Future<ResultadoEscritura> eliminar(String id);
}

class RecordatoriosRepositorioFirebase implements RecordatoriosRepositorio {
  RecordatoriosRepositorioFirebase({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authInyectado = auth,
        _firestoreInyectado = firestore;

  final FirebaseAuth? _authInyectado;
  final FirebaseFirestore? _firestoreInyectado;
  FirebaseAuth get _auth => _authInyectado ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore => _firestoreInyectado ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _coleccion {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw FirebaseAuthException(code: 'user-token-expired');
    return _firestore.collection('Negocios').doc(uid).collection('Recordatorios');
  }

  @override
  Stream<List<Recordatorio>> observar() => _coleccion.snapshots().map(
        (c) => c.docs.map((d) => Recordatorio.desdeMapa(d.id, d.data())).toList()
          ..sort((a, b) => a.fechaHora.compareTo(b.fechaHora)),
      );

  @override
  String nuevoId() => _coleccion.doc().id;

  @override
  Future<ResultadoEscritura> crear(Recordatorio r) => esperarEscritura(
        _coleccion.doc(r.id).set({
          ...r.aMapa(),
          'creadoEn': FieldValue.serverTimestamp(),
          'actualizadoEn': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<ResultadoEscritura> completar(String id, bool completado) => esperarEscritura(
        _coleccion.doc(id).update({
          'completado': completado,
          'actualizadoEn': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<ResultadoEscritura> eliminar(String id) => esperarEscritura(_coleccion.doc(id).delete());
}

final proveedorRecordatoriosRepositorio = Provider<RecordatoriosRepositorio>(
  (ref) => RecordatoriosRepositorioFirebase(),
);
