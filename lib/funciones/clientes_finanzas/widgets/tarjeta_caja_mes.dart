import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/modelos/gasto.dart';
import '../../../datos/repositorios/gastos_repositorio.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../logica/cotizacion.dart' show MetodosPago;
import '../../../logica/apariencia.dart';
import '../../../logica/presupuesto_mensual.dart';
import '../../apariencia/widgets/controles_apariencia.dart';
import '../../apariencia/widgets/escena_viva.dart';
import '../../../core/textos_app.dart';
import '../textos_clientes.dart';
import '../../agenda/textos_agenda.dart';
import 'indicador_ganancia.dart' show FilaMonto;

/// Ids de los eventos cuyos gastos entran en la Caja del mes.
List<String> eventosDeCaja(List<Evento> eventos, String hoy) =>
    [for (final e in eventos) if (EstadoCaja.cuentaEnCaja(e.resumen, hoy)) e.id]..sort();

/// Presupuesto operativo mensual, "Caja del mes" (DERCAS 11.1, v2.16): tope
/// fijado por el dueño (guardado en el teléfono) frente a los gastos reales
/// del mes, con desglose por categoría y alerta Coral al pasar el 80 %.
class TarjetaCajaMes extends ConsumerStatefulWidget {
  const TarjetaCajaMes({
    super.key,
    required this.eventos,
    required this.hoy,
    this.estilo = EstiloRubro.calido,
    this.compacta = false,
    this.enHoja = false,
  });

  final List<Evento> eventos;

  /// Una sola fila "Caja de mes: Disponible $X · Ver detalle" que abre el
  /// detalle en una hoja inferior (Inicio).
  final bool compacta;

  /// Detalle completo sin el fondo de tarjeta (dentro de la hoja inferior).
  final bool enHoja;

  /// fechaClave de hoy (Ecuador).
  final String hoy;
  final EstiloRubro estilo;

  @override
  ConsumerState<TarjetaCajaMes> createState() => _TarjetaCajaMesState();
}

class _TarjetaCajaMesState extends ConsumerState<TarjetaCajaMes> {
  StreamSubscription<Map<String, List<Gasto>>>? _sub;
  String _ids = '';
  Map<String, List<Gasto>>? _gastos;
  Object? _error;

  void _suscribir() {
    final ids = eventosDeCaja(widget.eventos, widget.hoy);
    final clave = ids.join(',');
    if (clave == _ids && _sub != null) return;
    _ids = clave;
    _sub?.cancel();
    _error = null;
    _sub = ref.read(proveedorGastosRepositorio).observarVarios(ids).listen(
          (g) => setState(() => _gastos = g),
          onError: (Object e) => setState(() => _error = e),
        );
  }

  @override
  void initState() {
    super.initState();
    _suscribir();
  }

