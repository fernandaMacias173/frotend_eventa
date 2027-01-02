// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/modelos/gasto.dart';
import '../../../datos/repositorios/gastos_repositorio.dart';
import '../../../logica/finanzas.dart';
import '../../../logica/perfil_rubro.dart';
import '../../cotizador/acciones_evento.dart';
import 'formulario_gasto.dart';
import 'indicador_ganancia.dart';
import '../../../core/textos_app.dart';
import '../textos_clientes.dart';

/// Rentabilidad dentro de la ficha del evento (DERCAS 11): cobrado, gastos,
/// ayudantes y Ganancia Neta Real, con la lista de gastos en tiempo real.
/// Un gasto no se borra: se anula con su motivo y, si hace falta, se registra
/// su corrección enlazada (v2.35).
class RentabilidadEvento extends ConsumerStatefulWidget {
  const RentabilidadEvento({super.key, required this.evento, this.rubro = ''});
  final Evento evento;

  /// Rubro del negocio: define las categorías de gasto (v2.18).
  final String rubro;

  @override
  ConsumerState<RentabilidadEvento> createState() => _RentabilidadEventoState();
}

class _RentabilidadEventoState extends ConsumerState<RentabilidadEvento> {
  late Stream<List<Gasto>> _gastos = ref.read(proveedorGastosRepositorio).observar(widget.evento.id);

  bool get _editable => ValidacionGasto.admiteGastos(widget.evento.estado);

  /// Anular también en Finalizado (excepción a DERCAS 15); nunca en Cancelado.
  bool get _anulable => ValidacionGasto.admiteAnulacion(widget.evento.estado);

  Future<void> _registrar({required bool ayudante}) async {
    final gasto = await pedirGasto(
      context,
      ayudante: ayudante,
      fechaEvento: widget.evento.fechaClave,
      rubro: widget.rubro,
    );
    if (gasto == null || !mounted) return;
    final repo = ref.read(proveedorGastosRepositorio);
    final id = widget.evento.id;
    try {
      final r = await repo.crear(
        id,
        Gasto(
          id: repo.nuevoId(id),
          concepto: gasto.concepto,
          tipo: gasto.tipo,
          montoCentavos: gasto.montoCentavos,
          fecha: gasto.fecha,
          nombreAyudante: gasto.nombreAyudante,
        ),
      );
      if (mounted) avisar(context, mensajeEscritura(r, ayudante ? context.textos.pagoAyudanteRegistrado : context.textos.gastoRegistrado));
    } catch (e) {
      if (mounted) avisar(context, context.textos.gastoNoGuardado(ErroresApp.mensajeFirebase(e)));
    }
  }

  /// Concepto sin la categoría (que ya va en el subtítulo).
  static String _titulo(Gasto g) {
    final c = PerfilRubro.leerConcepto(g.concepto, g.tipo).concepto;
    return g.esAyudante && g.nombreAyudante.isNotEmpty ? '${g.nombreAyudante} · $c' : c;
  }

  Future<void> _anular(Gasto g) async {
    final decision = await showDialog<({String motivo, bool corregir})>(
      context: context,
      builder: (_) => _DialogoAnular(gasto: g),
    );
    if (decision == null || !mounted) return;
    final repo = ref.read(proveedorGastosRepositorio);
    final id = widget.evento.id;
    Gasto? reemplazo;
    if (decision.corregir) {
      final corregido = await pedirGasto(
        context,
        ayudante: g.esAyudante,
        fechaEvento: Fechas.fechaClave(g.fecha.toDate()),
        rubro: widget.rubro,
      );
      // Sin corrección no se anula: nada queda a medias.
      if (corregido == null || !mounted) return;
      reemplazo = Gasto(
        id: repo.nuevoId(id),
        concepto: corregido.concepto,
        tipo: corregido.tipo,
        montoCentavos: corregido.montoCentavos,
        fecha: corregido.fecha,
        nombreAyudante: corregido.nombreAyudante,
      );
    }
    try {
      final r = await repo.anular(id, g.id, decision.motivo, reemplazo: reemplazo);
      if (mounted) {
        avisar(context, mensajeEscritura(r, reemplazo == null ? context.textos.gastoAnulado : context.textos.gastoAnuladoCorregido));
      }
    } catch (e) {
      if (mounted) avisar(context, context.textos.gastoNoAnulado(ErroresApp.mensajeFirebase(e)));
    }
  }

  String _detalle(Gasto g) {
    final t = context.textos;
    final anuladoEn = g.anuladoEn;
    return [
      '${categoriaDeGasto(t, g.concepto, g.tipo)} · ${Fechas.legible(Fechas.fechaClave(g.fecha.toDate()))}',
      if (g.esCorreccion) t.gastoCorrigeA,
      if (g.anulado)
        // Sin conexión, la hora del servidor aún no llega.
        anuladoEn == null
            ? t.gastoAnuladoSinFecha(g.motivoAnulacion)
            : t.gastoAnuladoEtiqueta(Fechas.legible(Fechas.fechaClave(anuladoEn.toDate())), g.motivoAnulacion),
    ].join('\n');
  }

