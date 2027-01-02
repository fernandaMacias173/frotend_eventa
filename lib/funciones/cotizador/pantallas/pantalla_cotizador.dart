import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/plataforma.dart';
import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/cliente.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/repositorios/eventos_repositorio.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../logica/analisis_ventas.dart';
import '../../../logica/cotizacion.dart';
import '../../../datos/servicios/seguridad_servicio.dart';
import '../../../logica/hoja_ruta.dart';
import '../../../logica/maqueta/adorno_maqueta.dart';
import '../../../logica/perfil_rubro.dart';
import '../../../logica/ubicacion.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../agenda/mensajes_cliente.dart';
import '../../agenda/acciones_rapidas.dart' show escribirWhatsapp, whatsappDe;
import '../../agenda/widgets/boton_whatsapp.dart';
import '../../apariencia/widgets/fondo_rubro.dart';
import '../../agenda/widgets/ubicacion_entrega.dart';
import '../../catalogo/widgets/filtro_categorias.dart';
import '../../clientes_finanzas/widgets/insignia_categoria.dart';
import '../../maqueta/maqueta_controlador.dart' show ResultadoMaqueta;
import '../../maqueta/pantallas/pantalla_maqueta.dart';
import '../acciones_evento.dart';
import '../cotizacion_pendiente.dart';
import '../datos_operacion.dart';
import '../widgets/barra_combos.dart';
import '../widgets/lista_articulos.dart';
import '../widgets/selector_cliente.dart';
import '../../../core/textos_app.dart';
import '../textos_cotizador.dart';
import '../../agenda/textos_agenda.dart';

/// Cotizador One-Touch (DERCAS 13 y 14). Como pestaña crea cotizaciones;
/// con [evento] edita un Borrador o una Enviada y vuelve atrás al guardar.
class PantallaCotizador extends StatelessWidget {
  const PantallaCotizador({super.key, this.evento, this.fechaInicial});
  final Evento? evento;

  /// `fechaClave` propuesta al agendar desde un día del calendario.
  final String? fechaInicial;

