import 'dart:async';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart' show Text, Widget;

import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';

import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';

import 'clientes_falso.dart';

/// Registra los PDF generados en lugar de abrir el menú del sistema.
class SalidaPdfFalsa extends SalidaPdf {
  final generados = <(String, Uint8List, bool)>[];

  @override
  Future<Uint8List?> logo(String url) async => null;

  @override
  Future<Uint8List?> foto(String url) async => null;

  @override
  Widget vista(Uint8List bytes) => Text('Vista previa (${bytes.length} bytes)');

  @override
  Future<void> compartir(Uint8List bytes, String nombre) async => generados.add((nombre, bytes, true));

  @override
  Future<void> previsualizar(Uint8List bytes, String nombre) async => generados.add((nombre, bytes, false));

  /// Archivos de la Maqueta compartidos: (nombre, bytes, tipo, texto).
  final archivos = <(String, Uint8List, String, String)>[];

  @override
  Future<void> compartirArchivo(Uint8List bytes, String nombre, String tipo, String texto) async =>
      archivos.add((nombre, bytes, tipo, texto));
}

/// Doble en memoria de eventos; si recibe [clientes], aplica el ajuste de
/// `totalEventos` como lo haría el lote de Firestore.
class EventosFalso implements EventosRepositorio {
  EventosFalso([List<Evento>? iniciales, this.clientes]) : eventos = [...?iniciales];

  final List<Evento> eventos;
  final ClientesFalso? clientes;
  final ajustes = <AjusteCliente>[];
  final _cambios = StreamController<List<Evento>>.broadcast();
  var _contador = 0;

  void _emitir() => _cambios.add(List.of(eventos));

  @override
  Stream<List<Evento>> observar() async* {
    yield List.of(eventos);
    yield* _cambios.stream;
  }

  @override
  String nuevoId() => 'e${_contador++}';

  @override
  Future<ResultadoEscritura> crear(Evento evento) async {
    eventos.add(evento);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> actualizar(Evento evento) async {
    eventos[eventos.indexWhere((e) => e.id == evento.id)] = evento;
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> cambiar(Evento evento, {AjusteCliente? ajuste}) async {
    if (ajuste != null) {
      ajustes.add(ajuste);
      final repo = clientes;
      if (repo != null) {
        final i = repo.clientes.indexWhere((c) => c.id == evento.clienteId);
        if (i >= 0) {
          final c = repo.clientes[i];
          await repo.actualizar(c.conEventos(c.totalEventos + ajuste.delta, ajuste.categoria));
        }
      }
    }
    return actualizar(evento);
  }
}
