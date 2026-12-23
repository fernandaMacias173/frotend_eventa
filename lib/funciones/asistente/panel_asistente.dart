import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/textos_app.dart';
import '../../core/tema/colores.dart';
import '../../core/utilidades/errores.dart';
import '../../core/utilidades/fechas.dart';
import '../../datos/modelos/gasto.dart';
import '../../datos/repositorios/gastos_repositorio.dart';
import '../../datos/servicios/apariencia_servicio.dart';
import '../../datos/servicios/conexion_servicio.dart';
import '../../logica/agenda_operativa.dart' show MensajesWhatsapp;
import '../agenda/widgets/boton_whatsapp.dart';
import '../clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;
import '../../datos/servicios/operacion_local.dart';
import '../../datos/servicios/seguridad_servicio.dart';
import '../../datos/servicios/voz_servicio.dart';
import '../../logica/asistente/asistente.dart';
import '../cotizador/datos_operacion.dart';
import '../apariencia/widgets/escena_viva.dart';
import '../apariencia/widgets/movimiento.dart';
import 'contexto_asistente.dart';
import 'ejecutor_asistente.dart';
import 'widgets/burbuja_asistente.dart';
import 'widgets/tarjeta_confirmacion.dart';

/// Abre a Flexi, el asistente operativo por voz y texto (F13, DERCAS 19.6, v2.26).
Future<void> abrirAsistente(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const FractionallySizedBox(heightFactor: 0.92, child: PanelAsistente()),
    );

class _Mensaje {
  const _Mensaje.usuario(this.texto) : respuesta = null;
  _Mensaje.asistente(RespuestaAsistente r)
      : texto = r.texto,
        respuesta = r;

  final String texto;
  final RespuestaAsistente? respuesta;
  bool get delUsuario => respuesta == null;
}

class PanelAsistente extends ConsumerStatefulWidget {
  const PanelAsistente({super.key});

  @override
  ConsumerState<PanelAsistente> createState() => _PanelAsistenteState();
}

class _PanelAsistenteState extends ConsumerState<PanelAsistente> {
  late final Asistente _asistente = Asistente(
    () {
      final uid = uidSesion(ref);
      return contextoAsistente(
        _datos!,
        hoy: Fechas.ahora(),
        gastos: _gastos,
        tope: uid == null ? null : ref.read(proveedorTope(uid)),
        finanzasProtegidas: ref.read(proveedorSeguridad(uid ?? '')).finanzasBloqueadas,
      );
    },
  );
  final _mensajes = <_Mensaje>[];
  final _texto = TextEditingController();
  final _scroll = ScrollController();
  DatosOperacion? _datos;
  Map<String, List<Gasto>>? _gastos;
  StreamSubscription<Map<String, List<Gasto>>>? _subGastos;
  String _idsGastos = '';
  bool _escuchando = false;
  bool _fraseEnviada = false;
  String _parcial = '';
  bool _leerEnVoz = false;
  bool _guardando = false;

  /// Sin red (v2.26): Flexi sigue funcionando con los datos guardados y lo
  /// avisa con amabilidad; nunca bloquea la app.
  bool _sinRed = false;
  StreamSubscription<bool>? _subRed;

  /// Se guarda al iniciar: en dispose ya no se puede usar `ref`.
  late final ServicioVoz _voz;

  @override
  void initState() {
    super.initState();
    _voz = ref.read(proveedorServicioVoz);
    _subRed = ref.read(proveedorConexion).hayRed().listen(
          (hay) {
            if (mounted && _sinRed == hay) setState(() => _sinRed = !hay);
          },
          onError: (_) {},
        );
    // Empieza a leer el tope de la Caja del mes desde el teléfono.
    final uid = uidSesion(ref);
    if (uid != null) ref.read(proveedorTope(uid));
  }

  @override
  void dispose() {
    _subGastos?.cancel();
    _subRed?.cancel();
    _texto.dispose();
    _scroll.dispose();
    if (_escuchando) _voz.detener();
    _voz.callar();
    super.dispose();
  }

  /// Gastos de los eventos del mes, para "¿cuánto gané?" (F6) y la Caja del mes (v2.16).
  void _vigilarGastos(DatosOperacion d) {
    final ids = eventosDelMes(d, Fechas.ahora());
    final clave = ids.join(',');
    if (clave == _idsGastos && _subGastos != null) return;
    _idsGastos = clave;
    _subGastos?.cancel();
    _subGastos = ref.read(proveedorGastosRepositorio).observarVarios(ids).listen(
          (g) => _gastos = g,
          onError: (_) => _gastos = null,
        );
  }