  @override
  Widget build(BuildContext context) {
    final cuerpo = ConDatos(
      builder: (_, datos) =>
          _Formulario(datos: datos, evento: evento, fechaInicial: fechaInicial),
    );
    if (evento == null && fechaInicial == null) return cuerpo;
    return Scaffold(
      appBar: AppBar(
        title: Text(evento == null ? context.textos.nuevaCotizacion : context.textos.editarCotizacion),
      ),
      body: FondoRubro(child: cuerpo),
    );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({required this.datos, this.evento, this.fechaInicial});
  final DatosOperacion datos;
  final Evento? evento;
  final String? fechaInicial;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  String? _clienteId;
  String _clienteNombre = '';
  String? _fechaClave;
  final _direccion = TextEditingController();
  Coordenadas? _gps;
  final _notas = TextEditingController();
  final _descuento = TextEditingController();
  // Transporte / envío cobrado al cliente (v2.23).
  _ModoEnvio _modoEnvio = _ModoEnvio.ninguno;
  final _conceptoEnvio = TextEditingController();
  final _montoEnvio = TextEditingController();
  final _lineas = <String, LineaCotizacion>{};

  /// Tope local de las piezas nuevas que vinieron de la Maqueta (v2.29):
  /// clave de la pieza → unidades máximas. No se guarda en Firestore.
  final _topesPiezas = <String, int>{};
  String? _categoria;
  bool _guardando = false;
  String? _error;
  String? _guardadoId;

  DatosOperacion get _datos => widget.datos;

  @override
  void initState() {
    super.initState();
    final e = widget.evento;
    if (e != null) {
      _clienteId = e.clienteId;
      _clienteNombre = e.clienteNombre;
      _fechaClave = e.fechaClave;
      _direccion.text = e.direccionReferencia;
      _gps = e.gps;
      _notas.text = e.notas;
      if (e.descuentoCentavos > 0) {
        _descuento.text = Dinero.aTextoEditable(e.descuentoCentavos);
      }
      _modoEnvio = e.envio.gratis
          ? _ModoEnvio.gratis
          : (e.envio.cobrado ? _ModoEnvio.cobrar : _ModoEnvio.ninguno);
      if (e.envio.cobrado) {
        _conceptoEnvio.text = e.envio.concepto;
        _montoEnvio.text = Dinero.aTextoEditable(e.envio.costoCentavos);
      }
      // Varias líneas del mismo artículo (piezas con precio propio, v2.29)
      // no se pisan: cada una conserva su clave.
      _lineas.addAll(ClavesLinea.desdeGuardadas(e.items, {for (final i in _datos.items) i.id: i.nombre}));
    } else {
      _fechaClave = widget.fechaInicial;
      final pendiente = ref.read(proveedorCotizacionPendiente);
      if (pendiente != null) {
        final c = _datos.cliente(pendiente.id);
        if (c != null) _usarCliente(c);
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_direccion, _notas, _descuento, _conceptoEnvio, _montoEnvio]) {
      c.dispose();
    }
    super.dispose();
  }

  void _usarCliente(Cliente c) {
    _clienteId = c.id;
    _clienteNombre = c.nombre;
    // Autocompleta la dirección del cliente; editable solo para este evento (14.1).
    if (_direccion.text.trim().isEmpty) {
      _direccion.text = c.direccionReferencia;
      _gps = c.gps;
    } else if (_gps == null && _direccion.text.trim() == c.direccionReferencia.trim()) {
      // Misma dirección del cliente: también se copia su punto GPS (F12).
      _gps = c.gps;
    }
  }

  Future<void> _elegirCliente() async {
    final c = await elegirCliente(context, _datos.clientes);
    if (c != null) setState(() => _usarCliente(c));
  }

  void _quitarCliente() {
    ref.read(proveedorCotizacionPendiente.notifier).limpiar();
    setState(() {
      _clienteId = null;
      _clienteNombre = '';
    });
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final actual = _fechaClave == null ? hoy : DateTime.parse(_fechaClave!);
    final dia = await showDatePicker(
      context: context,
      initialDate: actual.isBefore(hoy) ? hoy : actual,
      firstDate: DateTime(hoy.year, hoy.month, hoy.day),
      lastDate: DateTime(hoy.year + 3),
      helpText: context.textos.fechaEvento,
    );
    if (dia != null) {
      setState(
        () => _fechaClave = Fechas.fechaClave(Fechas.mediodiaEcuador(dia)),
      );
    }
  }

  Future<void> _elegirHora() async {
    final actual = ValidacionHojaRuta.horaDeNotas(_notas.text);
    final p = actual.isEmpty ? const [12, 0] : actual.split(':').map(int.parse).toList();
    final h = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: p[0], minute: p[1]),
      helpText: context.textos.horaServicio,
    );
    if (h == null || !mounted) return;
    final texto = '${h.hour.toString().padLeft(2, '0')}:${h.minute.toString().padLeft(2, '0')}';
    setState(() => _notas.text = ValidacionHojaRuta.conHora(_notas.text, texto));
  }

  Widget _horaServicio() {
    final hora = ValidacionHojaRuta.horaDeNotas(_notas.text);
    return ListTile(
      key: const ValueKey('hora-servicio'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.room_service_outlined),
      title: Text(context.textos.horaServicio),
      subtitle: Text(hora.isEmpty ? context.textos.horaServicioSinDefinir : hora),
      onTap: _elegirHora,
      trailing: hora.isEmpty
          ? const Icon(Icons.schedule)
          : IconButton(
              key: const ValueKey('quitar-hora-servicio'),
              tooltip: context.textos.quitarHoraServicio,
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _notas.text = ValidacionHojaRuta.conHora(_notas.text, '')),
            ),
    );
  }

  int get _descuentoCentavos => Dinero.aCentavos(_descuento.text) ?? 0;
  Envio get _envio => switch (_modoEnvio) {
        _ModoEnvio.ninguno => Envio.ninguno,
        _ModoEnvio.gratis => Envio.cortesia,
        _ModoEnvio.cobrar => Envio(
            costoCentavos: Dinero.aCentavos(_montoEnvio.text) ?? 0,
            concepto: _conceptoEnvio.text.trim(),
          ),
      };
  Totales get _totales =>
      Totales.de(_lineas.values.toList(), _descuentoCentavos, envio: _envio);

  String? get _alerta => _fechaClave == null || _lineas.isEmpty
      ? null
      : alertaCapacidadTraducida(
          context.textos,
          _datos.capacidad(
            fechaClave: _fechaClave!,
            lineas: _lineas.values.toList(),
            excluirId: widget.evento?.id ?? _guardadoId,
          ),
        );

  List<VentaEvento> get _ventas => [
        for (final e in _datos.eventos)
          if (e.id != (widget.evento?.id ?? _guardadoId))
            VentaEvento(estado: e.estado, fechaClave: e.fechaClave, lineas: e.items, totalCentavos: e.totalCentavos),
      ];

  /// Venta cruzada (v2.26): lo que suele ir con lo elegido, con un toque se
  /// agrega 1 unidad. No sugiere lo agotado ese día.
  Widget _ventaCruzada(BuildContext context) {
    if (_lineas.isEmpty) return const SizedBox.shrink();
    final porId = {for (final i in _datos.items) i.id: i};
    final libres = _fechaClave == null ? null : _datos.libres(_fechaClave!, excluirId: widget.evento?.id ?? _guardadoId);
    final ids = AnalisisVentas.complementos(
      elegidos: {for (final l in _lineas.values) l.inventarioId},
      eventos: _ventas,
      catalogo: [
        for (final i in _datos.items)
          ArticuloVenta(id: i.id, nombre: i.nombre, categoria: i.categoria, activo: i.activo && (libres?[i.id] ?? 1) > 0),
      ],
    );
    if (ids.isEmpty) return const SizedBox.shrink();
    final textos = Theme.of(context).textTheme;
    return Padding(
      key: const ValueKey('venta-cruzada'),
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.auto_awesome_outlined, size: 18),
            const SizedBox(width: 6),
            Text(context.textos.sueleIrConEsto, style: textos.titleSmall),
          ]),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final id in ids)
              ActionChip(
                key: ValueKey('sugerencia-$id'),
                avatar: const Icon(Icons.add, size: 18),
                label: Text(porId[id]!.nombre),
                onPressed: () => setState(() => _lineas[id] = ListaArticulos.nueva(porId[id]!)),
              ),
          ]),
        ],
      ),
    );
  }

  /// Compara el total con la venta promedio del negocio (v2.26). Se oculta
  /// con "Proteger Finanzas" activo.
  Widget _comparaTicket(BuildContext context, int total) {
    if (total <= 0) return const SizedBox.shrink();
    final uid = uidSesion(ref);
    if (uid != null && ref.watch(proveedorSeguridad(uid)).finanzasBloqueadas) return const SizedBox.shrink();
    final promedio = AnalisisVentas.ticketPromedio(_ventas);
    if (promedio == null || promedio <= 0) return const SizedBox.shrink();
    final texto = total >= promedio
        ? context.textos.ventaPromedioArriba(Dinero.formatear(promedio))
        : context.textos.ventaPromedioAbajo(Dinero.formatear(promedio));
    return Padding(
      key: const ValueKey('cotizacion-ticket'),
      padding: const EdgeInsets.only(top: 4),
      child: Row(children: [
        Icon(total >= promedio ? Icons.trending_up : Icons.lightbulb_outline, size: 18),
        const SizedBox(width: 6),
        Expanded(child: Text(texto, style: Theme.of(context).textTheme.bodySmall)),
      ]),
    );
  }

  /// Abre la Maqueta Visual (12.7). Cada artículo toma la cantidad del
  /// lienzo; las piezas con precio propio (v2.29) entran como líneas
  /// separadas. Las demás líneas de la cotización se conservan.
  Future<void> _abrirMaqueta() async {
    final r = await Navigator.of(context).push<ResultadoMaqueta>(
      MaterialPageRoute(
        builder: (_) => PantallaMaqueta(fechaClave: _fechaClave, excluirId: widget.evento?.id ?? _guardadoId),
      ),
    );
    if (r == null || !mounted) return;
    final porId = {for (final i in _datos.items) i.id: i};
    var unidades = 0;
    setState(() {
      for (final MapEntry(key: clave, value: linea) in r.lineas.entries) {
        final previa = _lineas[clave];
        if (ClavesLinea.esPrincipal(clave, linea)) {
          final item = porId[linea.inventarioId];
          if (item == null) continue;
          _lineas[clave] = (previa ?? ListaArticulos.nueva(item)).con(cantidad: linea.cantidad);
        } else {
          // Pieza: basada en un artículo o libre (sin artículo en el Inventario).
          _lineas[clave] = linea.con(duracion: previa?.duracion);
        }
        unidades += linea.cantidad;
      }
      _topesPiezas.addAll(r.topes);
      _fechaClave ??= r.fechaClave;
      if (_modoEnvio == _ModoEnvio.ninguno && r.envioCentavos > 0) {
        _modoEnvio = _ModoEnvio.cobrar;
        _conceptoEnvio.text = 'Envío y montaje';
        _montoEnvio.text = Dinero.aTextoEditable(r.envioCentavos);
      }
    });
    avisar(context, unidades == 1 ? context.textos.maquetaUnaUnidad : context.textos.maquetaUnidades('$unidades'));
  }

  /// Líneas con nombre o precio propio (piezas de la maqueta, v2.29): no
  /// están en la lista del catálogo; aquí se cambian sus unidades (sin pasar
  /// el tope de una pieza nueva) o se quitan.
  Widget _lineasPropias(BuildContext context) {
    final propias = [
      for (final MapEntry(:key, :value) in _lineas.entries)
        if (!ClavesLinea.esPrincipal(key, value)) (key, value),
    ];
    if (propias.isEmpty) return const SizedBox.shrink();
    final textos = Theme.of(context).textTheme;
    return Padding(
      key: const ValueKey('cotizacion-piezas'),
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.textos.piezasPrecioPropio, style: textos.titleSmall),
        for (final (clave, l) in propias) _filaPieza(context, clave, l),
      ]),
    );
  }

  /// Precio final de un adorno estimado: quita la marca (12.7, v2.36).
  Future<void> _confirmarPrecio(String clave, LineaCotizacion l) async {
    final control = TextEditingController(text: Dinero.aTextoEditable(l.precioUnitarioCentavos));
    final precio = await showDialog<int>(
      context: context,
      builder: (c) {
        String? error;
        return StatefulBuilder(
          builder: (c, set) => AlertDialog(
            title: Text(c.textos.confirmarPrecio),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(c.textos.confirmarPrecioAyuda, style: Theme.of(c).textTheme.bodySmall),
              TextField(
                key: const ValueKey('precio-confirmado'),
                controller: control,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.nombre, prefixText: r'$ ', errorText: error),
              ),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: Text(c.textos.botonCancelar)),
              TextButton(
                key: const ValueKey('guardar-precio-confirmado'),
                onPressed: () {
                  final v = Dinero.aCentavos(control.text);
                  if (v == null || v <= 0 || v > maxPrecioAdorno) return set(() => error = c.textos.adornoFaltaPrecio);
                  Navigator.pop(c, v);
                },
                child: Text(c.textos.confirmarPrecio),
              ),
            ],
          ),
        );
      },
    );
    control.dispose();
    if (precio == null || !mounted) return;
    setState(() => _lineas[clave] = l.conPrecioConfirmado(precio));
    avisar(context, context.textos.precioConfirmado);
  }

  Widget _filaPieza(BuildContext context, String clave, LineaCotizacion l) {
    final tope = _topesPiezas[clave];
    final agotado = tope != null && l.cantidad >= tope;
    final textos = Theme.of(context).textTheme;
    return Padding(
      key: ValueKey('cotizacion-pieza-$clave'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        const Icon(Icons.sell_outlined),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.nombre, style: textos.bodyLarge),
            Text(
              tope == null
                  ? context.textos.precioCadaUno(Dinero.formatear(l.precioUnitarioCentavos))
                  : context.textos.precioCadaUnoTope(Dinero.formatear(l.precioUnitarioCentavos), '$tope'),
              style: textos.bodySmall,
            ),
            // Adorno con precio estimado (12.7, v2.36): marcado hasta confirmarlo.
            if (l.estimado)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Container(
                    key: ValueKey('cotizacion-estimado-$clave'),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: ColoresEventa.ambar, borderRadius: BorderRadius.circular(6)),
                    child: Text(context.textos.precioEstimadoEtiqueta,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ColoresEventa.primario)),
                  ),
                  TextButton(
                    key: ValueKey('confirmar-precio-$clave'),
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6)),
                    onPressed: () => _confirmarPrecio(clave, l),
                    child: Text(context.textos.confirmarPrecio),
                  ),
                ]),
              ),
            if (agotado)
              Container(
                key: ValueKey('cotizacion-pieza-agotado-$clave'),
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: ColoresEventa.coral, borderRadius: BorderRadius.circular(6)),
                child: Text(context.textos.agotadoEtiqueta, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ColoresEventa.primario)),
              ),
          ]),
        ),
        IconButton(
          key: ValueKey('menos-pieza-$clave'),
          tooltip: context.textos.unaUnidadMenos,
          onPressed: l.cantidad <= 1 ? null : () => setState(() => _lineas[clave] = l.con(cantidad: l.cantidad - 1)),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('${l.cantidad}', key: ValueKey('cantidad-pieza-$clave'), style: textos.titleMedium),
        IconButton(
          key: ValueKey('mas-pieza-$clave'),
          tooltip: agotado ? context.textos.agotadoTope : context.textos.unaUnidadMas,
          onPressed: agotado ? null : () => setState(() => _lineas[clave] = l.con(cantidad: l.cantidad + 1)),
          icon: const Icon(Icons.add_circle_outline),
        ),
        IconButton(
          key: ValueKey('quitar-pieza-$clave'),
          tooltip: context.textos.quitarDeCotizacion,
          icon: const Icon(Icons.delete_outline),
          onPressed: () => setState(() => _lineas.remove(clave)),
        ),
      ]),
    );
  }

  String? _validar() {
    final t = context.textos;
    if (_clienteId == null) return t.eligeCliente;
    if (_fechaClave == null) return t.eligeFechaEvento;
    if (_lineas.isEmpty) return t.agregaArticulo;
    if (_descuento.text.trim().isNotEmpty &&
        Dinero.aCentavos(_descuento.text) == null) {
      return t.revisaDescuento;
    }
    if (_modoEnvio == _ModoEnvio.cobrar) {
      final error = validarEnvio(t, concepto: _conceptoEnvio.text, centavos: Dinero.aCentavos(_montoEnvio.text));
      if (error != null) return error;
    }
    // Con pagos, el nuevo total no puede cambiar el estado sin registrar el
    // pago (DERCAS 15): así el estado sigue coherente con lo pagado.
    final previo = widget.evento ?? _guardado;
    if (previo != null && previo.totalPagadoCentavos > 0) {
      final estado = EstadosEvento.porPagos(
        actual: previo.estado,
        totalCentavos: _totales.total,
        pagadoCentavos: previo.totalPagadoCentavos,
      );
      if (estado != previo.estado) {
        return t.totalCambiaEstado(estadoEvento(t, estado), Dinero.formatear(previo.totalPagadoCentavos));
      }
    }
    // Un Borrador se valida contra el disponible actual (DERCAS 14).
    return _alerta;
  }

  Future<void> _guardar() async {
    final problema = _validar();
    if (problema != null) {
      setState(() => _error = problema);
      avisar(context, problema);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _guardando = true;
      _error = null;
    });
    final repo = ref.read(proveedorEventosRepositorio);
    final previo = widget.evento;
    final t = _totales;
    final evento = Evento(
      id: previo?.id ?? _guardadoId ?? repo.nuevoId(),
      clienteId: _clienteId!,
      clienteNombre: _clienteNombre,
      fecha: Timestamp.fromDate(DateTime.parse('${_fechaClave!}T17:00:00Z')),
      fechaClave: _fechaClave!,
      estado: previo?.estado ?? EstadosEvento.borrador,
      items: _lineas.values.toList(),
      descuentoCentavos: t.descuento,
      descuentoMotivo: t.descuento > 0 ? 'Descuento general' : '',
      totalCentavos: t.total,
      pagos: previo?.pagos ?? const [],
      totalPagadoCentavos: previo?.totalPagadoCentavos ?? 0,
      notas: _notas.text.trim(),
      direccionReferencia: _direccion.text.trim(),
      latitud: _gps?.latitud,
      longitud: _gps?.longitud,
      envio: _envio,
    );
    try {
      final existe = previo != null || _guardadoId != null;
      final r = existe
          ? await repo.actualizar(evento)
          : await repo.crear(evento);
      if (!mounted) return;
      final mensaje = mensajeEscritura(
        r,
        existe
            ? context.textos.cotizacionActualizada
            : context.textos.cotizacionGuardadaBorrador,
      );
      if (previo != null) {
        Navigator.of(context).pop(mensaje);
        return;
      }
      ref.read(proveedorCotizacionPendiente.notifier).limpiar();
      setState(() => _guardadoId = evento.id);
      avisar(context, mensaje);
    } catch (fallo) {
      // Sin red o sin permiso: mensaje claro en el formulario y en SnackBar.
      if (!mounted) return;
      final mensaje = ErroresApp.mensajeFirebase(fallo);
      setState(() => _error = mensaje);
      avisar(context, mensaje);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _nueva() => setState(() {
    _guardadoId = null;
    _clienteId = null;
    _clienteNombre = '';
    _fechaClave = null;
    _lineas.clear();
    _topesPiezas.clear();
    for (final c in [_direccion, _notas, _descuento, _conceptoEnvio, _montoEnvio]) {
      c.clear();
    }
    _modoEnvio = _ModoEnvio.ninguno;
    _error = null;
  });

  Evento? get _guardado {
    for (final e in _datos.eventos) {
      if (e.id == _guardadoId) return e;
    }
    return null;
  }

  /// Transporte / Envío (v2.23): sin envío, cortesía o cobrado al cliente.
  Widget _selectorEnvio(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.textos.transporteEnvio, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<_ModoEnvio>(
            key: const ValueKey('envio-modo'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: _ModoEnvio.ninguno, label: Text(context.textos.sinEnvio)),
              ButtonSegment(value: _ModoEnvio.gratis, label: Text(context.textos.envioGratisCorto), icon: const Icon(Icons.card_giftcard_outlined)),
              ButtonSegment(value: _ModoEnvio.cobrar, label: Text(context.textos.accionCobrar), icon: const Icon(Icons.local_shipping_outlined)),
            ],
            selected: {_modoEnvio},
            onSelectionChanged: (v) => setState(() => _modoEnvio = v.first),
          ),
          if (_modoEnvio == _ModoEnvio.cobrar) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: const ValueKey('envio-concepto'),
                    controller: _conceptoEnvio,
                    maxLength: Envio.maxConcepto,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: context.textos.zonaConcepto, counterText: ''),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: const ValueKey('envio-monto'),
                    controller: _montoEnvio,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: context.textos.montoEtiqueta, prefixText: '\$ '),
                  ),
                ),
              ],
            ),
          ],
        ],
      );

  Widget _seccion(String titulo, List<Widget> hijos) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...hijos,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cliente = _clienteId == null ? null : _datos.cliente(_clienteId!);
    // Si el rubro cambió y la categoría elegida ya no existe, se ve "Todas".
    final categoria = _datos.negocio.categorias.contains(_categoria) ? _categoria : null;
    final items =
        _datos.items
            .where(
              (i) =>
                  i.activo && (categoria == null || i.categoria == categoria),
            )
            .toList()
          ..sort(
            (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
          );
    final rubro = _datos.negocio.rubro;
    final t = _totales;
    final alerta = _alerta;
    final guardado = _guardado;
    // Formulario corto: Column (no perezoso) para que Guardar exista siempre.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _seccion(context.textos.seccionCliente, [
            if (_clienteId == null)
              OutlinedButton.icon(
                key: const ValueKey('elegir-cliente'),
                onPressed: _elegirCliente,
                icon: const Icon(Icons.person_search_outlined),
                label: Text(context.textos.elegirCrearCliente),
              )
            else
              Card(
                child: ListTile(
                  key: const ValueKey('cliente-preseleccionado'),
                  title: Text(context.textos.cotizacionPara(_clienteNombre)),
                  subtitle: cliente == null ? null : Text(cliente.whatsapp),
                  leading: cliente == null
                      ? null
                      : InsigniaCategoria(
                          categoria: _datos.categoriaDe(cliente),
                        ),
                  trailing: IconButton(
                    tooltip: context.textos.quitarCliente,
                    onPressed: widget.evento == null
                        ? _quitarCliente
                        : _elegirCliente,
                    icon: Icon(
                      widget.evento == null ? Icons.close : Icons.swap_horiz,
                    ),
                  ),
                ),
              ),
          ]),
          _seccion(context.textos.seccionFechaLugar, [
            OutlinedButton.icon(
              key: const ValueKey('elegir-fecha'),
              onPressed: _elegirFecha,
              icon: const Icon(Icons.event_outlined),
              label: Text(
                _fechaClave == null
                    ? context.textos.elegirFechaEvento
                    : Fechas.larga(_fechaClave!),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('cotizacion-direccion'),
              controller: _direccion,
              maxLength: 200,
              decoration: InputDecoration(
                labelText: context.textos.direccionEvento,
              ),
            ),
            // F12: punto GPS opcional de este evento; no cambia el del cliente.
            CampoGps(valor: _gps, alCambiar: (c) => setState(() => _gps = c)),
            // Catering (v2.18): hora de servicio en las notas ("Hora: HH:MM"),
            // que leen la hoja de ruta, el panel del día y "Hoy y mañana".
            if (PerfilRubro.usaHoraServicio(rubro)) _horaServicio(),
          ]),
          _seccion(context.textos.seccionArticulos, [
            // La Maqueta guarda fotos en el teléfono; llega a la web en la Etapa 5.
            // v2.36: Repostería y Catering no la ven (12.7).
            if (ref.watch(proveedorCapacidades).maquetaYPortafolio &&
                MaquetaPorRubro.nivel(rubro, todosLosRubros: maquetaTodosLosRubros) != NivelMaqueta.oculta) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const ValueKey('cotizacion-maqueta'),
                  onPressed: _abrirMaqueta,
                  icon: const Icon(Icons.view_in_ar_outlined),
                  label: Text(context.textos.maquetaVisual),
                ),
              ),
              const SizedBox(height: 8),
            ],
            // Combos rápidos guardados en el teléfono (v2.17).
            if (uidSesion(ref) case final uid?)
              BarraCombos(
                uid: uid,
                items: _datos.items,
                lineas: _lineas,
                alAplicar: (nuevas) => setState(() => _lineas
                  ..clear()
                  ..addAll(nuevas)),
              ),
            FiltroCategorias(
              categorias: _datos.negocio.categorias,
              rubro: rubro,
              seleccionada: categoria,
              alSeleccionar: (c) => setState(() => _categoria = c),
            ),
            const SizedBox(height: 8),
            ListaArticulos(
              items: items,
              rubro: rubro,
              // Insignia de stock libre del día elegido (rubros de alquiler).
              libres: _fechaClave != null && PerfilRubro.muestraStock(rubro)
                  ? _datos.libres(_fechaClave!, excluirId: widget.evento?.id ?? _guardadoId)
                  : null,
              lineas: _lineas,
              alCambiar: (item, l) => setState(
                () =>
                    l == null ? _lineas.remove(item.id) : _lineas[item.id] = l,
              ),
            ),
            _lineasPropias(context),
            _ventaCruzada(context),
          ]),
          _seccion(context.textos.seccionResumen, [
            // Desglose exacto por línea: "5 Carpas × 2 días" (DERCAS v2.9).
            for (final MapEntry(key: clave, value: l) in _lineas.entries)
              _Linea(
                desgloseLinea(context.textos, l),
                l.subtotalCentavos,
                clave: 'resumen-$clave',
              ),
            if (_lineas.isNotEmpty) const Divider(),
            TextField(
              key: const ValueKey('cotizacion-descuento'),
              controller: _descuento,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: context.textos.descuentoGeneral,
                prefixText: '\$ ',
              ),
            ),
            const SizedBox(height: 16),
            _selectorEnvio(context),
            const SizedBox(height: 12),
            _Linea(context.textos.subtotalProductos, t.subtotal),
            if (t.descuento > 0) _Linea(context.textos.descuentoEtiqueta, -t.descuento),
            if (_modoEnvio == _ModoEnvio.gratis)
              _Linea(context.textos.envioGratis, 0, clave: 'resumen-envio')
            else if (t.envio > 0)
              _Linea(context.textos.transporteEnvio, t.envio, clave: 'resumen-envio'),
            _Linea(context.textos.totalEtiqueta, t.total, clave: 'cotizacion-total', fuerte: true),
            _comparaTicket(context, t.total),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('cotizacion-notas'),
              controller: _notas,
              maxLength: 500,
              // La hora de servicio de catering se lee de aquí (v2.18).
              onChanged: PerfilRubro.usaHoraServicio(_datos.negocio.rubro) ? (_) => setState(() {}) : null,
              decoration: InputDecoration(labelText: context.textos.notasOpcional),
            ),
          ]),
          if (alerta != null)
            Card(
              key: const ValueKey('alerta-capacidad'),
              color: ColoresEventa.coral,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.block, color: ColoresEventa.primario),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        alerta,
                        style: const TextStyle(color: ColoresEventa.primario),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(_error!, key: const ValueKey('error-cotizacion')),
              ),
            ),
          ElevatedButton.icon(
            key: const ValueKey('guardar-cotizacion'),
            onPressed: _guardando ? null : _guardar,
            icon: const Icon(Icons.save_outlined),
            label: Text(
              _guardando
                  ? context.textos.perfilGuardando
                  : (widget.evento != null || _guardadoId != null
                        ? context.textos.guardarCambios
                        : context.textos.guardarCotizacion),
            ),
          ),
          if (guardado != null) ...[
            const SizedBox(height: 16),
            _Acciones(datos: _datos, evento: guardado, alNueva: _nueva),
          ],
        ],
      ),
    );
  }
}

