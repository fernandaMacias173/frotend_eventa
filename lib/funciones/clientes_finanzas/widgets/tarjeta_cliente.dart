// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../datos/modelos/cliente.dart';
import '../../../logica/catalogo.dart' show iniciales;
import 'insignia_categoria.dart';
import '../../../core/textos_app.dart';

class TarjetaCliente extends StatelessWidget {
  const TarjetaCliente({
    super.key,
    required this.cliente,
    required this.categoria,
    required this.alCotizar,
    required this.alWhatsapp,
    required this.alLlamar,
    required this.alEditar,
    required this.alEliminar,
  });

  final Cliente cliente;

  /// Categoría calculada con los umbrales actuales del perfil.
  final String categoria;
  final VoidCallback alCotizar;
  final VoidCallback alWhatsapp;
  final VoidCallback alLlamar;
  final VoidCallback alEditar;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: alEditar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: ColoresEventa.fondo,
                    foregroundColor: ColoresEventa.primario,
                    child: Text(iniciales(cliente.nombre)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cliente.nombre, style: textos.titleMedium),
                        Text(cliente.whatsapp, style: textos.bodySmall),
                        if (cliente.direccionReferencia.isNotEmpty)
                          Text(
                            cliente.direccionReferencia,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textos.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  InsigniaCategoria(categoria: categoria),
                ],
              ),
              const Divider(height: 24),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton.icon(
                    key: ValueKey('cotizar-${cliente.id}'),
                    onPressed: alCotizar,
                    icon: const Icon(Icons.request_quote_outlined),
                    label: Text(context.textos.accionCotizar),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: context.textos.whatsappA(cliente.nombre),
                        onPressed: alWhatsapp,
                        icon: const Icon(Icons.chat_outlined),
                      ),
                      IconButton(
                        tooltip: context.textos.llamarA(cliente.nombre),
                        onPressed: alLlamar,
                        icon: const Icon(Icons.call_outlined),
                      ),
                      IconButton(
                        tooltip: context.textos.editarA(cliente.nombre),
                        onPressed: alEditar,
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: context.textos.eliminarA(cliente.nombre),
                        onPressed: alEliminar,
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