  @override
  void didUpdateWidget(TarjetaCajaMes anterior) {
    super.didUpdateWidget(anterior);
    _suscribir();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _ajustar(String uid, int actual) async {
    final nuevo = await pedirTope(context, actual);
    if (nuevo == null || !mounted) return;
    final ok = await ref.read(proveedorTope(uid).notifier).fijar(nuevo);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? context.textos.topeMes(Dinero.formatear(nuevo))
          : context.textos.topeSoloSesion),
    ));
  }

  Map<String, int> _cobrosDelMes() => MetodosPago.sumar([
        for (final e in widget.eventos)
          for (final p in e.pagos)
            if (Fechas.fechaClave(p.fecha.toDate()).startsWith(widget.hoy.substring(0, 7)))
              (metodo: p.metodoPago, centavos: p.montoCentavos),
      ]);

  @override
  Widget build(BuildContext context) {
    final uid = uidSesion(ref);
    if (uid == null) return const SizedBox.shrink();
    final tope = ref.watch(proveedorTope(uid));
    final textos = Theme.of(context).textTheme;
    final mes = Fechas.nombreMes(int.parse(widget.hoy.substring(5, 7)));
    final gastos = _gastos;
    final cargando = tope == null || (gastos == null && _error == null);
    final caja = EstadoCaja.calcular(
      topeCentavos: tope ?? 0,
      eventos: {for (final e in widget.eventos) e.id: e.resumen},
      gastosPorEvento: {
        for (final MapEntry(:key, :value) in (gastos ?? const <String, List<Gasto>>{}).entries)
          key: [for (final g in value) g.movimiento],
      },
      hoy: widget.hoy,
    );
    if (widget.compacta) return _fila(context, caja, cargando, mes);
    final contenido = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(Icons.savings_outlined, color: context.colorTexto),
            const SizedBox(width: 8),
            Expanded(child: Text(context.textos.cajaDe(mes), style: textos.titleMedium)),
            if (tope != null && tope > 0)
              TextButton.icon(
                key: const ValueKey('caja-ajustar'),
                onPressed: () => _ajustar(uid, tope),
                icon: const Icon(Icons.tune, size: 18),
                label: Text(context.textos.ajustar),
              ),
          ]),
          const SizedBox(height: 8),
          if (cargando)
            const LinearProgressIndicator()
          else if (_error != null)
            Text(context.textos.noLeeGastos(ErroresApp.mensajeFirebase(_error!)), style: textos.bodySmall)
          else if (!caja.tieneTope)
            _SinTope(alFijar: () => _ajustar(uid, 0), gastado: caja.gastadoCentavos)
          else
            _ConTope(caja: caja),
          // Cobros del mes por método (v2.23): Efectivo vs. Transferencia.
          if (_cobrosDelMes() case final cobros when cobros.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: context.colorBorde),
            const SizedBox(height: 8),
            Text(context.textos.cobradoEsteMes, style: textos.labelLarge),
            const SizedBox(height: 4),
            for (final MapEntry(:key, :value) in cobros.entries)
              FilaMonto(metodoPago(context.textos, key), Dinero.formatear(value), clave: 'caja-cobro-${key.isEmpty ? 'otro' : key}'),
          ],
        ],
      );
    if (widget.enHoja) return KeyedSubtree(key: const ValueKey('caja-mes'), child: contenido);
    return TarjetaProfunda(key: const ValueKey('caja-mes'), estilo: widget.estilo, child: contenido);
  }

  /// Fila compacta de Inicio: disponible, barra fina y acceso al detalle.
  Widget _fila(BuildContext context, EstadoCaja caja, bool cargando, String mes) {
    final textos = Theme.of(context).textTheme;
    final valor = cargando || _error != null
        ? '…'
        : !caja.tieneTope
            ? context.textos.gastadoSinTope(Dinero.formatear(caja.gastadoCentavos))
            : caja.disponibleCentavos >= 0
                ? context.textos.disponibleValor(Dinero.formatear(caja.disponibleCentavos.abs()))
                : context.textos.excedidoValor(Dinero.formatear(caja.disponibleCentavos.abs()));
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: const ValueKey('caja-fila'),
        borderRadius: BorderRadius.circular(Medidas.radioControl),
        onTap: () => abrirDetalleCaja(context, widget.eventos, widget.hoy),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Medidas.espacioS),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Etiqueta pequeña arriba y cifra abajo: cabe a 360 dp junto al micrófono.
                Row(children: [
                  Icon(Icons.savings_outlined, size: 20, color: context.colorTexto),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.textos.cajaDe(mes), style: textos.bodySmall),
                        Text(
                          valor,
                          key: const ValueKey('caja-resumen'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textos.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(context.textos.verDetalle, style: textos.labelLarge?.copyWith(color: context.colorTexto)),
                  Icon(Icons.chevron_right, color: context.colorTexto),
                ]),
                if (!cargando && _error == null && caja.tieneTope) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: caja.fraccionBarra,
                      minHeight: 4,
                      color: caja.enAlerta ? ColoresEventa.coral : ColoresEventa.terciario,
                      backgroundColor: context.colorSuave,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hoja inferior con el detalle de la Caja: barra, por categoría, ajustar
/// tope y cobrado del mes por método (v2.23).
Future<void> abrirDetalleCaja(BuildContext context, List<Evento> eventos, String hoy) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.85),
          child: SingleChildScrollView(
            key: const ValueKey('caja-hoja'),
            padding: const EdgeInsets.fromLTRB(Medidas.espacioM, 0, Medidas.espacioM, Medidas.espacioL),
            child: TarjetaCajaMes(eventos: eventos, hoy: hoy, enHoja: true),
          ),
        ),
      ),
    );

class _SinTope extends StatelessWidget {
  const _SinTope({required this.alFijar, required this.gastado});

