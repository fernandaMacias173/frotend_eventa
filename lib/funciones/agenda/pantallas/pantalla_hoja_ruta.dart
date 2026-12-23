// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../core/utilidades/formato_hora.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../datos/servicios/salida_texto.dart';
import '../../../logica/hoja_ruta.dart';
import '../../../logica/modalidad_cobro.dart';
import '../../../logica/ubicacion.dart';
import '../../apariencia/widgets/escena_viva.dart';
import '../widgets/ubicacion_entrega.dart';
import '../../../core/textos_app.dart';
import '../textos_agenda.dart';

/// Hoja de ruta del evento (DERCAS 14.2, v2.16): checklist operativo con
/// barra de progreso e indicaciones para el ayudante **sin precios** (RN-04
/// aplicado a terceros: solo datos operativos). Se guarda solo en el teléfono.
class PantallaHojaRuta extends ConsumerStatefulWidget {
  const PantallaHojaRuta({
    super.key,
    required this.evento,
    required this.telefonoCliente,
    required this.nombreNegocio,
  });

  final Evento evento;
  final String telefonoCliente;
  final String nombreNegocio;

  @override
  ConsumerState<PantallaHojaRuta> createState() => _PantallaHojaRutaState();
}

class _PantallaHojaRutaState extends ConsumerState<PantallaHojaRuta> {
  HojaRuta? _hoja;
  String? _uid;
  final _nueva = TextEditingController();
  final _hora = TextEditingController();
  final _focoHora = FocusNode();
  String? _errorNueva;
  String? _errorHora;

  List<String> get _articulos => [for (final l in widget.evento.items) ModalidadCobro.desglose(l)];

  @override
  void initState() {
    super.initState();
    _uid = uidSesion(ref);
    _cargar();
  }

  @override
  void dispose() {
    _nueva.dispose();
    _hora.dispose();
    _focoHora.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    var hoja = const HojaRuta();
    final uid = _uid;
    if (uid != null) {
      try {
        hoja = await ref.read(proveedorAlmacenOperacion).leerHoja(uid, widget.evento.id);
      } catch (_) {
        // Sin almacenamiento: se empieza con una hoja vacía.
      }
    }
    if (hoja.horaLlegada.isEmpty) {
      // La hora dictada al asistente queda en las notas del evento (F13).
      hoja = hoja.copiar(horaLlegada: ValidacionHojaRuta.horaDeNotas(widget.evento.notas));
    }
    if (!mounted) return;
    _hora.text = hoja.horaLlegada;
    setState(() => _hoja = hoja);
  }

