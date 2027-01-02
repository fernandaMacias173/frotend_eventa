import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/medidas.dart';
import '../../../core/textos_app.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/modelos/gasto.dart';
import '../../../datos/repositorios/gastos_repositorio.dart';
import '../../../logica/cotizacion.dart';
import '../../../logica/finanzas.dart';
import '../../../logica/finanzas_mes.dart';
import '../../../logica/seguimiento.dart';
import '../../agenda/textos_agenda.dart';
import '../../agenda/widgets/insignia_estado.dart';
import '../../cotizador/datos_operacion.dart';
import '../../dashboard/widgets/hoja_seguimiento.dart';
import '../../perfil/widgets/candado.dart';

/// Finanzas por mes (DERCAS 11, v2.35): selector de mes y año y tres
/// pestañas etiquetadas. Usa los eventos que la app ya escucha y solo abre
/// lecturas de gastos para los eventos del mes elegido.
class PantallaFinanzasMes extends StatefulWidget {
  const PantallaFinanzasMes({super.key, required this.hoy});

  /// fechaClave de hoy (Ecuador): fija el mes inicial y qué fechas ya pasaron.
  final String hoy;

  @override
  State<PantallaFinanzasMes> createState() => _PantallaFinanzasMesState();
}

class _PantallaFinanzasMesState extends State<PantallaFinanzasMes> {
  late String _mes = FinanzasMes.mesDe(widget.hoy);

  String get _nombre => context.textos.mesAnio(
        Fechas.nombreMes(int.parse(_mes.substring(5, 7))),
        _mes.substring(0, 4),
      );

