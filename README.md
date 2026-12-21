# EventaFlex — App móvil (FRONT_MOVIL)

Aplicación móvil B2B (Flutter) para microempresas de eventos de Chone, Manabí
(Ecuador): catálogo, cotizador con proforma PDF, agenda con control de
capacidad, clientes (CRM), finanzas por evento, Caja del mes, hoja de ruta
para ayudantes y asistente por voz.

Los requisitos están en `DERCAS.md` y las reglas de trabajo en `AGENTS.md`
(carpeta raíz del proyecto, fuera de este repositorio).

## Requisitos

- Flutter (canal estable) y Android SDK. iOS requiere macOS.
- Modo desarrollador de Windows activado (enlaces simbólicos de plugins).
- Archivos de Firebase propios (`android/app/google-services.json` y
  `lib/firebase_options.dart`); no se versionan.

## Comandos

```
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

## App Web de clientes (DERCAS 5.1, v2.30)

La App Web usa su propia entrada, `lib/main_web.dart`. La app móvil sigue con `lib/main.dart`.

```
flutter build web -t lib/main_web.dart --dart-define=EVENTAFLEX_WORKER_URL=<url del Worker>
```

- No tiene registro: las cuentas se crean en el teléfono.
- Tras la contraseña, el Worker (`/cuenta/sesion-web`) comprueba el acceso web y la suspensión. Sin permiso, la web muestra el motivo, ofrece WhatsApp de soporte y cierra la sesión.
- El Worker solo acepta los orígenes de `ORIGENES_WEB`, así que desde `localhost` el navegador bloquea la verificación y la web muestra el aviso de conexión.
- No se publica sin autorización: primero van las reglas y el Worker (ver `BACK/docs/acceso_web.md`).

## Autoría

- **Autora:** Fernanda Macias
- **Proyecto:** EventaFlex, versión 1.0
- **Año:** 2026
- **Derechos:** © 2026 EventaFlex. Todos los derechos reservados. Ver
  [`LICENSE`](LICENSE).

Los datos de autoría que muestra la app están en
`lib/core/constantes/constantes.dart` (clase `InfoApp`).