  final VoidCallback alFijar;
  final int gastado;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.textos.llevasGastos(Dinero.formatear(gastado)),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const ValueKey('caja-fijar'),
              onPressed: alFijar,
              icon: const Icon(Icons.flag_outlined),
              label: Text(context.textos.fijarTopeMes),
            ),
          ),
        ],
      );
}

class _ConTope extends ConsumerWidget {
  const _ConTope({required this.caja});

  final EstadoCaja caja;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    final mover = hayMovimiento(context, ref);
    final color = caja.enAlerta ? ColoresEventa.coral : ColoresEventa.terciario;
    final disponible = caja.disponibleCentavos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: context.textos.gastadoPorcentajeTope('${caja.porcentaje}'),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: Stack(children: [
                Positioned.fill(child: ColoredBox(color: context.colorSuave)),
                // Barra Gastado vs. Disponible: crece suavemente hasta su valor.
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: caja.fraccionBarra),
                  duration: mover ? const Duration(milliseconds: 900) : Duration.zero,
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => FractionallySizedBox(
                    key: const ValueKey('caja-barra'),
                    widthFactor: v,
                    heightFactor: 1,
                    alignment: Alignment.centerLeft,
                    child: ColoredBox(color: color),
                  ),
                ),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _Cifra(context.textos.gastadoPorcentaje('${caja.porcentaje}'), Dinero.formatear(caja.gastadoCentavos), 'caja-gastado')),
          Expanded(
            child: _Cifra(
              disponible >= 0 ? context.textos.disponibleEtiqueta : context.textos.excedidoEtiqueta,
              Dinero.formatear(disponible.abs()),
              'caja-disponible',
            ),
          ),
          Expanded(child: _Cifra(context.textos.topeEtiqueta, Dinero.formatear(caja.topeCentavos), 'caja-tope')),
        ]),
        if (caja.enAlerta) ...[
          const SizedBox(height: 8),
          // Coral con texto Azul noche (DERCAS 19.3) y siempre con ícono.
          Container(
            key: const ValueKey('caja-alerta'),
            padding: const EdgeInsets.all(Medidas.espacioS),
            decoration: BoxDecoration(color: ColoresEventa.coral, borderRadius: BorderRadius.circular(Medidas.radioControl)),
            child: Row(children: [
              const Icon(Icons.warning_amber_rounded, color: ColoresEventa.primario),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  caja.excedido
                      ? context.textos.topePasado(Dinero.formatear(-disponible))
                      : context.textos.topeCasi('${caja.porcentaje}', Dinero.formatear(disponible)),
                  style: const TextStyle(color: ColoresEventa.primario, fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        Text(context.textos.porCategoria, style: textos.labelLarge),
        const SizedBox(height: 4),
        if (caja.porCategoria.isEmpty)
          Text(context.textos.sinGastosMes, style: textos.bodySmall)
        else
          for (final tipo in CategoriasCaja.orden)
            if (caja.porCategoria[tipo] case final monto?)
              FilaMonto(categoriaCaja(context.textos, tipo), Dinero.formatear(monto), clave: 'caja-$tipo'),
      ],
    );
  }
}

/// Diálogo para fijar o ajustar el tope. Devuelve centavos o null.
Future<int?> pedirTope(BuildContext context, int actual) {
  final campo = TextEditingController(text: actual > 0 ? Dinero.aTextoEditable(actual) : '');
  String? error;
  return showDialog<int>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, actualizar) => AlertDialog(
        title: Text(c.textos.topeGastosMes),
        content: TextField(
          key: const ValueKey('caja-campo-tope'),
          controller: campo,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: c.textos.montoMaximo,
            prefixText: '\$ ',
            helperText: c.textos.soloEsteTelefono,
            errorText: error,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(c.textos.botonCancelar)),
          TextButton(
            key: const ValueKey('caja-guardar-tope'),
            onPressed: () {
              final v = Dinero.aCentavos(campo.text);
              final e = validarTope(c.textos, v);
              if (e != null) {
                actualizar(() => error = e);
                return;
              }
              Navigator.pop(c, v);
            },
            child: Text(c.textos.botonGuardar),
          ),
        ],
      ),
    ),
  );
}

/// Cifra compacta de la Caja: etiqueta pequeña y monto de ancho fijo.
class _Cifra extends StatelessWidget {
  const _Cifra(this.etiqueta, this.valor, this.clave);

  final String etiqueta;
  final String valor;
  final String clave;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: textos.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            valor,
            key: ValueKey<String>(clave),
            style: textos.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
