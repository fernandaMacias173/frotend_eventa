// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../datos/modelos/cliente.dart';
import '../../../logica/clientes.dart';
import '../../clientes_finanzas/pantallas/pantalla_cliente.dart';
import '../../../core/textos_app.dart';

/// Hoja inferior para elegir un cliente o crear uno nuevo sin salir del
/// Cotizador. Devuelve el cliente elegido.
Future<Cliente?> elegirCliente(BuildContext context, List<Cliente> clientes) =>
    showModalBottomSheet<Cliente>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _Selector(clientes: clientes),
    );

class _Selector extends StatefulWidget {
  const _Selector({required this.clientes});
  final List<Cliente> clientes;

  @override
  State<_Selector> createState() => _SelectorState();
}

class _SelectorState extends State<_Selector> {
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final lista = widget.clientes
        .where((c) => ReglasClientes.coincide(nombre: c.nombre, whatsapp: c.whatsapp, busqueda: _busqueda))
        .toList()
      ..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.textos.eligeElCliente, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('buscar-cliente-cotizador'),
                onChanged: (v) => setState(() => _busqueda = v),
                decoration: InputDecoration(
                  labelText: context.textos.buscarNombreTelefono,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('crear-cliente-cotizador'),
                // El cliente nuevo aparece en la lista al guardarse (stream).
                onPressed: () async {
                  final mensaje = await Navigator.of(context).push<String>(
                    MaterialPageRoute(builder: (_) => const PantallaCliente()),
                  );
                  if (mensaje != null && context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: Text(context.textos.crearClienteNuevo),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: lista.isEmpty
                    ? Center(child: Text(context.textos.sinClientesCoinciden))
                    : ListView(
                        children: [
                          for (final c in lista)
                            ListTile(
                              key: ValueKey('elegir-${c.id}'),
                              leading: const Icon(Icons.person_outline),
                              title: Text(c.nombre),
                              subtitle: Text(c.whatsapp),
                              onTap: () => Navigator.pop(context, c),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
