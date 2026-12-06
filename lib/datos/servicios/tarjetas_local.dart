import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fecha (`AAAA-MM-DD`) de la última tarjeta para Estados compartida, guardada
/// **solo en este teléfono** y separada por uid (DERCAS 12.4, F11). Sirve para
/// avisar si ya se generó una el mismo día; no se escribe en Firestore.
abstract class RegistroTarjetas {
  Future<String?> ultima(String uid);
  Future<void> marcar(String uid, String fechaClave);
}

class RegistroTarjetasPreferencias implements RegistroTarjetas {
  const RegistroTarjetasPreferencias();

  static String _clave(String uid) => 'tarjetaEstado.ultima.$uid';

  @override
  Future<String?> ultima(String uid) async => (await SharedPreferences.getInstance()).getString(_clave(uid));

  @override
  Future<void> marcar(String uid, String fechaClave) async =>
      (await SharedPreferences.getInstance()).setString(_clave(uid), fechaClave);
}

final proveedorRegistroTarjetas = Provider<RegistroTarjetas>((ref) => const RegistroTarjetasPreferencias());