  void _agregar(_Mensaje m) {
    setState(() => _mensajes.add(m));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _enviar(String frase) {
    final t = frase.trim();
    if (t.isEmpty || _datos == null || _guardando) return;
    _texto.clear();
    _agregar(_Mensaje.usuario(t));
    _responder(_asistente.procesar(t));
  }

  void _responder(RespuestaAsistente r) {
    if (r is RespuestaEjecutar) {
      _ejecutar(r.confirmada);
      return;
    }
    // Preferencia del teléfono (19.7): se aplica en el acto y se guarda.
    if (r is RespuestaApariencia) ref.read(proveedorApariencia.notifier).aplicar(r.cambio.sobre);
    _agregar(_Mensaje.asistente(r));
    _decir(r.texto, lineas: r is RespuestaInfo ? r.lineas : const []);
  }

  /// Lee la respuesta y, si hay, sus primeras líneas (v2.26: el texto se
  /// limpia de viñetas y símbolos antes de hablar; ver TextoHablado).
  void _decir(String texto, {List<String> lineas = const []}) {
    if (_leerEnVoz) _voz.hablar([texto, ...lineas.take(4)].join('\n'));
  }

  Future<void> _abrirWhatsapp(RespuestaWhatsapp r) async {
    final enlace = MensajesWhatsapp.enlace(r.whatsapp, r.mensaje);
    var ok = false;
    if (enlace != null) {
      try {
        ok = await ref.read(proveedorAbrirEnlace)(enlace);
      } catch (_) {}
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir WhatsApp en este teléfono.')),
      );
    }
  }

