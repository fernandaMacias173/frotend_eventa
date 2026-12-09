import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modelos/cliente.dart';
import 'catalogo_repositorio.dart' show ResultadoEscritura, esperarEscritura;

/// CRUD de clientes del negocio autenticado (`Negocios/{uid}/Clientes`).
abstract class ClientesRepositorio {
  Stream<List<Cliente>> observar();
  Future<ResultadoEscritura> crear(Cliente cliente);
  Future<ResultadoEscritura> actualizar(Cliente cliente);
  Future<ResultadoEscritura> eliminar(String id);
  String nuevoId();
}

class ClientesRepositorioFirebase implements ClientesRepositorio {
  ClientesRepositorioFirebase({FirebaseAuth? auth, FirebaseFirestore? firestore})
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
    return _firestore.collection('Negocios').doc(uid).collection('Clientes');
  }

  @override
  Stream<List<Cliente>> observar() => _coleccion.snapshots().map(
    (c) => c.docs.map((d) => Cliente.desdeMapa(d.id, d.data())).toList(),
  );

  @override
  String nuevoId() => _coleccion.doc().id;

  @override
  Future<ResultadoEscritura> crear(Cliente cliente) => esperarEscritura(
    _coleccion.doc(cliente.id).set({
      ...cliente.camposEditables(),
      // Cliente nuevo: sin eventos confirmados todavía (DERCAS 10), salvo
      // que el dueño lo marque VIP a mano (v2.24).
      'categoria': cliente.esVipManual ? 'vip' : 'nuevo',
      'totalEventos': 0,
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<ResultadoEscritura> actualizar(Cliente cliente) => esperarEscritura(
    _coleccion.doc(cliente.id).update({
      ...cliente.camposEditables(),
      // Sin GPS: quita las coordenadas anteriores (F12, opcionales).
      if (cliente.gps == null) ...{'latitud': FieldValue.delete(), 'longitud': FieldValue.delete()},
      // Desmarcado: vuelve a la clasificación automática (v2.24).
      if (!cliente.esVipManual) 'esVipManual': FieldValue.delete(),
      'categoria': cliente.categoria,
      'actualizadoEn': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<ResultadoEscritura> eliminar(String id) =>
      esperarEscritura(_coleccion.doc(id).delete());
}

final proveedorClientesRepositorio = Provider<ClientesRepositorio>(
  (ref) => ClientesRepositorioFirebase(),
);
