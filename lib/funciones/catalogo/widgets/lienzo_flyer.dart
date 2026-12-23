import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/idioma.dart';
import '../../../core/tema/colores.dart';
import '../../../core/textos_app.dart';
import '../../../l10n/textos.dart';
import '../../apariencia/widgets/textos_apariencia.dart';
import '../textos_documentos.dart';
import '../../../core/tema/medidas.dart';
import '../../../logica/apariencia.dart';
import '../../../logica/catalogo.dart' show iniciales;
import '../../../logica/flyer.dart';
import '../../apariencia/widgets/pintor_escena.dart';

/// Afiche publicitario de una sola imagen (DERCAS 12.5, v2.15). Se dibuja en
/// un lienzo lógico de 360 × 450 que, capturado con `pixelRatio` 3, da un
/// PNG de 1080 × 1350. Plantillas cerradas: solo cambian datos y fotos.
///
/// Colores: solo Azul noche, Lila suave, Menta y Blanco/Blanco humo. Sobre
/// Azul noche el texto es Blanco; sobre fondos claros, Azul noche (19.3).
class LienzoFlyer extends StatelessWidget {
  const LienzoFlyer({
    super.key,
    required this.plantilla,
    required this.tipo,
    required this.nombreNegocio,
    required this.telefono,
    required this.eslogan,
    required this.lineas,
    required this.fotos,
    this.rubro = '',
    this.fechas = '',
    this.temporada,
    this.logo,
    this.idioma,
  });

  /// Idioma de los textos fijos (DERCAS 19.8); por defecto el de la app.
  final String? idioma;

  final PlantillaFlyer plantilla;
  final TipoAnuncio tipo;
  final String nombreNegocio;
  final String rubro;
  final String telefono;
  final String eslogan;
  final List<String> lineas;
  final List<Uint8List> fotos;

  /// Texto de fechas del aviso; vacío en los otros tipos.
  final String fechas;
  final Temporada? temporada;

  /// Logo del negocio (nunca el de EventaFlex: marca blanca).
  final Uint8List? logo;

  bool get _oscura => plantilla.oscura;
  Color get _texto => _oscura ? ColoresEventa.superficie : ColoresEventa.primario;
  Color get _fondo => switch (plantilla) {
        PlantillaFlyer.ritmo || PlantillaFlyer.temporada => ColoresEventa.primario,
        PlantillaFlyer.geometrico => ColoresEventa.superficie,
        _ => ColoresEventa.fondo,
      };

  /// Cinta: Menta sobre fondos claros y Lila sobre Azul noche; texto Azul.
  Color get _cinta => _oscura ? ColoresEventa.secundario : ColoresEventa.terciario;

  TextStyle _estilo(double tam, {FontWeight peso = FontWeight.w500, Color? color, double espaciado = 0, double? alto}) =>
      TextStyle(
        fontFamily: 'Montserrat',
        fontSize: tam,
        fontWeight: peso,
        color: color ?? _texto,
        letterSpacing: espaciado,
        height: alto,
        decoration: TextDecoration.none,
      );

  @override
  Widget build(BuildContext context) => IdiomaActual.enIdioma(idioma ?? IdiomaActual.codigo, () => _construir(context));

  Textos get _t => textosActuales;

