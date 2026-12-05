// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/evento.dart';
import '../../../logica/cotizacion.dart';
import 'insignia_estado.dart';

/// Evento o cotización del día: cliente, estado, cobro y dirección.
/// Toda la tarjeta abre la ficha con sus acciones.
class TarjetaEvento extends StatelessWidget {
  const TarjetaEvento({
    super.key,
    required this.evento,
    required this.alAbrir,
    this.nota,
  });
  final Evento evento;
  final VoidCallback alAbrir;

  /// Aviso extra, p. ej. el día en que empezó un alquiler por días.
  final String? nota;

  @override
  Widget build(BuildContext context) {
    final e = evento;
    final texto = Theme.of(context).textTheme;
    final cobrado = e.totalCentavos <= 0
        ? 0.0
        : (e.totalPagadoCentavos / e.totalCentavos).clamp(0.0, 1.0);
    final cancelado = e.estado == EstadosEvento.cancelado;
    return Material(
      color: context.colorTarjeta,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: ValueKey('evento-${e.id}'),
        borderRadius: BorderRadius.circular(20),
        onTap: alAbrir,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: ColoresEventa.secundario,
                    child: Text(
                      _iniciales(e.clienteNombre),
                      style: const TextStyle(
                        color: ColoresEventa.primario,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.clienteNombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: texto.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${e.items.length} '
                          '${e.items.length == 1 ? 'artículo' : 'artículos'}',
                          style: texto.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(child: InsigniaEstado(estado: e.estado)),
                ],
              ),
              if (nota != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.date_range_outlined, size: 18),
                    const SizedBox(width: 6),
                    Expanded(child: Text(nota!, style: texto.bodyMedium)),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      Dinero.formatear(e.totalCentavos),
                      style: texto.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: cancelado ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (!cancelado && e.saldoCentavos > 0)
                    Text(
                      'Saldo ${Dinero.formatear(e.saldoCentavos)}',
                      style: texto.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Semantics(
                label: 'Cobrado ${(cobrado * 100).floor()} %',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: cobrado,
                    minHeight: 8,
                    color: ColoresEventa.terciario,
                    backgroundColor: context.colorSuave,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pagado ${Dinero.formatear(e.totalPagadoCentavos)}',
                style: texto.bodyMedium,
              ),
              if (e.direccionReferencia.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        e.direccionReferencia,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: texto.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _iniciales(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letras = partes.take(2).map((p) => p[0].toUpperCase()).join();
    return letras.isEmpty ? '?' : letras;
  }
}