  static const _tachado = TextStyle(decoration: TextDecoration.lineThrough);

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return StreamBuilder<List<Gasto>>(
      stream: _gastos,
      builder: (context, s) {
        if (s.hasError) {
          return ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: Text(ErroresApp.mensajeFirebase(s.error!)),
            trailing: TextButton(
              onPressed: () => setState(
                () => _gastos = ref.read(proveedorGastosRepositorio).observar(widget.evento.id),
              ),
              child: Text(context.textos.botonReintentar),
            ),
          );
        }
        if (!s.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final gastos = s.data!;
        final r = Rentabilidad.calcular(
          cobradoCentavos: widget.evento.totalPagadoCentavos,
          gastos: gastos.map((g) => g.movimiento),
        );
        return Container(
          key: const ValueKey('rentabilidad-evento'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colorSuave,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // "Gastos del evento" (v2.18): Total cobrado − Total gastos =
              // Ganancia neta real; los mismos datos que Clientes y Finanzas.
              Text(context.textos.gastosEvento, style: textos.titleMedium),
              const SizedBox(height: 8),
              FilaMonto(context.textos.totalCobrado, Dinero.formatear(r.cobradoCentavos), clave: 'rent-cobrado'),
              FilaMonto(context.textos.gastosOperativos, '− ${Dinero.formatear(r.operativosCentavos)}', clave: 'rent-operativos'),
              FilaMonto(context.textos.ayudantesEtiqueta, '− ${Dinero.formatear(r.ayudantesCentavos)}', clave: 'rent-ayudantes'),
              FilaMonto(
                context.textos.totalGastos,
                '− ${Dinero.formatear(r.operativosCentavos + r.ayudantesCentavos)}',
                clave: 'rent-total-gastos',
              ),
              const Divider(),
              FilaMonto(context.textos.gananciaNetaReal, Dinero.formatear(r.gananciaCentavos), clave: 'rent-ganancia', destacada: true),
              const SizedBox(height: 10),
              IndicadorGanancia(rentabilidad: r),
              if (gastos.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final g in gastos)
                  ListTile(
                    key: ValueKey('gasto-${g.id}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(g.anulado ? Icons.do_not_disturb_on_outlined : iconoGasto(g.tipo), color: context.colorTexto),
                    // Anulado: visible y tachado, pero fuera de las sumas.
                    title: Text(_titulo(g), style: g.anulado ? _tachado : null),
                    subtitle: Text(_detalle(g)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          Dinero.formatear(g.montoCentavos),
                          key: ValueKey('monto-gasto-${g.id}'),
                          style: g.anulado ? _tachado : null,
                        ),
                        if (_anulable && !g.anulado)
                          IconButton(
                            key: ValueKey('anular-gasto-${g.id}'),
                            tooltip: context.textos.anularGasto,
                            icon: const Icon(Icons.do_not_disturb_on_outlined),
                            onPressed: () => _anular(g),
                          ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              if (_editable)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('registrar-gasto'),
                      onPressed: () => _registrar(ayudante: false),
                      icon: const Icon(Icons.add_shopping_cart_outlined),
                      label: Text(context.textos.registrarGasto),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('registrar-ayudante'),
                      onPressed: () => _registrar(ayudante: true),
                      icon: const Icon(Icons.person_add_alt_outlined),
                      label: Text(context.textos.pagoAyudante),
                    ),
                  ],
                )
              else
                Text(
                  gastos.isEmpty
                      ? context.textos.sinGastosEvento
                      : _anulable
                          ? context.textos.gastosFinalizado
                          : context.textos.gastosCerrados,
                  key: const ValueKey('gastos-cerrados'),
                  style: textos.bodySmall,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Pide el motivo de la anulación (3–120 caracteres, como las reglas) y si se
/// registrará el gasto corregido.
class _DialogoAnular extends StatefulWidget {
  const _DialogoAnular({required this.gasto});
  final Gasto gasto;

  @override
  State<_DialogoAnular> createState() => _DialogoAnularState();
}

class _DialogoAnularState extends State<_DialogoAnular> {
  final _form = GlobalKey<FormState>();
  final _motivo = TextEditingController();
  bool _corregir = true;

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final g = widget.gasto;
    return AlertDialog(
      title: Text(t.anularGastoPregunta),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${conceptoGasto(t, g.concepto, g.tipo)} — ${Dinero.formatear(g.montoCentavos)}'),
              const SizedBox(height: 8),
              Text(t.anularGastoAyuda, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('motivo-anulacion'),
                controller: _motivo,
                autofocus: true,
                maxLength: ValidacionGasto.maxMotivo,
                decoration: InputDecoration(labelText: t.motivoAnulacion),
                validator: (v) => validarMotivoAnulacion(t, v ?? ''),
              ),
              CheckboxListTile(
                key: const ValueKey('anular-con-correccion'),
                contentPadding: EdgeInsets.zero,
                value: _corregir,
                onChanged: (v) => setState(() => _corregir = v ?? false),
                title: Text(t.registrarCorreccion),
                subtitle: Text(t.registrarCorreccionAyuda),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.botonVolver)),
        TextButton(
          key: const ValueKey('confirmar-anular-gasto'),
          onPressed: () {
            if (_form.currentState?.validate() != true) return;
            Navigator.pop(context, (motivo: _motivo.text.trim(), corregir: _corregir));
          },
          child: Text(t.botonAnular),
        ),
      ],
    );
  }
}
