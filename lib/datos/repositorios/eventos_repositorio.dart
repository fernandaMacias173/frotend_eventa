import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logica/cotizacion.dart';
import '../modelos/evento.dart';
import 'catalogo_repositorio.dart' show ResultadoEscritura, esperarEscritura;

/// Ajuste del cliente al cambiar de estado (DERCAS 10): `totalEventos` sube o
/// baja y `categoria` se recalcula con los umbrales del perfil.
class AjusteCliente {
  const AjusteCliente({required this.delta, required this.categoria});
  final int delta;
  final String categoria;
}

/// Cotizaciones/eventos del negocio autenticado (`Negocios/{uid}/Eventos`).
abstract class EventosRepositorio {
  Stream<List<Evento>> observar();
  String nuevoId();
  Future<ResultadoEscritura> crear(Evento evento);
  Future<ResultadoEscritura> actualizar(Evento evento);

  /// Cambia estado y/o pagos y, si aplica, ajusta al cliente en el mismo lote.
  Future<ResultadoEscritura> cambiar(Evento evento, {AjusteCliente? ajuste});
}

class EventosRepositorioFirebase implements EventosRepositorio {
  EventosRepositorioFirebase({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _authInyectado = auth,
      _firestoreInyectado = firestore;

  final FirebaseAuth? _authInyectado;
  final FirebaseFirestore? _firestoreInyectado;
  FirebaseAuth get _auth => _authInyectado ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreInyectado ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _negocio {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw FirebaseAuthException(code: 'user-token-expired');
    return _firestore.collection('Negocios').doc(uid);
  }

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _negocio.collection('Eventos');

  @override
  Stream<List<Evento>> observar() => _coleccion.snapshots().map(
    (c) => c.docs.map((d) => Evento.desdeMapa(d.id, d.data())).toList(),
  );

  @override
  String nuevoId() => _coleccion.doc().id;

  @override
  Future<ResultadoEscritura> crear(Evento evento) => esperarEscritura(
    _coleccion.doc(evento.id).set({
      ...evento.aMapa(),
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<ResultadoEscritura> actualizar(Evento evento) => esperarEscritura(
    _coleccion.doc(evento.id).update({
      ...evento.aMapa(),
      // Sin GPS: quita las coordenadas anteriores (F12, opcionales).
      if (evento.gps == null) ...{'latitud': FieldValue.delete(), 'longitud': FieldValue.delete()},
      // Sin envío: quita los campos de un envío anterior (v2.23, opcionales).
      if (!evento.envio.definido) for (final c in Envio.campos) c: FieldValue.delete(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<ResultadoEscritura> cambiar(Evento evento, {AjusteCliente? ajuste}) {
    final lote = _firestore.batch();
    lote.update(_coleccion.doc(evento.id), {
      'estado': evento.estado,
      'pagos': evento.pagos.map((p) => p.aMapa()).toList(),
      'totalPagadoCentavos': evento.totalPagadoCentavos,
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    if (ajuste != null && ajuste.delta != 0 && evento.clienteId.isNotEmpty) {
      lote.update(_negocio.collection('Clientes').doc(evento.clienteId), {
        'totalEventos': FieldValue.increment(ajuste.delta),
        'categoria': ajuste.categoria,
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
    }
    return esperarEscritura(lote.commit());
  }
}

final proveedorEventosRepositorio = Provider<EventosRepositorio>(
  (ref) => EventosRepositorioFirebase(),
);

/// Atajo para no importar la lógica en las pantallas que solo cambian estado.
String estadoTrasPagos(Evento e, int pagado) => EstadosEvento.porPagos(
  actual: e.estado,
  totalCentavos: e.totalCentavos,
  pagadoCentavos: pagado,
);
