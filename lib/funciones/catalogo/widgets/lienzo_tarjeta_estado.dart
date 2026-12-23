import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/idioma.dart';
import '../../../core/tema/colores.dart';
import '../../../core/textos_app.dart';
import '../../../l10n/textos.dart';
import '../../cotizador/textos_cotizador.dart';
import '../textos_documentos.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../logica/catalogo.dart' show iniciales;
import '../../../logica/flyer.dart' show Flyers;
import '../../../logica/tarjetas_estado.dart';
import 'icono_categoria.dart';

/// Tarjeta cuadrada para Estados de WhatsApp (DERCAS 12.4, F11). Lienzo
/// lógico de 360 × 360 que, capturado con `pixelRatio` 3, da un PNG de
/// 1080 × 1080. Plantilla cerrada de marca blanca: logo del negocio (o sus
/// iniciales), nunca el de EventaFlex; solo la firma de texto discreta.
///
/// Colores de la paleta 19.3: sobre Azul noche el texto es Blanco; sobre
/// Blanco humo, Lila suave, Menta, Ámbar y Coral, Azul noche.
class LienzoTarjetaEstado extends StatelessWidget {
  const LienzoTarjetaEstado({
    super.key,
    required this.plantilla,
    required this.tipo,
    required this.nombreNegocio,
    required this.telefono,
    this.rubro = '',
    this.rangos = const [],
    this.dias = const [],
    this.items = const [],
    this.logo,
    this.idioma,
  });

  /// Idioma de los textos fijos (DERCAS 19.8); por defecto el de la app.
  final String? idioma;

  final PlantillaTarjeta plantilla;
  final TipoTarjeta tipo;
  final String nombreNegocio;
  final String telefono;
  final String rubro;
  final List<RangoDias> rangos;
  final List<DiaCupo> dias;
  final List<ItemInventario> items;
  final Uint8List? logo;

  bool get _oscura => plantilla.oscura;
  Color get _texto => _oscura ? ColoresEventa.superficie : ColoresEventa.primario;
  Color get _fondo => switch (plantilla) {
        PlantillaTarjeta.menta => ColoresEventa.fondo,
        PlantillaTarjeta.noche => ColoresEventa.primario,
        PlantillaTarjeta.lila => ColoresEventa.secundario,
      };

  /// Acento de cinta y decoración, siempre con texto Azul noche.
  Color get _acento => switch (plantilla) {
        PlantillaTarjeta.menta => ColoresEventa.terciario,
        PlantillaTarjeta.noche => ColoresEventa.secundario,
        PlantillaTarjeta.lila => ColoresEventa.superficie,
      };

  TextStyle _estilo(double tam, {FontWeight peso = FontWeight.w500, Color? color, double espaciado = 0}) => TextStyle(
        fontFamily: 'Montserrat',
        fontSize: tam,
        fontWeight: peso,
        color: color ?? _texto,
        letterSpacing: espaciado,
        height: 1.2,
        decoration: TextDecoration.none,
      );

  @override
  Widget build(BuildContext context) => IdiomaActual.enIdioma(idioma ?? IdiomaActual.codigo, () => _construir(context));

  Textos get _t => textosActuales;

  Widget _construir(BuildContext context) => MediaQuery.withNoTextScaling(
        child: SizedBox.square(
          dimension: TarjetasEstado.ladoLogico,
          child: ClipRect(
            child: Stack(children: [
              Positioned.fill(child: ColoredBox(color: _fondo)),
              // Decoración fija de la plantilla: dos círculos del acento.
              Positioned(right: -60, top: -60, child: _circulo(170, 0.35)),
              Positioned(left: -40, bottom: -50, child: _circulo(120, 0.25)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _cabecera(),
                  const SizedBox(height: 14),
                  _cinta(),
                  const SizedBox(height: 8),
                  Text(titularTarjeta(_t, tipo), maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: _estilo(24, peso: FontWeight.w700)),
                  const SizedBox(height: 8),
                  // El contenido se centra en el espacio libre.
                  // Con muchas filas se reduce un poco para que nunca se corte.
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: SizedBox(width: TarjetasEstado.ladoLogico - 40, child: _contenido()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(fraseTarjeta(_t, tipo), maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(11, peso: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _contacto(),
                ]),
              ),
              Positioned(
                right: 10,
                bottom: 6,
                child: Opacity(opacity: 0.55, child: Text(Flyers.firma, style: _estilo(6.5, espaciado: 0.3))),
              ),
            ]),
          ),
        ),
      );

  Widget _circulo(double d, double alfa) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(shape: BoxShape.circle, color: _acento.withValues(alpha: alfa)),
      );

