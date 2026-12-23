import 'dart:typed_data';
import 'dart:ui' as ui;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../datos/servicios/salida_imagen.dart';
import '../../../datos/servicios/tarjetas_local.dart';
import '../../../logica/ocupacion_dia.dart';
import '../../../logica/tarjetas_estado.dart';
import '../../cotizador/datos_operacion.dart';
import '../../cotizador/proforma_pdf.dart';
import '../widgets/lienzo_tarjeta_estado.dart';
import '../../../core/textos_app.dart';
import '../textos_catalogo.dart';
import '../../../core/idioma.dart';
import '../../cotizador/widgets/selector_idioma_documento.dart';
import '../../cotizador/textos_cotizador.dart';

/// Tarjetas 1:1 para Estados de WhatsApp (DERCAS 12.4, RF-08, F11): tres
/// casos con datos reales de la Agenda y del catálogo, plantillas cerradas
/// y menú nativo de compartir. La app no publica nada.
class PantallaTarjetasEstado extends StatelessWidget {
  const PantallaTarjetasEstado({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.textos.tarjetasParaEstados)),
        body: ConDatos(builder: (_, datos) => _Generador(datos: datos)),
      );
}

class _Generador extends ConsumerStatefulWidget {
  const _Generador({required this.datos});
  final DatosOperacion datos;

  @override
  ConsumerState<_Generador> createState() => _GeneradorState();
}

class _GeneradorState extends ConsumerState<_Generador> {
  final _lienzo = GlobalKey();
  var _tipo = TipoTarjeta.ultimosCupos;
  var _plantilla = PlantillaTarjeta.menta;

  /// Idioma de la tarjeta (DERCAS 19.8): arranca en el de la app, no se guarda.
  String _idioma = IdiomaActual.codigo;
  List<String>? _elegidos;
  Uint8List? _logo;
  var _compartiendo = false;

  DatosOperacion get _datos => widget.datos;

  @override
  void initState() {
    super.initState();
    ref.read(proveedorSalidaPdf).logo(_datos.negocio.logoPath).then((b) {
      if (mounted && b != null) setState(() => _logo = b);
    }, onError: (_) {});
  }

  /// Ítems activos; los paquetes primero porque son los que se anuncian.
  List<ItemInventario> get _activos => [
        ..._datos.items.where((i) => i.activo && i.reglaCobro == 'paquete'),
        ..._datos.items.where((i) => i.activo && i.reglaCobro != 'paquete'),
      ];

  List<String> get _seleccion {
    final activos = _activos;
    final ids = {for (final i in activos) i.id};
    return (_elegidos ?? activos.take(TarjetasEstado.maxItems).map((i) => i.id).toList())
        .where(ids.contains)
        .toList();
  }

