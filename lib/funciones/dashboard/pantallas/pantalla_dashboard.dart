// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/tema/paleta_rubro.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../logica/cotizacion.dart';
import '../../agenda/widgets/insignia_estado.dart';
import '../../apariencia/widgets/cabecera_viva.dart';
import '../../apariencia/widgets/escena_viva.dart';
import '../../apariencia/widgets/movimiento.dart';
import '../../catalogo/pantallas/pantalla_item.dart';
import '../../clientes_finanzas/pantallas/pantalla_cliente.dart';
import '../../clientes_finanzas/widgets/tarjeta_caja_mes.dart';
import '../../cotizador/acciones_evento.dart';
import '../../cotizador/datos_operacion.dart';
import '../../perfil/widgets/candado.dart';
import '../widgets/entregas_retiros.dart';
import '../widgets/resumen_financiero.dart';
import '../widgets/tablero_avisos.dart';

/// Resumen en tiempo real (DERCAS 9 y 11) y accesos directos.
class PantallaDashboard extends ConsumerWidget {
  const PantallaDashboard({
    super.key,
    required this.alNuevaCotizacion,
    required this.alAbrirPerfil,
  });
  final VoidCallback alNuevaCotizacion;
  final VoidCallback alAbrirPerfil;

  Future<void> _abrir(BuildContext context, Widget pantalla) async {
    final mensaje = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => pantalla),
    );
    if (mensaje != null && context.mounted) avisar(context, mensaje);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ConDatos(
    builder: (context, datos) {
      final hoy = Fechas.ahora();
      final m = Metricas.calcular(datos.eventos.map((e) => e.resumen), hoy);
      final proximos = datos.eventos
          .where((e) => EstadosEvento.bloqueaCapacidad(e.estado) && e.fechaClave.compareTo(hoy) >= 0)
          .toList()
        ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
      final vip = datos.clientes.where((c) => datos.categoriaDe(c) == 'vip').length;
      final textos = Theme.of(context).textTheme;
      final mover = hayMovimiento(context, ref);
      final estilo = ref.watch(proveedorApariencia).estiloPara(datos.negocio.rubro);
      var orden = 0;
      // Entrada escalonada: cada bloque aparece un poco después del anterior.
      Widget entra(Widget w) => EntradaEscalonada(indice: orden++, activo: mover, child: w);
      return ListView(
        // El Dashboard es corto: se construye completo para que las cifras
        // y la escena no se reinicien al desplazarse.
        scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          entra(CabeceraViva(nombre: datos.negocio.nombre, rubro: datos.negocio.rubro, hoy: hoy)),
          const SizedBox(height: 12),
          entra(Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Rebote(activo: mover, child: FilledButton.icon(
                key: const ValueKey('atajo-cotizacion'),
                onPressed: alNuevaCotizacion,
                icon: const Icon(Icons.request_quote_outlined),
                label: const Text('Nueva cotización'),
              )),
              Rebote(activo: mover, child: OutlinedButton.icon(
                key: const ValueKey('atajo-articulo'),
                onPressed: () => _abrir(context, PantallaItem(categorias: datos.negocio.categorias, rubro: datos.negocio.rubro)),
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Agregar artículo'),
              )),
              Rebote(activo: mover, child: OutlinedButton.icon(
                key: const ValueKey('atajo-cliente'),
                onPressed: () => _abrir(context, const PantallaCliente()),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Nuevo cliente'),
              )),
              OutlinedButton.icon(
                onPressed: alAbrirPerfil,
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Perfil del negocio'),
              ),
            ],
          ),
          ),
          const SizedBox(height: 16),
          // Vista operativa del día (v2.17).
          entra(EntregasRetiros(datos: datos, hoy: hoy)),
          const SizedBox(height: 16),
          entra(TableroAvisos(datos: datos, hoy: hoy)),
          const SizedBox(height: 16),
          // Finanzas y Caja del mes: ocultas si el dueño activó "Proteger Finanzas" (v2.16).
          entra(CandadoFinanzas(
            child: Column(children: [
              ResumenFinanciero(eventos: datos.eventos, hoy: hoy, estilo: estilo),
              const SizedBox(height: 16),
              TarjetaCajaMes(eventos: datos.eventos, hoy: hoy, estilo: estilo),
            ]),
          )),
          const SizedBox(height: 12),
          entra(LayoutBuilder(
            builder: (context, c) {
              // Carrusel deslizable de métricas (en pantallas anchas caben las 3).
              final ancho = c.maxWidth >= 600 ? (c.maxWidth - 16) / 3 : c.maxWidth * 0.46;
              final paleta = PaletaRubro.de(estilo);
              Widget tarjeta(String clave, IconData icono, String titulo, Widget valor, Color? fondo) {
                // Ámbar y Lila conservan su significado y llevan texto Azul noche.
                final texto = fondo == null ? context.colorTexto : ColoresEventa.primario;
                return Rebote(
                  activo: mover,
                  child: Container(
                    width: ancho,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: fondo,
                      gradient: fondo == null ? paleta.degradado(oscuro: context.modoOscuro) : null,
                      borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
                      border: Border.all(color: fondo == null ? context.colorBorde : ColoresEventa.superficie.withValues(alpha: 0.5)),
                      boxShadow: context.modoOscuro
                          ? null
                          : [BoxShadow(color: (fondo ?? paleta.acentoA).withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icono, color: texto),
                        const SizedBox(height: 8),
                        FittedBox(child: DefaultTextStyle.merge(style: textos.headlineSmall?.copyWith(color: texto), child: valor)),
                        Text(titulo, style: textos.bodySmall?.copyWith(color: texto)),
                      ],
                    ),
                  ),
                );
              }
              final estiloValor = textos.headlineSmall;
              return SingleChildScrollView(
                key: const ValueKey('carrusel-metricas'),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                clipBehavior: Clip.none,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    tarjeta('metrica-por-cobrar', Icons.account_balance_wallet_outlined, 'Por cobrar (reservas)',
                        CifraAnimada(
                          centavos: m.porCobrar,
                          activo: mover,
                          claveTexto: const ValueKey('metrica-por-cobrar'),
                          estilo: estiloValor?.copyWith(color: ColoresEventa.primario),
                        ),
                        ColoresEventa.ambar),
                    const SizedBox(width: 8),
                    tarjeta('metrica-pendientes', Icons.pending_actions_outlined, 'Cotizaciones pendientes',
                        Text('${m.pendientes}', key: const ValueKey('metrica-pendientes')), ColoresEventa.secundario),
                    const SizedBox(width: 8),
                    tarjeta('metrica-clientes', Icons.people_outline, 'Clientes · VIP',
                        Text('${datos.clientes.length} · $vip', key: const ValueKey('metrica-clientes')), null),
                  ],
                ),
              );
            },
          )),
          const SizedBox(height: 16),
          Text('Próximos eventos agendados (${m.proximos})', style: textos.titleMedium),
          const SizedBox(height: 8),
          if (proximos.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Sin eventos reservados por ahora. Registra un abono en la Agenda para reservar una fecha.'),
              ),
            )
          else
            for (final e in proximos.take(5))
              Card(
                child: ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(e.clienteNombre),
                  subtitle: Text('${Fechas.larga(e.fechaClave)} · Saldo ${Dinero.formatear(e.saldoCentavos)}'),
                  trailing: InsigniaEstado(estado: e.estado),
                ),
              ),
        ],
      );
    },
  );
}
