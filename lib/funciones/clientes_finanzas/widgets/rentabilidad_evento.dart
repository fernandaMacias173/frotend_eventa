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

/// Rentabilidad dentro de la ficha del evento (DERCAS 11): cobrado, gastos,
/// ayudantes y Ganancia Neta Real, con la lista de gastos en tiempo real.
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
      if (mounted) avisar(context, mensajeEscritura(r, ayudante ? 'Pago a ayudante registrado.' : 'Gasto registrado.'));
    } catch (e) {
      if (mounted) avisar(context, 'No se pudo guardar el gasto. ${ErroresApp.mensajeFirebase(e)}');
    }
  }

  /// Concepto sin la categoría (que ya va en el subtítulo).
  static String _titulo(Gasto g) {
    final c = PerfilRubro.leerConcepto(g.concepto, g.tipo).concepto;
    return g.esAyudante && g.nombreAyudante.isNotEmpty ? '${g.nombreAyudante} · $c' : c;
  }

  Future<void> _eliminar(Gasto g) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Eliminar este gasto?'),
        content: Text('${g.concepto} — ${Dinero.formatear(g.montoCentavos)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Volver')),
          TextButton(
            key: const ValueKey('confirmar-eliminar-gasto'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final r = await ref.read(proveedorGastosRepositorio).eliminar(widget.evento.id, g.id);
      if (mounted) avisar(context, mensajeEscritura(r, 'Gasto eliminado.'));
    } catch (e) {
      if (mounted) avisar(context, 'No se pudo eliminar. ${ErroresApp.mensajeFirebase(e)}');
    }
  }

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
              child: const Text('Reintentar'),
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
              Text('Gastos del evento', style: textos.titleMedium),
              const SizedBox(height: 8),
              FilaMonto('Total cobrado', Dinero.formatear(r.cobradoCentavos), clave: 'rent-cobrado'),
              FilaMonto('Gastos operativos', '− ${Dinero.formatear(r.operativosCentavos)}', clave: 'rent-operativos'),
              FilaMonto('Ayudantes', '− ${Dinero.formatear(r.ayudantesCentavos)}', clave: 'rent-ayudantes'),
              FilaMonto(
                'Total gastos',
                '− ${Dinero.formatear(r.operativosCentavos + r.ayudantesCentavos)}',
                clave: 'rent-total-gastos',
              ),
              const Divider(),
              FilaMonto('Ganancia Neta Real', Dinero.formatear(r.gananciaCentavos), clave: 'rent-ganancia', destacada: true),
              const SizedBox(height: 10),
              IndicadorGanancia(rentabilidad: r),
              if (gastos.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final g in gastos)
                  ListTile(
                    key: ValueKey('gasto-${g.id}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(iconoGasto(g.tipo), color: context.colorTexto),
                    title: Text(_titulo(g)),
                    subtitle: Text(
                      '${PerfilRubro.leerConcepto(g.concepto, g.tipo).categoria} · '
                      '${Fechas.legible(Fechas.fechaClave(g.fecha.toDate()))}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(Dinero.formatear(g.montoCentavos)),
                        if (_editable)
                          IconButton(
                            key: ValueKey('eliminar-gasto-${g.id}'),
                            tooltip: 'Eliminar gasto',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _eliminar(g),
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
                      label: const Text('Registrar gasto'),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('registrar-ayudante'),
                      onPressed: () => _registrar(ayudante: true),
                      icon: const Icon(Icons.person_add_alt_outlined),
                      label: const Text('Pago a ayudante'),
                    ),
                  ],
                )
              else
                Text(
                  gastos.isEmpty ? 'Este evento no tiene gastos registrados.' : 'Los gastos de un evento cerrado ya no se modifican.',
                  style: textos.bodySmall,
                ),
            ],
          ),
        );
      },
    );
  }
}
