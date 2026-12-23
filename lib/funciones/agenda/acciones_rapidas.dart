// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilidades/dinero.dart';
import '../../datos/modelos/evento.dart';
import '../../datos/servicios/operacion_local.dart';
import '../../logica/agenda_operativa.dart';
import '../../logica/cotizacion.dart';
import '../clientes_finanzas/pantallas/pantalla_clientes.dart'
    show proveedorAbrirEnlace;
import '../cotizador/acciones_evento.dart';
import '../cotizador/widgets/selector_metodo_pago.dart';
import '../cotizador/datos_operacion.dart';
import 'pantallas/pantalla_hoja_ruta.dart';
import '../../core/textos_app.dart';
import '../dashboard/widgets/textos_dashboard.dart';
import 'mensajes_cliente.dart';

/// Acciones de un toque sobre un evento (DERCAS v2.17): cobrar, escribir
/// al cliente por WhatsApp y abrir la hoja de ruta. Las usan la tarjeta de
/// evento, el panel del día, las alertas y "Hoy y mañana".

/// ¿Se puede cobrar? Evento abierto con saldo pendiente.
bool puedeCobrar(Evento e) =>
    !EstadosEvento.cerrado(e.estado) && e.saldoCentavos > 0;

/// WhatsApp del cliente del evento ('' si no lo tiene).
String whatsappDe(DatosOperacion datos, Evento e) =>
    datos.cliente(e.clienteId)?.whatsapp ?? '';

Future<void> abrirHojaRuta(
  BuildContext context,
  DatosOperacion datos,
  Evento e,
) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    builder: (_) => PantallaHojaRuta(
      evento: e,
      telefonoCliente: whatsappDe(datos, e),
      nombreNegocio: datos.negocio.nombre,
    ),
  ),
);

/// Abre WhatsApp con un mensaje prellenado: recordatorio de cobro si hay
/// saldo pendiente (o si [cobro] es true); si no, un saludo. El dueño
/// revisa el texto (y su idioma, DERCAS 19.8) y lo envía él mismo.
/// [mensaje] arma el texto con `textosActuales` en el idioma elegido.
Future<void> escribirWhatsapp(
  BuildContext context,
  WidgetRef ref,
  DatosOperacion datos,
  Evento e, {
  bool? cobro,
  String Function()? mensaje,
}) async {
  final numero = whatsappDe(datos, e);
  final conCobro = cobro ?? puedeCobrar(e);
  if (MensajesWhatsapp.enlace(numero, '') == null) {
    avisar(
      context,
      context.textos.sinWhatsappCliente,
    );
    return;
  }
  final texto = await vistaPreviaMensaje(
    context,
    generar: mensaje ??
        () => conCobro
            ? mensajeCobro(
                textosActuales,
                cliente: e.clienteNombre,
                negocio: datos.negocio.nombre,
                saldoCentavos: e.saldoCentavos,
                fechaClave: e.fechaClave,
              )
            : mensajeSaludo(
                textosActuales,
                cliente: e.clienteNombre,
                negocio: datos.negocio.nombre,
                fechaClave: e.fechaClave,
              ),
  );
  if (texto == null || !context.mounted) return;
  final enlace = MensajesWhatsapp.enlace(numero, texto)!;
  bool ok;
  try {
    ok = await ref.read(proveedorAbrirEnlace)(enlace);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    avisar(context, context.textos.noAbreWhatsapp);
  }
}

enum _OpcionCobro { saldo, abono, whatsapp }