  Future<void> _guardar(HojaRuta hoja) async {
    setState(() => _hoja = hoja);
    final uid = _uid;
    if (uid == null) return;
    try {
      await ref.read(proveedorAlmacenOperacion).guardarHoja(uid, widget.evento.id, hoja);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.textos.noGuardaTelefonoHoja)),
        );
      }
    }
  }

  void _agregar() {
    final hoja = _hoja!;
    final error = validarTarea(context.textos, _nueva.text) ??
        (hoja.tareas.length >= HojaRuta.maxTareas ? context.textos.maximoTareas('${HojaRuta.maxTareas}') : null);
    setState(() => _errorNueva = error);
    if (error != null) return;
    _guardar(hoja.copiar(tareas: [...hoja.tareas, TareaRuta(_nueva.text.trim())]));
    _nueva.clear();
  }

  void _marcar(int i, bool hecha) {
    final tareas = [..._hoja!.tareas];
    tareas[i] = tareas[i].copiar(hecha: hecha);
    _guardar(_hoja!.copiar(tareas: tareas));
  }

  void _quitar(int i) => _guardar(_hoja!.copiar(tareas: [..._hoja!.tareas]..removeAt(i)));

  Future<void> _editar(int i) async {
    final campo = TextEditingController(text: _hoja!.tareas[i].texto);
    String? error;
    final texto = await showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, actualizar) => AlertDialog(
          title: Text(c.textos.editarTarea),
          content: TextField(
            key: const ValueKey('ruta-editar-campo'),
            controller: campo,
            autofocus: true,
            maxLength: HojaRuta.maxTexto,
            decoration: InputDecoration(errorText: error),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: Text(c.textos.botonCancelar)),
            TextButton(
              onPressed: () {
                final e = validarTarea(c.textos, campo.text);
                if (e != null) {
                  actualizar(() => error = e);
                  return;
                }
                Navigator.pop(c, campo.text.trim());
              },
              child: Text(c.textos.botonGuardar),
            ),
          ],
        ),
      ),
    );
    if (texto == null || !mounted) return;
    final tareas = [..._hoja!.tareas];
    tareas[i] = tareas[i].copiar(texto: texto);
    _guardar(_hoja!.copiar(tareas: tareas));
  }

  /// Tras cerrar el reloj sin elegir, los toques siguientes escriben a mano.
  bool _escribiendoHora = false;

  Future<void> _elegirHora() async {
    // Sin teclado detrás del reloj.
    _focoHora.unfocus();
    final actual = FormatoHora.leer(_hora.text) ?? (9, 0);
    final elegida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: actual.$1, minute: actual.$2),
      helpText: context.textos.horaLlegada,
      cancelText: context.textos.horaEscribir,
      confirmText: context.textos.horaListo,
      // Formato de 24 h (HH:mm), como se guarda en la hoja.
      builder: (c, hijo) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: hijo!,
      ),
    );
    if (!mounted) return;
    if (elegida == null) {
      // "Escribir": queda el teclado con ":" para escribir a mano.
      setState(() => _escribiendoHora = true);
      _focoHora.requestFocus();
      return;
    }
    final texto = FormatoHora.de(elegida.hour, elegida.minute);
    _hora.text = texto;
    setState(() => _escribiendoHora = false);
    _cambiarHora(texto);
  }

  void _cambiarHora(String texto) {
    final error = validarHora(context.textos, texto);
    setState(() => _errorHora = error);
    if (error == null) _guardar(_hoja!.copiar(horaLlegada: texto.trim()));
  }

  IndicacionesAyudante get _indicaciones {
    final e = widget.evento;
    final hoja = _hoja!;
    return IndicacionesAyudante(
      nombreNegocio: widget.nombreNegocio,
      clienteNombre: e.clienteNombre,
      telefonoCliente: widget.telefonoCliente,
      fechaTexto: Fechas.conDiaSemana(e.fechaClave),
      horaLlegada: hoja.horaLlegada,
      lugar: e.lugar,
      direccion: e.direccionReferencia,
      articulos: _articulos,
      notas: e.notas,
      pendientes: [for (final t in hoja.tareas) if (!t.hecha) t.texto],
      latitud: e.gps?.latitud,
      longitud: e.gps?.longitud,
    );
  }

  /// Vista previa antes de compartir: el dueño ve que no van precios.
  Future<void> _enviar() async {
    final texto = _indicaciones.mensaje();
    final asunto = context.textos.indicacionesAsunto;
    final enviar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Medidas.espacioM),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(c.textos.indicacionesAyudante, style: Theme.of(c).textTheme.titleMedium),
              const SizedBox(height: Medidas.espacioXs),
              Text(c.textos.indicacionesAyuda),
              const SizedBox(height: Medidas.espacioS),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(c).size.height * 0.5),
                child: Container(
                  padding: const EdgeInsets.all(Medidas.espacioS),
                  decoration: BoxDecoration(
                    color: c.colorSuave,
                    borderRadius: BorderRadius.circular(Medidas.radioControl),
                  ),
                  child: SingleChildScrollView(child: SelectableText(texto, key: const ValueKey('ruta-vista-previa'))),
                ),
              ),
              const SizedBox(height: Medidas.espacioM),
              FilledButton.icon(
                key: const ValueKey('ruta-compartir'),
                onPressed: () => Navigator.pop(c, true),
                icon: const Icon(Icons.share_outlined),
                label: Text(c.textos.compartirWhatsappOtra),
              ),
            ],
          ),
        ),
      ),
    );
    if (enviar != true || !mounted) return;
    try {
      await ref.read(proveedorSalidaTexto).compartir(texto, asunto: asunto);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.textos.noAbreCompartir)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hoja = _hoja;
    final textos = Theme.of(context).textTheme;
    final t = context.textos;
    final e = widget.evento;
    return Scaffold(
      appBar: AppBar(title: Text(t.hojaRuta)),
      body: hoja == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Text(e.clienteNombre, style: textos.titleLarge),
                Text(Fechas.larga(e.fechaClave)),
                if (e.direccionReferencia.isNotEmpty) Text(t.direccionValor(e.direccionReferencia)),
                // F12: ruta al lugar del evento en Google Maps o Waze.
                Align(
                  alignment: Alignment.centerLeft,
                  child: BotonComoLlegar(
                    gps: e.gps,
                    busqueda: Ubicacion.busqueda(e.direccionReferencia, e.lugar),
                  ),
                ),
                if (_uid == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(t.sinSesionChecklist),
                  ),
                const SizedBox(height: Medidas.espacioM),
                _Progreso(hoja: hoja, mover: hayMovimiento(context, ref)),
                const SizedBox(height: Medidas.espacioM),
                // Al tocar se abre el reloj nativo (24 h). Si se cierra sin
                // elegir, queda el teclado con ":" y los dos puntos automáticos.
                TextField(
                  key: const ValueKey('ruta-hora'),
                  controller: _hora,
                  focusNode: _focoHora,
                  keyboardType: TextInputType.datetime,
                  inputFormatters: const [FormatoHora()],
                  onTap: _escribiendoHora ? null : _elegirHora,
                  onTapOutside: (_) {
                    _escribiendoHora = false;
                    _focoHora.unfocus();
                  },
                  onChanged: _cambiarHora,
                  decoration: InputDecoration(
                    labelText: t.horaLlegadaOpcional,
                    hintText: '15:30',
                    prefixIcon: const Icon(Icons.schedule),
                    suffixIcon: IconButton(
                      key: const ValueKey('ruta-hora-reloj'),
                      tooltip: t.elegirEnReloj,
                      icon: const Icon(Icons.access_time),
                      onPressed: _elegirHora,
                    ),
                    errorText: _errorHora,
                  ),
                ),
                const SizedBox(height: Medidas.espacioM),
                Text(t.checklistOperativo, style: textos.titleMedium),
                const SizedBox(height: Medidas.espacioXs),
                if (hoja.tareas.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Medidas.espacioM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(t.sinTareasAyuda),
                          const SizedBox(height: Medidas.espacioS),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              key: const ValueKey('ruta-sugeridas'),
                              onPressed: () => _guardar(hoja.copiar(tareas: HojaRuta.sugeridas(_articulos))),
                              icon: const Icon(Icons.auto_awesome_outlined),
                              label: Text(t.usarTareasSugeridas),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Card(
                    child: Column(children: [
                      for (var i = 0; i < hoja.tareas.length; i++)
                        CheckboxListTile(
                          key: ValueKey('ruta-tarea-$i'),
                          value: hoja.tareas[i].hecha,
                          onChanged: (v) => _marcar(i, v ?? false),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: GestureDetector(
                            onLongPress: () => _editar(i),
                            child: Text(
                              hoja.tareas[i].texto,
                              style: hoja.tareas[i].hecha ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
                            ),
                          ),
                          secondary: Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                              tooltip: t.editarTarea,
                              onPressed: () => _editar(i),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              key: ValueKey('ruta-quitar-$i'),
                              tooltip: t.quitarTarea,
                              onPressed: () => _quitar(i),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ]),
                        ),
                    ]),
                  ),
                const SizedBox(height: Medidas.espacioS),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('ruta-nueva'),
                      controller: _nueva,
                      maxLength: HojaRuta.maxTexto,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _agregar(),
                      decoration: InputDecoration(labelText: t.nuevaTarea, errorText: _errorNueva),
                    ),
                  ),
                  const SizedBox(width: Medidas.espacioS),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: IconButton.filledTonal(
                      key: const ValueKey('ruta-agregar'),
                      tooltip: t.agregarTarea,
                      onPressed: _agregar,
                      icon: const Icon(Icons.add),
                    ),
                  ),
                ]),
              ],
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: hoja == null
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('ruta-enviar'),
              onPressed: _enviar,
              icon: const Icon(Icons.send_outlined),
              label: Text(t.enviarIndicaciones),
            ),
    );
  }
}

class _Progreso extends StatelessWidget {
  const _Progreso({required this.hoja, required this.mover});

  final HojaRuta hoja;
  final bool mover;

  @override
  Widget build(BuildContext context) {
    final completa = hoja.tareas.isNotEmpty && hoja.hechas == hoja.tareas.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Icon(completa ? Icons.task_alt : Icons.checklist, color: context.colorTexto),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hoja.tareas.isEmpty
                  ? context.textos.sinTareas
                  : context.textos.tareasListas('${hoja.hechas}', '${hoja.tareas.length}', '${hoja.porcentaje}'),
              key: const ValueKey('ruta-progreso'),
            ),
          ),
        ]),
        const SizedBox(height: Medidas.espacioS),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: hoja.fraccion),
            duration: mover ? const Duration(milliseconds: 500) : Duration.zero,
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 12,
              color: ColoresEventa.terciario,
              backgroundColor: context.colorSuave,
            ),
          ),
        ),
      ],
    );
  }
}