  Future<void> _ejecutar(AccionConfirmada c) async {
    setState(() => _guardando = true);
    try {
      final mensaje = await ejecutarAccion(ref, c, hoy: Fechas.ahora(), datos: _datos);
      if (!mounted) return;
      _agregar(_Mensaje.asistente(RespuestaInfo(mensaje)));
      _decir(mensaje);
    } catch (e) {
      if (mounted) _agregar(_Mensaje.asistente(RespuestaInfo('No se pudo guardar. ${ErroresApp.mensajeFirebase(e)}')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _confirmar() {
    final c = _asistente.confirmar();
    if (c != null) _ejecutar(c);
  }

  Future<void> _microfono() async {
    if (_escuchando) {
      await _voz.detener();
      return;
    }
    // La primera vez el sistema pide el permiso del micrófono.
    final estado = await _voz.preparar();
    if (!mounted) return;
    if (estado != EstadoMicrofono.listo) {
      _responder(RespuestaInfo(estado == EstadoMicrofono.denegado
          ? 'No tengo permiso para usar el micrófono. Actívalo en Ajustes > Aplicaciones > EventaFlex > Permisos > Micrófono. Mientras tanto, puedes escribir la orden.'
          : 'El reconocimiento de voz no está disponible en este teléfono. Puedes escribir la orden.'));
      return;
    }
    setState(() {
      _escuchando = true;
      _fraseEnviada = false;
      _parcial = '';
    });
    await _voz.escuchar(
      alTexto: (texto, definitivo) {
        if (!mounted) return;
        setState(() => _parcial = texto);
        if (definitivo && !_fraseEnviada) {
          _fraseEnviada = true;
          setState(() => _escuchando = false);
          _enviar(texto);
        }
      },
      alTerminar: () {
        if (mounted) setState(() => _escuchando = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) => ConDatos(
        builder: (context, datos) {
          _datos = datos;
          _vigilarGastos(datos);
          return _contenido(context);
        },
      );

  Widget _contenido(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
            child: Row(children: [
              Expanded(child: Text('Flexi', style: textos.titleLarge)),
              IconButton(
                key: const ValueKey('asistente-voz'),
                tooltip: _leerEnVoz ? 'Silenciar respuestas' : 'Leer respuestas en voz alta',
                isSelected: _leerEnVoz,
                onPressed: () {
                  setState(() => _leerEnVoz = !_leerEnVoz);
                  if (!_leerEnVoz) _voz.callar();
                },
                icon: Icon(_leerEnVoz ? Icons.volume_up : Icons.volume_off_outlined),
              ),
              IconButton(
                tooltip: 'Cerrar Flexi',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ]),
          ),
          // DERCAS 19.8: la voz y Flexi entienden y responden en español; con
          // la app en inglés se avisa (en español el texto está vacío).
          if (context.textos.vozSoloEspanol.isNotEmpty)
            Padding(
              key: const ValueKey('flexi-solo-espanol'),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(children: [
                const Icon(Icons.translate, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(context.textos.vozSoloEspanol, style: textos.bodySmall)),
              ]),
            ),
          if (_sinRed)
            Padding(
              key: const ValueKey('flexi-sin-red'),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(children: [
                const Icon(Icons.cloud_off_outlined, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Estás sin internet. Sigo respondiendo con tus datos guardados y lo que anotes se sincroniza al volver la conexión.',
                    style: textos.bodySmall,
                  ),
                ),
              ]),
            ),
          Expanded(child: _conversacion(context)),
          if (_escuchando)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Text(
                _parcial.isEmpty ? 'Escuchando…' : _parcial,
                key: const ValueKey('asistente-parcial'),
                style: textos.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          _entrada(context),
        ],
      ),
    );
  }

  Widget _conversacion(BuildContext context) {
    if (_mensajes.isEmpty) {
      final datos = _datos;
      // Saludo del rubro y avisos de capacidad y stock de la semana (v2.23).
      final avisos = datos == null
          ? const <String>[]
          : AvisosVoz.proactivos(contextoAsistente(datos, hoy: Fechas.ahora()));
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(AvisosVoz.saludo(datos?.negocio.rubro ?? '')),
          if (avisos.isNotEmpty) ...[
            const SizedBox(height: 12),
            BurbujaAsistente(
              key: const ValueKey('asistente-avisos'),
              texto: 'Para tener en cuenta esta semana:',
              lineas: avisos,
            ),
          ],
          const SizedBox(height: 12),
          const Text('Dicta o escribe lo que necesitas. Antes de guardar cualquier dato del negocio te mostraré una tarjeta para confirmarlo.'),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final ejemplo in const [
              '¿Qué eventos tengo?',
              '¿Qué se alquila más?',
              'Dame un resumen del negocio',
              '¿Quién es mi cliente más fiel?',
              '¿Cuánto me deben?',
              '¿Cuánto gané este mes?',
              '50 platos a 10 dólares y 5 mesas a 15 dólares',
              'Recuérdame comprar insumos mañana a las 9 de la mañana',
              'Pon modo oscuro',
              '¿Cómo uso la Agenda?',
            ])
              ActionChip(label: Text(ejemplo), onPressed: () => _enviar(ejemplo)),
          ]),
        ],
      );
    }
    final ultimo = _mensajes.length - 1;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _mensajes.length,
      itemBuilder: (context, i) {
        final m = _mensajes[i];
        if (m.delUsuario) return BurbujaAsistente(texto: m.texto, delUsuario: true);
        final r = m.respuesta!;
        final vigente = i == ultimo;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BurbujaAsistente(texto: r.texto, lineas: r is RespuestaInfo ? r.lineas : const []),
            if (r is RespuestaConfirmacion && vigente && identical(_asistente.pendiente, r.accion))
              TarjetaConfirmacion(
                accion: r.accion,
                guardando: _guardando,
                alConfirmar: _confirmar,
                alCancelar: () => _responder(_asistente.cancelar()),
              ),
            if (r is RespuestaEleccion && vigente)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final o in r.opciones)
                    ActionChip(
                      key: ValueKey('opcion-${o.id}'),
                      label: Text(o.etiqueta),
                      onPressed: () {
                        _agregar(_Mensaje.usuario(o.etiqueta));
                        _responder(_asistente.elegir(o.id));
                      },
                    ),
                ]),
              ),
            if (r is RespuestaWhatsapp)
              Card(
                key: const ValueKey('flexi-mensaje'),
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SelectableText(r.mensaje),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: BotonWhatsapp(
                          texto: 'Abrir en WhatsApp',
                          alTocar: () => _abrirWhatsapp(r),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (r is RespuestaInfo && r.ofreceBorrador && vigente)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const ValueKey('asistente-borrador'),
                  onPressed: () {
                    _agregar(const _Mensaje.usuario('Crear borrador de cotización'));
                    _responder(_asistente.crearBorrador());
                  },
                  icon: const Icon(Icons.request_quote_outlined),
                  label: const Text('Crear borrador de cotización'),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _entrada(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(children: [
            Row(children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('asistente-texto'),
                  controller: _texto,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _enviar,
                  decoration: const InputDecoration(hintText: 'Escribe una orden o pregunta'),
                ),
              ),
              IconButton(
                key: const ValueKey('asistente-enviar'),
                tooltip: 'Enviar',
                onPressed: () => _enviar(_texto.text),
                icon: const Icon(Icons.send),
              ),
            ]),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: _escuchando ? 'Dejar de escuchar' : 'Hablar con el asistente',
              // Pulso vivo mientras escucha (si se permite el movimiento).
              child: Pulso(
                activo: _escuchando && hayMovimiento(context, ref),
                color: ColoresEventa.terciario,
                child: SizedBox(
                width: 72,
                height: 72,
                child: FloatingActionButton(
                  key: const ValueKey('asistente-microfono'),
                  heroTag: null,
                  elevation: 2,
                  // Escuchando: Menta con ícono Azul noche; en reposo, el botón
                  // principal del tema (Azul noche, o Lila en modo oscuro).
                  backgroundColor: _escuchando ? ColoresEventa.terciario : Theme.of(context).colorScheme.primary,
                  foregroundColor: _escuchando ? ColoresEventa.primario : Theme.of(context).colorScheme.onPrimary,
                  onPressed: _guardando ? null : _microfono,
                  shape: const CircleBorder(),
                  child: Icon(_escuchando ? Icons.stop_rounded : Icons.mic, size: 36),
                ),
              ),
              ),
            ),
            const SizedBox(height: 4),
            Text(_escuchando ? 'Toca para terminar' : 'Toca para hablar', style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      );
}
