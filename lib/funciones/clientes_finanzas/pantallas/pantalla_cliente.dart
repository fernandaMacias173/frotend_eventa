// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utilidades/errores.dart';
import '../../../datos/modelos/cliente.dart';
import '../../../datos/repositorios/catalogo_repositorio.dart';
import '../../../datos/repositorios/clientes_repositorio.dart';
import '../../../logica/clientes.dart';
import '../../../logica/ubicacion.dart';
import '../../agenda/widgets/ubicacion_entrega.dart';
import '../../apariencia/widgets/fondo_rubro.dart';
import '../../../core/textos_app.dart';
import '../textos_clientes.dart';

/// Crear o editar un cliente. Devuelve un mensaje al cerrar.
class PantallaCliente extends ConsumerStatefulWidget {
  const PantallaCliente({super.key, this.cliente, this.umbralRecurrente = 1, this.umbralVip = 5});
  final Cliente? cliente;

  /// Umbrales del perfil (DERCAS 10) para recalcular la categoría al
  /// marcar o desmarcar "Cliente VIP".
  final int umbralRecurrente;
  final int umbralVip;

  @override
  ConsumerState<PantallaCliente> createState() => _PantallaClienteState();
}

class _PantallaClienteState extends ConsumerState<PantallaCliente> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.cliente?.nombre);
  late final _whatsapp = TextEditingController(text: widget.cliente?.whatsapp);
  late final _correo = TextEditingController(text: widget.cliente?.correo);
  late final _identificacion = TextEditingController(
    text: widget.cliente?.identificacion,
  );
  late final _direccion = TextEditingController(
    text: widget.cliente?.direccionReferencia,
  );
  late final _notas = TextEditingController(text: widget.cliente?.notas);
  late Coordenadas? _gps = widget.cliente?.gps;
  late bool _vipManual = widget.cliente?.esVipManual ?? false;
  bool _guardando = false;
  String? _error;

  bool get _editando => widget.cliente != null;

  @override
  void dispose() {
    for (final c in [_nombre, _whatsapp, _correo, _identificacion, _direccion, _notas]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _guardando = true;
      _error = null;
    });
    final repositorio = ref.read(proveedorClientesRepositorio);
    final cliente = Cliente(
      id: widget.cliente?.id ?? repositorio.nuevoId(),
      nombre: _nombre.text,
      whatsapp: ReglasClientes.normalizarWhatsapp(_whatsapp.text)!,
      correo: _correo.text,
      identificacion: _identificacion.text,
      direccionReferencia: _direccion.text,
      notas: _notas.text,
      latitud: _gps?.latitud,
      longitud: _gps?.longitud,
      categoria: ReglasClientes.categoria(
        totalEventos: widget.cliente?.totalEventos ?? 0,
        umbralRecurrente: widget.umbralRecurrente,
        umbralVip: widget.umbralVip,
        esVipManual: _vipManual,
      ),
      totalEventos: widget.cliente?.totalEventos ?? 0,
      esVipManual: _vipManual,
    );
    try {
      final resultado = _editando
          ? await repositorio.actualizar(cliente)
          : await repositorio.crear(cliente);
      if (!mounted) return;
      Navigator.of(context).pop(
        resultado == ResultadoEscritura.pendiente
            ? context.textos.guardadoDispositivo
            : _editando
            ? context.textos.clienteActualizado
            : context.textos.clienteCreado,
      );
    } catch (fallo) {
      setState(() => _error = ErroresApp.mensajeFirebase(fallo));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _campo(
    String clave,
    TextEditingController controlador,
    String etiqueta, {
    String? Function(String?)? validar,
    TextInputType? teclado,
    int? maximo,
    int lineas = 1,
    String? ayuda,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: ValueKey(clave),
      controller: controlador,
      enabled: !_guardando,
      keyboardType: teclado,
      maxLength: maximo,
      minLines: lineas,
      maxLines: lineas == 1 ? 1 : lineas + 2,
      validator: validar,
      decoration: InputDecoration(labelText: etiqueta, helperText: ayuda),
    ),
  );

  @override
  // Ambiente del rubro detrás del formulario (19.7).
  Widget build(BuildContext context) => FondoRubro(child: Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(title: Text(_editando ? context.textos.editarCliente : context.textos.nuevoCliente)),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _campo(
                    'cliente-nombre',
                    _nombre,
                    context.textos.nombreCompleto,
                    validar: (v) => validarNombreCliente(context.textos, v),
                    maximo: ReglasClientes.maxNombre,
                  ),
                  _campo(
                    'cliente-whatsapp',
                    _whatsapp,
                    context.textos.telefonoWhatsapp,
                    validar: (v) => validarWhatsappCliente(context.textos, v),
                    teclado: TextInputType.phone,
                    ayuda: context.textos.telefonoAyuda,
                  ),
                  _campo(
                    'cliente-correo',
                    _correo,
                    context.textos.correoOpcional,
                    validar: (v) => validarCorreoCliente(context.textos, v),
                    teclado: TextInputType.emailAddress,
                  ),
                  _campo(
                    'cliente-identificacion',
                    _identificacion,
                    context.textos.identificacionOpcional,
                    validar: (v) => validarIdentificacionCliente(context.textos, v),
                    teclado: TextInputType.number,
                  ),
                  _campo(
                    'cliente-direccion',
                    _direccion,
                    context.textos.direccionReferenciaOpcional,
                    validar: (v) =>
                        validarLargoCliente(context.textos, v, ReglasClientes.maxDireccion),
                    maximo: ReglasClientes.maxDireccion,
                  ),
                  // F12: punto GPS opcional de la entrega (DERCAS 14.1).
                  CampoGps(valor: _gps, alCambiar: (c) => setState(() => _gps = c)),
                  const SizedBox(height: 12),
                  _campo(
                    'cliente-notas',
                    _notas,
                    context.textos.notasOpcional,
                    validar: (v) =>
                        validarLargoCliente(context.textos, v, ReglasClientes.maxNotas),
                    maximo: ReglasClientes.maxNotas,
                    lineas: 2,
                  ),
                  // VIP manual (v2.24): encendido manda VIP; apagado, la
                  // categoría vuelve a calcularse por eventos (DERCAS 10).
                  Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: SwitchListTile(
                      key: const ValueKey('cliente-vip-manual'),
                      value: _vipManual,
                      onChanged: _guardando ? null : (v) => setState(() => _vipManual = v),
                      secondary: const Icon(Icons.workspace_premium_outlined),
                      title: Text(context.textos.clienteVip),
                      subtitle: Text(_vipManual
                          ? context.textos.vipManual
                          : context.textos.vipAutomatico('${widget.umbralVip}', '${widget.cliente?.totalEventos ?? 0}')),
                    ),
                  ),
                  // Aviso LOPDP: datos personales bajo responsabilidad del dueño (DERCAS 18).
                  Text(
                    context.textos.avisoDatosCliente,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Semantics(liveRegion: true, child: Text(_error!)),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const ValueKey('guardar-cliente'),
                    onPressed: _guardando ? null : _guardar,
                    child: Text(_guardando ? context.textos.perfilGuardando : context.textos.botonGuardar),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ));
}
