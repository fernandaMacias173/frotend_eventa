import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilidades/errores.dart';
import '../../datos/modelos/evento.dart';
import '../../datos/repositorios/catalogo_repositorio.dart';
import '../../datos/repositorios/eventos_repositorio.dart';
import '../../logica/cotizacion.dart';
import 'datos_operacion.dart';
import 'widgets/selector_metodo_pago.dart';
import 'proforma_pdf.dart';
import 'pantallas/pantalla_vista_documento.dart';
import '../../core/idioma.dart';
import '../../core/textos_app.dart';
import 'textos_cotizador.dart';
import '../agenda/textos_agenda.dart';

void avisar(BuildContext context, String mensaje) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensaje)));
}

String mensajeEscritura(ResultadoEscritura r, String ok) => r == ResultadoEscritura.pendiente
    ? textosActuales.guardadoDispositivo
    : ok;

/// Genera la proforma y la comparte o previsualiza (DERCAS 13, < 3 s).
Future<void> abrirProforma(
  BuildContext context,
  WidgetRef ref,
  DatosOperacion datos,
  Evento evento, {
  required bool compartir,
}) async {
  final salida = ref.read(proveedorSalidaPdf);
  if (datos.negocio.clausulas.isEmpty) {
    avisar(context, context.textos.sinClausulasGarantia);
  }
  try {
    final logo = await salida.logo(datos.negocio.logoPath);
    // Textos fijos, fechas y dinero en el idioma elegido (DERCAS 19.8).
    Future<Uint8List> generar(String idioma) => IdiomaActual.enDocumento(
          idioma,
          () => ProformaPdf.generar(
            negocio: datos.negocio,
            evento: evento,
            cliente: datos.cliente(evento.clienteId),
            logo: logo,
          ),
        );
    final bytes = await generar(IdiomaActual.codigo);
    final nombre = 'proforma_${evento.clienteNombre.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')}_${evento.fechaClave}.pdf';
    if (compartir) {
      await salida.compartir(bytes, nombre);
    } else if (context.mounted) {
      // Vista previa dentro de la app: ahí se puede cambiar el idioma antes de compartir.
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PantallaVistaDocumento(generar: generar, nombreArchivo: nombre, inicial: bytes),
      ));
    }
  } catch (fallo) {
    if (context.mounted) avisar(context, context.textos.pdfNoGenerado);
  }
}

/// Cambia el estado manualmente (Enviada, Finalizada, Cancelada) y ajusta
/// al cliente si deja de contar o pasa a contar (DERCAS 10 y 15).
Future<void> cambiarEstado(
  BuildContext context,
  WidgetRef ref,
  DatosOperacion datos,
  Evento evento,
  String nuevo,
) async {
  try {
    final r = await ref.read(proveedorEventosRepositorio).cambiar(
      evento.copiar(estado: nuevo),
      ajuste: datos.ajuste(evento, nuevo),
    );
    if (context.mounted) {
      avisar(context, mensajeEscritura(r, context.textos.estadoNuevo(estadoEvento(context.textos, nuevo))));
    }
  } catch (fallo) {
    if (context.mounted) avisar(context, ErroresApp.mensajeFirebase(fallo));
  }
}

/// Registra un pago; el estado cambia solo según lo pagado (DERCAS 15).
/// Si el pago hace que el evento empiece a ocupar agenda, revalida capacidad.
Future<bool> registrarPago(
  BuildContext context,
  WidgetRef ref,
  DatosOperacion datos,
  Evento evento,
  int montoCentavos, {
  String nota = '',
  String? metodoPago,
}) async {
  // Método del pago (v2.23): si no se eligió antes, se pregunta aquí.
  final metodo = metodoPago ?? await pedirMetodoPago(context, montoCentavos);
  if (metodo == null || !context.mounted) return false;
  final pagado = evento.totalPagadoCentavos + montoCentavos;
  final nuevo = estadoTrasPagos(evento, pagado);
  if (EstadosEvento.bloqueaCapacidad(nuevo) && !EstadosEvento.bloqueaCapacidad(evento.estado)) {
    final alerta = alertaCapacidadTraducida(context.textos, datos.capacidad(
      fechaClave: evento.fechaClave,
      lineas: evento.items,
      excluirId: evento.id,
    ));
    if (alerta != null) {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(c.textos.capacidadSuperada),
          content: Text(c.textos.pagoNoRegistradoCapacidad(alerta)),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(c.textos.guiaEntendido))],
        ),
      );
      return false;
    }
  }
  final pago = Pago(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    montoCentavos: montoCentavos,
    fecha: Timestamp.now(),
    nota: nota,
    metodoPago: metodo,
  );
  try {
    final r = await ref.read(proveedorEventosRepositorio).cambiar(
      evento.copiar(estado: nuevo, pagos: [...evento.pagos, pago], totalPagadoCentavos: pagado),
      ajuste: datos.ajuste(evento, nuevo),
    );
    if (context.mounted) {
      avisar(context, mensajeEscritura(r, context.textos.pagoRegistradoEstado(estadoEvento(context.textos, nuevo))));
    }
    return true;
  } catch (fallo) {
    if (context.mounted) avisar(context, ErroresApp.mensajeFirebase(fallo));
    return false;
  }
}
