// Mensajes de WhatsApp prellenados para el cliente en el idioma del
// documento (DERCAS 19.8). En español son idénticos a MensajesWhatsapp, que
// sigue sirviendo a Flexi (solo en español). El dueño revisa el mensaje en
// una vista previa con el selector Español / English antes de abrir WhatsApp.
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/tema/colores_contexto.dart';
import '../../core/tema/medidas.dart';
import '../../core/textos_app.dart';
import '../../core/utilidades/dinero.dart';
import '../../core/utilidades/fechas.dart';
import '../../l10n/textos.dart';
import '../../logica/cotizacion.dart';
import '../cotizador/widgets/selector_idioma_documento.dart';

String _hola(Textos t, String cliente, String negocio) {
  final p = cliente.trim().split(RegExp(r'\s+')).first;
  return t.waHola(p.isEmpty ? '' : ' $p', negocio.trim().isEmpty ? '' : t.waFirma(negocio.trim()));
}

/// "sábado, 19 de diciembre de 2026" o "Saturday, December 19".
String _fecha(String fechaClave) {
  final f = Fechas.conDiaSemana(fechaClave);
  return IdiomaActual.ingles ? f : f.toLowerCase();
}

String mensajeCobro(Textos t, {required String cliente, required String negocio, required int saldoCentavos, required String fechaClave}) =>
    t.waCobro(_hola(t, cliente, negocio), Dinero.formatear(saldoCentavos), _fecha(fechaClave));

String mensajeSaludo(Textos t, {required String cliente, required String negocio, required String fechaClave}) =>
    t.waSaludo(_hola(t, cliente, negocio), _fecha(fechaClave));

String mensajeMovimiento(Textos t, {required String cliente, required String negocio, required bool entrega, required bool hoy}) {
  final h = _hola(t, cliente, negocio);
  return switch ((entrega, hoy)) {
    (true, true) => t.waEntregaHoy(h),
    (true, false) => t.waEntregaManana(h),
    (false, true) => t.waRetiroHoy(h),
    (false, false) => t.waRetiroManana(h),
  };
}

String mensajeCotizacion(
  Textos t, {
  required String cliente,
  required String negocio,
  required String fechaClave,
  required List<LineaCotizacion> lineas,
  required int totalCentavos,
}) {
  final detalle = [
    for (final l in lineas.take(8)) '• ${l.cantidad} ${l.nombre}',
    if (lineas.length > 8) t.waArticulosMas('${lineas.length - 8}'),
  ].join('\n');
  return t.waCotizacionDetallada(_hola(t, cliente, negocio), _fecha(fechaClave), detalle, Dinero.formatear(totalCentavos));
}

/// Vista previa del mensaje con el selector de idioma. [generar] arma el
/// texto con `textosActuales` en el idioma indicado. Devuelve el texto
/// elegido, o null si el dueño cierra sin enviar.
Future<String?> vistaPreviaMensaje(
  BuildContext context, {
  required String Function() generar,
  String? boton,
  String? titulo,
  String? ayuda,
  IconData icono = Icons.chat_outlined,
  Key claveTexto = const ValueKey('mensaje-vista-previa'),
  Key claveBoton = const ValueKey('mensaje-enviar'),
}) {
  String enIdioma(String idioma) => IdiomaActual.enIdioma(idioma, generar);
  var idioma = IdiomaActual.codigo;
  var texto = enIdioma(idioma);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Medidas.espacioM),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titulo ?? c.textos.waVistaPrevia, style: Theme.of(c).textTheme.titleMedium),
              const SizedBox(height: Medidas.espacioXs),
              Text(ayuda ?? c.textos.waVistaPreviaAyuda),
              const SizedBox(height: Medidas.espacioS),
              SelectorIdiomaDocumento(
                idioma: idioma,
                alCambiar: (i) => setState(() {
                  idioma = i;
                  texto = enIdioma(i);
                }),
              ),
              const SizedBox(height: Medidas.espacioS),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(c).size.height * 0.45),
                child: Container(
                  padding: const EdgeInsets.all(Medidas.espacioS),
                  decoration: BoxDecoration(color: c.colorSuave, borderRadius: BorderRadius.circular(Medidas.radioControl)),
                  child: SingleChildScrollView(child: SelectableText(texto, key: claveTexto)),
                ),
              ),
              const SizedBox(height: Medidas.espacioM),
              FilledButton.icon(
                key: claveBoton,
                onPressed: () => Navigator.pop(c, texto),
                icon: Icon(icono),
                label: Text(boton ?? c.textos.waAbrir),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