  Widget _cabecera() => Row(children: [
        Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ColoresEventa.superficie,
            shape: BoxShape.circle,
            border: Border.all(color: _oscura ? ColoresEventa.secundario : ColoresEventa.primario, width: 1.5),
          ),
          child: logo != null
              ? ClipOval(child: Image.memory(logo!, fit: BoxFit.contain, errorBuilder: (_, _, _) => _iniciales()))
              : _iniciales(),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(nombreNegocio, maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(14, peso: FontWeight.w700)),
            if (rubro.isNotEmpty) Text(rubro, maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(9.5)),
          ]),
        ),
      ]);

  Widget _iniciales() =>
      Text(iniciales(nombreNegocio), style: _estilo(13, peso: FontWeight.w700, color: ColoresEventa.primario));

  Widget _cinta() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: tipo == TipoTarjeta.noDisponible ? ColoresEventa.coral : _acento,
          borderRadius: BorderRadius.circular(Medidas.radioChip),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(switch (tipo) {
            TipoTarjeta.noDisponible => Icons.event_busy,
            TipoTarjeta.ultimosCupos => Icons.local_fire_department_outlined,
            TipoTarjeta.semana => Icons.auto_awesome,
          }, size: 14, color: ColoresEventa.primario),
          const SizedBox(width: 6),
          Flexible(
            child: Text(cintaTarjeta(_t, tipo), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: _estilo(11.5, peso: FontWeight.w700, color: ColoresEventa.primario, espaciado: 1)),
          ),
        ]),
      );

  Widget _contenido() => switch (tipo) {
        TipoTarjeta.noDisponible => _listaFechas(),
        TipoTarjeta.ultimosCupos => _listaCupos(),
        TipoTarjeta.semana => _listaItems(),
      };

  /// Fila sobre una pastilla clara (texto Azul noche en todas las plantillas).
  Widget _pastilla({required Widget izquierda, required String texto, Widget? derecha}) => Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: ColoresEventa.superficie,
          borderRadius: BorderRadius.circular(Medidas.radioControl),
        ),
        child: Row(children: [
          izquierda,
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _estilo(11.5, peso: FontWeight.w600, color: ColoresEventa.primario),
            ),
          ),
          ?derecha,
        ]),
      );

  Widget _listaFechas() => Column(mainAxisSize: MainAxisSize.min, children: [
        for (final r in rangos)
          _pastilla(
            izquierda: const Icon(Icons.block, size: 16, color: ColoresEventa.coral),
            texto: fechasDocumento(r.desde, r.hasta),
          ),
      ]);

  Widget _listaCupos() => Column(mainAxisSize: MainAxisSize.min, children: [
        for (final d in dias)
          _pastilla(
            izquierda: Icon(d.lleno ? Icons.block : Icons.hourglass_bottom, size: 16, color: ColoresEventa.primario),
            texto: diaCortoDocumento(d.fechaClave),
            derecha: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: d.lleno ? ColoresEventa.coral : ColoresEventa.ambar,
                borderRadius: BorderRadius.circular(Medidas.radioChip),
              ),
              child: Text(etiquetaCupo(_t, d), style: _estilo(9.5, peso: FontWeight.w700, color: ColoresEventa.primario)),
            ),
          ),
      ]);

  Widget _listaItems() => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final i in items)
            Container(
              width: (TarjetasEstado.ladoLogico - 40 - 6) / 2,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: ColoresEventa.superficie,
                borderRadius: BorderRadius.circular(Medidas.radioControl),
              ),
              child: Row(children: [
                Icon(iconoCategoria(i.categoria, rubro: rubro), size: 18, color: ColoresEventa.primario),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(i.nombre, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: _estilo(10.5, peso: FontWeight.w700, color: ColoresEventa.primario)),
                    Text('${Dinero.formatear(i.precioCentavos)}${sufijoPrecio(_t, i.reglaCobro)}',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: _estilo(9.5, color: ColoresEventa.primario)),
                  ]),
                ),
              ]),
            ),
        ],
      );

  Widget _contacto() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: ColoresEventa.terciario, borderRadius: BorderRadius.circular(Medidas.radioHoja)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.chat_rounded, size: 13, color: ColoresEventa.primario),
          const SizedBox(width: 6),
          Text(
            contactoWhatsapp(_t, telefono),
            style: _estilo(10.5, peso: FontWeight.w700, color: ColoresEventa.primario),
          ),
        ]),
      );
}