/// "Cobrar": registrar el saldo completo, un abono o recordar el saldo por
/// WhatsApp. Los pagos siguen las reglas de estado de DERCAS 15.
Future<void> cobrarEvento(
  BuildContext context,
  WidgetRef ref,
  DatosOperacion datos,
  Evento e,
) async {
  if (!puedeCobrar(e)) {
    avisar(context, context.textos.sinSaldoPendiente);
    return;
  }
  final opcion = await showModalBottomSheet<_OpcionCobro>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              c.textos.cobrarA(e.clienteNombre, Dinero.formatear(e.saldoCentavos)),
              style: Theme.of(c).textTheme.titleMedium,
            ),
          ),
          ListTile(
            key: const ValueKey('cobro-saldo'),
            leading: const Icon(Icons.verified_outlined),
            title: Text(
              c.textos.registrarSaldoCompleto(Dinero.formatear(e.saldoCentavos)),
            ),
            subtitle: Text(c.textos.pasaAConfirmado),
            onTap: () => Navigator.pop(c, _OpcionCobro.saldo),
          ),
          ListTile(
            key: const ValueKey('cobro-abono'),
            leading: const Icon(Icons.payments_outlined),
            title: Text(c.textos.registrarUnAbono),
            onTap: () => Navigator.pop(c, _OpcionCobro.abono),
          ),
          ListTile(
            key: const ValueKey('cobro-whatsapp'),
            leading: const Icon(Icons.chat_outlined),
            title: Text(c.textos.recordarSaldoWhatsapp),
            subtitle: Text(
              c.textos.whatsappMensajeListo,
            ),
            onTap: () => Navigator.pop(c, _OpcionCobro.whatsapp),
          ),
        ],
      ),
    ),
  );
  if (opcion == null || !context.mounted) return;
  switch (opcion) {
    case _OpcionCobro.saldo:
      await registrarPago(
        context,
        ref,
        datos,
        e,
        e.saldoCentavos,
        nota: 'Saldo',
      );
    case _OpcionCobro.abono:
      final abono = await pedirMontoAbono(context, e.saldoCentavos);
      if (abono != null && context.mounted) {
        await registrarPago(context, ref, datos, e, abono.monto, nota: 'Abono', metodoPago: abono.metodo);
      }
    case _OpcionCobro.whatsapp:
      await escribirWhatsapp(context, ref, datos, e, cobro: true);
  }
}

/// Monto de un abono, validado (> 0), y cómo se pagó (v2.23).
Future<({int monto, String metodo})?> pedirMontoAbono(BuildContext context, int saldo) {
  final campo = TextEditingController();
  String? error;
  var metodo = MetodosPago.efectivo;
  return showDialog<({int monto, String metodo})>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, actualizar) => AlertDialog(
        title: Text(c.textos.registrarAbono),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('monto-abono'),
              controller: campo,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: c.textos.montoEtiqueta,
                prefixText: '\$ ',
                helperText: c.textos.saldoPendienteValor(Dinero.formatear(saldo)),
                errorText: error,
              ),
            ),
            const SizedBox(height: 16),
            SelectorMetodoPago(metodo: metodo, alCambiar: (m) => actualizar(() => metodo = m)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.textos.botonCancelar),
          ),
          TextButton(
            key: const ValueKey('confirmar-abono'),
            onPressed: () {
              final v = Dinero.aCentavos(campo.text);
              if (v == null || v <= 0) {
                actualizar(() => error = c.textos.montoMayorCero);
                return;
              }
              Navigator.pop(c, (monto: v, metodo: metodo));
            },
            child: Text(c.textos.botonRegistrar),
          ),
        ],
      ),
    ),
  );
}

/// Estado del cierre rápido guardado en el teléfono (v2.18), o null si no
/// hay sesión o no se pudo leer.
Future<bool?> leerCierre(WidgetRef ref, String eventoId) async {
  final uid = uidSesion(ref);
  if (uid == null) return null;
  try {
    return (await ref.read(proveedorAlmacenOperacion).leerHoja(uid, eventoId)).cerrado;
  } catch (_) {
    return null;
  }
}

/// "Marcar recogido" / "Marcar cerrado" (v2.18): alterna el cierre local
/// del evento. No cambia su `estado` en Firestore. Devuelve el nuevo
/// estado, o null si no se pudo guardar.
Future<bool?> alternarCierre(BuildContext context, WidgetRef ref, Evento e, String rubro) async {
  final uid = uidSesion(ref);
  if (uid == null) {
    avisar(context, context.textos.cierreSinSesion);
    return null;
  }
  final almacen = ref.read(proveedorAlmacenOperacion);
  try {
    final hoja = await almacen.leerHoja(uid, e.id);
    final nuevo = hoja.copiar(cerradoEn: hoja.cerrado ? '' : DateTime.now().toIso8601String());
    await almacen.guardarHoja(uid, e.id, nuevo);
    if (context.mounted) {
      avisar(
        context,
        nuevo.cerrado
            ? context.textos.cierreHecho(estadoCierre(context.textos, rubro), e.clienteNombre)
            : context.textos.cierreReabierto(e.clienteNombre),
      );
    }
    return nuevo.cerrado;
  } catch (_) {
    if (context.mounted) avisar(context, context.textos.noGuardaTelefono);
    return null;
  }
}
