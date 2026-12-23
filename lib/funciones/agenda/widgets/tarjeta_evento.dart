// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/evento.dart';
import '../../../logica/cotizacion.dart';
import 'insignia_estado.dart';
import '../../../core/textos_app.dart';

/// Evento o cotización del día: cliente, estado, cobro y dirección.
/// Toda la tarjeta abre la ficha con sus acciones.
class TarjetaEvento extends StatelessWidget {
  const TarjetaEvento({
    super.key,
    required this.evento,
    required this.alAbrir,
    this.nota,
    this.conAcciones = false,
    this.alCobrar,
    this.alWhatsapp,
    this.alHojaRuta,
  });
  final Evento evento;
  final VoidCallback alAbrir;

  /// Muestra la fila de acciones rápidas de 48 dp (v2.17). Una acción sin
  /// callback se ve deshabilitada (p. ej. Cobrar sin saldo pendiente).
  final bool conAcciones;
  final VoidCallback? alCobrar;
  final VoidCallback? alWhatsapp;
  final VoidCallback? alHojaRuta;

  /// Aviso extra, p. ej. el día en que empezó un alquiler por días.
  final String? nota;

  @override
  Widget build(BuildContext context) {
    final e = evento;
    final texto = Theme.of(context).textTheme;
    final t = context.textos;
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
                          e.items.length == 1 ? t.unArticulo : t.variosArticulos('${e.items.length}'),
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
                        decoration: cancelado
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  if (!cancelado && e.saldoCentavos > 0)
                    Text(
                      t.saldoValor(Dinero.formatear(e.saldoCentavos)),
                      style: texto.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Semantics(
                label: t.cobradoPorcentaje('${(cobrado * 100).floor()}'),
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
                t.pagadoValor(Dinero.formatear(e.totalPagadoCentavos)),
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
              if (conAcciones) ...[
                const SizedBox(height: 8),
                const Divider(height: 1),
                Row(
                  children: [
                    _AccionRapida(
                      clave: 'cobrar-${e.id}',
                      icono: Icons.payments_outlined,
                      texto: t.accionCobrar,
                      alTocar: alCobrar,
                    ),
                    _AccionRapida(
                      clave: 'whatsapp-${e.id}',
                      icono: Icons.chat_outlined,
                      texto: 'WhatsApp',
                      alTocar: alWhatsapp,
                      destacada: true,
                    ),
                    _AccionRapida(
                      clave: 'ruta-${e.id}',
                      icono: Icons.checklist_rtl_outlined,
                      texto: t.accionRuta,
                      alTocar: alHojaRuta,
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
    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty);
    final letras = partes.take(2).map((p) => p[0].toUpperCase()).join();
    return letras.isEmpty ? '?' : letras;
  }
}

/// Botón de acción rápida: 48 dp de alto como mínimo (zona táctil, 19.6).
class _AccionRapida extends StatelessWidget {
  const _AccionRapida({
    required this.clave,
    required this.icono,
    required this.texto,
    required this.alTocar,
    this.destacada = false,
  });
  final String clave;
  final IconData icono;
  final String texto;
  final VoidCallback? alTocar;

  /// WhatsApp (v2.23): el ícono va en un círculo Menta.
  final bool destacada;

  @override
  Widget build(BuildContext context) => Expanded(
    // Ícono arriba y texto abajo: "WhatsApp" cabe completo en 360 dp.
    child: TextButton(
      key: ValueKey(clave),
      onPressed: alTocar,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        foregroundColor: context.colorTexto,
        textStyle: Theme.of(context).textTheme.labelMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (destacada && alTocar != null)
            Container(
              width: 32,
              height: 26,
              decoration: BoxDecoration(color: ColoresEventa.terciario, borderRadius: BorderRadius.circular(13)),
              child: Icon(icono, size: 18, color: ColoresEventa.primario),
            )
          else
            Icon(icono, size: 22),
          const SizedBox(height: 2),
          Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );
}