  void _avisar(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  void _alternar(String id) {
    final nueva = TarjetasEstado.alternar(_seleccion, id);
    if (nueva == null) return _avisar(context.textos.maxProductosTarjeta('${TarjetasEstado.maxItems}'));
    setState(() => _elegidos = nueva);
  }

  Future<Uint8List?> _capturar() async {
    await WidgetsBinding.instance.endOfFrame;
    final ro = _lienzo.currentContext?.findRenderObject();
    if (ro is! RenderRepaintBoundary) return null;
    final imagen = await ro.toImage(pixelRatio: TarjetasEstado.pixelRatio);
    try {
      final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
      return datos?.buffer.asUint8List();
    } finally {
      imagen.dispose();
    }
  }

  /// Aviso no bloqueante si ya se compartió una tarjeta hoy (12.4).
  Future<bool> _confirmarSiYaHubo(String? uid, String hoy) async {
    if (uid == null) return true;
    String? ultima;
    try {
      ultima = await ref.read(proveedorRegistroTarjetas).ultima(uid);
    } catch (_) {
      return true;
    }
    if (!TarjetasEstado.yaGeneradaHoy(ultima, hoy) || !mounted) return true;
    final seguir = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.textos.tarjetaHoyTitulo),
        content: Text(
          c.textos.tarjetaHoyDetalle,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.textos.mejorDespues)),
          TextButton(
            key: const ValueKey('tarjeta-compartir-igual'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.textos.compartirIgual),
          ),
        ],
      ),
    );
    return seguir == true;
  }

  Future<void> _compartir() async {
    final hoy = Fechas.ahora();
    final uid = uidSesion(ref);
    if (!await _confirmarSiYaHubo(uid, hoy) || !mounted) return;
    setState(() => _compartiendo = true);
    try {
      final png = await _capturar();
      if (png == null) throw StateError('sin imagen');
      await ref.read(proveedorSalidaImagen).compartir(png, TarjetasEstado.nombreArchivo(_datos.negocio.nombre, _tipo));
      if (uid != null) {
        try {
          await ref.read(proveedorRegistroTarjetas).marcar(uid, hoy);
        } catch (_) {
          // Sin almacenamiento local solo se pierde el aviso del mismo día.
        }
      }
    } catch (_) {
      if (mounted) _avisar(context.textos.imagenNoCreada);
    } finally {
      if (mounted) setState(() => _compartiendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final hoy = Fechas.ahora();
    final ocupacion = OcupacionDia.calcular(
      eventos: _datos.eventos.map((e) => e.ocupacion),
      stockTotales: _datos.stockTotales,
      limiteProduccionDiario: _datos.negocio.limiteProduccionDiario,
      umbralAmarillo: _datos.negocio.umbralAmarillo,
    );
    final rangos = TarjetasEstado.rangosBloqueados(ocupacion, hoy: hoy);
    final dias = TarjetasEstado.ultimosCupos(ocupacion, hoy: hoy);
    final activos = _activos;
    final seleccion = _seleccion;
    final porId = {for (final i in activos) i.id: i};
    final items = [for (final id in seleccion) ?porId[id]];
    final problema = problemaTarjeta(context.textos, _tipo, rangos: rangos.length, dias: dias.length, items: items.length);
    final negocio = _datos.negocio;

    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioM, Medidas.espacioM, Medidas.espacioL),
          children: [
            Text(context.textos.queAnunciar, style: textos.titleMedium),
            const SizedBox(height: Medidas.espacioS),
            Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
              for (final t in TipoTarjeta.values)
                ChoiceChip(
                  key: ValueKey('tarjeta-tipo-${t.name}'),
                  label: Text(tipoTarjeta(context.textos, t)),
                  selected: t == _tipo,
                  onSelected: (_) => setState(() => _tipo = t),
                ),
            ]),
            const SizedBox(height: Medidas.espacioM),
            SelectorIdiomaDocumento(idioma: _idioma, alCambiar: (i) => setState(() => _idioma = i)),
            const SizedBox(height: Medidas.espacioS),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
                    child: FittedBox(
                      child: RepaintBoundary(
                        key: _lienzo,
                        child: LienzoTarjetaEstado(
                          key: const ValueKey('lienzo-tarjeta'),
                          plantilla: _plantilla,
                          tipo: _tipo,
                          nombreNegocio: negocio.nombre,
                          telefono: negocio.telefono,
                          rubro: negocio.rubro,
                          rangos: rangos,
                          dias: dias,
                          items: items,
                          logo: _logo,
                          idioma: _idioma,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Medidas.espacioM),
            Text(context.textos.plantilla, style: textos.titleMedium),
            const SizedBox(height: Medidas.espacioS),
            Wrap(spacing: Medidas.espacioS, children: [
              for (final p in PlantillaTarjeta.values)
                ChoiceChip(
                  key: ValueKey('tarjeta-plantilla-${p.name}'),
                  label: Text(plantillaTarjeta(context.textos, p)),
                  selected: p == _plantilla,
                  onSelected: (_) => setState(() => _plantilla = p),
                ),
            ]),
            const SizedBox(height: Medidas.espacioM),
            ..._datosDelTipo(textos, rangos, dias, activos, seleccion),
          ],
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioS, Medidas.espacioM, Medidas.espacioM),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (problema != null) ...[
              Text(problema, key: const ValueKey('tarjeta-problema'), textAlign: TextAlign.center, style: textos.bodySmall),
              const SizedBox(height: Medidas.espacioXs),
            ],
            FilledButton.icon(
              key: const ValueKey('tarjeta-compartir'),
              onPressed: problema == null && !_compartiendo ? _compartir : null,
              icon: _compartiendo
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.share_outlined),
              label: Text(context.textos.compartirEstados),
            ),
          ]),
        ),
      ),
    ]);
  }

  /// Explica de dónde salen los datos de cada caso (siempre datos reales).
  List<Widget> _datosDelTipo(
    TextTheme textos,
    List<RangoDias> rangos,
    List<DiaCupo> dias,
    List<ItemInventario> activos,
    List<String> seleccion,
  ) =>
      switch (_tipo) {
        TipoTarjeta.noDisponible => [
            Text(
              context.textos.datosRojos('${TarjetasEstado.diasBloqueados}'),
              style: textos.bodySmall,
            ),
          ],
        TipoTarjeta.ultimosCupos => [
            Text(
              context.textos.datosAmarillos('${TarjetasEstado.diasCupos}'),
              style: textos.bodySmall,
            ),
          ],
        TipoTarjeta.semana => [
            Text(context.textos.productosPaquetes('${seleccion.length}', '${TarjetasEstado.maxItems}'), style: textos.titleMedium),
            const SizedBox(height: Medidas.espacioXs),
            if (activos.isEmpty)
              Text(context.textos.sinProductosActivos)
            else
              for (final i in activos)
                CheckboxListTile(
                  key: ValueKey('tarjeta-item-${i.id}'),
                  value: seleccion.contains(i.id),
                  onChanged: (_) => _alternar(i.id),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(i.nombre),
                  subtitle: Text('${Dinero.formatear(i.precioCentavos)}${sufijoPrecio(context.textos, i.reglaCobro)} · ${i.categoria}'),
                ),
          ],
      };
}