/// Transporte de la cotización (v2.23).
enum _ModoEnvio { ninguno, gratis, cobrar }

class _Linea extends StatelessWidget {
  const _Linea(this.texto, this.centavos, {this.clave, this.fuerte = false});
  final String texto;
  final int centavos;
  final String? clave;
  final bool fuerte;

  @override
  Widget build(BuildContext context) {
    final estilo = fuerte
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyLarge;
    return Row(
      children: [
        Expanded(child: Text(texto, style: estilo)),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              Dinero.formatear(centavos),
              key: clave == null ? null : ValueKey<String>(clave!),
              // Cifras de ancho fijo: los montos quedan alineados.
              style: estilo?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Acciones tras guardar: PDF, marcar como Enviada y empezar otra.
class _Acciones extends ConsumerWidget {
  const _Acciones({
    required this.datos,
    required this.evento,
    required this.alNueva,
  });
  final DatosOperacion datos;
  final Evento evento;
  final VoidCallback alNueva;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    // Superficie con borde fino Menta (éxito, 19.3) para que el botón Menta
    // de WhatsApp destaque.
    color: context.colorTarjeta,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
      side: const BorderSide(color: ColoresEventa.terciario, width: 1.5),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Icon(Icons.check_circle, color: ColoresEventa.terciario),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.textos.cotizacionGuardadaEstado(estadoEvento(context.textos, evento.estado)),
                style: TextStyle(color: context.colorTexto, fontWeight: FontWeight.w600),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          // WhatsApp con mensaje listo (v2.23): el PDF se comparte aparte.
          if (whatsappDe(datos, evento).isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: BotonWhatsapp(
                key: const ValueKey('whatsapp-cotizacion'),
                texto: context.textos.enviarWhatsapp,
                alTocar: () => escribirWhatsapp(
                  context,
                  ref,
                  datos,
                  evento,
                  // v2.26: con el detalle de artículos y cómo reservar.
                  mensaje: () => mensajeCotizacion(
                    textosActuales,
                    cliente: evento.clienteNombre,
                    negocio: datos.negocio.nombre,
                    fechaClave: evento.fechaClave,
                    lineas: evento.items,
                    totalCentavos: evento.totalCentavos,
                  ),
                ),
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                key: const ValueKey('ver-pdf'),
                onPressed: () => abrirProforma(
                  context,
                  ref,
                  datos,
                  evento,
                  compartir: false,
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(context.textos.verPdf),
              ),
              TextButton.icon(
                key: const ValueKey('compartir-pdf'),
                onPressed: () =>
                    abrirProforma(context, ref, datos, evento, compartir: true),
                icon: const Icon(Icons.share_outlined),
                label: Text(context.textos.compartirPdf),
              ),
              if (evento.estado == EstadosEvento.borrador)
                TextButton.icon(
                  key: const ValueKey('marcar-enviada'),
                  onPressed: () => cambiarEstado(
                    context,
                    ref,
                    datos,
                    evento,
                    EstadosEvento.enviado,
                  ),
                  icon: const Icon(Icons.send_outlined),
                  label: Text(context.textos.marcarEnviada),
                ),
              TextButton.icon(
                key: const ValueKey('nueva-cotizacion'),
                onPressed: alNueva,
                icon: const Icon(Icons.add),
                label: Text(context.textos.nuevaCotizacion),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