  Future<void> _elegirAnio() async {
    final anioActual = int.parse(widget.hoy.substring(0, 4));
    final elegido = await showDialog<int>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(c.textos.finanzasPorMes),
        children: [
          for (var a = anioActual; a >= anioActual - 5; a--)
            SimpleDialogOption(
              key: ValueKey('anio-$a'),
              onPressed: () => Navigator.pop(c, a),
              child: Text('$a'),
            ),
        ],
      ),
    );
    if (elegido != null) setState(() => _mes = '$elegido${_mes.substring(4)}');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final esActual = _mes == FinanzasMes.mesDe(widget.hoy);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.finanzasPorMes),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(key: const ValueKey('pestana-ganancia'), text: t.pestanaGananciaEventos),
              Tab(key: const ValueKey('pestana-cobrado'), text: t.pestanaCobradoMes),
              Tab(key: const ValueKey('pestana-conciliar'), text: t.pestanaPorConciliar),
            ],
          ),
        ),
        // "Proteger Finanzas" (DERCAS 24.1): la pantalla entera se oculta.
        body: CandadoFinanzas(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Medidas.espacioS, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      key: const ValueKey('mes-anterior'),
                      tooltip: t.mesAnterior,
                      onPressed: () => setState(() => _mes = FinanzasMes.desplazar(_mes, -1)),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: TextButton(
                        key: const ValueKey('mes-elegido'),
                        onPressed: _elegirAnio,
                        child: Text(_nombre, style: Theme.of(context).textTheme.titleMedium),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('mes-siguiente'),
                      tooltip: t.mesSiguiente,
                      // Sin meses futuros: aún no hay nada que conciliar.
                      onPressed: esActual ? null : () => setState(() => _mes = FinanzasMes.desplazar(_mes, 1)),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ConDatos(
                  builder: (context, datos) => TabBarView(
                    children: [
                      _GananciaEventos(key: ValueKey('ganancia-$_mes'), eventos: datos.eventos, mes: _mes, nombreMes: _nombre),
                      _CobradoMes(eventos: datos.eventos, mes: _mes, nombreMes: _nombre),
                      _PorConciliar(datos: datos, mes: _mes, nombreMes: _nombre, hoy: widget.hoy),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lista con la ayuda de la pestaña arriba.
class _Lista extends StatelessWidget {
  const _Lista({required this.clave, required this.ayuda, required this.hijos});
  final String clave;
  final String ayuda;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) => ListView(
        key: ValueKey(clave),
        padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioS, Medidas.espacioM, Medidas.espacioL),
        children: [
          Text(ayuda, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          ...hijos,
        ],
      );
}

class _Total extends StatelessWidget {
  const _Total(this.etiqueta, this.centavos, {required this.clave, this.resta = false});
  final String etiqueta;
  final int centavos;
  final String clave;
  final bool resta;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(etiqueta)),
          Text(
            '${resta ? '− ' : ''}${Dinero.formatear(centavos)}',
            key: ValueKey(clave),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      );
}

class _Vacio extends StatelessWidget {
  const _Vacio(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(padding: const EdgeInsets.all(Medidas.espacioM), child: Text(texto, textAlign: TextAlign.center)),
      );
}

/// Ganancia por eventos del mes: misma regla que la Ganancia del Dashboard,
/// aplicada al mes elegido. Escucha solo los gastos de esos eventos.
class _GananciaEventos extends ConsumerStatefulWidget {
  const _GananciaEventos({super.key, required this.eventos, required this.mes, required this.nombreMes});
  final List<Evento> eventos;
  final String mes;
  final String nombreMes;

  @override
  ConsumerState<_GananciaEventos> createState() => _GananciaEventosState();
}

class _GananciaEventosState extends ConsumerState<_GananciaEventos> {
  StreamSubscription<Map<String, List<Gasto>>>? _sub;
  String _ids = '';
  Map<String, List<Gasto>>? _gastos;
  Object? _error;

  Map<String, ResumenEvento> get _resumenes => {for (final e in widget.eventos) e.id: e.resumen};

  void _suscribir({bool forzar = false}) {
    final ids = FinanzasMes.eventosConGastos(_resumenes, widget.mes);
    final clave = ids.join(',');
    if (!forzar && clave == _ids && _sub != null) return;
    _ids = clave;
    _sub?.cancel();
    _error = null;
    _gastos = null;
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
  void didUpdateWidget(_GananciaEventos anterior) {
    super.didUpdateWidget(anterior);
    _suscribir();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final ayuda = t.gananciaEventosMesAyuda(widget.nombreMes);
    if (_error != null) {
      return _Lista(clave: 'lista-ganancia', ayuda: ayuda, hijos: [
        Text(t.errorLeerGastos(ErroresApp.mensajeFirebase(_error!))),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: () => setState(() => _suscribir(forzar: true)), child: Text(t.botonReintentar)),
        ),
      ]);
    }
    final gastos = _gastos;
    if (gastos == null) return const Center(child: CircularProgressIndicator());
    final movimientos = {
      for (final MapEntry(:key, :value) in gastos.entries) key: [for (final g in value) g.movimiento],
    };
    final resumen = ResumenMes.calcular(
      eventos: _resumenes,
      gastosPorEvento: movimientos,
      hoy: FinanzasMes.primerDia(widget.mes),
    );
    final delMes = [
      for (final e in widget.eventos)
        if (gastos.containsKey(e.id)) e,
    ]..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    return _Lista(clave: 'lista-ganancia', ayuda: ayuda, hijos: [
      _Total(t.totalCobrado, resumen.cobradoCentavos, clave: 'mes-cobrado-eventos'),
      _Total(t.totalGastos, resumen.gastosCentavos, clave: 'mes-gastos', resta: true),
      const Divider(),
      _Total(t.gananciaNetaReal, resumen.gananciaCentavos, clave: 'mes-ganancia'),
      const SizedBox(height: 12),
      if (delMes.isEmpty)
        _Vacio(t.sinEventosMes(widget.nombreMes))
      else
        for (final e in delMes)
          Card(
            child: ListTile(
              key: ValueKey('mes-evento-${e.id}'),
              title: Text(e.clienteNombre.trim().isEmpty ? t.seguimientoSinCliente : e.clienteNombre),
              subtitle: Text(t.eventoGananciaDetalle(
                Fechas.larga(e.fechaClave),
                Dinero.formatear(e.totalPagadoCentavos),
                Dinero.formatear(Rentabilidad.calcular(cobradoCentavos: 0, gastos: movimientos[e.id] ?? const []).gastosCentavos),
              )),
              trailing: InsigniaEstado(estado: e.estado),
            ),
          ),
    ]);
  }
}

/// Cobrado en el mes: pagos por su fecha real (hora de Ecuador). Sin lecturas
/// nuevas: los pagos van dentro de cada evento.
class _CobradoMes extends StatelessWidget {
  const _CobradoMes({required this.eventos, required this.mes, required this.nombreMes});
  final List<Evento> eventos;
  final String mes;
  final String nombreMes;

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final cobrado = FinanzasMes.cobrado([
      for (final e in eventos)
        for (final p in e.pagos)
          PagoDelMes(
            eventoId: e.id,
            clienteNombre: e.clienteNombre,
            fechaClaveEvento: e.fechaClave,
            fechaClave: Fechas.fechaClave(p.fecha.toDate()),
            montoCentavos: p.montoCentavos,
            metodoPago: p.metodoPago,
          ),
    ], mes);
    return _Lista(clave: 'lista-cobrado', ayuda: t.cobradoMesAyuda(nombreMes), hijos: [
      _Total(t.pestanaCobradoMes, cobrado.totalCentavos, clave: 'mes-cobrado-pagos'),
      for (final MapEntry(:key, :value) in cobrado.porMetodo.entries)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(children: [
            Expanded(child: Text(metodoPago(t, key), style: Theme.of(context).textTheme.bodySmall)),
            Text(Dinero.formatear(value), style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      const SizedBox(height: 12),
      if (cobrado.pagos.isEmpty)
        _Vacio(t.sinPagosMes(nombreMes))
      else
        for (final (i, p) in cobrado.pagos.indexed)
          Card(
            child: ListTile(
              key: ValueKey('mes-pago-$i'),
              title: Text(p.clienteNombre.trim().isEmpty ? t.seguimientoSinCliente : p.clienteNombre),
              subtitle: Text(t.pagoDeEvento(Fechas.larga(p.fechaClave), Fechas.larga(p.fechaClaveEvento))),
              trailing: Text(Dinero.formatear(p.montoCentavos)),
            ),
          ),
    ]);
  }
}

/// Pendientes / por conciliar del mes: reservas con saldo y cotizaciones con
/// fecha pasada. Cada una abre su cotización.
class _PorConciliar extends StatelessWidget {
  const _PorConciliar({required this.datos, required this.mes, required this.nombreMes, required this.hoy});
  final DatosOperacion datos;
  final String mes;
  final String nombreMes;
  final String hoy;

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final c = FinanzasMes.conciliar(datos.eventos.map(fichaDe), mes, hoy);
    Widget fila(FichaSeguimiento f, String detalle) => Card(
          child: ListTile(
            key: ValueKey('conciliar-${f.id}'),
            title: Text(f.clienteNombre.trim().isEmpty ? t.seguimientoSinCliente : f.clienteNombre),
            // Reserva o cotización cuya fecha ya pasó: hay que conciliarla.
            subtitle: Text([detalle, if (Seguimiento.vencido(f, hoy)) t.seguimientoFechaPasada].join('\n')),
            trailing: InsigniaEstado(estado: f.estado),
            onTap: () => abrirCotizacionDe(context, datos, f.id),
          ),
        );
    return _Lista(clave: 'lista-conciliar', ayuda: t.conciliarMesAyuda(nombreMes), hijos: [
      if (c.vacia) _Vacio(t.sinConciliarMes(nombreMes)),
      if (c.reservasConSaldo.isNotEmpty) ...[
        Text(t.reservasConSaldo(Dinero.formatear(c.saldoCentavos)),
            key: const ValueKey('mes-saldo'), style: Theme.of(context).textTheme.titleSmall),
        for (final f in c.reservasConSaldo)
          fila(f, t.seguimientoSaldoEvento(
            Fechas.larga(f.fechaClave), Dinero.formatear(f.saldoCentavos), Dinero.formatear(f.totalCentavos))),
        const SizedBox(height: 12),
      ],
      if (c.cotizacionesVencidas.isNotEmpty) ...[
        Text(t.cotizacionesVencidas, style: Theme.of(context).textTheme.titleSmall),
        for (final f in c.cotizacionesVencidas)
          fila(f, t.seguimientoDetalle(Fechas.larga(f.fechaClave), Dinero.formatear(f.totalCentavos))),
      ],
    ]);
  }
}
