import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../logica/combos.dart';

/// Combos rápidos del Cotizador, guardados **solo en este teléfono** y
/// separados por uid (DERCAS v2.17, como la Caja del mes de v2.16). No se
/// escriben en Firestore ni se sincronizan entre dispositivos.
abstract class AlmacenCombos {
  Future<List<Combo>> leer(String uid);
  Future<void> guardar(String uid, List<Combo> combos);
}

class AlmacenCombosPreferencias implements AlmacenCombos {
  const AlmacenCombosPreferencias();

  static String _clave(String uid) => 'combos.$uid';

  @override
  Future<List<Combo>> leer(String uid) async => ReglasCombos.listaDesdeJson(
    (await SharedPreferences.getInstance()).getString(_clave(uid)),
  );

  @override
  Future<void> guardar(String uid, List<Combo> combos) async =>
      (await SharedPreferences.getInstance()).setString(
        _clave(uid),
        ReglasCombos.listaAJson(combos),
      );
}

final proveedorAlmacenCombos = Provider<AlmacenCombos>(
  (ref) => const AlmacenCombosPreferencias(),
);

/// Combos del uid dado: null mientras se leen.
class ControladorCombos extends Notifier<List<Combo>?> {
  ControladorCombos(this.uid);

  final String uid;

  @override
  List<Combo>? build() {
    _cargar();
    return null;
  }

  Future<void> _cargar() async {
    try {
      final v = await ref.read(proveedorAlmacenCombos).leer(uid);
      if (ref.mounted) state = v;
    } catch (_) {
      if (ref.mounted) state = const [];
    }
  }

  Future<bool> _guardar(List<Combo> nuevos) async {
    state = nuevos;
    try {
      await ref.read(proveedorAlmacenCombos).guardar(uid, nuevos);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Devuelve false si el teléfono no pudo guardarlo.
  Future<bool> agregar(Combo combo) => _guardar([...?state, combo]);

  Future<bool> eliminar(String id) => _guardar([
    for (final c in state ?? const <Combo>[])
      if (c.id != id) c,
  ]);
}

final proveedorCombos =
    NotifierProvider.family<ControladorCombos, List<Combo>?, String>(
      ControladorCombos.new,
    );
