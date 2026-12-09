import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_cliente.dart';
import 'package:eventaflex/logica/clientes.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/clientes_falso.dart';

/// VIP manual del cliente (DERCAS 10, v2.24).
void main() {
  String cat(int eventos, {bool manual = false}) =>
      ReglasClientes.categoria(totalEventos: eventos, umbralRecurrente: 1, umbralVip: 5, esVipManual: manual);

  test('automático por eventos; marcado a mano siempre es VIP', () {
    expect([cat(0), cat(1), cat(4), cat(5)], ['nuevo', 'recurrente', 'recurrente', 'vip']);
    expect([cat(0, manual: true), cat(2, manual: true)], ['vip', 'vip']);
  });

  test('esVipManual se guarda solo cuando es true', () {
    const base = Cliente(id: 'c', nombre: 'Ana', whatsapp: '+593991111111');
    expect(base.camposEditables().containsKey('esVipManual'), isFalse);
    const vip = Cliente(id: 'c', nombre: 'Ana', whatsapp: '+593991111111', esVipManual: true);
    expect(vip.camposEditables()['esVipManual'], isTrue);
    expect(Cliente.desdeMapa('c', {'esVipManual': true}).esVipManual, isTrue);
    expect(Cliente.desdeMapa('c', const {}).esVipManual, isFalse);
    expect(vip.conEventos(3, 'vip').esVipManual, isTrue);
  });

  testWidgets('el interruptor "Cliente VIP" marca y desmarca, recalculando la categoría', (tester) async {
    const ana = Cliente(id: 'a', nombre: 'Ana Vera', whatsapp: '+593991111111', categoria: 'recurrente', totalEventos: 2);
    final repo = ClientesFalso([ana]);
    Future<void> abrir(Cliente c) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [proveedorClientesRepositorio.overrideWithValue(repo)],
        child: MaterialApp(
          theme: TemaEventa.claro,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<String>(
                builder: (_) => PantallaCliente(cliente: c, umbralRecurrente: 1, umbralVip: 5),
              )),
              child: const Text('abrir'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await abrir(ana);
    final interruptor = find.byKey(const ValueKey('cliente-vip-manual'));
    expect(tester.widget<SwitchListTile>(interruptor).value, isFalse);
    expect(find.text('Automático: será VIP con 5 eventos confirmados o finalizados (lleva 2).'), findsOneWidget);
    await tocar(interruptor);
    expect(find.text('Marcado a mano: siempre será VIP.'), findsOneWidget);
    await tocar(find.byKey(const ValueKey('guardar-cliente')));
    expect((repo.clientes.single.esVipManual, repo.clientes.single.categoria), (true, 'vip'));

    // Desmarcar: vuelve a la categoría automática (2 eventos → Recurrente).
    await abrir(repo.clientes.single);
    expect(tester.widget<SwitchListTile>(interruptor).value, isTrue);
    await tocar(interruptor);
    await tocar(find.byKey(const ValueKey('guardar-cliente')));
    expect((repo.clientes.single.esVipManual, repo.clientes.single.categoria), (false, 'recurrente'));
  });
}
