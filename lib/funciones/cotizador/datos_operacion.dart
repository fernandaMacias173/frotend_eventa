import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilidades/errores.dart';
import '../../datos/modelos/cliente.dart';
import '../../datos/modelos/evento.dart';
import '../../datos/modelos/item_inventario.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/catalogo_repositorio.dart';
import '../../datos/repositorios/clientes_repositorio.dart';
import '../../datos/repositorios/eventos_repositorio.dart';
import '../../datos/repositorios/perfil_repositorio.dart';
import '../../logica/clientes.dart';
import '../../logica/cotizacion.dart';
import '../perfil/widgets/estado_perfil.dart';

/// Datos del negocio que comparten Dashboard, Agenda y Cotizador.
class DatosOperacion {
  const DatosOperacion({
    required this.negocio,
    required this.eventos,
    required this.clientes,
    required this.items,
  });
  final Negocio negocio;
  final List<Evento> eventos;
  final List<Cliente> clientes;
  final List<ItemInventario> items;

  Map<String, int> get stockTotales => {
    for (final i in items)
      if (i.control == 'stock') i.id: i.stockTotal ?? 0,
  };

  Cliente? cliente(String id) {
    for (final c in clientes) {
      if (c.id == id) return c;
    }
    return null;
  }

  String categoriaDe(Cliente c, [int delta = 0]) => ReglasClientes.categoria(
    totalEventos: c.totalEventos + delta,
    umbralRecurrente: negocio.umbralRecurrente,
    umbralVip: negocio.umbralVip,
    esVipManual: c.esVipManual,
  );

  /// Ajuste del cliente al pasar el evento a [nuevo] (null si no cambia o
  /// el cliente ya no existe).
  AjusteCliente? ajuste(Evento evento, String nuevo) {
    final delta = EstadosEvento.deltaCliente(evento.estado, nuevo);
    final c = cliente(evento.clienteId);
    if (delta == 0 || c == null) return null;
    return AjusteCliente(delta: delta, categoria: categoriaDe(c, delta));
  }

  ResultadoCapacidad capacidad({
    required String fechaClave,
    required List<LineaCotizacion> lineas,
    String? excluirId,
  }) => Capacidad.validar(
    fechaClave: fechaClave,
    lineas: lineas,
    eventos: eventos.map((e) => e.ocupacion),
    stockTotales: stockTotales,
    limiteProduccionDiario: negocio.limiteProduccionDiario,
    excluirId: excluirId,
  );
}

extension StockLibre on DatosOperacion {
  /// Unidades libres por ítem ese día (insignia de stock, v2.18).
  Map<String, int> libres(String fechaClave, {String? excluirId}) => Capacidad.libres(
        fechaClave: fechaClave,
        eventos: eventos.map((e) => e.ocupacion),
        stockTotales: stockTotales,
        excluirId: excluirId,
      );
}

/// Texto de alerta de capacidad, o null si hay cupo (DERCAS 14).
String? alertaCapacidad(ResultadoCapacidad r) {
  final partes = <String>[
    if (r.superaProduccion)
      'Límite de producción alcanzado: ya hay ${r.pedidosProduccion} de '
          '${r.limiteProduccion} pedidos ese día.',
    for (final f in r.faltantesStock.entries)
      'Stock insuficiente de "${f.key}": quedan ${f.value} disponibles ese día.',
  ];
  return partes.isEmpty ? null : partes.join('\n');
}

/// Escucha perfil, eventos, clientes y catálogo, y construye con los cuatro.
class ConDatos extends ConsumerStatefulWidget {
  const ConDatos({super.key, required this.builder});
  final Widget Function(BuildContext context, DatosOperacion datos) builder;

  @override
  ConsumerState<ConDatos> createState() => _ConDatosState();
}

class _ConDatosState extends ConsumerState<ConDatos> {
  final _subs = <StreamSubscription<Object?>>[];
  Negocio? _negocio;
  List<Evento>? _eventos;
  List<Cliente>? _clientes;
  List<ItemInventario>? _items;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _suscribir();
  }

  void _suscribir() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _error = null;
    void fallo(Object e) => mounted ? setState(() => _error = e) : null;
    _subs.addAll([
      ref.read(proveedorPerfilRepositorio).observar().listen(
        (v) => setState(() => _negocio = v),
        onError: fallo,
      ),
      ref.read(proveedorEventosRepositorio).observar().listen(
        (v) => setState(() => _eventos = v),
        onError: fallo,
      ),
      ref.read(proveedorClientesRepositorio).observar().listen(
        (v) => setState(() => _clientes = v),
        onError: fallo,
      ),
      ref.read(proveedorCatalogoRepositorio).observar().listen(
        (v) => setState(() => _items = v),
        onError: fallo,
      ),
    ]);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return EstadoPerfil(
        mensaje: ErroresApp.mensajeFirebase(_error!),
        reintentar: () => setState(_suscribir),
      );
    }
    final negocio = _negocio;
    if (negocio == null || _eventos == null || _clientes == null || _items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return widget.builder(
      context,
      DatosOperacion(
        negocio: negocio,
        eventos: _eventos!,
        clientes: _clientes!,
        items: _items!,
      ),
    );
  }
}
