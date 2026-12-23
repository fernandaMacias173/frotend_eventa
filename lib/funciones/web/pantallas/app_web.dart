// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/escritorio.dart';
import '../../../core/tema/tema_app.dart';
import '../../../datos/repositorios/sesion_web_repositorio.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../datos/servicios/sesion_web_servicio.dart';
import '../../../logica/acceso_web.dart';
import '../../../logica/apariencia.dart';
import '../../autenticacion/pantallas/acceso_negocio.dart';
import '../../autenticacion/pantallas/pantalla_autenticacion.dart';
import 'pantalla_sin_acceso_web.dart';

/// Motivo por el que se cerró la sesión web, para explicarlo tras el cierre.
class AvisoWeb {
  const AvisoWeb(this.motivo, {this.correo = '', this.whatsapp});
  final MotivoAccesoWeb motivo;
  final String correo;
  final String? whatsapp;
}

class ControladorAvisoWeb extends Notifier<AvisoWeb?> {
  @override
  AvisoWeb? build() => null;

  void mostrar(AvisoWeb aviso) => state = aviso;
  void limpiar() => state = null;
}

final proveedorAvisoWeb = NotifierProvider<ControladorAvisoWeb, AvisoWeb?>(ControladorAvisoWeb.new);

/// Raíz de la App Web (DERCAS 5.1 y 24.3, v2.30). Sin registro: solo inicio de
/// sesión. Ningún dato del negocio se carga hasta que el Worker confirma el
/// acceso web y la sesión queda marcada con `canal: 'web'`.
class EventaFlexWeb extends ConsumerStatefulWidget {
  const EventaFlexWeb({super.key});

  @override
  ConsumerState<EventaFlexWeb> createState() => _EventaFlexWebState();
}

class _EventaFlexWebState extends ConsumerState<EventaFlexWeb> {
  late final _sesion = ref.read(proveedorSesionWebRepositorio).cambios;

  @override
  Widget build(BuildContext context) {
    final modo = switch (ref.watch(proveedorApariencia).modo) {
      ModoApariencia.claro => ThemeMode.light,
      ModoApariencia.oscuro => ThemeMode.dark,
      ModoApariencia.sistema => ThemeMode.system,
    };
    final aviso = ref.watch(proveedorAvisoWeb);
    return StreamBuilder<CuentaWeb?>(
      stream: _sesion,
      builder: (context, snapshot) {
        final cuenta = snapshot.data;
        return MaterialApp(
          title: 'EventaFlex',
          debugShowCheckedModeBanner: false,
          theme: TemaEventa.claro,
          darkTheme: TemaEventa.oscuro,
          // v2.32 (19.8): español por defecto o inglés, elegido en Apariencia.
          locale: ref.watch(proveedorIdioma),
          localizationsDelegates: delegadosIdioma,
          supportedLocales: idiomasSoportados,
          themeMode: cuenta?.web == true ? modo : ThemeMode.light,
          // Etapa 6: menú lateral y columnas cuando la ventana es ancha.
          builder: (context, child) => ModoWeb(child: child ?? const SizedBox.shrink()),
          home: Builder(builder: (context) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasError) {
              return const Scaffold(
                body: Center(child: Text('No se pudo verificar tu sesión. Recarga la página.')),
              );
            }
            if (cuenta == null) {
              if (aviso != null && TextosAccesoWeb.pantallaCompleta(aviso.motivo)) {
                return PantallaSinAccesoWeb(
                  motivo: aviso.motivo,
                  correo: aviso.correo,
                  whatsapp: aviso.whatsapp,
                  alVolver: ref.read(proveedorAvisoWeb.notifier).limpiar,
                );
              }
              return PantallaAutenticacion(
                key: ValueKey(aviso),
                permitirRegistro: false,
                avisoInicial: aviso == null ? null : TextosAccesoWeb.aviso(aviso.motivo),
              );
            }
            if (!cuenta.web) return PuertaWeb(key: ValueKey(cuenta.uid), cuenta: cuenta);
            return AccesoNegocio(
              key: ValueKey('web-${cuenta.uid}'),
              alPerderAcceso: () => cerrarConAviso(ref, AvisoWeb(MotivoAccesoWeb.accesoPerdido, correo: cuenta.correo)),
            );
          }),
        );
      },
    );
  }
}

/// Guarda el motivo y cierra la sesión: la raíz vuelve a la entrada y lo explica.
Future<void> cerrarConAviso(WidgetRef ref, AvisoWeb aviso) async {
  ref.read(proveedorAvisoWeb.notifier).mostrar(aviso);
  try {
    await ref.read(proveedorSesionWebRepositorio).cerrar();
  } catch (_) {
    // Sin red el cierre local igual ocurre en Firebase Auth.
  }
}

/// Sesión con contraseña recién iniciada: pide al Worker la sesión web y la
/// canjea, o cierra la sesión con el motivo. Solo muestra un indicador.
class PuertaWeb extends ConsumerStatefulWidget {
  const PuertaWeb({super.key, required this.cuenta});

  final CuentaWeb cuenta;

  @override
  ConsumerState<PuertaWeb> createState() => _PuertaWebState();
}

class _PuertaWebState extends ConsumerState<PuertaWeb> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _verificar());
  }

  Future<void> _verificar() async {
    final correo = widget.cuenta.correo;
    ref.read(proveedorAvisoWeb.notifier).limpiar();
    ResultadoSesionWeb r;
    try {
      final token = await ref.read(proveedorSesionWebRepositorio).tokenId();
      r = token == null
          ? const ResultadoSesionWeb(MotivoAccesoWeb.sesionVencida)
          : await ref.read(proveedorSesionWebServicio).solicitar(token);
      if (r.motivo == MotivoAccesoWeb.autorizada) {
        await ref.read(proveedorSesionWebRepositorio).canjear(r.token!);
        return;
      }
    } catch (_) {
      r = const ResultadoSesionWeb(MotivoAccesoWeb.sinConexion);
    }
    if (!mounted) return;
    await cerrarConAviso(ref, AvisoWeb(r.motivo, correo: correo, whatsapp: r.whatsapp));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Comprobando tu acceso web…', key: ValueKey('comprobando-acceso-web')),
            ],
          ),
        ),
      );
}
