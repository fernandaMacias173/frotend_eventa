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

## Autoría

- **Autora:** Fernanda Macias
- **Proyecto:** EventaFlex, versión 1.0
- **Año:** 2026
- **Derechos:** © 2026 EventaFlex. Todos los derechos reservados. Ver
  [`LICENSE`](LICENSE).

Los datos de autoría que muestra la app están en
`lib/core/constantes/constantes.dart` (clase `InfoApp`).
