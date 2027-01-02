// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/escritorio.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/textos_app.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/tema/paleta_rubro.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../logica/apariencia.dart';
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
import '../widgets/hoja_seguimiento.dart';
import '../widgets/resumen_financiero.dart';
import '../widgets/tablero_avisos.dart';
import '../widgets/tarjeta_metrica.dart';

/// Resumen en tiempo real (DERCAS 9 y 11) y accesos directos.
class PantallaDashboard extends ConsumerWidget {
  const PantallaDashboard({
    super.key,
    required this.alNuevaCotizacion,
    required this.alAbrirPerfil,
    this.alIrA,
  });
  final VoidCallback alNuevaCotizacion;
  final VoidCallback alAbrirPerfil;

  /// Abre la pestaña Clientes y Finanzas (4) desde la métrica de clientes
  /// (v2.18). Null: esa métrica no navega. "Por cobrar" y "Pendientes" abren
  /// siempre su hoja de detalle.
  final ValueChanged<int>? alIrA;

  Future<void> _abrir(BuildContext context, Widget pantalla) async {
    final mensaje = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => pantalla),
    );
    if (mensaje != null && context.mounted) avisar(context, mensaje);
  }

  /// Las tres métricas tocables (v2.18), iguales en teléfono y computadora.
  /// Con valor 0 explican en vez de navegar. "Por cobrar" y "Pendientes" abren
  /// su detalle en una hoja inferior (drill-down); "Clientes" abre la pestaña.
  /// Con "Proteger Finanzas" (DERCAS 24.1) la cifra de "Por cobrar" se oculta y
  /// las dos hojas, que muestran montos, piden antes la huella o el PIN.
  List<Widget> _metricas(BuildContext context, WidgetRef ref, DatosOperacion datos, Metricas m, String hoy, int vip,
      double ancho, PaletaRubro paleta, bool mover) {
    final t = context.textos;
    final ir = alIrA;
    final oculto = finanzasOcultas(ref);
    final estiloCifra = Theme.of(context).textTheme.headlineSmall?.copyWith(color: ColoresEventa.primario);
    VoidCallback tocar(bool vacia, String avisoVacio, VoidCallback abrir) =>
        () => vacia ? avisar(context, avisoVacio) : abrir();
    VoidCallback protegido(bool Function() vacia, String avisoVacio, VoidCallback abrir) =>
        () => conFinanzasAbiertas(context, ref, () => vacia() ? avisar(context, avisoVacio) : abrir());
    return [
      TarjetaMetrica(
        clave: 'metrica-por-cobrar',
        icono: Icons.account_balance_wallet_outlined,
        titulo: t.metricaPorCobrar,
        valor: oculto
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.lock_outline, size: 18, color: ColoresEventa.primario),
                const SizedBox(width: 4),
                Text(t.cifraOculta, key: const ValueKey('metrica-por-cobrar'), style: estiloCifra),
              ])
            : CifraAnimada(
                centavos: m.porCobrar,
                activo: mover,
                claveTexto: const ValueKey('metrica-por-cobrar'),
                estilo: estiloCifra,
              ),
        fondo: ColoresEventa.ambar,
        ancho: ancho,
        paleta: paleta,
        mover: mover,
        // Oculto: no se revela si es 0 hasta que el dueño se identifique.
        alTocar: protegido(() => m.porCobrar == 0, t.metricaPorCobrarVacia, () => abrirPorCobrar(context, datos)),
      ),
      const SizedBox(width: 8),
      TarjetaMetrica(
        clave: 'metrica-pendientes',
        icono: Icons.pending_actions_outlined,
        titulo: t.metricaPendientes,
        valor: Text('${m.pendientes}', key: const ValueKey('metrica-pendientes')),
        fondo: ColoresEventa.secundario,
        ancho: ancho,
        paleta: paleta,
        mover: mover,
        // La cantidad no es un monto; la hoja sí muestra totales.
        alTocar: m.pendientes == 0
            ? tocar(true, t.metricaPendientesVacia, () {})
            : protegido(() => false, t.metricaPendientesVacia, () => abrirPendientes(context, datos, hoy)),
      ),
      const SizedBox(width: 8),
      TarjetaMetrica(
        clave: 'metrica-clientes',
        icono: Icons.people_outline,
        titulo: t.metricaClientes,
        valor: Text('${datos.clientes.length} · $vip', key: const ValueKey('metrica-clientes')),
        fondo: null,
        ancho: ancho,
        paleta: paleta,
        mover: mover,
        alTocar: ir == null ? null : tocar(datos.clientes.isEmpty, t.metricaClientesVacia, () => ir(4)),
      ),
    ];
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
      final t = context.textos;
      final mover = hayMovimiento(context, ref);
      final estilo = ref.watch(proveedorApariencia).estiloPara(datos.negocio.rubro);
      var orden = 0;
      // Entrada escalonada: cada bloque aparece un poco después del anterior.
      Widget entra(Widget w) => EntradaEscalonada(indice: orden++, activo: mover, child: w);
      // Computadora (etapa 6): el día a la izquierda y el dinero a la derecha.
      final escritorio = Escritorio.activo(context);
      return ListView(
        // El Dashboard es corto: se construye completo para que las cifras
        // y la escena no se reinicien al desplazarse.
        scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
        padding: escritorio ? const EdgeInsets.fromLTRB(24, 0, 24, 48) : const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          entra(CabeceraViva(nombre: datos.negocio.nombre, rubro: datos.negocio.rubro, hoy: hoy)),
          const SizedBox(height: 12),
          // Accesos rápidos: una fila simétrica de 4 botones iguales.
          entra(Row(
            children: [
              for (final (i, a) in [
                (const ValueKey('atajo-cotizacion'), Icons.request_quote_outlined, t.atajoCotizar, t.atajoCotizarDescripcion, alNuevaCotizacion),
                (const ValueKey('atajo-articulo'), Icons.add_box_outlined, t.atajoArticulo, t.atajoArticuloDescripcion,
                    () => _abrir(context, PantallaItem(categorias: datos.negocio.categorias, rubro: datos.negocio.rubro))),
                (const ValueKey('atajo-cliente'), Icons.person_add_alt_1_outlined, t.atajoCliente, t.atajoClienteDescripcion,
                    () => _abrir(context, const PantallaCliente())),
                (const ValueKey('atajo-perfil'), Icons.storefront_outlined, t.atajoPerfil, t.perfilNegocio, alAbrirPerfil),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Rebote(
                    activo: mover,
                    child: _AccesoRapido(clave: a.$1, icono: a.$2, etiqueta: a.$3, descripcion: a.$4, alTocar: a.$5, principal: i == 0),
                  ),
                ),
              ],
            ],
          )),
          if (!escritorio) ...[
          const SizedBox(height: 16),
          // Vista operativa del día (v2.17).
          entra(EntregasRetiros(datos: datos, hoy: hoy)),
          const SizedBox(height: 16),
          entra(TableroAvisos(datos: datos, hoy: hoy)),
          const SizedBox(height: 16),
          // Finanzas y Caja del mes: ocultas si el dueño activó "Proteger Finanzas" (v2.16).
          entra(CandadoFinanzas(
            // Una sola tarjeta: Ganancia Neta, Cobrado/Gastos y la fila de la
            // Caja, que abre su detalle en una hoja inferior.
            child: ResumenFinanciero(
              eventos: datos.eventos,
              hoy: hoy,
              estilo: estilo,
              pie: TarjetaCajaMes(eventos: datos.eventos, hoy: hoy, compacta: true),
            ),
          )),
          const SizedBox(height: 12),
          entra(LayoutBuilder(
            builder: (context, c) {
              // Carrusel deslizable de métricas (en pantallas anchas caben las 3).
              // En teléfono, las dos primeras tarjetas (y su flecha ›) quedan a
              // la izquierda de la franja del micrófono (v2.18): la lista tiene
              // 16 dp de margen y se dejan 8 dp de aire antes del botón.
              final ancho = c.maxWidth >= 600
                  ? (c.maxWidth - 16) / 3
                  : ((c.maxWidth + 16 - PosicionMicrofono.franjaDerecha - 8 - 8) / 2).clamp(112.0, c.maxWidth * 0.46);
              return SingleChildScrollView(
                key: const ValueKey('carrusel-metricas'),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                clipBehavior: Clip.none,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _metricas(context, ref, datos, m, hoy, vip, ancho, PaletaRubro.de(estilo), mover),
                ),
              );
            },
          )),
          const SizedBox(height: 16),
          Text(t.proximosEventos('${m.proximos}'), style: textos.titleMedium),
          const SizedBox(height: 8),
          if (proximos.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t.proximosVacio),
              ),
            )
          else
            for (final e in proximos.take(5))
              Card(
                child: ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(e.clienteNombre),
                  subtitle: Text(t.proximoDetalle(Fechas.larga(e.fechaClave), Dinero.formatear(e.saldoCentavos))),
                  trailing: InsigniaEstado(estado: e.estado),
                ),
              ),
          ] else ...[
          const SizedBox(height: 16),
          entra(LayoutBuilder(
            builder: (context, c) {
              // Carrusel deslizable de métricas (en pantallas anchas caben las 3).
              // En teléfono, las dos primeras tarjetas (y su flecha ›) quedan a
              // la izquierda de la franja del micrófono (v2.18): la lista tiene
              // 16 dp de margen y se dejan 8 dp de aire antes del botón.
              final ancho = c.maxWidth >= 600
                  ? (c.maxWidth - 16) / 3
                  : ((c.maxWidth + 16 - PosicionMicrofono.franjaDerecha - 8 - 8) / 2).clamp(112.0, c.maxWidth * 0.46);
              return SingleChildScrollView(
                key: const ValueKey('carrusel-metricas'),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                clipBehavior: Clip.none,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _metricas(context, ref, datos, m, hoy, vip, ancho, PaletaRubro.de(estilo), mover),
                ),
              );
            },
          )),
          const SizedBox(height: 20),
          ColumnasEscritorio(
            izquierda: [
          // Vista operativa del día (v2.17).
          entra(EntregasRetiros(datos: datos, hoy: hoy)),
          entra(TableroAvisos(datos: datos, hoy: hoy)),
            ],
            derecha: [
          // Finanzas y Caja del mes: ocultas si el dueño activó "Proteger Finanzas" (v2.16).
          entra(CandadoFinanzas(
            // Una sola tarjeta: Ganancia Neta, Cobrado/Gastos y la fila de la
            // Caja, que abre su detalle en una hoja inferior.
            child: ResumenFinanciero(
              eventos: datos.eventos,
              hoy: hoy,
              estilo: estilo,
              pie: TarjetaCajaMes(eventos: datos.eventos, hoy: hoy, compacta: true),
            ),
          )),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.proximosEventos('${m.proximos}'), style: textos.titleMedium),
          const SizedBox(height: 8),
          if (proximos.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t.proximosVacio),
              ),
            )
          else
            for (final e in proximos.take(5))
              Card(
                child: ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(e.clienteNombre),
                  subtitle: Text(t.proximoDetalle(Fechas.larga(e.fechaClave), Dinero.formatear(e.saldoCentavos))),
                  trailing: InsigniaEstado(estado: e.estado),
                ),
              ),
              ]),
            ],
          ),
          ],
        ],
      );
    },
  );
}

