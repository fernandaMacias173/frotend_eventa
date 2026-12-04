import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Puente Clientes → Cotizador (Módulo 4): cliente preseleccionado para la
/// próxima cotización. Solo guarda id y nombre; no escribe en Firestore.
class ClienteCotizacion {
  const ClienteCotizacion({required this.id, required this.nombre});
  final String id;
  final String nombre;
}

class CotizacionPendiente extends Notifier<ClienteCotizacion?> {
  @override
  ClienteCotizacion? build() => null;

  void preseleccionar(ClienteCotizacion cliente) => state = cliente;
  void limpiar() => state = null;
}

final proveedorCotizacionPendiente =
    NotifierProvider<CotizacionPendiente, ClienteCotizacion?>(
      CotizacionPendiente.new,
    );
