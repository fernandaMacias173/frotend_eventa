// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../logica/cotizacion.dart';
import '../../agenda/widgets/insignia_estado.dart';
import '../../catalogo/pantallas/pantalla_item.dart';
import '../../clientes_finanzas/pantallas/pantalla_cliente.dart';
import '../../cotizador/acciones_evento.dart';
import '../../cotizador/datos_operacion.dart';
import '../widgets/resumen_financiero.dart';
import '../widgets/tablero_avisos.dart';

/// Resumen en tiempo real (DERCAS 9 y 11) y accesos directos.
class PantallaDashboard extends StatelessWidget {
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
  Widget build(BuildContext context) => ConDatos(
    builder: (context, datos) {
      final hoy = Fechas.ahora();
      final m = Metricas.calcular(datos.eventos.map((e) => e.resumen), hoy);
      final proximos = datos.eventos
          .where((e) => EstadosEvento.bloqueaCapacidad(e.estado) && e.fechaClave.compareTo(hoy) >= 0)
          .toList()
        ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
      final vip = datos.clientes.where((c) => datos.categoriaDe(c) == 'vip').length;
      final textos = Theme.of(context).textTheme;
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text('Hola, ${datos.negocio.nombre}', style: textos.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                key: const ValueKey('atajo-cotizacion'),
                onPressed: alNuevaCotizacion,
                icon: const Icon(Icons.request_quote_outlined),
                label: const Text('Nueva cotización'),
              ),
              OutlinedButton.icon(
                key: const ValueKey('atajo-articulo'),
                onPressed: () => _abrir(context, PantallaItem(categorias: datos.negocio.categorias, rubro: datos.negocio.rubro)),
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Agregar artículo'),
              ),
              OutlinedButton.icon(
                key: const ValueKey('atajo-cliente'),
                onPressed: () => _abrir(context, const PantallaCliente()),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Nuevo cliente'),
              ),
              OutlinedButton.icon(
                onPressed: alAbrirPerfil,
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Perfil del negocio'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TableroAvisos(datos: datos, hoy: hoy),
          const SizedBox(height: 16),
          ResumenFinanciero(eventos: datos.eventos, hoy: hoy),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, c) {
              final ancho = c.maxWidth >= 600 ? (c.maxWidth - 16) / 3 : (c.maxWidth - 8) / 2;
              Widget tarjeta(String clave, IconData icono, String titulo, String valor, Color fondo) => SizedBox(
                width: ancho,
                child: Card(
                  color: fondo,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icono, color: ColoresEventa.primario),
                        const SizedBox(height: 8),
                        FittedBox(
                          child: Text(valor, key: ValueKey(clave), style: textos.headlineSmall?.copyWith(color: ColoresEventa.primario)),
                        ),
                        Text(titulo, style: textos.bodySmall?.copyWith(color: ColoresEventa.primario)),
                      ],
                    ),
                  ),
                ),
              );
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  tarjeta('metrica-por-cobrar', Icons.account_balance_wallet_outlined, 'Por cobrar (reservas)',
                      Dinero.formatear(m.porCobrar), ColoresEventa.ambar),
                  tarjeta('metrica-pendientes', Icons.pending_actions_outlined, 'Cotizaciones pendientes',
                      '${m.pendientes}', ColoresEventa.secundario),
                  tarjeta('metrica-clientes', Icons.people_outline, 'Clientes · VIP',
                      '${datos.clientes.length} · $vip', ColoresEventa.superficie),
                ],
              );
            },
          ),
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
