// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/escritorio.dart';
import '../../../core/tema/colores.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/cliente.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/catalogo_repositorio.dart';
import '../../../datos/repositorios/clientes_repositorio.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../logica/clientes.dart';
import '../../perfil/widgets/candado.dart';
import '../../perfil/widgets/estado_perfil.dart';
import '../widgets/tarjeta_cliente.dart';
import 'pantalla_cliente.dart';
import 'pantalla_finanzas_mes.dart';
import '../../../core/textos_app.dart';

/// Abre un enlace externo (WhatsApp o marcador). Reemplazable en pruebas.
final proveedorAbrirEnlace = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Clientes del negocio autenticado con categoría CRM (DERCAS 10).
class PantallaClientes extends ConsumerStatefulWidget {
  const PantallaClientes({super.key, required this.alCotizar});
  final ValueChanged<Cliente> alCotizar;

  @override
  ConsumerState<PantallaClientes> createState() => _PantallaClientesState();
}

class _PantallaClientesState extends ConsumerState<PantallaClientes> {
  static const _filtros = <String?>[null, 'vip', 'recurrente', 'nuevo'];

  String _nombreFiltro(String? f) => switch (f) {
        'vip' => context.textos.filtroVip,
        'recurrente' => context.textos.filtroRecurrentes,
        'nuevo' => context.textos.filtroNormales,
        _ => context.textos.filtroTodos,
      };

  late Stream<Negocio?> _negocio;
  late Stream<List<Cliente>> _clientes;
  final _busqueda = TextEditingController();
  String? _filtro;

  ClientesRepositorio get _repo => ref.read(proveedorClientesRepositorio);

  @override
  void initState() {
    super.initState();
    _suscribir();
  }

  void _suscribir() {
    _negocio = ref.read(proveedorPerfilRepositorio).observar();
    _clientes = _repo.observar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _avisar(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  /// Umbrales del perfil para recalcular la categoría al editar (v2.24).
  (int, int) _umbrales = (1, 5);

  Future<void> _abrirFormulario([Cliente? cliente]) async {
    // Un aviso anterior no debe tapar el botón Guardar del formulario.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final mensaje = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => PantallaCliente(cliente: cliente, umbralRecurrente: _umbrales.$1, umbralVip: _umbrales.$2),
      ),
    );
    if (mensaje != null) _avisar(mensaje);
  }

  Future<void> _abrir(Uri uri, String falla) async {
    try {
      if (!await ref.read(proveedorAbrirEnlace)(uri)) _avisar(falla);
    } catch (_) {
      _avisar(falla);
    }
  }

  Future<void> _eliminar(Cliente cliente) async {
    final t = context.textos;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(contexto.textos.eliminarClientePregunta),
        content: Text(contexto.textos.eliminarClienteDetalle(cliente.nombre)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: Text(contexto.textos.botonCancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text(contexto.textos.botonEliminar),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      final r = await _repo.eliminar(cliente.id);
      _avisar(
        r == ResultadoEscritura.pendiente
            ? t.eliminadoDispositivo
            : t.clienteEliminado,
      );
    } catch (fallo) {
      _avisar(ErroresApp.mensajeFirebase(fallo));
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Negocio?>(
    stream: _negocio,
    builder: (context, perfil) {
      if (perfil.hasError) return _error(perfil.error!);
      final negocio = perfil.data;
      if (negocio == null) return const Center(child: CircularProgressIndicator());
      _umbrales = (negocio.umbralRecurrente, negocio.umbralVip);
      String categoriaDe(Cliente c) => ReglasClientes.categoria(
        totalEventos: c.totalEventos,
        umbralRecurrente: negocio.umbralRecurrente,
        umbralVip: negocio.umbralVip,
        esVipManual: c.esVipManual,
      );
      return Scaffold(
        // Transparente: se ve el fondo del rubro (19.7).
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          key: const ValueKey('nuevo-cliente'),
          onPressed: _abrirFormulario,
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: Text(context.textos.botonNuevo),
        ),
        body: StreamBuilder<List<Cliente>>(
          stream: _clientes,
          builder: (context, consulta) {
            if (consulta.hasError) return _error(consulta.error!);
            if (!consulta.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final todos = consulta.data!;
            final lista = todos
                .where((c) => _filtro == null || categoriaDe(c) == _filtro)
                .where((c) => ReglasClientes.coincide(
                      nombre: c.nombre,
                      whatsapp: c.whatsapp,
                      busqueda: _busqueda.text,
                    ))
                .toList()
              ..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
            Widget tarjeta(Cliente c) =>
                TarjetaCliente(
                  key: ValueKey('cliente-${c.id}'),
                  cliente: c,
                  categoria: categoriaDe(c),
                  alCotizar: () => widget.alCotizar(c),
                  alWhatsapp: () => _abrir(
                    ReglasClientes.enlaceWhatsapp(c.whatsapp),
                    context.textos.noAbreWhatsappCorto,
                  ),
                  alLlamar: () => _abrir(
                    ReglasClientes.enlaceLlamada(c.whatsapp),
                    context.textos.noAbreTelefono,
                  ),
                  alEditar: () => _abrirFormulario(c),
                  alEliminar: () => _eliminar(c),
                );
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                // Finanzas por mes (DERCAS 11, v2.35). El nombre no revela
                // cifras; con "Proteger Finanzas" se pide la huella al tocar.
                Card(
                  child: ListTile(
                    key: const ValueKey('finanzas-por-mes'),
                    leading: const Icon(Icons.calendar_month_outlined),
                    title: Text(context.textos.finanzasPorMes),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => conFinanzasAbiertas(
                      context,
                      ref,
                      () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => PantallaFinanzasMes(hoy: Fechas.ahora())),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('buscar-cliente'),
                  controller: _busqueda,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: context.textos.buscarNombreTelefono,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _busqueda.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: context.textos.limpiarBusqueda,
                            onPressed: () => setState(_busqueda.clear),
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in _filtros)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: ValueKey('filtro-cliente-${f ?? 'todos'}'),
                            label: Text(_nombreFiltro(f)),
                            selected: _filtro == f,
                            onSelected: (_) => setState(() => _filtro = f),
                            selectedColor: ColoresEventa.secundario,
                            checkmarkColor: ColoresEventa.primario,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (lista.isEmpty)
                  _Aviso(
                    todos.isEmpty
                        ? context.textos.sinClientes
                        : context.textos.sinClientesFiltro,
                  )
                // Computadora (etapa 6): dos columnas de tarjetas.
                else if (Escritorio.activo(context) && lista.length > 1)
                  CuadriculaEscritorio(hijos: [for (final c in lista) tarjeta(c)])
                else
                  for (final c in lista) tarjeta(c),
              ],
            );
          },
        ),
      );
    },
  );

  Widget _error(Object fallo) => EstadoPerfil(
    mensaje: ErroresApp.mensajeFirebase(fallo),
    reintentar: () => setState(_suscribir),
  );
}

class _Aviso extends StatelessWidget {
  const _Aviso(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.people_outline, size: 40),
          const SizedBox(height: 12),
          Text(texto, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