  Widget _construir(BuildContext context) => MediaQuery.withNoTextScaling(
        child: SizedBox(
          width: Flyers.anchoLogico,
          height: Flyers.altoLogico,
          child: ClipRect(
            child: Stack(children: [
              Positioned.fill(child: ColoredBox(color: _fondo)),
              // Fondo temático: la escena del estilo del Bloque 1, quieta.
              Positioned.fill(
                child: CustomPaint(
                  painter: PintorEscena(
                    estilo: plantilla.estilo,
                    temporada: plantilla == PlantillaFlyer.temporada ? (temporada ?? Temporada.navidad) : null,
                    oscuro: _oscura,
                    animacion: const AlwaysStoppedAnimation(0.35),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _cabecera(),
                  const SizedBox(height: 14),
                  _cintaPromo(),
                  const SizedBox(height: 10),
                  Text(eslogan, maxLines: 2, overflow: TextOverflow.ellipsis, style: _estilo(22, peso: FontWeight.w700, alto: 1.15)),
                  const SizedBox(height: Medidas.espacioXs),
                  Text(
                    fechas.isNotEmpty ? fechas : subtituloAnuncio(_t, tipo),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _estilo(11.5, peso: fechas.isNotEmpty ? FontWeight.w700 : FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: _collage()),
                  if (lineas.isNotEmpty) ...[const SizedBox(height: 10), _lista()],
                  const SizedBox(height: 10),
                  _whatsapp(),
                ]),
              ),
              // Firma discreta y semitransparente de la plataforma (v2.15).
              Positioned(
                right: 10,
                bottom: 7,
                child: Opacity(
                  opacity: 0.55,
                  child: Text(Flyers.firma, style: _estilo(6.5, espaciado: 0.3)),
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _cabecera() => Row(children: [
        Container(
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ColoresEventa.superficie,
            shape: BoxShape.circle,
            border: Border.all(color: _cinta, width: 2),
          ),
          child: logo != null
              ? ClipOval(child: Image.memory(logo!, fit: BoxFit.contain, errorBuilder: (_, _, _) => _iniciales()))
              : _iniciales(),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(nombreNegocio, maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(14, peso: FontWeight.w700)),
            if (rubro.isNotEmpty)
              Text(rubro, maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(9.5)),
          ]),
        ),
        if (plantilla == PlantillaFlyer.temporada && temporada != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: ColoresEventa.terciario, borderRadius: BorderRadius.circular(Medidas.radioChip)),
            child: Text(temporada!.saludoTraducido(_t), style: _estilo(8, peso: FontWeight.w700, color: ColoresEventa.primario)),
          ),
      ]);

  Widget _iniciales() => Text(iniciales(nombreNegocio), style: _estilo(14, peso: FontWeight.w700, color: ColoresEventa.primario));

  /// Cinta promocional ligeramente inclinada, de borde a borde.
  Widget _cintaPromo() => SizedBox(
        height: 28,
        child: OverflowBox(
          minWidth: Flyers.anchoLogico + 60,
          maxWidth: Flyers.anchoLogico + 60,
          child: Transform.rotate(
            angle: -0.035,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              color: _cinta,
              alignment: Alignment.center,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.auto_awesome, size: 12, color: ColoresEventa.primario),
                const SizedBox(width: 6),
                Text(cintaAnuncio(_t, tipo), style: _estilo(12, peso: FontWeight.w700, color: ColoresEventa.primario, espaciado: 2.5)),
                const SizedBox(width: 6),
                const Icon(Icons.auto_awesome, size: 12, color: ColoresEventa.primario),
              ]),
            ),
          ),
        ),
      );

  Widget _foto(Uint8List b) => Container(
        decoration: BoxDecoration(
          color: ColoresEventa.superficie,
          borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
          boxShadow: [BoxShadow(color: ColoresEventa.primario.withValues(alpha: 0.18), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        padding: const EdgeInsets.all(3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Medidas.radioTarjeta - 3),
          child: SizedBox.expand(
            child: Image.memory(
              b,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: ColoresEventa.fondo,
                child: Icon(Icons.photo_outlined, color: ColoresEventa.primario),
              ),
            ),
          ),
        ),
      );

  /// 1 foto grande; 2 lado a lado; 3 = una grande y dos chicas; 4 = 2 × 2.
  Widget _collage() {
    const s = Medidas.espacioS;
    final f = fotos.take(Flyers.maxFotos).map(_foto).toList();
    Widget fila(List<Widget> h) => Row(children: [
          for (final (i, w) in h.indexed) ...[if (i > 0) const SizedBox(width: s), Expanded(child: w)],
        ]);
    return switch (f.length) {
      0 => const SizedBox.shrink(),
      1 => f[0],
      2 => fila(f),
      3 => Row(children: [
          Expanded(flex: 3, child: f[0]),
          const SizedBox(width: s),
          Expanded(flex: 2, child: Column(children: [Expanded(child: f[1]), const SizedBox(height: s), Expanded(child: f[2])])),
        ]),
      _ => Column(children: [
          Expanded(child: fila(f.sublist(0, 2))),
          const SizedBox(height: s),
          Expanded(child: fila(f.sublist(2, 4))),
        ]),
    };
  }

  /// Servicios o trabajos destacados en dos columnas.
  Widget _lista() => Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          for (final l in lineas)
            SizedBox(
              width: (Flyers.anchoLogico - 40 - 10) / 2,
              child: Row(children: [
                Icon(Icons.check_circle, size: 12, color: _oscura ? ColoresEventa.terciario : ColoresEventa.primario),
                const SizedBox(width: 5),
                Expanded(child: Text(l, maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(10, peso: FontWeight.w600))),
              ]),
            ),
        ],
      );

  /// Insignia de contacto por WhatsApp (ícono genérico de chat, sin la
  /// marca registrada de WhatsApp).
  Widget _whatsapp() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: ColoresEventa.terciario, borderRadius: BorderRadius.circular(Medidas.radioHoja)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.chat_rounded, size: 14, color: ColoresEventa.primario),
          const SizedBox(width: 6),
          Text(
            contactoWhatsapp(_t, telefono),
            style: _estilo(11, peso: FontWeight.w700, color: ColoresEventa.primario),
          ),
        ]),
      );
}