/// Acceso rápido del Inicio: ícono en círculo y etiqueta corta, mismo
/// tamaño para los 4. "Cotizar" va destacado en Azul noche (botón principal).
class _AccesoRapido extends StatelessWidget {
  const _AccesoRapido({
    required this.clave,
    required this.icono,
    required this.etiqueta,
    required this.descripcion,
    required this.alTocar,
    this.principal = false,
  });
  final Key clave;
  final IconData icono;
  final String etiqueta;
  final String descripcion;
  final VoidCallback alTocar;
  final bool principal;

  @override
  Widget build(BuildContext context) {
    // Principal: Azul noche con texto blanco (Lila en modo oscuro, texto Azul noche).
    final fondo = principal
        ? (context.modoOscuro ? ColoresEventa.secundario : ColoresEventa.primario)
        : context.colorTarjeta;
    final texto = principal
        ? (context.modoOscuro ? ColoresEventa.primario : ColoresEventa.superficie)
        : context.colorTexto;
    final circulo = principal ? texto.withValues(alpha: 0.16) : ColoresEventa.secundario.withValues(alpha: 0.35);
    return Semantics(
      button: true,
      label: descripcion,
      excludeSemantics: true,
      onTap: alTocar,
      child: Tooltip(
        message: descripcion,
        excludeFromSemantics: true,
        child: Material(
          color: fondo,
          borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
          child: InkWell(
            key: clave,
            onTap: alTocar,
            borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
            child: Container(
              constraints: const BoxConstraints(minHeight: 84),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
                border: principal ? null : Border.all(color: context.colorBorde),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: circulo, shape: BoxShape.circle),
                    child: Icon(icono, color: texto, size: 22),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      etiqueta,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: texto, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
