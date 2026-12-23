# DERCAS
**Documento de Especificación de Requisitos y Características del Sistema**
**Proyecto:** EventaFlex | **Versión:** 2.32 | **Ubicación:** Chone, Manabí, Ecuador

> Este documento es la **fuente de verdad** del proyecto. Todo agente de IA debe leerlo antes de desarrollar cualquier funcionalidad. Si algo no está aquí, no se inventa: se pregunta.
>
> **Versión 2.3:** incorpora el brochure promocional en PDF (12.3), las tarjetas 1:1 para Estados de WhatsApp (12.4), la ubicación de entrega con ruta (14.1) y el asistente por comandos de voz (19.6), con las reglas RN-07 y RN-08.
>
> **Versión 2.4 (cambio autorizado):** sustituye Firebase Storage y Cloud Functions por Cloudinary Free y Cloudflare Workers Free, sin R2 ni tarjeta. Firebase Auth y Firestore permanecen en Spark. Arquitectura aprobada condicionada a la prueba B3 de privacidad y cuotas: no se declara implementada ni gratuita sin límites. B4 requiere validar su protocolo de borrado reiniciable.
>
> **Versión 2.5 (cambio autorizado por la responsable del proyecto, 2026-12-03):** el **logo comercial del negocio** se sube directamente desde la app a Cloudinary con el preset unsigned `eventaflex_logos` (carpeta `eventaflex/logos`) y `logoPath` guarda su `secure_url` pública. Es una excepción **solo para el logo**, que es material de marca destinado a mostrarse a clientes; las fotos de catálogo y portafolio siguen siendo privadas mediante el Worker. Se añaden al negocio `rubro` y `categorias` (categorías propias editables). El logo de EventaFlex no cambia: es la marca fija de la plataforma.
>
> **Versión 2.6 (cambio autorizado por la responsable del proyecto, 2026-12-03):** las **fotos del catálogo** (`Inventario.fotoPath`) también se suben con el preset unsigned `eventaflex_logos` (carpeta `eventaflex/catalogo`) y guardan su `secure_url` pública; el **portafolio** sigue privado mediante el Worker. `Inventario` añade `descripcion` (opcional). Se completan las categorías sugeridas de Catering y Decoración.
>
> **Versión 2.7 (cambio autorizado por la responsable del proyecto, 2026-12-03):** `Clientes` añade `correo` e `identificacion` (cédula o RUC), ambos opcionales. La categoría `nuevo` se muestra en la interfaz como **"Normal"**. Desde cada cliente se puede iniciar una cotización con el cliente preseleccionado y abrir WhatsApp (`https://wa.me/...`) o el marcador (`tel:`) mediante enlaces del sistema.
>
> **Versión 2.8 (cambio autorizado por la responsable del proyecto, 2026-12-03):** la cotización es el mismo documento `Negocios/{uid}/Eventos/{id}` (no se crea una colección `Cotizaciones`). Se añade el estado **`enviado`** ("Enviada": proforma compartida con el cliente, sin pagos; no bloquea agenda ni stock). En la interfaz los estados se muestran como Borrador, Enviada, Reserva parcial, Confirmada, Finalizada y Cancelada. Las reglas exigen que el estado sea coherente con `totalPagadoCentavos` (15). Al pasar a Confirmado o Finalizado (o salir de ellos), la app ajusta `Clientes.totalEventos` y `categoria` en el mismo lote de escritura. El PDF incluye un pie discreto de texto "Generado con EventaFlex" (sin el logo de EventaFlex).
>
> **Versión 2.9 (cambio autorizado por la responsable del proyecto, 2026-12-04):** modalidades de cobro según el rubro. `reglaCobro` añade **`dia`** (por día); `unidad` se muestra como "Por evento" en rubros de alquiler y "Por unidad" en rubros de consumo. Los rubros de consumo (Repostería y Postres, Catering y Banquetes, o texto libre de bocaditos/pastelería/comida) solo ofrecen unidad y paquete; los de alquiler (Mobiliario, Decoración, sonido, carpas, locales, fotografía… y cualquier rubro no reconocido) ofrecen por evento, por día y por hora. Los ítems del evento guardan **`duracion`** (horas o días cobrados; 1 en las demás reglas) en lugar de `horas` (los eventos anteriores se siguen leyendo). El evento sigue ocurriendo en un solo día (`fechaClave`), pero un ítem `stock` cobrado por días con `duracion` N **bloquea ese stock N días consecutivos** desde `fechaClave` (14). No se crea el campo `unidadCobro`.
>
> **Versión 2.10 (cambio autorizado por la responsable del proyecto, 2026-12-04):** el panel de administración muestra también `rubro` y `creadoEn` (fecha de registro) del documento principal en la lista y en la ficha, permite buscar por rubro y añade el conteo de negocios por rubro a las métricas. Siguen prohibidos los datos operativos: el panel **no** cuenta eventos ni cotizaciones (viven en subcolecciones, RN-04). La cuenta del superadministrador se crea y recibe el claim `admin: true` con el script `BACK/scripts/superadmin.mjs` (B5); una cuenta dueña de un negocio no puede ser superadministradora.
>
> **Versión 2.11 (cambio autorizado por la responsable del proyecto, 2026-12-05):** soporte público antes de iniciar sesión y clasificación por emergencia. Desde la pantalla de inicio de sesión, una persona que perdió acceso a su correo o cuenta puede enviar una solicitud a `Soporte` **sin sesión** ("Ayuda de acceso"), con nombre del negocio, correo registrado, teléfono/WhatsApp, tipo de problema y descripción. Se añaden a `Soporte` los campos `correoContacto`, `telefonoContacto`, `categoria`, `prioridad`, `origen` y `creadoEn`; se conservan `nombreNegocio` y `mensaje`. La prioridad se asigna automáticamente según el tipo de problema. Nadie sin sesión puede leer, editar ni borrar solicitudes. El formulario público muestra un aviso breve de que los datos solo se usan para responder la solicitud. **Limitación conocida:** sin sesión ni App Check no se puede limitar la cantidad de solicitudes públicas; las reglas validan estrictamente cada campo y el riesgo se revisará más adelante (App Check).
>
> **Versión 2.12 (cambio autorizado por la responsable del proyecto, 2026-12-05):** el asistente por voz (19.6, tarea F13) se amplía a un **asistente operativo por voz y texto**: además de agendar, cotizar y consultar, crea recordatorios, registra gastos y ayudantes (solo en eventos en Reserva parcial o Confirmado, como en F6), consulta eventos próximos, saldo por cobrar, deuda de un cliente y ganancia neta del mes, y calcula presupuestos rápidos con cantidades y precios dictados. El presupuesto rápido **no muestra margen** (el catálogo no guarda costos). Para convertirlo en borrador de cotización, cada producto debe existir en el catálogo y se usan sus precios; si un producto no está en el catálogo, el cálculo se muestra pero el borrador no se crea. Toda escritura sigue RN-07 con una tarjeta de confirmación.
>
> **Versión 2.13 (cambio autorizado por la responsable del proyecto, 2026-12-05):** el brochure de una página (12.3, tarea F10) se amplía a un **catálogo PDF de varias páginas** con tres **plantillas cerradas** (Editorial Menta, Gala Nocturna y Festiva Coral), que se eligen pero no se editan. Permite incluir todo el catálogo activo o una selección personalizada, mostrar u ocultar precios y escribir un título de portada opcional. Usa las fotos de los productos del catálogo (o un marcador con el ícono de la categoría si no hay foto o no hay red). Excepción de color (19.3): Coral y Ámbar pueden usarse como acento decorativo **solo** en la plantilla Festiva Coral del PDF; el texto sobre ellos sigue siendo Azul noche.
>
> **Versión 2.14 (cambio autorizado por la responsable del proyecto, 2026-12-05):** se levanta la restricción de modo oscuro y se añade la sección **19.7 (Apariencia)**. Incluye modo Claro/Oscuro/Automático, una escena viva de fondo según el rubro y micro-interacciones. En 19.5 se añade un selector de temporada con sugerencia automática, y en 19.6 el micrófono se puede arrastrar. Todo se guarda solo en el teléfono (`shared_preferences`) y no crea campos ni colecciones en Firestore. El modo oscuro y los estilos de rubro usan **solo** colores de la paleta 19.3 con transparencias. Coral y Ámbar no se usan como decoración en la app.
>
> **Versión 2.15 (cambio autorizado por la responsable del proyecto, 2026-12-05):** Catálogo y Portafolio se divide en dos pestañas: **"Productos / Servicios"** y **"Portafolio (Trabajos Realizados)"** (12.2). El portafolio guarda fotos de eventos anteriores con título breve, categoría y fecha opcional, **sin precio**, y se **reordena arrastrando** para destacar primero los mejores trabajos. Mientras el Worker no tenga la ruta privada del portafolio (B3), las fotos, sus datos y su orden se guardan **solo en el teléfono** (carpeta privada de la app, separada por uid): no se suben a Cloudinary ni a Firestore, no son públicas y no se sincronizan entre dispositivos. El catálogo PDF puede incluir una sección **"Trabajos realizados"** y suma la 4ª plantilla cerrada **Temporada y Festividades** (12.3). Se añade el **flyer publicitario en una sola imagen PNG 1080 × 1350** (12.5, RF-11). El flyer y los catálogos PDF llevan una firma de texto discreta **"Creado con EventaFlex"** (semitransparente en el flyer, muy pequeña en el pie del PDF); nunca el logo de EventaFlex ni en lugar del logo del negocio. La plantilla de temporada y el flyer usan **solo** Azul noche, Lila suave, Menta y Blanco/Blanco humo.
>
> **Versión 2.16 (cambio autorizado por la responsable del proyecto, 2026-12-05):** se añaden la **Caja del mes** (presupuesto operativo mensual, 11.1), la **hoja de ruta para ayudantes** con checklist e indicaciones sin precios (14.2), el **bloqueo opcional con huella o PIN** del teléfono (24.1, paquete `local_auth`) y la pantalla **Acerca de EventaFlex** con versión, autoría y derechos (8), más el pie "EventaFlex © 2026" en el inicio de sesión. El tope mensual, el checklist y las preferencias de bloqueo se guardan **solo en el teléfono** (`shared_preferences`, separados por uid): no crean campos ni colecciones en Firestore, no cambian las reglas de `BACK` y no se sincronizan entre dispositivos. Lo gastado sale de los `Gastos` reales del mes.
>
> **Versión 2.17 (cambio autorizado por la responsable del proyecto, 2026-12-05):** mejoras de agenda y operación, todas locales y sin infraestructura nueva. (1) **Etiquetas tipo calendario** bajo el número de cada día con eventos (14.3). (2) **Vista ampliada del día**: tocar un día con eventos activos abre un panel deslizable con el detalle y accesos directos (14.3). (3) **Acciones rápidas** de 48 dp en cada tarjeta de evento: Cobrar, WhatsApp y Hoja de ruta (14.3). (4) **Recordatorio de cobro por WhatsApp** con mensaje prellenado mediante `wa.me` (9). (5) Sección **"Hoy y mañana: entregas y retiros"** en el Dashboard (9). (6) **Combos rápidos** en el Cotizador (13). (7) Nuevo **lugar inicial del micrófono**: abajo a la derecha, encima de la barra inferior (19.6). Los combos se guardan **solo en el teléfono** (22.2). Las etiquetas, el panel, las acciones y los mensajes se calculan con los datos existentes: no se crean campos ni colecciones en Firestore y las reglas de `BACK` no cambian. WhatsApp solo se abre con el texto listo: el dueño lo revisa y lo envía (RF-06, sin API de WhatsApp Business ni envíos automáticos).
>
> **Versión 2.18 (cambio autorizado por la responsable del proyecto, 2026-12-05):** interfaz adaptada al rubro y gastos por evento, 100 % local, costo $0 y sin cambiar el contrato de Firestore ni las reglas de `BACK`. (1) **Perfil del rubro** (12.6): modalidades de cobro con nombre propio por rubro, categorías de gasto por rubro, insignia de stock libre del día, vitrina de fotos y hora de servicio para catering. Las modalidades son etiquetas sobre los valores de `reglaCobro` existentes (`unidad`, `hora`, `dia`, `paquete`). (2) **Gastos del evento** en la ficha (11): Total cobrado − Total gastos = Ganancia neta real, con las categorías del rubro guardadas sobre los `tipo` existentes de `Gastos` y el nombre de la categoría al inicio del `concepto`. (3) **Cierre rápido** "Marcar recogido" / "Marcar cerrado" en "Hoy y mañana" y en la ficha (14.4), guardado solo en el teléfono. (4) **Mejora visual**: categorías como botones circulares con ícono y selección animada, tarjetas de artículo con foto o ilustración, vista previa con miniaturas de la misma categoría y botón + circular animado (12.6); las métricas del Dashboard son tocables (9).

> **Versión 2.19 (cambio autorizado por la responsable del proyecto, 2026-12-06):** F8 y blindajes de la auditoría de seguridad. (1) **Ubicación (F12, ya implementada):** las indicaciones para ayudantes enlazan a Google Maps (`https://www.google.com/maps/search/?api=1&query=`) en lugar de OpenStreetMap, con el GPS si existe o la dirección. (2) **App Check:** se aprueba el paquete `firebase_app_check` (oficial de Firebase, BSD-3) para proteger Auth y Firestore contra bots y abuso: Play Integrity en Android en *release* y proveedor de depuración en *debug* (el emulador funciona registrando su token de depuración en la consola). La aplicación obligatoria se activa en la consola solo después de verificar las métricas. (3) **Respaldo:** la app desactiva el respaldo automático de Android (`android:allowBackup="false"`) para que la caché y los datos locales de clientes no se copien fuera del teléfono (LOPDP). (4) **Auditoría:** `Negocios/{uid}` registra `estadoActualizadoEn` y `estadoActualizadoPor` cuando el superadministrador cambia el `estado` (22.1, 23). (5) **`Eliminaciones/{uid}`:** se aprueba su esquema de control sin datos personales (22.1). (6) **Textos legales:** Términos y Política de Privacidad redactados (18) con la responsable y el contacto del proyecto. (7) **Conexión:** indicador visual de conexión con `connectivity_plus` y aviso de cambios pendientes de sincronizar (16).
>
> **Versión 2.20 (cambio autorizado por la responsable del proyecto, 2026-12-06):** el asistente (19.6, F13) ejecuta acciones dentro de la app. (1) **Apariencia por voz o texto:** "pon modo oscuro", "cambia a modo claro", "modo automático", "activa/quita las figuras de fondo" y "activa/apaga los detalles festivos" se aplican al instante y el asistente lo confirma; son preferencias del teléfono (19.7), no datos del negocio, por eso no pasan por la tarjeta de RN-07 ni tocan Firestore. (2) **Pedidos dictados con el catálogo:** "crea un pedido para Ana de 20 sillas y 2 mesas para el sábado" busca cada artículo en el catálogo y usa su precio (y sus descuentos por volumen); solo pregunta lo que falta (cliente, productos, fecha o cuál artículo si hay varios); si un artículo no está en el catálogo pregunta su nombre en el catálogo o permite "quitar", nunca inventa un precio (v2.12); siempre muestra la tarjeta y guarda un Borrador de cotización solo al confirmar (RN-07). (3) **Consultas nuevas:** cliente más fiel (más eventos Confirmados o Finalizados, como el CRM de la sección 10; sin montos si "Proteger Finanzas" está activo), resumen del negocio y guía rápida de cada pestaña (Inicio, Agenda, Cotizador, Catálogo y Portafolio, Clientes y Finanzas, Perfil). (4) **Orientación amable:** saludos y agradecimientos tienen respuesta, y una frase no reconocida recibe una orientación con ejemplos en lugar de "No entendí".
>
> **Versión 2.21 (cambio autorizado por la responsable del proyecto, 2026-12-06):** protecciones de acceso. (1) **Bloqueo temporal:** en el login de la app y del panel, 5 intentos fallidos seguidos (o la respuesta `too-many-requests` de Firebase Auth) bloquean el botón de ingreso 15 minutos en ese dispositivo, con el tiempo restante en pantalla; recuperar la contraseña sigue disponible. Los errores de red no cuentan. (2) **Alerta al superadministrador:** al activarse el bloqueo, la app o el panel envían al Worker `POST /seguridad/alerta-intentos` (sin sesión; límite por IP, campos validados y una alerta por correo y tipo cada 15 minutos), que la guarda en la nueva colección `AlertasSeguridad` (22.1). El panel muestra un aviso y una bandeja "Seguridad"; solo el superadministrador las lee y las marca como atendidas. (3) **Privacidad (LOPDP):** al atenderla se borra el correo y queda quién y cuándo la atendió. (4) **Recuperación de contraseña sin enumeración:** la app y el panel muestran el mismo mensaje neutro exista o no la cuenta, y el login no distingue "correo no registrado" de "contraseña incorrecta". Las colecciones siguen la convención PascalCase del diccionario.
>
> **Versión 2.22 (cambio autorizado por la responsable del proyecto, 2026-12-06):** el asistente (19.6, F13) consulta y registra los datos guardados del negocio. (1) **Disponibilidad de la agenda:** "¿tengo el día disponible mañana?", "¿estoy libre el sábado 12?", "¿qué días tengo libres esta semana?" o "¿y el fin de semana?" responden con los eventos del día y su nivel Verde/Amarillo/Rojo (14 y 16); los Borradores y Enviadas no ocupan agenda (RN-02). Frases como "para el día…" o "para agendar una cita" ya no se toman como nombre de cliente. (2) **Inventario:** "¿hay sillas disponibles?", "¿me alcanza para 30 mesas?", "¿qué materiales tengo?" o "¿quedan ingredientes?" leen el catálogo real: unidades libres del día (stock total menos lo reservado), control por producción o sin control. El catálogo no guarda ingredientes por separado y el asistente lo explica. (3) **Clientes:** lista, búsqueda por nombre o teléfono e historial de pedidos de un cliente, con su categoría (10). (4) **Finanzas por periodo:** ingresos (pagos), gastos y balance de hoy, la semana o el mes, y pedidos pendientes (cotizaciones por cerrar y reservas con saldo). Respetan "Proteger Finanzas". (5) **Registros con tarjeta de confirmación (RN-07):** registrar un cliente (nombre y WhatsApp obligatorio, sin duplicar nombre ni número); al pedir un pedido o evento para un cliente que no existe, ofrece registrarlo en el mismo flujo y guarda ambos al confirmar; sumar, quitar o fijar el stock total de un artículo con control `stock` (nunca por debajo de 0); y registrar un pago de un pedido con saldo, con el estado según lo pagado (15) y sin sobrevender la fecha (RN-02, 14). Usa los mismos repositorios, campos y reglas que los formularios: **no se crean colecciones ni campos** y las reglas de `BACK` no cambian. Los artículos nuevos del catálogo se siguen creando solo desde Catálogo (necesitan precio y categoría).
>
> **Versión 2.26 (cambio autorizado por la responsable del proyecto, 2026-12-11; rama `mejoras-pre-jurado`):** (1) **Combos con hasta 3 fotos (12.1, 22.1):** solo los artículos cuya categoría empieza por "Combos" (en cualquier rubro; "Combos" se ofrece siempre al crear un artículo y se sugiere en los 5 rubros) admiten hasta 3 fotos; las demás categorías siguen con una sola. `fotoPath` sigue siendo la principal y `Inventario` añade `fotosExtra` (opcional, lista de hasta 2 URL con el mismo formato que `fotoPath`); los artículos anteriores se leen igual. La tarjeta del Catálogo y el catálogo PDF muestran las fotos del combo en collage (2 lado a lado; 3 con una grande y dos apiladas). Las reglas de `BACK` validan `fotosExtra` (23). (2) **Flexi (19.6):** el asistente se llama Flexi y sigue siendo local (sin IA en la nube, sin costo, funciona sin internet). Responde "¿qué se alquila más?" o "¿qué me conviene promocionar?" con lo más pedido, lo que más ingresos deja (no margen: el catálogo no guarda costos), venta promedio, tasa de cierre, combos, artículos sin salida y la temporada; y prepara mensajes de WhatsApp de seguimiento, anticipo, saldo, confirmación de entrega y cotización detallada para un cliente (el dueño los revisa y envía, RF-06). Sin red, avisa con amabilidad y sigue respondiendo con los datos guardados. (3) **Voz:** antes de hablar se quitan viñetas, símbolos y emojis, los montos se leen en dólares, la voz se configura una sola vez (velocidad 0,48, tono 1,0), cada respuesta calla la anterior y los textos largos se leen en fila por frases. (4) **Cotizador:** "Suele ir con esto" sugiere hasta 3 artículos según lo que se vendió junto antes (sin historial, primero los Combos), sin repetir lo elegido ni ofrecer inactivos o agotados ese día; bajo el total se compara con la venta promedio (oculto con "Proteger Finanzas"); el WhatsApp de la cotización guardada lleva el detalle de artículos, el total y cómo reservar. Solo con la paleta 19.3. **Catálogo PDF compacto (12.3):** las cuatro plantillas reemplazan la hoja de portada por un encabezado del negocio en la primera hoja (logo, nombre, título y vigencia) y muestran tarjetas de alto fijo en 2 columnas, 3 filas por hoja: foto o collage del Combo a todo el ancho arriba y, debajo, nombre en negrita, categoría discreta, descripción de hasta 2 líneas y precio destacado. Cada fila es un bloque indivisible (ninguna tarjeta queda cortada entre hojas); en Gala Nocturna la barra de categoría va unida a su primera fila.

> **Versión 2.27 (cambio autorizado por la responsable del proyecto, 2026-12-11; rama `mejoras-pre-jurado`):** **soporte técnico remoto** del superadministrador, sin Cloud Functions y sin que el superadmin conozca contraseñas ni lea subcolecciones (23, RN-04, LOPDP). Todo pasa por el Worker (24), con un registro de cada acción en `AuditoriaSoporte`. (1) **Código de recuperación de un solo uso** (decisión de la responsable: en lugar de una contraseña temporal visible): desde la ficha del negocio, el panel genera un código de 8 símbolos que vence en 30 minutos y admite 5 intentos, y lo copia o lo envía por WhatsApp. En la app, "Tengo un código de soporte" pide correo, código y la contraseña nueva **que elige el dueño**. El Worker la fija y cierra las sesiones anteriores. Solo se guarda el hash del código, en `Recuperaciones/{uid}`. (2) **Actualizar correo de acceso:** el Worker cambia el correo en Auth y en `Negocios.correo`. Rechaza correos en uso. (3) **Desbloquear acceso:** el bloqueo de 15 minutos (v2.21) sigue en el dispositivo. El superadmin lo anula desde la ficha o desde la alerta en "Seguridad" (la alerta queda atendida y sin correo). El Worker anota la hora en `BloqueosAcceso`, y la app, con "Ya me desbloquearon", pregunta si su bloqueo fue anulado. (4) **Limpiar caché y re-sincronizar:** el Worker pone `Negocios.resincronizarEn`. La app reconecta Firestore, vacía las cachés de imágenes y, solo si ya subió los cambios pendientes, borra la caché local de Firestore en el siguiente arranque. Nunca pierde datos sin sincronizar. (5) **Contacto por WhatsApp** al teléfono registrado del negocio, con mensaje prellenado (enlace `wa.me`, sin API de WhatsApp Business). (6) **Reportes técnicos:** `Soporte` añade `subtipo` (`sincronizacion`, `almacenamiento`, `red`, `otro`) solo con categoría técnica; el tipo sugiere la emergencia (sincronización → Crítica, red → Baja, los demás → Media). La bandeja del panel filtra los reportes técnicos y muestra su tipo. Se aprueba `url_launcher` (6.2) también en el panel. Las acciones no se aplican sobre negocios en borrado ni sobre cuentas de superadmin; el código y el desbloqueo exigen un negocio activo.

> **Versión 2.30 (cambio autorizado por la responsable del proyecto, 2026-12-19; rama `feature/app-web-clientes`):** **App Web de clientes** (5.1): los dueños que pagan usan EventaFlex desde la computadora con su misma cuenta, en un sitio aparte del panel (`https://eventaflex-app.web.app`). (1) **Sin registro en la web:** solo inicio de sesión con correo y contraseña. (2) **Acceso pagado:** nuevo campo `Negocios.accesoWeb`, que solo cambia el superadministrador (7.2, 22.1). Sin él, la web explica que es una función de pago, ofrece contacto por WhatsApp y no carga datos. (3) **Sesión web marcada:** el Worker comprueba el acceso y entrega una sesión con `canal: 'web'`, y las reglas exigen `accesoWeb` a esas sesiones (23, 24.3). (4) **App Check con Play Integrity** será obligatorio al publicar la app móvil en Play Store (24.3). (5) **Maqueta y Portafolio sincronizados** entre teléfono y computadora (12.2, 12.7, 22.1); las fotos del espacio del cliente siguen sin subirse. (6) **Entrada separada** `lib/main_web.dart`: la app móvil conserva `lib/main.dart`. El pago se gestiona fuera del sistema (26). La app web se entrega por etapas (5.1).
>
> **Versión 2.31 (cambio autorizado por la responsable del proyecto, 2026-12-20; rama `feature/app-web-sincronizacion`):** se aprueba el **contrato de sincronización** de la etapa 5 de la App Web (5.1). (1) **Portafolio:** `Negocios/{uid}/Portafolio/{id}` suma `orden` y `fechaClave` (22.1). Su foto es un JPEG privado de hasta 1 000 000 bytes. (2) **Maqueta:** nueva subcolección `Negocios/{uid}/Maqueta/{id}` con tres tipos: `recorte`, `pieza` y `plantilla` (22.1). Las imágenes de recortes y piezas son PNG privados de hasta 1 000 000 bytes. (3) **Topes:** hasta 60 trabajos en el Portafolio, 150 imágenes entre piezas y recortes, y 30 plantillas. (4) **Imágenes:** el Worker lee, sube y borra las fotos del Portafolio y la Maqueta con las mismas comprobaciones que el logo, incluido el acceso web (22.2, 24). `fotoPath` guarda la ruta relativa, no una URL. (5) **Privacidad:** las fotos del espacio del cliente **nunca** se suben (18). (6) **Migración:** la versión nueva de la app móvil sube lo que ya está en el teléfono y no borra la copia local hasta confirmar la subida. Si dos dispositivos cambian lo mismo, gana la última escritura (16).

> **Versión 2.32 (cambio autorizado por la responsable del proyecto, 2026-12-23):** **Idioma de la interfaz** (19.8). (1) La app móvil y la App Web se ven en **Español (Ecuador)**, el idioma por defecto, o en **Inglés**. (2) **Selector** en Perfil > Apariencia con tres opciones (Español, Inglés e "Igual que el teléfono"); reemplaza al botón "Devolver el micrófono a su lugar", y el micrófono se reubica arrastrándolo (19.6). (3) La elección se guarda **solo en el dispositivo** (`shared_preferences`); no se usa Firestore ni cambian las reglas. (4) **Los datos del negocio no se traducen.** (5) **Voz, Flexi y el panel `ADMIN`** siguen solo en español. (6) **Documentos y mensajes para el cliente final:** usan el idioma de la app, con opción de cambiarlo al generarlos (19.8). (7) **Textos legales en inglés:** pendientes de revisión; mientras tanto se muestran en español.

> **Versión 2.29 (cambio autorizado por la responsable del proyecto, 2026-12-19; rama `feature/maqueta-precio-y-fondo`):** en la **Maqueta Visual (12.7)**: (1) **piezas con precio propio** ("Mis piezas"): una foto nueva recortada se guarda en el teléfono como **pieza nueva** por categoría (producto que aún no está en el `Inventario`; sin límite o con un tope local opcional) o **basada en un artículo** del Inventario (descuenta su stock), siempre con nombre y precio libres para la cotización y sin cambiar el `Inventario`; entra al Cotizador como una línea separada. (2) **Quitar fondo automático** local para fondos lisos, sin internet ni servicios de pago, retocable con el borrador. No cambia Firestore, las reglas ni `BACK`.

> **Versión 2.28 (cambio autorizado por la responsable del proyecto, 2026-12-19; rama `feature/maqueta-visual`):** **Maqueta Visual (12.7)**: boceto de la decoración sobre la foto del espacio del cliente, con los artículos reales del catálogo, presupuesto con semáforo, stock por fecha (14) y paso de las cantidades al Cotizador. Todo se guarda en el teléfono (recortes, fotos de espacios y plantillas): no hay campos, colecciones ni reglas nuevas en Firestore ni cambios en BACK.
>
> **Versión 2.25 (cambio autorizado por la responsable del proyecto, 2026-12-09):** el ambiente visual por rubro (19.7) se extiende a Catálogo, Cotizador y Clientes.

> **Versión 2.24 (cambio pedido por la responsable del proyecto, 2026-12-09):** VIP manual. En la edición del cliente, un interruptor "Cliente VIP" permite al dueño marcarlo como VIP en cualquier momento (`Clientes.esVipManual`, booleano opcional; ausente = `false`). Si está marcado, la categoría es VIP sin importar sus eventos; al desmarcarlo, el campo se borra y vuelve la clasificación automática por eventos Confirmados o Finalizados y los umbrales del perfil (10). Un cliente que ya es VIP por sus eventos no se puede rebajar a mano. Las reglas exigen `categoria == 'vip'` cuando `esVipManual` es `true` (23).

> **Versión 2.23 (cambio autorizado por la responsable del proyecto, 2026-12-09):** transporte en la cotización y método de pago. (1) **Transporte / Envío (13):** en el Resumen del Cotizador, debajo del descuento general, un selector "Envío gratis / Cortesía" o "Cobrar envío" (concepto o zona y monto). El envío cobrado se suma al total: `totalCentavos` = Σ subtotales − descuento general + `costoEnvioCentavos`; el descuento general no se aplica al envío. La proforma lo muestra en su propia línea ("Transporte / Envío" o "Envío gratis / Cortesía: $0,00"). Es un **cobro al cliente**: no se mezcla con los gastos operativos internos (`Gastos` de tipo `transporte`, 11). (2) **Método de pago (15):** cada pago registrado (anticipo, abono o pago completo, desde la Agenda, el Cotizador o el asistente) indica "Efectivo" o "Transferencia" (`metodoPago`). Se muestra en el detalle de pagos y en la proforma. (3) **Diccionario (22.1):** `Eventos` añade `costoEnvioCentavos`, `conceptoEnvio` y `envioGratis` (opcionales; los eventos anteriores se leen sin envío) y cada elemento de `pagos` añade `metodoPago` (opcional; los pagos anteriores se muestran "Sin especificar"). Las reglas de `BACK` validan los tres campos del envío (23). (4) **Interfaz:** el Inicio compacta Ganancia Neta Real y Caja del mes, y las tarjetas de cotizaciones y pedidos del día ofrecen un acceso directo a WhatsApp con el mensaje listo (RF-06: el dueño lo revisa y lo envía). Siempre con la paleta 19.3.

## 1. Introducción
El presente documento establece los requisitos funcionales, no funcionales, reglas de negocio y arquitectura de **EventaFlex**. La plataforma es un sistema B2B (Business to Business) diseñado para microempresas del sector de eventos (pastelerías, alquiler de mobiliario, animadores, decoradores). Actuará como un asistente digital integral que centraliza el inventario, automatiza cotizaciones, gestiona clientes, controla la rentabilidad por evento y previene la sobreventa de capacidad operativa.

## 2. Objetivos del sistema
### 2.1. Objetivo general
Desarrollar una aplicación móvil inteligente con arquitectura cliente-servidor que optimice la logística, cotización y gestión operativa de negocios de eventos, permitiendo su uso sin conexión a internet y cumpliendo con la normativa de protección de datos de Ecuador (LOPDP).

### 2.2. Objetivos específicos
*   Automatizar el cálculo de proformas mediante una interfaz "One-Touch" y generar documentos PDF personalizados.
*   Diferenciar el control de inventario entre stock físico (ej. mobiliario) y capacidad de producción (ej. pastelería).
*   Proveer herramientas CRM para fidelizar clientes mediante descuentos y seguimientos.
*   Calcular la rentabilidad neta por evento, descontando gastos operativos y pagos a ayudantes.
*   Garantizar la privacidad de los datos de los clientes finales y facilitar el cumplimiento de la LOPDP.

## 3. Alcance del sistema
El sistema se compone de una aplicación móvil para el administrador del negocio (Android/iOS), su versión web de pago para computadora (v2.30, 5.1) y un panel web independiente para el superadministrador (`ADMIN`, Flutter Web). La app móvil gestiona pre-venta (proformas, portafolio), logística (agenda, ayudantes, recordatorios) y finanzas internas; el panel web solo administra cuentas de negocio y soporte, sin acceso a datos operativos.

**Supuestos generales del sistema:**
*   Idioma de la interfaz y de los documentos: español (Ecuador) por defecto. **(v2.32)** La app móvil y la App Web también se pueden usar en inglés (19.8). El panel `ADMIN`, el asistente de voz y Flexi quedan solo en español.
*   Moneda: dólar estadounidense (USD).
*   Zona horaria: America/Guayaquil (UTC-5, sin horario de verano).
*   Cada evento ocurre en **un solo día**. Los eventos de varios días quedan fuera del alcance. Excepción v2.9: los artículos de stock alquilados por días ocupan su stock durante los días que dura el alquiler, contados desde el día del evento (14).

**Exclusiones:**
*   No integra pasarelas de pago electrónico ni facturación SRI; los pagos se registran manualmente como control de caja interno.
*   No existe un rol de "asistente" con cuenta propia. Si el dueño desea usar la app en otro dispositivo, inicia sesión con su misma cuenta y ve los mismos datos sincronizados.
*   Los ayudantes ("Personal de Apoyo") son solo registros de gasto dentro de un evento; no usan la aplicación.
*   No hay chat en vivo ni integración con la API de WhatsApp Business.
*   No se aplica un impuesto (IVA) automático a las proformas; si el dueño desea incluirlo, lo agrega como ítem o descuento propio (RN-01).
*   No incluye editor gráfico libre: el catálogo PDF, el flyer publicitario y las tarjetas para Estados usan plantillas cerradas de marca blanca.
*   No usa APIs de pago de mapas ni de voz: la ruta se abre por *deep link* y la voz usa el reconocimiento nativo del dispositivo.
*   No publica automáticamente en WhatsApp ni en Estados: solo genera el archivo y abre el menú nativo de compartir.

## 4. Usuarios y roles del sistema
*   **Superadministrador:** Creador del software. Usa el panel web (`ADMIN`) para habilitar, suspender o dar soporte a las cuentas de los negocios. **No tiene acceso a los datos internos de los negocios** (clientes, eventos, inventario, finanzas): solo al documento principal de cada negocio (estado, datos de contacto, métricas de adopción) y a las solicitudes de soporte.
*   **Administrador de Negocio (Dueño):** Usuario principal. Gestiona su catálogo, crea proformas, registra pagos, administra ayudantes y accede a su rentabilidad. Sus datos están completamente aislados (Multi-tenant).
*   **Cliente Final:** No interactúa con la aplicación. Es el receptor de las proformas en PDF, mensajes de WhatsApp y referencias visuales.

## 5. Estructura general de la aplicación (Navegación)
La aplicación móvil se estructurará con una barra de navegación inferior (Bottom Navigation Bar) de 5 pestañas principales:
1.  **Dashboard:** Resumen diario, alertas automáticas operativas y ganancias del mes en curso.
2.  **Agenda:** Calendario interactivo con estados de ocupación (Verde, Amarillo, Rojo) y fichas logísticas de eventos.
3.  **Cotizador:** Interfaz rápida de creación de proformas, selección de clientes y aplicación de descuentos.
4.  **Catálogo y Portafolio:** dos pestañas (v2.15): "Productos / Servicios" (inventario) y "Portafolio (Trabajos Realizados)" (galería de trabajos previos, reordenable y compartible).
5.  **Clientes y Finanzas:** Base de datos de clientes (CRM), historial de compras y cálculo de rentabilidad.

El perfil del negocio, el soporte y la eliminación de cuenta se acceden desde un menú de perfil (ícono en la barra superior), no son una sexta pestaña.

El **catálogo PDF**, el **flyer publicitario** (v2.15) y las **tarjetas visuales** se generan desde **Catálogo y Portafolio**. La **ubicación de entrega** se captura en el cliente y se ajusta en la ficha logística del evento (Agenda). El **botón flotante de micrófono** está disponible en Dashboard, Agenda, Cotizador y Clientes y abre los flujos de voz.

### 5.1. App Web de clientes (v2.30)
Versión de EventaFlex para usar en el navegador de la computadora, con la misma cuenta y los mismos datos del teléfono. Es una **función de pago**. No es el panel `ADMIN` ni una página pública.
*   **Sitio:** Firebase Hosting, en un sitio propio (`eventaflex-app.web.app`, sujeto a que el nombre esté libre), separado de `eventaflex.web.app`.
*   **Código:** en `FRONT_MOVIL`, con entrada propia `lib/main_web.dart`. `lib/main.dart` sigue siendo la entrada de la app móvil oficial.
*   **Acceso:** solo inicio de sesión con correo y contraseña, y recuperación por correo. **No hay botón ni ruta para crear cuentas**; el registro y sus consentimientos (18) se hacen en la app móvil. La recuperación por WhatsApp y el código de soporte siguen siendo del teléfono.
*   **Sin acceso pagado:** muestra "El acceso web es una función de pago" con un botón para escribir por WhatsApp, no carga datos del negocio y cierra la sesión.
*   **Negocio suspendido:** muestra que la cuenta está suspendida, con el mismo contacto, y cierra la sesión. La suspensión prevalece sobre el acceso pagado.
*   **Corte en uso:** si el superadministrador suspende el negocio o quita `accesoWeb` con la web abierta, se ocultan los datos y se cierra la sesión.
*   **Funciones:** las 5 secciones de la app, con diseño para computadora (menú lateral y uso del ancho disponible), incluidas **Maqueta (12.7) y Portafolio (12.2)**.
*   **Solo en el teléfono:** huella o PIN (24.1), notificaciones locales (9) y eliminación de la cuenta (18).
*   **Conexión:** la versión web requiere internet; no ofrece el modo offline del teléfono (16).
*   **Etapas:** (1) DERCAS, reglas y Worker; (2) botón en el panel; (3) entrada web y control de acceso; (4) compatibilidad con el navegador; (5) Maqueta y Portafolio sincronizados; (6) diseño para computadora; (7) pruebas completas y publicación. Nada se publica sin autorización expresa.

## 6. Requisitos funcionales generales
*   **RF-01 (Autenticación):** El sistema permitirá el registro, inicio de sesión, cierre de sesión y recuperación de contraseña por correo mediante Firebase Auth (correo y contraseña).
*   **RF-02 (Offline-First):** El sistema guardará datos en caché local cuando no haya internet y sincronizará automáticamente al recuperar la red.
*   **RF-03 (Generación de Documentos):** El sistema compilará y generará documentos PDF nativos para proformas y mini-contratos.
*   **RF-04 (Tematización Dinámica):** La interfaz adaptará sutilmente su diseño a festividades estacionales basándose en la fecha del dispositivo (ver 19.5).
*   **RF-05 (Personalización de Marca B2B):** El sistema permitirá al Administrador de Negocio subir, editar y recortar su propio logotipo comercial, garantizando *White-Labeling* frente a sus clientes finales.
*   **RF-06 (Compartir):** Las proformas (PDF o imagen) y las fotos del portafolio se enviarán a WhatsApp mediante el menú nativo de compartir del dispositivo, sin integrar la API de WhatsApp Business.
*   **RF-07 (Catálogo Promocional):** El sistema generará un catálogo PDF con plantillas cerradas, con todo el catálogo activo o una selección de productos, sus fotos, precios vigentes (opcionales) y datos de contacto del negocio, listo para compartir (ver 12.3, v2.13).
*   **RF-08 (Tarjetas para Estados):** El sistema generará imágenes PNG 1:1 con plantillas cerradas para avisos de fechas no disponibles, últimos cupos y resumen semanal de paquetes (ver 12.4).
*   **RF-09 (Ubicación y Ruta):** El sistema guardará la dirección de referencia y coordenadas opcionales del cliente y del evento, y abrirá la ruta en Google Maps o Waze mediante *deep link* (ver 14.1).
*   **RF-11 (Flyer Publicitario, v2.15):** El sistema generará un afiche publicitario en una sola imagen PNG de 1080 × 1350 con plantillas cerradas, de 1 a 4 fotos de Productos o del Portafolio, listo para compartir por WhatsApp o Estados (ver 12.5).
*   **RF-10 (Comandos de Voz):** El sistema permitirá agendar, cotizar y consultar por voz en español, con confirmación obligatoria antes de escribir en Firestore (ver 19.6 y RN-07).

## 7. Panel de Administración Web (Superadministrador)
El panel `ADMIN` es una aplicación **Flutter Web independiente**, de uso exclusivo del superadministrador, publicada en **Firebase Hosting**. No forma parte de la app móvil y no comparte pantallas con ella. La cuenta del superadministrador no se registra desde la app: se crea manualmente en Firebase Auth y se le asigna el permiso especial `admin: true` mediante un script documentado (B5). Una cuenta sin ese permiso no puede iniciar sesión en el panel.

### 7.1. Acceso y sesión
*   Inicio de sesión con correo y contraseña mediante Firebase Auth y verificación del *custom claim* `admin: true`.
*   Si el claim falta o es falso, el panel muestra "Acceso restringido" y cierra la sesión de inmediato, sin mostrar ningún dato.
*   Recuperación de contraseña por correo, igual que en la app móvil, con mensaje neutro (v2.21).
*   **Bloqueo temporal (v2.21):** 5 intentos fallidos seguidos, o `too-many-requests`, bloquean "Entrar al panel" 15 minutos en ese navegador, con el tiempo restante en pantalla, y envían una alerta de seguridad (24.2).
*   Cierre de sesión manual visible en todas las pantallas.
*   No existe registro público ni autoasignación de permisos desde el panel.

### 7.2. Lista de negocios
*   Tabla con `nombre`, `correo`, `telefono`, `rubro`, `creadoEn` (fecha de registro), `estado` y `ultimoAcceso` de cada documento principal `Negocios/{uid}` (v2.10).
*   Búsqueda por nombre, correo o rubro y orden por fecha de último acceso.
*   Acción **Suspender / Activar** con diálogo de confirmación; el panel solo modifica el campo `estado`. Un negocio suspendido no puede leer ni escribir sus datos hasta ser reactivado.
*   Acción **Activar / Quitar acceso web** (v2.30) con diálogo de confirmación: cambia `accesoWeb` y registra quién y cuándo. La ficha muestra si el acceso está activo. Solo se usa después de publicar las reglas v2.30 (24.3).
*   El panel no crea, no elimina y no edita ningún otro campo del negocio (el borrado total solo lo realiza el Worker de derecho al olvido).
*   Ficha de negocio de **solo lectura** con los datos del documento principal: nombre, correo, teléfono, rubro, fecha de registro, estado y último acceso. No muestra clientes, eventos, inventario, finanzas ni archivos.

### 7.3. Métricas de adopción
*   Conteos globales: negocios registrados (total), activos y suspendidos, y número de negocios por rubro (rubros más frecuentes, v2.10).
*   Fecha de último acceso por negocio en la lista.
*   No se añaden ventanas de tiempo ni series históricas: solo los conteos anteriores.
*   Sin datos operativos de ningún negocio.

### 7.4. Bandeja de soporte
*   Lista de solicitudes de `Soporte` con `nombreNegocio`, `mensaje`, `estado` y fecha de creación, más correo y teléfono/WhatsApp de contacto cuando existan (v2.11).
*   Insignia de prioridad: Crítica (Coral, con ícono de alerta), Media (Ámbar) y Baja (neutra); etiqueta "Sin acceso (pre-login)" si `origen` es `pre_login` (v2.11).
*   Orden: primero las abiertas, y entre ellas las de prioridad Crítica; dentro de cada grupo, de la más reciente a la más antigua (v2.11).
*   Filtro por estado: `abierto`, `respondido` y `cerrado`; y filtro por emergencia: Todas, Crítica, Media y Baja (v2.11).
*   Al responder, el panel guarda `respuesta` y `respondidoEn`, y cambia el estado a `respondido`.
*   El superadministrador puede marcar manualmente una solicitud como `cerrado`.

### 7.4.1. Alertas de seguridad (v2.21)
*   Sección "Seguridad" con contador Coral de alertas pendientes y un aviso visible en todas las secciones mientras haya alguna pendiente.
*   Cada alerta muestra el correo intentado, el tipo de acceso (app del dueño o panel), la fecha y hora y cuántos bloqueos se agruparon.
*   Filtro Pendientes / Todas. "Marcar como atendida" pide confirmación, borra el correo (LOPDP) y registra `atendidaEn` y `atendidaPor`.

### 7.5. Estados de pantalla
*   Todas las vistas tienen estados de carga, vacío, error y contenido.
*   Los mensajes van en español; un error de permisos se muestra como "No tienes acceso a esta información".
*   El panel requiere conexión a internet: no tiene funcionamiento offline.

### 7.6. Límites de acceso
*   Solo lee el documento principal `Negocios/{uid}` y la colección `Soporte`.
*   Solo modifica `estado` y `accesoWeb` (v2.30) de `Negocios/{uid}`, cada uno con su auditoría, y los campos de respuesta de `Soporte`.
*   No lee ni escribe subcolecciones (Clientes, Eventos, Inventario, Portafolio, Recordatorios, Gastos) ni imágenes mediante Cloudinary o el Worker (RN-04 y sección 23).

## 8. Funcionalidades del Administrador de Negocio (Dueño)
Podrá configurar su perfil empresarial (Logo, Nombre, Teléfono, Términos de garantía, límite de producción diario), solicitar soporte técnico mediante un formulario integrado en el menú de perfil, y ejercer su derecho de eliminar permanentemente su cuenta y sus datos registrados en los servidores.

**Seguridad y Acerca de (v2.16):** el menú de perfil incluye **Seguridad** (bloqueo opcional con huella o PIN, 24.1) y **Acerca de EventaFlex**, una tarjeta con la versión (v1.0), la autoría del proyecto (Fernanda Macias, 2026), el aviso "© 2026 EventaFlex. Todos los derechos reservados." y el acceso a las licencias de terceros. La pantalla de inicio de sesión muestra un pie discreto "EventaFlex © 2026". El repositorio incluye un archivo `LICENSE` y la sección de Autoría en `README.md`.

Además, podrá generar un **brochure promocional** y **tarjetas para Estados de WhatsApp** desde su catálogo y portafolio, guardar la **ubicación de entrega** de sus clientes y usar los **comandos de voz** (secciones 12.3, 12.4, 14.1 y 19.6).

## 9. Módulo Asistente de Tareas y Notificaciones
El sistema generará alertas automáticas basadas en la fecha de proximidad de un evento, mediante notificaciones locales programadas en el dispositivo (funcionan sin internet) y alertas visuales en el Dashboard. Incluirá recordatorios configurables como: "Comprar insumos", "Confirmar diseño del pastel" o "Cobrar saldo pendiente del 50%".

Alertas automáticas por defecto en el Dashboard:
*   Eventos en los próximos 3 días.
*   Reservas parciales con saldo pendiente y evento en los próximos 7 días.
*   Conflicto de capacidad detectado tras sincronizar (ver sección 16).

**Recordatorio de cobro por WhatsApp (v2.17):** la alerta de saldo pendiente, la opción "Cobrar" y la ficha del evento ofrecen "Recordar el saldo por WhatsApp". Esa opción abre `https://wa.me/<número>?text=…` con un mensaje amable ya escrito: saludo con el primer nombre del cliente, nombre del negocio, saldo y fecha del evento. El dueño revisa el mensaje y lo envía él mismo. Si el cliente no tiene WhatsApp registrado, la app lo indica.

**Hoy y mañana: entregas y retiros (v2.17):** el Dashboard lista los movimientos de hoy y mañana:
*   **Entrega:** evento en Reserva parcial o Confirmado cuya `fechaClave` es hoy o mañana.
*   **Retiro:** alquiler por días (ítem `stock` con regla `dia` y `duracion` > 1, v2.9) cuyo último día ocupado es hoy o mañana. También cuenta si el evento ya está Finalizado.
*   Cada fila muestra cliente, día, hora (si quedó en las notas) y el progreso del checklist de la hoja de ruta (14.2). Al tocarla se abre la hoja de ruta.
*   Borradores, Enviadas y Canceladas no generan movimientos.
*   **(v2.18)** Cada fila ofrece el cierre rápido "Marcar recogido" o "Marcar cerrado" según el rubro (14.4).

**Métricas tocables del Dashboard (v2.18):** las tarjetas "Por cobrar (reservas)", "Cotizaciones pendientes" y "Clientes · VIP" muestran una flecha (›) y se pueden tocar. "Por cobrar" y "Clientes" abren Clientes y Finanzas; "Cotizaciones pendientes" abre la Agenda. Si el valor es 0, en vez de navegar muestran un aviso breve que explica por qué está vacía. En teléfono, las dos primeras tarjetas y su flecha quedan a la izquierda de la franja del micrófono (19.6), que conserva su lugar inicial abajo a la derecha; la tercera asoma para indicar que el carrusel se desliza.

## 10. Módulo CRM y Fidelización
Incluirá una base de datos interna de clientes que registre el historial de contrataciones. El sistema categorizará automáticamente a los clientes según su número de eventos en estado Confirmado o Finalizado (umbrales por defecto, configurables por el dueño):
*   **Nuevo** (se muestra como "Normal", v2.7): 0 eventos.
*   **Recurrente:** de 1 a 4 eventos.
*   **VIP:** 5 o más eventos.
*   **VIP manual (v2.24):** el dueño puede marcar a un cliente como VIP en su ficha ("Cliente VIP"). Mientras esté marcado es VIP; al desmarcarlo vuelve la clasificación automática.

El sistema sugerirá descuentos aplicables directamente en la pantalla del cotizador; el porcentaje lo define el dueño (RN-01). El dueño siempre puede aceptar, cambiar o ignorar la sugerencia.

**Ubicación del cliente:** cada cliente puede guardar una dirección de referencia y, opcionalmente, coordenadas GPS. Al crear un evento para un cliente ya visitado, la ubicación se autocompleta y puede ajustarse solo para ese evento (14.1).

## 11. Módulo de Rentabilidad y Gestión de Personal
Dentro de la ficha de cada evento confirmado, el usuario podrá registrar "Gastos Operativos" (ingredientes como harina y fondant, transporte o daños). Además, existirá un registro de "Personal de Apoyo" para asignar ayudantes temporales y el monto a pagarles; cada ayudante se guarda como un gasto de tipo "ayudante".

El sistema calculará automáticamente la **Ganancia Neta Real** de la operación:

`Ganancia Neta Real = Total pagado (suma de pagos registrados) − Σ Gastos del evento (insumos, transporte, daños, otros) − Σ Pagos a Ayudantes`

**Gastos del evento (v2.18):** el bloque de la ficha se titula "Gastos del evento" y muestra Total cobrado, Gastos operativos, Ayudantes, **Total gastos** y **Ganancia neta real** (Total cobrado − Total gastos), con la lista de gastos: agregar, ver y eliminar (concepto, categoría y monto). Solo se edita en Reserva parcial y Confirmado; en Finalizado se ve pero no se modifica.
*   **Categorías por rubro (12.6):** el formulario ofrece las categorías del rubro. Cada una se guarda sobre un `tipo` existente de `Gastos` (22.1) y su nombre va al inicio del `concepto`, separado por " · " (p. ej. `Bebidas / Hielo · 3 fundas de hielo`). "Otros" no se antepone. El concepto completo respeta el máximo de 80 caracteres y el formulario indica cuántos quedan.
*   Las categorías de personal (Personal / Montaje, Ayudantes, Personal / Meseros, Personal de montaje, Personal / Seguridad) se guardan como `tipo` `ayudante` y piden el nombre del ayudante.
*   Clientes y Finanzas, la Ganancia del mes y la Caja del mes leen los mismos documentos `Gastos`, así que todo queda sincronizado sin datos nuevos. El formulario de gasto es único para toda la app.

**Ganancia del mes (Dashboard):** suma de la Ganancia Neta Real de los eventos Confirmados o Finalizados cuya fecha cae en el mes en curso. "Por cobrar" es la suma de los saldos pendientes de eventos en Reserva Parcial.

### 11.1. Presupuesto operativo mensual, "Caja del mes" (v2.16)
*   Tarjeta en el Dashboard donde el dueño fija un **tope mensual** de gastos operativos (por ejemplo $500). El tope se guarda en centavos **solo en el teléfono**, por uid.
*   **Gastado** = suma de los `Gastos` registrados en los eventos cuya `fechaClave` cae en el mes en curso y que admiten o admitieron gastos (Reserva parcial, Confirmado, Finalizado y también Cancelado, porque el dinero ya salió). Borrador y Enviada no tienen gastos.
*   Barra animada Gastado vs. Disponible y desglose por categoría según `Gastos.tipo`: `dano` → "Reposición de mobiliario", `transporte` → "Pasajes y fletes", `ayudante` → "Pago de ayudantes", `insumo` → "Insumos" y `otro` → "Otros".
*   **Alerta en Coral** (texto Azul noche e ícono) al **superar** el 80 % del tope; si se pasa del tope, muestra cuánto se excedió.
*   Por voz (19.6) se puede **consultar** la caja y **ajustar** el tope; ajustar muestra la tarjeta de confirmación (RN-07) antes de guardar.

## 12. Gestión de Catálogo, Portafolio y Material Promocional

### 12.1. Catálogo
Creación de categorías libres (guardadas en `Negocios/{uid}.categorias` y sugeridas según el `rubro` del negocio, siempre editables por el dueño) e ítems con precio, fotografía, categoría y regla de cobro (**por unidad/evento, por día, por hora o por paquete**; las opciones visibles dependen del rubro, v2.9). Cada ítem define también su **tipo de control de capacidad** (ver sección 14). Permite configurar descuentos por volumen (a partir de X unidades, Y % de descuento).

### 12.2. Portafolio aislado
Galería visual interna donde el usuario guarda fotos de sus mejores decoraciones o pasteles. Podrá seleccionar imágenes y enviarlas a WhatsApp (RF-06) para mostrar referencias rápidas sin buscar en el carrete general de su teléfono.

**v2.15:**
*   Es la pestaña **"Portafolio (Trabajos Realizados)"** de Catálogo, junto a "Productos / Servicios".
*   Cada trabajo tiene foto (obligatoria, comprimida a un máximo de 1280 px), **título breve** (1–60 caracteres), **categoría** (1–40; se sugieren las del negocio) y **fecha opcional** del evento (`AAAA-MM-DD`). **No lleva precio.**
*   Los trabajos se **reordenan arrastrando** (mantener presionado o usar el asa). El primero se marca como destacado. El orden se guarda y se respeta en el catálogo PDF y en el flyer.
*   Cada foto se puede compartir sola por el menú nativo (RF-06). Editar permite cambiar los datos o la foto; eliminar pide confirmación.
*   **Almacenamiento provisional:** hasta que el Worker tenga la ruta privada del portafolio (B3), todo se guarda **solo en el teléfono**, en la carpeta privada de la app separada por uid. Funciona sin conexión y no es público. **No se sincroniza ni se respalda:** se pierde al desinstalar la app o cambiar de teléfono. No se escribe en `Negocios/{uid}/Portafolio` ni se sube a Cloudinary. Migrarlo al Worker requiere aprobar antes el contrato (22.1) y actualizar las reglas en `BACK`.
*   **Sincronización (v2.30; contrato aprobado en v2.31, etapa 5 de la App Web; hasta publicarla rige el almacenamiento provisional):** los trabajos se guardan en `Negocios/{uid}/Portafolio` y sus fotos, como imágenes privadas mediante el Worker (22.2). Se ven iguales en el teléfono y en la computadora. Hasta **60 trabajos**. Los trabajos que ya están en el teléfono se suben desde una versión nueva de la app móvil, sin borrar la copia local hasta confirmar la subida. Sin conexión no se pueden agregar fotos nuevas.

### 12.3. Catálogo promocional en PDF (v2.13 y v2.15; antes brochure de 1 página)
*   Desde la pantalla de Catálogo, el botón **"Generar Catálogo PDF"** permite elegir **todo el catálogo activo** o una **selección personalizada** (casillas por producto), un interruptor **"Mostrar precios"** (activado por defecto) y un **título de portada** opcional (máximo 60 caracteres; vacío usa "Catálogo de productos y servicios").
*   El PDF tiene una portada (logo y nombre del negocio, título y fecha de vigencia de los precios; desde v2.26 es un encabezado compacto en la primera hoja) y páginas de productos con foto, categoría, descripción breve y precio. Todas las hojas llevan un pie con el nombre del negocio, su WhatsApp y el número de página.
*   Cuatro **plantillas cerradas** (se eligen, no se editan): **Editorial Menta** (limpia y moderna, tarjetas en 2 columnas), **Gala Nocturna** (portada en Azul noche con marcos finos Lila y encabezados oscuros, para eventos formales), **Festiva Coral** (confeti Coral, Ámbar y Lila sobre Blanco humo, para pastelería y fiestas) y **Temporada y Festividades** (v2.15).
*   **Temporada y Festividades (v2.15):** portada con franja Azul noche y motivos de la festividad activa (19.5): copos para Navidad y fin de año, corazones para San Valentín y flores para el Día de la Madre. Si no hay festividad activa, usa estrellas y el texto "Temporada de celebraciones". Las páginas interiores tienen tarjetas blancas en 2 columnas sobre Blanco humo. Usa **solo** Azul noche, Lila suave, Menta y Blanco/Blanco humo, con los radios y espacios uniformes de 19.7.
*   **Trabajos del Portafolio (v2.15):** el interruptor "Incluir trabajos del Portafolio" (apagado por defecto, visible solo si hay trabajos) añade al final una sección **"Trabajos realizados"**. Muestra hasta **12** trabajos en el orden del dueño, con foto, título, categoría y fecha, sin precios. El PDF se puede generar solo con trabajos.
*   **Firma discreta (v2.15):** el pie de todas las hojas incluye, en texto muy pequeño y semitransparente, "Creado con EventaFlex". Nunca se usa el logo de EventaFlex y la firma no reemplaza el logo ni el nombre del negocio.
*   Se genera en el dispositivo con el motor PDF del proyecto (`pdf` + Montserrat incrustada), con vista previa dentro de la app y el menú nativo de compartir (RF-06). Las fotos son las de los productos del catálogo; si un producto no tiene foto o no hay red para descargarla, se dibuja un marcador con el ícono de su categoría. **No** incluye editor gráfico libre.
*   Los precios se leen del catálogo en el momento de generar el documento; no se guarda una copia de los precios en el catálogo PDF.
*   Si el negocio no tiene logo, se muestra su nombre en texto; **nunca** el logo de EventaFlex.

### 12.4. Tarjetas visuales rápidas para Estados de WhatsApp (PNG 1:1)
*   Genera con un toque una imagen cuadrada (1:1) lista para Estados de WhatsApp, con plantillas cerradas de marca blanca (sin editor libre), para tres casos:
    *   **Fechas no disponibles / vacaciones:** toma el rango bloqueado en la Agenda.
    *   **Últimos cupos disponibles:** toma el semáforo de capacidad real (sección 14).
    *   **Resumen de paquetes/productos de la semana:** toma ítems activos del catálogo.
*   Las plantillas usan la paleta oficial (19.3) y el logo del negocio; no se configuran colores por negocio.
*   La imagen se compone en el dispositivo y se comparte con el menú nativo. La app **no publica** en WhatsApp: solo prepara el archivo.
*   Para evitar publicar varios estados seguidos, la app avisa si ya se generó una tarjeta el mismo día y sugiere espaciarlas; no bloquea la acción.

### 12.5. Flyer publicitario en una sola imagen (PNG 1080 × 1350, v2.15)
*   En Catálogo, junto a "Generar Catálogo PDF", el botón **"Crear Flyer Publicitario (1 Imagen)"** (también disponible en la pestaña Portafolio).
*   **Plantillas cerradas:** los cinco estilos de rubro de 19.7 (Dulce, Ritmo, Floral, Geométrico y Cálido) más una de **Temporada**, que solo se ofrece si hay una festividad activa (19.5). La app **sugiere** la de temporada si está activa y, si no, la del estilo de rubro (o la que el dueño eligió en Apariencia). El dueño puede elegir otra.
*   **Datos:** de **1 a 4 fotos** de Productos (las que tienen foto) o del Portafolio, un **tipo de anuncio** y un **eslogan corto** opcional (máximo 60 caracteres; si está vacío, se usa la frase del tipo). Tipos de anuncio:
    *   **Agenda abierta:** cinta "AGENDA ABIERTA" y "Reserva tu fecha con anticipación".
    *   **Promoción / Catálogo destacado:** cinta "PROMOCIÓN".
    *   **Aviso importante:** cinta "AVISO IMPORTANTE" y un rango de fechas obligatorio ("Del 20 al 31 de diciembre").
*   **Composición:** fondo temático (la escena del estilo, quieta), logo del negocio (o sus iniciales; **nunca** el logo de EventaFlex), nombre y rubro, cinta promocional, eslogan, fotos destacadas (de 1 a 4 en mosaico), lista de servicios o trabajos (los títulos de las fotos elegidas, máximo 4), una insignia de WhatsApp con el teléfono del negocio (ícono genérico de chat, sin la marca de WhatsApp) y, en una esquina, la firma semitransparente "Creado con EventaFlex".
*   **Colores:** solo Azul noche, Lila suave, Menta y Blanco/Blanco humo. Sobre Azul noche el texto es Blanco; sobre fondos claros, Menta y Lila, Azul noche (19.3). Coral y Ámbar no se usan.
*   **Exportación:** se compone en el dispositivo y se captura como **una sola imagen PNG de 1080 × 1350** (lienzo de 360 × 450 capturado con densidad 3). Se comparte por el menú nativo (RF-06); la app no publica nada. Las fotos del Portafolio funcionan sin conexión. Las de Productos necesitan red para descargarse y, si fallan, la app avisa y no las incluye.

### 12.6. Perfil del rubro y catálogo visual (v2.18)
La interfaz se adapta al `rubro` del negocio. Para "Otro personalizado" se usa el texto libre: si suena a comida (bocaditos, pastelería…) se tratan sus categorías y su cobro como repostería; si no, como salones, locales y quintas.

| Rubro | Categorías sugeridas (ícono) | Diseño | Modalidades (valor de `reglaCobro`) | Cierre rápido |
|---|---|---|---|---|
| Eventos y Alquiler de Mobiliario | Sillas (silla), Mesas (mesa), Mantelería (textura), Carpas (carpa), Combos (caja) | Lista enfocada en inventario y logística, insignia de stock libre | Por evento (`unidad`), Por día / noche (`dia`), Por horas (`hora`) | Marcar recogido |
| Repostería y Postres | Tortas (pastel), Bocadillos (panadería), Postres (helado), Bebidas (vaso), Combos dulces (galleta) | Vitrina en 2 columnas con foto protagonista | Por unidad / porción (`unidad`), Por paquete (`paquete`); sin días | Marcar cerrado |
| Catering y Banquetes | Menús (cubiertos), Entradas (bandeja), Bebidas (copa), Postres (helado), Paquetes (buffet) | Vitrina, Hora de servicio | Por persona / platillo (`unidad`), Por paquete (`paquete`) | Marcar cerrado |
| Decoración | Temáticas (fiesta), Globos (globos), Flores (flor), Mobiliario (silla decorativa), Paquetes (luz) | Vitrina con foto del montaje, insignia de stock libre | Paquete temático (`paquete`), Por evento / unidad (`unidad`) | Marcar recogido |
| Otro personalizado (salones, quintas) | Salones (edificio), Estadía (cama), Piscina (piscina), Comida (cubiertos), Paquetes (regalo) | Vitrina, insignia de stock libre | Por jornada / noche (`dia`), Por horas (`hora`), Paquete (comida, piscina…) (`paquete`), Por evento (`unidad`) | Marcar cerrado |

**Categorías de gasto por rubro (11):**

| Rubro | Categorías de gasto (`tipo`) |
|---|---|
| Eventos y Alquiler de Mobiliario | Flete / Transporte (`transporte`), Personal / Montaje (`ayudante`), Daños / Reposición (`dano`), Lavandería / Limpieza (`otro`), Otros (`otro`) |
| Repostería y Postres | Harina e ingredientes (`insumo`), Empaques / Cajas (`insumo`), Gas / Servicios (`otro`), Delivery / Pasaje (`transporte`), Ayudantes (`ayudante`), Otros (`otro`) |
| Catering y Banquetes | Insumos / Alimentos (`insumo`), Bebidas / Hielo (`insumo`), Menaje / Desechables (`insumo`), Personal / Meseros (`ayudante`), Transporte (`transporte`), Otros (`otro`) |
| Decoración | Globos / Flores / Insumos (`insumo`), Transporte (`transporte`), Personal de montaje (`ayudante`), Reposición (`dano`), Otros (`otro`) |
| Otro personalizado | Limpieza / Mantenimiento (`otro`), Servicios / Piscina (`otro`), Insumos / Comida (`insumo`), Personal / Seguridad (`ayudante`), Otros (`otro`) |

*   **Cambio de rubro:** al elegir otro rubro en Perfil, las categorías del formulario se reemplazan al instante por las sugeridas del rubro nuevo, con un aviso, y se guardan con "Guardar". Se conservan las categorías creadas a mano por el dueño y las que todavía usan artículos del catálogo, para que ningún artículo quede sin categoría; las sugeridas de otros rubros que nadie usa se quitan. Si no se puede leer el catálogo, no se quita ninguna. Catálogo y Cotizador muestran de inmediato las categorías, los íconos y el diseño del rubro guardado; si la categoría elegida ya no existe, vuelven a "Todas". Las categorías siguen siendo editables (RN-01).
*   **Íconos:** cada categoría sugerida tiene su ícono propio según el rubro ("Bebidas" es un vaso en repostería y una copa en catering). Las categorías creadas por el dueño reciben un ícono por palabras clave de su nombre, o uno genérico.
*   **Sin campos nuevos:** "noche" y "jornada" son nombres de `dia`; "persona", "porción" y "platillo" son nombres de `unidad`. El cálculo sigue siendo precio × cantidad × duración (13, v2.9). Un ítem conserva su regla aunque el rubro no la sugiera.
*   **Insignia de stock libre (Cotizador):** con fecha elegida, cada ítem `stock` de un rubro de alquiler muestra cuántas unidades quedan ese día, descontando los eventos que bloquean capacidad (RN-02, 14): Menta "N libres", Ámbar "Últimas N" (3 o menos) y Coral "Sin stock", siempre con ícono y texto Azul noche.
*   **Vitrina (todos los rubros menos mobiliario):** los artículos del Catálogo y del Cotizador se muestran en dos columnas con la foto en grande o, sin foto, el ícono de su categoría.
*   **Hora de servicio (catering):** el Cotizador ofrece "Hora de servicio". Se guarda en las notas como `Hora: HH:MM`, el formato que ya leen la hoja de ruta, el panel del día y "Hoy y mañana" (14.2, 14.3). No se crea un campo de hora en `Eventos`.
*   **Categorías circulares:** el filtro de categorías del Catálogo y del Cotizador usa botones circulares con un ícono temático según el nombre (Tortas, Bocadillos, Mesas dulces, Bebidas, Sillas, Carpas, Globos, Menús, Piscina…). La categoría elegida crece levemente con fondo Lila suave y borde Azul noche.
*   **Tarjetas de artículo:** muestran la foto o, sin foto, el ícono de su categoría. Al tocar la foto se abre una vista previa: la foto en grande y miniaturas de los demás artículos de la misma categoría para pasar de uno a otro. Cada artículo sigue teniendo una sola foto (`fotoPath`, 22.1), salvo los Combos, que pueden tener hasta 3 en collage (v2.26). El botón para agregar es un círculo de 40 dp (área táctil de 48 dp), Azul noche con "+" blanco (Lila suave con "+" Azul noche en modo oscuro), que se encoge al tocarlo y se transforma en el contador de cantidad.

### 12.7. Maqueta Visual (v2.28, ampliada en v2.29)
Boceto rápido para mostrar al cliente cómo se verá la decoración y cuánto costará. Se abre desde el Cotizador con el botón "Maqueta visual" (no es una pestaña nueva; la navegación de 5 pestañas no cambia).
*   **Lienzo:** fondo con la foto del espacio del cliente (galería, cámara o "Del Catálogo" de espacios ya usados) o un patio de ejemplo. Los artículos se mueven con un dedo, se agrandan y giran con dos dedos o con las manijas, y se duplican o eliminan.
*   **Artículos:** solo los artículos activos del catálogo real (`Inventario`), por categoría del negocio, con su precio. Cada artículo se dibuja con su **recorte** (si existe), si no con su **foto** del catálogo, y si no con un **dibujo vectorial** según su nombre o categoría (silla, mesa, mantel, arco, globos, flores, luces, pastel…) o el ícono de su categoría. El **modo rápido** dibuja todo con los dibujos vectoriales, para un boceto sin fotos.
*   **Presupuesto y semáforo:** el dueño fija el presupuesto del cliente y el envío o montaje. Material = suma de las líneas como las calcula el Cotizador (13, con descuentos por volumen). Píldora en Menta (dentro), Ámbar (desde el 90 % del tope) o Coral (excedido), siempre con texto: "Quedan $X" o "Te pasas por $X". Formato de dinero `$25,50` (22.2).
*   **Stock por fecha (14):** la maqueta usa la fecha del evento. Para ítems `stock`, disponible = unidades libres ese día (`Capacidad.libres`: solo Reserva Parcial y Confirmado, con alquileres por días) − unidades ya puestas en la maqueta; sin fecha se usa `stockTotal` y se avisa. En 0 la tarjeta muestra "Agotado" y no se puede colocar ni duplicar: "Stock agotado: no puedes añadir más unidades de [Nombre] (máximo disponible: X)". Eliminar del lienzo devuelve la unidad. Ítems `produccion`: no se colocan si el día ya alcanzó `limiteProduccionDiario`. Ítems `ninguno`: sin límite.
*   **Recorte de fondo:** borrador manual con el dedo (borrar/restaurar, pincel, deshacer), sobre la foto reducida a 800 px por lado. El resultado es un PNG transparente **guardado solo en el teléfono**, ligado al id del artículo; no se sube a Cloudinary ni cambia `fotoPath`. La foto puede ser la del catálogo (requiere conexión para descargarla) o una nueva de galería o cámara. **(v2.29) Quitar fondo automático:** algoritmo local para fondos lisos: parte de los bordes de la foto y vuelve transparentes los píxeles conectados de color parecido al del borde, con un control de tolerancia. Es gratis, funciona sin internet, no envía la foto a ningún servicio y se retoca con el borrador. Con fondos recargados el resultado puede ser incompleto.
*   **Piezas con precio propio (v2.29):** una foto nueva de galería o cámara, ya recortada, se guarda como **pieza** en "Mis piezas", solo en el teléfono (por `uid`). Al guardarla el dueño elige una de dos opciones; en las dos escribe el **precio** desde cero (obligatorio, mayor que 0; en la opción 2 puede copiar con un toque el precio del catálogo) y el precio **no cambia** el `Inventario`:
    1.  **Pieza nueva (por categoría):** para un producto que aún no existe en el Inventario. Elige la **categoría** del negocio y escribe el **nombre** (obligatorio, 1 a 60 caracteres). Campo opcional **"Cantidad disponible / Tope"** (entero de 1 a 9999): vacío = sin límite; con un número (p. ej. 50), la Maqueta y el Cotizador no dejan pasar de esa cantidad en la cotización y muestran "Agotado" al llegar a ella. El tope se guarda solo en el teléfono, vale por cotización (no se descuenta entre eventos ni de la agenda) y no es stock de Firestore. La línea se guarda con regla `unidad` y `control` `ninguno`, y la pieza **no crea nada en Firestore**: en la línea del Cotizador el `inventarioId` es la clave local de la pieza (`pieza:<id>`), que no corresponde a ningún documento de `Inventario`.
    2.  **Basar en un artículo del Inventario:** elige el artículo; el nombre es opcional (por defecto, el del artículo). Hereda el `inventarioId`, la regla de cobro, el tipo de control y el stock (la pieza y el artículo comparten las unidades libres del día); no aplica los descuentos por volumen del artículo. Si se borra o desactiva el artículo, sus piezas dejan de mostrarse.

    En el Cotizador cada pieza entra como una **línea separada**, en "Piezas con precio propio", con su nombre y precio (copia del precio al cotizar, 22.1), aunque el mismo artículo también esté en la cotización. La validación de stock (14) suma todas las líneas de un mismo artículo.
*   **Plantillas:** "Guardar plantilla" guarda en el teléfono la composición (artículos, posiciones, presupuesto y envío) para reutilizarla; los artículos borrados del catálogo se omiten al cargarla y se respeta el stock.
*   **Salidas:** "Exportar WhatsApp" comparte un PNG del lienzo por el menú nativo (RF-06; la app no publica nada). "Añadir a Cotización" pasa al Cotizador las cantidades por artículo (y la fecha si el Cotizador no tenía una); el Cotizador valida capacidad y guarda como siempre (RN-02). La maqueta **no escribe en Firestore**.
*   **Privacidad (18):** la foto del espacio del cliente no se sube a ningún servidor; queda en la carpeta privada de la app, separada por cuenta (`uid`), y se borra al desinstalar la app.
*   **Sincronización (v2.30, etapa 5 de la App Web; hasta entonces todo sigue solo en el teléfono):** los **recortes**, las **piezas** (con nombre, precio, categoría y tope) y las **plantillas** se sincronizan entre teléfono y computadora en `Negocios/{uid}/Maqueta` (22.1), y sus PNG, como imágenes privadas mediante el Worker (22.2). Las **fotos del espacio del cliente no se sincronizan** (18): cada dispositivo usa las suyas, y en la web se conservan solo mientras la maqueta está abierta. La composición en curso no escribe en Firestore; solo lo hacen las piezas, los recortes y las plantillas que el dueño guarda. **(v2.31)** Topes: 150 imágenes entre piezas y recortes, y 30 plantillas. Lo que ya está en el teléfono se sube desde la versión nueva de la app sin borrar la copia local hasta confirmar la subida.
*   **Fuera de alcance:** recorte con IA en la nube (Cloudinary o remove.bg). Se evaluará en una versión futura, con su costo y su aviso de privacidad.

## 13. Módulo Cotizador y Mini-Contratos
El cotizador permite la selección rápida de ítems del catálogo para sumar precios en tiempo real. Adicionalmente:
*   **Cabecera Dinámica en PDFs:** Todas las proformas y mini-contratos generados insertarán automáticamente el logotipo personalizado del dueño del negocio en la parte superior, garantizando una presentación formal y profesional (marca blanca). Si el dueño aún no subió logo, se muestra el nombre del negocio en texto; **nunca** el logo de EventaFlex.
*   **Contenido de la proforma (página 1):** cabecera con logo y datos del negocio, datos del cliente, fecha del evento, tabla de ítems (cantidad, precio unitario, subtotal), subtotal de productos, descuento, transporte o envío (v2.23), total, anticipo registrado (con su método de pago) y saldo, y en el pie el aviso de privacidad. Solo muestra cobros al cliente, nunca gastos internos.
*   **Aviso de Privacidad:** Toda proforma PDF incluirá en su pie un descargo de responsabilidad sobre la privacidad de la información (ver sección 18).
*   **Mini-Contratos:** El PDF generado incluirá una segunda página automática con las cláusulas de garantía del negocio (ej. "Anticipos no reembolsables", "Refrigeración requerida"). Si el negocio no configuró cláusulas, la app avisa antes de generar el PDF.
*   **Cálculo de ítems:** `subtotal = precio × cantidad` (regla unidad o paquete) o `precio × cantidad × duracion` (regla hora: horas; regla dia: días). El resumen y el PDF muestran el desglose ("50 Bocaditos variados" o "5 Carpas × 2 días"). El descuento por volumen se aplica por ítem según la cantidad; el descuento general (por ejemplo, de fidelización) se aplica sobre la suma de subtotales.
*   **Transporte / Envío (v2.23):** en el Resumen, debajo del descuento general, el dueño elige "Envío gratis / Cortesía" (no suma nada) o "Cobrar envío" (concepto o zona de 1 a 80 caracteres y monto mayor que 0). `totalCentavos` = Σ subtotales − descuento general + envío cobrado. El descuento general no se aplica al envío.
*   **Cálculo local:** el cotizador calcula en el dispositivo y funciona sin conexión.
*   **Combos rápidos (v2.17):** en "Artículos del catálogo", el dueño guarda los artículos elegidos como un combo con nombre (p. ej. "Combo Básico: 50 sillas + 5 mesas"). Después lo suma a cualquier cotización con un toque: si un artículo ya estaba en la cotización, se suma la cantidad. El combo guarda solo ids, cantidades y duración; los precios, la regla de cobro y los descuentos por volumen salen del catálogo vigente al aplicarlo. Los artículos inactivos o eliminados se omiten con un aviso. Límites: hasta 20 combos con nombre único de 1 a 40 caracteres, y 30 artículos por combo. Mantener presionado un combo lo elimina, con confirmación. Se guardan solo en el teléfono (22.2), no se sincronizan y la validación de capacidad (14) se aplica como a cualquier artículo.

## 14. Control de Agenda y Capacidad Operativa
El sistema bloqueará el calendario previniendo la sobreventa. Cada ítem del catálogo declara su tipo de control (`control`):
*   **`stock` (Límite de Stock Físico):** unidades tangibles (ej. sillas, mesas). Impide cotizar unidades que excedan el inventario disponible en una fecha.
*   **`produccion` (Límite de Producción):** capacidad de mano de obra (ej. pasteles). Bloquea el día al alcanzar el máximo de pedidos complejos simultáneos definido en el perfil (`limiteProduccionDiario`).
*   **`ninguno`:** servicios sin límite (ej. animación sin cupo, transporte).

**Cómo se calcula (siempre por `fechaClave`, ver 22.2):**
*   Solo cuentan los eventos en estado **Reserva Parcial** o **Confirmado** (RN-02: el Borrador no cuenta).
*   Disponible de un ítem `stock` = `stockTotal` − Σ cantidades de ese ítem en eventos que cuentan ese día. Un ítem con regla `dia` y `duracion` N ocupa su cantidad desde `fechaClave` hasta N − 1 días después (v2.9); el calendario marca esos días aunque no tengan eventos propios.
*   Pedidos del día de producción = número de eventos que cuentan ese día y que incluyen al menos un ítem `produccion` (cada evento cuenta 1, sin importar la cantidad).
*   Un Borrador se valida contra el disponible actual (no se puede cotizar más de lo disponible), pero no reserva nada.

**Colores del calendario:** el color del día refleja la mayor ocupación entre sus límites. Verde = menos del 80 % de capacidad; Amarillo = desde el 80 % y menos del 100 % (umbral configurable); Rojo = 100 %, límite alcanzado. El bloqueo efectivo es por ítem (stock) o por día (producción): un día en Rojo por producción no impide alquilar sillas disponibles.

### 14.1. Ubicación de entrega y ruta
*   La ficha logística del evento muestra `direccionReferencia` y, si existen, `latitud` y `longitud`.
*   Al seleccionar un cliente con ubicación guardada, el evento la autocompleta; el dueño puede cambiarla solo para ese evento sin alterar la del cliente.
*   El botón **"Cómo llegar / Ruta más cercana"** abre Google Maps o Waze mediante un *deep link* externo. No se consumen APIs de mapas de pago ni se rastrea la ubicación en segundo plano.
*   Si no hay coordenadas pero sí dirección, el *deep link* se arma con la dirección como texto de búsqueda.

### 14.2. Hoja de ruta para ayudantes (v2.16)
*   En la ficha de cada evento (Agenda), **"Hoja de ruta y checklist"** abre un checklist operativo editable (agregar, editar, marcar y quitar tareas; máximo 50 de 1–80 caracteres) con barra de progreso, tareas sugeridas según los artículos del evento y una hora de llegada opcional (`HH:MM`). Se guarda **solo en el teléfono**, por uid y evento.
*   **"Enviar indicaciones al ayudante"** muestra una vista previa y abre el menú nativo de compartir (RF-06; la app no envía nada sola). El mensaje lleva **solo datos operativos**: nombre y teléfono del cliente, fecha y hora de llegada, lugar, dirección con un enlace web gratuito de **Google Maps** (v2.19; sin API key ni facturación; con coordenadas marca el punto, sin ellas busca la dirección), artículos (cantidad y nombre), notas especiales y tareas pendientes. **Nunca** incluye precios, totales, pagos, saldos, gastos ni ganancias.
*   Compartir el nombre y teléfono del cliente con un ayudante es decisión del dueño, como Responsable del tratamiento (18).

### 14.3. Etiquetas, vista ampliada del día y acciones rápidas (v2.17)
**Etiqueta del día:**
*   Debajo del número de cada día con eventos (sin contar los Cancelados) aparece una píldora de una línea, de 9,5 px, que se corta con "…" si no cabe.
*   **Texto de la etiqueta:** primero busca en las notas una palabra clave del rubro (Boda, Cumple, XV Años, Bautizo, Comunión, Graduación, Baby shower, Pastel, Corporativo, entre otras), con o sin tildes. Si no la hay, usa la primera palabra de la categoría del primer artículo; si tampoco, la del nombre del artículo, y por último la de la nota, o "Evento".
*   **Varios eventos en un día:** se muestra el más firme (Confirmado > Reserva parcial > Finalizado > Enviada > Borrador) con "+N" por los demás.
*   **Tono según el estado:** Confirmado en Menta, Reserva parcial en Lila, Finalizado en Azul noche (Blanco en modo oscuro), Borrador y Enviada en neutro con borde Lila. **No se usan Ámbar ni Coral**, reservados al semáforo de ocupación (19.3).
*   La píldora tiene tamaño fijo y no crece con el texto grande del sistema; la etiqueta semántica del día la lee completa.

**Vista ampliada del día:**
*   Al tocar en el calendario un día con al menos un evento activo (no Cancelado) se abre un panel deslizable con cada evento: etiqueta en grande, estado, cliente, hora (si quedó en las notas), dirección, notas, artículos reservados y estado de pago (total, pagado, saldo y barra de cobro).
*   Cada evento ofrece "Ver ficha completa", "Cobrar" y "Hoja de ruta". Con varios eventos se apilan, y al final aparece "Agendar otro evento en este día" (deshabilitado en fechas pasadas).
*   Un día sin eventos activos y el botón "Hoy" mantienen el comportamiento anterior.

**Acciones rápidas:**
*   Cada tarjeta de evento de la Agenda muestra tres acciones de al menos 48 dp: **Cobrar**, **WhatsApp** y **Ruta** (hoja de ruta).
*   "Cobrar" ofrece registrar el saldo completo (pasa a Confirmado), registrar un abono o recordar el saldo por WhatsApp, siempre con las reglas de estado de la sección 15.
*   "WhatsApp" abre el chat con el recordatorio de cobro si hay saldo pendiente, o con un saludo si no lo hay.
*   Una acción que no aplica se ve deshabilitada: Cobrar sin saldo o en eventos cerrados, WhatsApp sin número registrado y Ruta en eventos Cancelados.

### 14.4. Cierre rápido de eventos (v2.18)
*   "Hoy y mañana" (9) y la ficha del evento ofrecen **"Marcar recogido"** en mobiliario y decoración, o **"Marcar cerrado"** en repostería, catering y "Otro personalizado". Sirve también en eventos de un solo día, sin exigir una fecha de retiro distinta.
*   Se ofrece en eventos en Reserva parcial, Confirmado o Finalizado. Al marcarlo, la fila muestra "Recogido · Deshacer" o "Cerrado · Deshacer" con un ícono Menta; tocarlo de nuevo lo reabre.
*   Se guarda **solo en el teléfono**, dentro de la hoja de ruta del evento (`cerradoEn`, 22.2). **No cambia el `estado` en Firestore**: finalizar el evento sigue siendo la acción de la ficha (15). Sin sesión no se ofrece.

## 15. Estados de los Eventos y Cotizaciones
*   **Borrador:** Proforma generada pero no confirmada. No bloquea nada.
*   **Enviada** (`enviado`, v2.8): Proforma marcada como compartida con el cliente, aún sin pagos. No bloquea nada; al registrar un anticipo pasa a Reserva Parcial.
*   **Reserva Parcial:** El cliente ha pagado un anticipo (total pagado mayor que 0 y menor que el total). Bloquea inventario y agenda.
*   **Confirmado:** Pagado al 100 % (total pagado mayor o igual al total).
*   **Finalizado:** Evento concluido (lo marca el dueño).
*   **Cancelado:** Libera el inventario y la capacidad de producción para esa fecha (lo marca el dueño). Los pagos registrados se conservan como historial; el sistema no devuelve dinero.

Flujo normal: Borrador → (Enviada) → Reserva Parcial → Confirmado → Finalizado. Cancelado puede ocurrir desde cualquier estado anterior. Las transiciones Borrador → Reserva Parcial → Confirmado ocurren **automáticamente** al registrar pagos; Finalizado y Cancelado son manuales. Un evento Finalizado o Cancelado no se puede editar.

## 16. Funcionamiento Offline y Sincronización
El usuario podrá abrir la aplicación, consultar su calendario logístico y generar proformas en lugares sin cobertura (salones lejanos o sótanos). Firestore almacenará las operaciones en caché local y, al detectar conexión, ejecutará una sincronización bidireccional en segundo plano, resolviendo posibles conflictos de datos mediante *timestamps* (gana la última escritura).

**Inicio de sesión y acceso offline:** al abrir la app sin conexión, el dueño entra con los datos en caché si el último estado conocido de su negocio fue `activo`; la app revalida el documento `Negocios/{uid}` con el servidor en segundo plano en cuanto hay red. Si la revalidación indica `suspendido` (o que el documento ya no existe), el acceso se bloquea de inmediato. Nunca se concede acceso desde caché si el último estado conocido no fue `activo` ni si no hay estado en caché; en ese caso se muestra el aviso de conexión necesaria. Mientras el negocio esté suspendido, las reglas de Firestore (23) siguen rechazando toda lectura y escritura en el servidor.

**Limitaciones conocidas:**
*   Sin conexión, las validaciones de capacidad se hacen contra los datos locales. Si el mismo negocio registra reservas desde dos dispositivos a la vez y ambos están offline, al sincronizar la capacidad podría superarse; la app mostrará una alerta de conflicto de capacidad en el Dashboard para que el dueño la resuelva.
*   Subir o cambiar fotografías y el logo **requiere conexión** al Worker y a Cloudinary; no se prometen subidas offline. Sin conexión la app avisa y no pierde el resto de los datos.
*   Para que el PDF muestre el logo sin conexión, la app guarda una copia local del logo la primera vez que lo descarga o lo sube.
*   Las notificaciones locales funcionan sin conexión.
*   El brochure, las tarjetas y la proforma se generan en el dispositivo y funcionan sin conexión; compartirlos requiere la app de destino.
*   La captura de GPS puede tardar o fallar sin conexión; en ese caso se puede pegar un enlace de ubicación o escribir la dirección.
*   El reconocimiento de voz depende del motor del dispositivo y puede requerir conexión; si no está disponible, la app avisa y mantiene los flujos manuales.

## 17. Reglas de Negocio
*   **RN-01:** El dueño de negocio es el único responsable de definir sus precios, descuentos y términos de garantía.
*   **RN-02:** Una proforma en estado "Borrador" no descuenta stock ni bloquea la agenda operativa hasta que se registre explícitamente un pago de anticipo.
*   **RN-03:** Un negocio con estado "suspendido" no puede acceder a sus datos hasta que el superadministrador lo reactive. El dueño no puede modificar su propio estado de cuenta.
*   **RN-04:** El superadministrador nunca lee ni modifica datos de clientes, eventos, inventario ni finanzas de un negocio.
*   **RN-05:** Todos los montos se guardan como números enteros en centavos de dólar y no se usan decimales binarios (ver 22.2).
*   **RN-06:** Un pago registrado no se borra; si hubo un error, se registra un pago de ajuste con monto negativo y una nota.
*   **RN-07:** Ningún comando de voz crea o modifica datos directamente: siempre prellena el formulario correspondiente o muestra un modal de confirmación, y solo escribe en Firestore cuando el dueño confirma.
*   **RN-08:** La ubicación (dirección o GPS) es opcional y se captura solo bajo demanda; no se rastrea al usuario ni se comparte con terceros.

## 18. Cumplimiento Legal y Privacidad (LOPDP Ecuador)
*   **Cláusula de Responsabilidad:** En el registro, el administrador aceptará explícitamente ser el "Responsable" del tratamiento de los datos de sus clientes. La app guardará la fecha y hora de cada aceptación con la hora del servidor (no la del dispositivo), y esa evidencia no puede modificarse después.
*   **Aviso de Privacidad:** Toda proforma PDF incluirá un descargo de responsabilidad sobre la privacidad de la información.
*   **Minimización de Agenda:** La app pedirá permiso de lectura de contactos solo al presionar "Importar Cliente", copiando exclusivamente el nombre y número seleccionado en ese instante, sin realizar volcados masivos. Si es posible, se preferirá el selector de contactos nativo del sistema, que no requiere permiso de lectura de toda la agenda.
*   **Derecho al Olvido:** Existirá un botón para eliminar permanentemente la cuenta, sus subcolecciones, solicitudes de Soporte e imágenes de Cloudinary y su usuario en Auth. Requiere confirmación explícita y reautenticación con contraseña. El Worker ejecutará lotes idempotentes y reiniciables, con Auth al final y bloqueo durable de escrituras/subidas durante el proceso. B4 debe definir y probar recuperación, subidas en vuelo y finalización antes de habilitar el botón. No se promete progreso autónomo con la app cerrada sin un ejecutor verificado. Sin Cloud Functions ni Blaze.
*   **Ubicación:** la dirección y las coordenadas son datos personales del cliente. Se capturan solo cuando el dueño las registra, son opcionales y quedan bajo el mismo aislamiento multi-tenant; no se usan para rastreo ni se envían a servicios de mapas más allá del *deep link* que abre el usuario.
*   **Casillas de Consentimiento:** En el formulario de registro, las casillas de "Términos y Condiciones" y "Políticas de Privacidad" estarán separadas y **desmarcadas por defecto**; el registro no avanza si no están marcadas por el usuario.
*   Los textos legales (términos, política de privacidad, descargo) deben ser redactados o validados por el responsable del proyecto; los agentes usan marcadores claros de texto provisional y no los presentan como asesoría legal.
*   **Textos legales (v2.19):** la app incluye los Términos y Condiciones y la Política de Privacidad redactados para la LOPDP de Ecuador y Google Play. **Responsable del tratamiento de los datos de la cuenta:** Fernanda Macias, contacto `soporteeventaflex@gmail.com`. El dueño de cada negocio es el responsable de los datos de sus clientes y EventaFlex actúa como encargado. Los textos se muestran en el registro y en Perfil → "Privacidad y términos". La responsable del proyecto debe validarlos (idealmente con asesoría legal) y publicarlos en una URL pública antes de distribuir la app en Google Play.

## 19. Requisitos No Funcionales (Diseño UI/UX)
La aplicación utilizará un enfoque *Mobile First*. Rendimiento: la generación de una proforma PDF con logotipo debe tardar menos de 3 segundos.

El panel `ADMIN` es la excepción a *Mobile First*: se diseña primero para escritorio y se adapta a pantallas menores, manteniendo la misma paleta (19.2 y 19.3), la tipografía Montserrat (19.4) y el logo oficial.

### 19.1. Logotipo
El logotipo oficial de EventaFlex muestra una mesa-sonrisa color menta que contiene un cupcake, una silla y un globo, junto a una libreta con lápiz y una calculadora, sobre el texto "Eventa" (azul noche) + "Flex" (lila suave). Representa los rubros que atiende la app (repostería, mobiliario, decoración) y sus herramientas (proforma y cotizador).

Archivos oficiales (en la carpeta raíz del proyecto):
*   `recursos/logo/logo_eventaflex.svg` y `.png`: logo normal.
*   `recursos/logo/logo_eventaflex_explotado.svg` y `.png`: logo con el globo explotado.
*   `recursos/logo/original/`: imágenes originales del autor.

El logo debe usarse tal cual, sin redibujarlo ni cambiar sus colores ni proporciones. Se prefiere el SVG por escalar sin perder calidad.

**Comportamiento interactivo:** el logo aparece en su estado normal (globo entero). Al tocarlo, el globo "explota" en confeti y destellos (estado explotado) y luego vuelve al estado normal. Se usa en la pantalla de inicio/bienvenida. En pantallas de trabajo el logo se muestra estático.

### 19.2. Paleta de colores de la aplicación y del logo
Los códigos son obligatorios y no se pueden reemplazar por otros tonos.

**Estado normal (antes del clic):**

| Color | Código | Uso en el logo |
|---|---|---|
| Azul noche | `#23205E` | "Eventa", silla, libreta, cupcake |
| Lila suave | `#B79CED` | "Flex", globo, calculadora |
| Menta | `#8FD6B4` | Mesa sonrisa |
| Blanco humo | `#F4F4F6` | Fondo |

**Estado explotado (después del clic):**

| Color | Código | Uso en el logo |
|---|---|---|
| Azul noche | `#23205E` | "Eventa", silla, libreta, estrellitas |
| Lila suave | `#B79CED` | "Flex", calculadora, confeti |
| Menta | `#8FD6B4` | Mesa sonrisa, confeti |
| Lila fuerte | `#8B6FE8` | Centro de la explosión |
| Blanco | `#FFFFFF` | Destellos y brillos |

### 19.3. Roles de color en la interfaz de la app
| Rol | Color | Código | Uso |
|---|---|---|---|
| **Primario** | Azul noche | `#23205E` | Textos principales, barra superior, botones principales, ítem activo del menú inferior, números y totales del cotizador |
| **Secundario** | Lila suave | `#B79CED` | Acentos, botones secundarios, chips y etiquetas, elementos seleccionados, categoría de cliente |
| **Terciario** | Menta | `#8FD6B4` | Confirmaciones y éxito, disponibilidad ("Verde" del calendario), indicadores de ganancia, destacados |
| **Fondo** | Blanco humo | `#F4F4F6` | Fondo general de pantallas |
| **Superficie** | Blanco | `#FFFFFF` | Tarjetas, formularios y hojas del PDF |

Lila fuerte (`#8B6FE8`) y los destellos blancos se reservan para la animación del logo.

**Colores de estado (funcionales):** el calendario exige los estados Verde, Amarillo y Rojo (sección 14) y la app necesita mostrar errores, pero la paleta de marca no incluye amarillo ni rojo. Se definen dos tonos suaves que combinan con la marca, usados **solo** para estados:

| Estado | Color | Código | Uso |
|---|---|---|---|
| Verde | Menta | `#8FD6B4` | Disponible (menos de 80 % de capacidad) |
| Amarillo | Ámbar | `#F5C84C` | Casi lleno (80 % a 99 %) |
| Rojo | Coral | `#E4606D` | Fecha bloqueada (100 %), errores y alertas críticas |

**Excepción v2.13 (solo PDF):** en la plantilla Festiva Coral del catálogo PDF (12.3), Coral y Ámbar pueden usarse como acento decorativo (confeti, franjas, etiquetas de precio y categoría). El Blanco humo hace de fondo cálido. Fuera de ese PDF siguen reservados para estados.

**Legibilidad:** sobre Lila suave, Menta, Ámbar y Coral el texto debe ser Azul noche (contraste mínimo 4,3:1). El texto blanco se usa solo sobre Azul noche (contraste 14,6:1); sobre Lila suave no cumple legibilidad (2,3:1). No se usa Lila suave ni Menta como color de texto sobre fondo claro. No se añaden otros colores a la app. El estado de un día nunca se comunica solo por color: se acompaña de texto o ícono (accesibilidad).

**Modo oscuro (v2.14):** el fondo y las tarjetas usan Azul noche; los textos, Blanco; y los acentos y botones principales, Lila suave con texto Azul noche. Los bordes son Lila suave translúcido. Las píldoras de estado (Menta, Ámbar, Coral, Lila) no cambian y llevan siempre texto Azul noche. La bienvenida, el registro y el inicio de sesión se muestran siempre en modo claro, porque llevan la tarjeta blanca de la marca. En modo oscuro, el logo de EventaFlex va sobre una placa blanca, sin alterarlo.

### 19.4. Tipografía y accesibilidad
*   **Tipografía:** Montserrat (la del logotipo, licencia libre OFL). Los archivos de la fuente se incluyen dentro de la app (no se descargan en ejecución) para que funcione sin conexión y para incrustarla en los PDF, de modo que tildes y "ñ" se vean correctamente.
*   Tamaño mínimo de elementos táctiles: 48 × 48 px lógicos. Texto de cuerpo de al menos 14 sp.
*   Los textos de la interfaz respetan el tamaño de fuente del sistema.
*   **Accesibilidad por voz:** los flujos de 19.6 son una alternativa de manos libres y baja visión; el botón de micrófono cumple 48 × 48 px, tiene etiqueta semántica y la retroalimentación auditiva es opcional.

### 19.5. Tematización dinámica (RF-04)
Según la fecha del dispositivo, la app cambia **sutilmente** detalles decorativos (ícono o ilustración de cabecera, fondo del saludo), sin alterar la paleta base ni la legibilidad. Festividades iniciales: Navidad y fin de año (1 al 31 de diciembre), San Valentín (1 al 14 de febrero) y Día de la Madre en Ecuador (la semana previa al segundo domingo de mayo, inclusive ese domingo). Otras festividades se añaden solo cuando el responsable del proyecto las defina aquí. Cualquier otra fecha usa el tema base. La tematización no usa colores fuera de la paleta (19.3).

*   **Selector de temporada (v2.14):** en Perfil > Apariencia el dueño puede activar o desactivar el tema de temporada. Puede dejarlo "Según la fecha" (las fechas de arriba) o fijar una de las tres festividades. La pantalla sugiere la festividad del mes en curso (febrero, mayo o diciembre).
*   El detalle festivo es una etiqueta Lila suave con ícono y saludo en la cabecera del Dashboard, más partículas suaves en la escena (copos, corazones o flores). No cambia los colores semánticos de alertas, finanzas ni calendario.

### 19.6. Asistente por comandos de voz (RF-10)
*   Botón flotante de micrófono accesible en Dashboard, Agenda, Cotizador y Clientes. **(v2.14)** El dueño puede arrastrarlo libremente. Al soltarlo se acopla al borde izquierdo o derecho más cercano y su posición se guarda en el teléfono. **(v2.32)** Para reubicarlo se arrastra de nuevo; siempre queda dentro de la pantalla. Apariencia ya no tiene el botón "Devolver el micrófono a su lugar". **(v2.17)** Su lugar inicial es abajo a la derecha, justo encima de la barra inferior, con 16 dp de margen, para no tapar la columna del domingo ni los botones del Dashboard. Las posiciones guardadas antes de v2.17 se restablecen una vez a ese lugar. Mientras escucha, el micrófono del panel muestra un pulso Menta.
*   Reconocimiento de voz nativo en español (`speech_to_text`) y retroalimentación auditiva opcional (`flutter_tts`); sin APIs de pago.
*   Tres flujos rápidos:
    *   **Agendar:** "Guarda en la agenda un evento para [cliente] el [fecha]".
    *   **Cotizar:** "Calcula/cotiza [cantidad y producto] para [cliente]".
    *   **Consultar:** "Busca el contacto [nombre]" o "Cuánto debe [cliente]".
*   Flujos ampliados (v2.12): **Recordatorio** ("Recuérdame comprar hielo mañana a las 9"), **Gasto** ("Gasté 20 dólares en hielo para el evento de Ana"; solo eventos en Reserva parcial o Confirmado), **Presupuesto rápido** ("50 platos a 10 dólares y 5 mesas a 15 dólares": subtotales y total, sin margen, convertible en borrador de cotización solo con productos y precios del catálogo) y **Consultas** de eventos de los próximos 7 días, saldo por cobrar, deuda de un cliente y ganancia neta del mes (F6).
*   **Caja del mes (v2.16):** "¿Cómo va la caja del mes?" responde lo gastado, lo disponible y el desglose; "Fija el presupuesto del mes en 500 dólares" muestra la tarjeta de confirmación y solo guarda el tope (en el teléfono) al confirmar. Si "Proteger Finanzas" está activo y sin desbloquear, el asistente no lee ganancias ni la caja.
*   Interfaz: botón grande de micrófono, campo de texto alternativo e interruptor para leer o silenciar las respuestas. Entiende fechas relativas (hoy, mañana, pasado mañana, días de la semana, "el 15", "15 de diciembre") y horas; si falta un dato crítico o la hora es ambigua (por ejemplo "a las 3"), lo pregunta antes de armar la tarjeta.
*   El permiso de micrófono (`RECORD_AUDIO`) se pide solo la primera vez que se toca el micrófono.
*   La app muestra lo que entendió y permite corregirlo antes de continuar. **Nunca escribe en Firestore sin confirmación** (RN-07): toda escritura (evento, recordatorio, gasto o borrador de cotización) muestra una tarjeta con Acción, Concepto, Fecha/Hora y Monto, con los botones "Confirmar y guardar" y "Corregir / Cancelar"; también acepta "Sí, confirmar" o "Cancelar" por voz.
*   Si el comando es ambiguo (varios clientes o productos), pide elegir. Si el permiso de micrófono está denegado, explica cómo activarlo y deja el flujo manual disponible.
*   **Acciones del asistente (v2.20):**
    *   **Apariencia:** "pon modo oscuro", "cambia a modo claro", "modo automático", "activa/quita las figuras de fondo", "activa/apaga los detalles festivos" (y combinaciones). Se aplican al instante y se confirman con un mensaje. Excepción a la tarjeta de RN-07: son preferencias del teléfono (19.7), no datos del negocio, y no tocan Firestore.
    *   **Pedidos y cotizaciones con el catálogo:** "crea un pedido para [cliente] de [cantidades y productos] para [fecha]" o "agrega un pedido para [cliente]". Usa los precios del catálogo (con descuentos por volumen) y pregunta solo lo que falta: cliente, productos, fecha o cuál artículo si hay varios. Si un artículo no está en el catálogo, pregunta cómo se llama ahí o permite "quitar"; nunca inventa precios (v2.12). Siempre muestra la tarjeta y guarda un Borrador de cotización solo al confirmar (RN-07).
    *   **Consultas del negocio:** cliente más fiel (más eventos Confirmados o Finalizados, como el CRM de la sección 10; sin montos si "Proteger Finanzas" está activo), resumen del negocio (próximo evento, eventos de los próximos 7 días, cotizaciones por cerrar, por cobrar, ganancia del mes si no está protegida, clientes y productos activos) y guía rápida de cada pestaña ("¿Cómo uso la Agenda?"), con el mismo texto del botón de guía.
    *   **Datos del negocio (v2.22):** disponibilidad de un día, la semana o el fin de semana; existencias del inventario ("¿me alcanza para 30 mesas?"); lista, búsqueda e historial de clientes; ingresos, gastos y balance de hoy, la semana o el mes; pedidos pendientes. Registra clientes (también dentro de un pedido para un cliente nuevo), ajusta el stock de artículos con control `stock` y registra pagos de pedidos con saldo; todo con la tarjeta de confirmación (RN-07).
    *   **Orientación amable:** responde saludos y agradecimientos; ante una frase que no reconoce, en lugar de "No entendí" explica lo que puede hacer y propone ejemplos.

### 19.7. Apariencia, escena viva y micro-interacciones (v2.14)
*   **Modo:** Claro, Oscuro o Automático (sigue al teléfono). Se elige en Perfil > Apariencia, y en el Dashboard hay un botón rápido Sol/Luna. Las preferencias de apariencia se guardan solo en el dispositivo (`shared_preferences`); no son datos del negocio ni se sincronizan.
*   **Escena viva:** detrás de la cabecera del Dashboard hay un fondo animado lento: orbes difuminados que "respiran" y partículas flotantes. Su estilo depende del rubro del registro, y el dueño puede cambiarlo en Apariencia, con vista previa:
    *   **Dulce** (Repostería): chispas y ondas suaves.
    *   **Ritmo** (Sonido, Luces, Foto): destellos y ondas rítmicas.
    *   **Floral** (Decoración, Bodas): pétalos y arcos finos.
    *   **Geométrico** (Mobiliario, Carpas): formas limpias.
    *   **Cálido** (Catering, Planner y otros): círculos y anillos.
    *   Cada estilo combina solo Azul noche, Lila suave, Menta y Blanco con transparencias (19.3).
*   **Ambiente por rubro en Catálogo, Cotizador y Clientes (v2.25):** estas pestañas (y la edición de cotización y de cliente) llevan un fondo con un tinte pastel muy suave del acento del estilo (Lila suave o Menta al 7 % sobre Blanco humo; 10 % en modo oscuro), para que las tarjetas blancas resalten. Tienen además una marca de agua con íconos del rubro y un aro fino al 6 % de opacidad: es decorativa, no recibe toques, el lector de pantalla no la lee y nunca compite con textos, precios ni botones. Los artículos del Catálogo sin foto propia usan un marco con un degradado suave del mismo acento. El color sigue el estilo de Apariencia y los íconos siguen el rubro del perfil. Al cambiar el rubro en Perfil, las pantallas se actualizan al instante. No usa Coral ni Ámbar y no crea campos en Firestore.
*   **Movimiento responsable:** si el teléfono tiene activado "Quitar animaciones", la escena y las animaciones decorativas se quedan quietas. Además, Apariencia tiene el interruptor "Animaciones del fondo", activado por defecto.
*   **Micro-interacciones:**
    *   Entrada escalonada (aparición y deslizamiento) de los bloques del Dashboard.
    *   Cifras que cuentan hasta su valor final.
    *   Barra de ganancia con crecimiento elástico.
    *   Botones con rebote al tocarlos.
    *   Tarjetas con degradado del estilo, borde fino translúcido y sombra coloreada suave.
    *   Métricas del Dashboard en un carrusel horizontal.
    *   Estados vacíos con una ilustración vectorial animada.
    *   Una guía breve ("Cómo funciona esta sección") en cada pestaña y en el perfil.
*   **Medidas uniformes:**
    *   Radios: 10 para chips, 12 para controles, 16 para tarjetas y 24 para hojas.
    *   Espaciados: 4, 8, 16 y 24.

### 19.8. Idioma de la interfaz (v2.32)
*   **Idiomas:** Español (Ecuador), el idioma por defecto, e Inglés. No se agregan otros sin una nueva versión de este documento.
*   **Selector:** en Perfil > Apariencia, donde estaba el botón del micrófono, con tres opciones:
    *   **Español**;
    *   **Inglés**;
    *   **Igual que el teléfono:** inglés si el dispositivo está en inglés y español en cualquier otro caso.

    El cambio se aplica al instante, sin reiniciar la app. La App Web tiene el mismo selector, en su propio Apariencia.
*   **Guardado:** solo en el dispositivo, con la clave `apariencia.idioma` (valores `es`, `en` o `sistema`; si no hay valor, `es`). En la web queda en el navegador. No es un dato del negocio y no se sincroniza.
*   **Qué se traduce:**
    *   pantallas, menús, botones, mensajes de error y de validación, diálogos y guías;
    *   notificaciones locales;
    *   las sugerencias de categorías por rubro, mientras son sugerencias (al guardarse pasan a ser datos del negocio).
*   **Qué no se traduce:** todo lo que escribe el dueño y se guarda en Firestore:
    *   nombres de productos y categorías, clientes y notas;
    *   trabajos del Portafolio;
    *   cláusulas de garantía;
    *   nombres de plantillas.
*   **Fechas y dinero:**
    *   la zona horaria (America/Guayaquil), la moneda (USD) y `fechaClave` no cambian;
    *   en inglés, las fechas usan nombres en inglés y el dinero se muestra como `$25.50`;
    *   en español se mantiene `$25,50` (22.2).
*   **Voz y Flexi:** siguen solo en español, porque su comprensión está hecha para el español de Ecuador. Con la app en inglés funcionan igual y muestran un aviso breve: *"The voice assistant and Flexi work in Spanish."*
*   **Documentos y mensajes para el cliente final:**
    *   incluye la proforma PDF, el catálogo PDF, el flyer, las tarjetas para Estados y los mensajes de WhatsApp prellenados;
    *   el idioma de sus textos fijos sale **preseleccionado según el idioma de la app** y se puede cambiar (Español / Inglés) en la vista previa, antes de compartir;
    *   la elección no se guarda: cada documento vuelve a partir del idioma de la app;
    *   los textos del dueño (productos, cláusulas) van tal como los escribió;
    *   la firma "Creado con EventaFlex" y la marca blanca (12.3) no cambian.
*   **Textos legales:**
    *   comprenden Términos y Condiciones, Política de Privacidad, los textos de consentimiento del registro y el aviso de privacidad de los PDF;
    *   su versión en inglés queda marcada **"Pendiente de revisión legal"**;
    *   hasta que la responsable la apruebe, se muestran **en español** aunque la app esté en inglés;
    *   las casillas legales siguen separadas y desmarcadas (18).
*   **Panel `ADMIN`:** solo en español y sin selector.
*   **Implementación:**
    *   `flutter_localizations` (incluido en Flutter) e `intl` (ya aprobado);
    *   textos en `lib/l10n/app_es.arb` (la fuente) y `lib/l10n/app_en.arb`;
    *   se migra por módulos;
    *   las pruebas existentes siguen en español, porque es el idioma por defecto.

## 20. Arquitectura del Sistema
### 20.1. Diagrama de arquitectura cliente-servidor
```
┌──────────────────────────────────────────────────────────────┐
│                         EventaFlex                           │
│            CLIENTE (App Móvil - Mobile First)                │
│  - UI intuitiva y táctil (Flutter / Dart)                    │
│  - Calculadora local de cotización y generador de PDF        │
│  - Soporte OFFLINE + caché local (persistencia de Firestore) │
│  - Notificaciones locales                                    │
└──────────────────────────────────────────────────────────────┘
          │  Peticiones                      ▲  Respuestas
          │  (consultas, catálogo,           │  (datos sincronizados,
          │   pedidos confirmados)           │   estados, confirmaciones)
          ▼                                  │
   [ SDK de Firebase · conexión HTTPS cifrada ]
          │                                  ▲
          ▼                                  │
┌──────────────────────────────────────────────────────────────┐
│                         EventaFlex                           │
│            SERVIDOR (Backend en la nube - Firebase)          │
│  - Firebase Authentication (+ custom claim admin)            │
│  - Reglas de Seguridad de Firestore: multi-tenant            │
│  - Base de datos NoSQL: Cloud Firestore                      │
│  - Firebase Auth y Firestore en plan Spark                   │
└──────────────────────────────────────────────────────────────┘
          ▲
          │  Panel web ADMIN (Flutter Web · Firebase Hosting) — solo superadministrador
```
**Canal de imágenes y borrado:** Flutter → HTTPS con token de Firebase Auth → Cloudflare Worker Free → Cloudinary Free (`authenticated`). El Worker devuelve bytes sin redirigir ni exponer URLs firmadas de Cloudinary. Para B4 accede también a las APIs administrativas de Firebase con credenciales de servidor. Es la única excepción al acceso por SDK: no es una API general para cotizaciones, clientes, agenda ni finanzas, ni un servidor Node.js propio. Sin R2.

**Notas:** el cliente sigue usando directamente el SDK de Firebase para Auth y Firestore, protegido por reglas. **Crashlytics** es opcional en fase final con aprobación; **Remote Config** no se usa. `ADMIN` se sirve en **Firebase Hosting** y consume Firebase por SDK; no tiene acceso al canal de imágenes.
**Respaldo:** los respaldos programados de Firestore son una configuración que el superadministrador activa en la consola de Firebase (requiere plan Blaze); no es una función de la app.

### 20.2. Organización de repositorios
Arquitectura Cliente-Servidor. El trabajo se organiza en una **carpeta raíz** que contiene la documentación (`DERCAS.md`, `AGENTS.md`, `recursos/`) y tres repositorios:
*   `FRONT_MOVIL`: aplicación móvil Flutter (presentación, UI, calculadora de cotización, generación de PDF, caché local).
*   `BACK`: reglas Firestore, índices, Worker de imágenes y borrado, pruebas y scripts de administración.
*   La App Web de clientes (v2.30) vive en `FRONT_MOVIL`, con entrada `lib/main_web.dart` y su propio sitio de Hosting (5.1).
*   `ADMIN`: panel web del superadministrador, desarrollado en Flutter Web y publicado en Firebase Hosting. Consume únicamente el documento principal de `Negocios` y la colección `Soporte`.

### 20.3. Responsabilidades por módulo

| Módulo | Repositorio | Hace | Nunca hace |
|---|---|---|---|
| App móvil | `FRONT_MOVIL` | UI, cálculo local, PDF, caché offline, notificaciones | Leer o escribir datos de otro negocio; editar reglas |
| Backend | `BACK` | Reglas Firestore, índices, Worker de imágenes y borrado y scripts de administración | Lógica de presentación; exponer datos operativos al superadmin |
| Panel web | `ADMIN` | Acceso del superadmin, activar/suspender cuentas, métricas y Soporte | Leer subcolecciones, imágenes o datos operativos |

Un cambio que afecte a más de un módulo se divide en tareas por repositorio y genera un Pull Request por cada uno, enlazados entre sí.

## 21. Tecnologías Seleccionadas
*   **Frontend Móvil y Panel Admin:** Flutter (Lenguaje Dart).
*   **Despliegue del panel:** Firebase Hosting (sitio estático del panel `ADMIN`). La app móvil se distribuye como APK/AAB y, para iOS, requiere un equipo macOS.
*   **Backend y Persistencia:** Firebase Cloud Firestore y Firebase Authentication en Spark; Cloudinary Free para imágenes privadas y Cloudflare Workers Free para su acceso autenticado y el borrado de cuenta. Sin Firebase Storage, Cloud Functions, Blaze ni R2. No activar facturación ni contratar planes de pago.
*   **Viabilidad gratuita:** referencias conocidas: Cloudinary Free ofrece 25 créditos compartidos entre almacenamiento, transformaciones y transferencia; Workers Free publica 100 000 solicitudes/día, 10 ms de CPU por invocación y 128 MB de memoria. B3 debe comprobar alta sin tarjeta, cuotas vigentes, CPU real, privacidad y comportamiento al agotarlas. Si no alcanza, detener e informar: no activar pago ni rebajar seguridad.
*   **Generación de catálogo PDF, flyer y tarjetas:** en el dispositivo con Flutter (motor PDF y captura de widgets con `RepaintBoundary`); sin servicios externos ni editor gráfico. El flyer y las fotos del portafolio se comparten con `share_plus`, y el portafolio provisional se guarda con `path_provider` (v2.15, paquetes aprobados).
*   **Mapas y voz:** *deep links* del sistema y APIs nativas del dispositivo (`geolocator`, `speech_to_text`, `flutter_tts`); sin APIs de pago. Las indicaciones para ayudantes usan enlaces web gratuitos de Google Maps (v2.19; antes OpenStreetMap, v2.16).
*   **Protección contra abuso (v2.19):** Firebase App Check con `firebase_app_check` (Play Integrity en Android; proveedor de depuración solo en *debug*; reCAPTCHA en el panel `ADMIN` cuando se configure su clave). Sin costo en Spark. **(v2.30)** Su aplicación obligatoria se activa al publicar la app en Play Store (24.3).
*   **Conexión (v2.19):** `connectivity_plus` (paquete aprobado en AGENTS §6.2) para el indicador de conexión.
*   **Bloqueo local (v2.16):** `local_auth` (paquete oficial de Flutter, BSD-3) para huella o PIN del dispositivo.
*   **Prototipado Visual:** Figma.
*   **Plataformas:** Android e iOS con un único código base. El desarrollo y las pruebas se hacen primero en Android; compilar para iOS requiere un equipo macOS, por lo que la entrega para iOS queda sujeta a disponer de uno.

## 22. Diseño de Base de Datos (NoSQL)
La estructura se orienta a documentos anidados (Sub-colecciones) bajo un `Negocio_ID` principal, que **es igual al `uid` de Firebase Auth del dueño**:
*   Colección **Negocios** (Configuración, logo, términos, límite de producción, `estado`, `ultimoAcceso`, consentimientos)
    *   Sub-col. **Inventario** (Productos y servicios: precios, regla de cobro, tipo de control, stock)
    *   Sub-col. **Clientes** (Nombre, WhatsApp, categoría Nuevo/Recurrente/VIP, ubicación de entrega)
    *   Sub-col. **Eventos** (Fecha, ítems, pagos, estado, ubicación de entrega)
        *   Sub-col. **Gastos** (Insumos, transporte, daños, ayudantes)
    *   Sub-col. **Portafolio** (Referencias a fotos privadas mediante el Worker)
    *   Sub-col. **Recordatorios** (Tareas por evento)
*   Colección **Soporte** (solicitudes de ayuda).
*   Se reserva **`Eliminaciones/{uid}`** como control privado B4, no como datos de negocio ni nuevo estado de `Negocios`. Su esquema se aprobó en v2.19 (22.1). Decisión del 2026-12-06: el Worker de Cloudflare (B4) ejecuta el borrado completo (datos en Firestore, imágenes en Cloudinary y eliminación de Auth al final) y deja solo el registro anónimo en `Eliminaciones/{uid}`; el ciclo de vida detallado lo define B4. Mientras B4 no esté verificado, no tiene acceso desde clientes ni se habilita el borrado. Es la excepción técnica adicional fuera de `Negocios`.

### 22.1. Diccionario de datos
Los nombres de colecciones y campos de esta tabla son **obligatorios y exactos** (todos los agentes los usan tal cual; cualquier cambio se aprueba primero y se actualiza aquí). Campos en `camelCase`, sin tildes ni "ñ". Toda colección incluye `creadoEn` (Timestamp) y, si se edita, `actualizadoEn` (Timestamp). En `Negocios/{uid}`, `creadoEn`, `consentimientos` y `ultimoAcceso` se escriben con la hora del servidor (`FieldValue.serverTimestamp()`), nunca con el reloj del dispositivo; `creadoEn`, `consentimientos` y `correo` son inmutables después del registro.

**`Negocios/{uid}`**
| Campo | Tipo | Detalle |
|---|---|---|
| `nombre` | string | Nombre comercial |
| `correo` | string | Correo del dueño; inmutable tras el registro |
| `telefono` | string | Teléfono del negocio |
| `logoPath` | string | Logo comercial del negocio (vacío si no hay). v2.5: `secure_url` de Cloudinary `https://res.cloudinary.com/gfbufvrk/image/upload/[v<n>/][carpetas/]{uid}_<id>.(png\|jpg\|jpeg\|webp)`. Las reglas aceptan también la URL canónica del Worker `https://<host>/negocios/{uid}/logo/logo.png`. Sin consulta, fragmento, tokens ni firma; máximo 300 caracteres |
| `rubro` | string | Rubro del negocio (opcional, máx. 60): `Eventos y Alquiler de Mobiliario`, `Repostería y Postres`, `Catering y Banquetes`, `Decoración` o texto libre ("Otro personalizado") |
| `categorias` | array de string | Categorías propias del negocio (opcional, máx. 30, sin duplicados); se sugieren según el rubro y el dueño las edita. Sugerencias: Mobiliario → Sillas, Mesas, Mantelería, Combos; Repostería → Tortas, Bocaditos, Postres fríos, Mesas dulces; Catering → Menús, Pasabocas, Bebidas, Menaje; Decoración → Arcos, Centros de mesa, Iluminación, Temáticos |
| `clausulas` | array de string | Cláusulas de garantía para la página 2 del PDF |
| `limiteProduccionDiario` | int | Máximo de pedidos de producción por día (0 si no aplica) |
| `umbralAmarillo` | int | Porcentaje desde el que el día es Amarillo (por defecto 80) |
| `umbralRecurrente` / `umbralVip` | int | Eventos para ser Recurrente / VIP (por defecto 1 y 5) |
| `estado` | string | `activo` o `suspendido` |
| `ultimoAcceso` | Timestamp | Último inicio de sesión |
| `consentimientos` | map | `terminos`, `privacidad`, `responsable`: Timestamp de cada aceptación, con la hora del servidor (`FieldValue.serverTimestamp()`); **inmutable** tras el registro |
| `estadoActualizadoEn` | Timestamp | (v2.19, auditoría) Hora del servidor (`request.time`) del último cambio de `estado` hecho por el superadministrador; ausente si nunca cambió. El dueño no puede modificarlo |
| `estadoActualizadoPor` | string | (v2.19, auditoría) `uid` del superadministrador que hizo ese cambio (`request.auth.uid`); ausente si nunca cambió. El dueño no puede modificarlo |
| `resincronizarEn` | Timestamp | (v2.27) Hora del servidor de la última orden de soporte "limpiar caché y re-sincronizar"; ausente si nunca se pidió. Solo la escribe el Worker; ni el dueño ni el superadmin desde el cliente |
| `accesoWeb` | bool | (v2.30) Acceso pagado a la App Web (5.1). Ausente = `false`. Solo lo cambia el superadministrador; el dueño no puede crearlo, modificarlo ni borrarlo |
| `accesoWebActualizadoEn` | Timestamp | (v2.30, auditoría) Hora del servidor (`request.time`) del último cambio de `accesoWeb`; ausente si nunca cambió |
| `accesoWebActualizadoPor` | string | (v2.30, auditoría) `uid` del superadministrador que hizo ese cambio; ausente si nunca cambió |

**`Negocios/{uid}/Inventario/{id}`**
| Campo | Tipo | Detalle |
|---|---|---|
| `nombre`, `categoria` | string | `nombre` 1–80 caracteres; `categoria` 1–40, elegida de `Negocios/{uid}.categorias` |
| `descripcion` | string | Opcional, máx. 300 caracteres (v2.6) |
| `precioCentavos` | int | Precio unitario en centavos de USD |
| `reglaCobro` | string | `unidad`, `hora`, `dia` (v2.9) o `paquete` |
| `control` | string | `stock`, `produccion` o `ninguno` |
| `stockTotal` | int | Solo si `control` = `stock` |
| `descuentosVolumen` | array de map | `{desdeCantidad: int, porcentaje: number}` |
| `fotoPath` | string | Opcional (`''` si no hay). v2.6: `secure_url` de Cloudinary `https://res.cloudinary.com/gfbufvrk/image/upload/[v<n>/][carpetas/]{uid}_cat_<id>.(png\|jpg\|jpeg\|webp)` (máx. 1 000 000 bytes, 1024 px). Las reglas aceptan también la ruta del Worker `negocios/{uid}/catalogo/{id}.jpg` |
| `fotosExtra` | array de string | v2.26, opcional: solo Combos; hasta 2 URL más con el mismo formato que `fotoPath`. `fotoPath` sigue siendo la principal |
| `activo` | bool | Ítems inactivos no aparecen en el cotizador |

**`Negocios/{uid}/Clientes/{id}`**
| Campo | Tipo | Detalle |
|---|---|---|
| `nombre`, `whatsapp`, `notas` | string | `nombre` 1–100; `whatsapp` en formato internacional, ej. `+593999999999` (`+` y 8–15 dígitos; la app convierte `0991234567`); `notas` máx. 500 |
| `correo` | string | Opcional, máx. 100 (v2.7) |
| `identificacion` | string | Cédula (10 dígitos) o RUC (13 dígitos), opcional (v2.7) |
| `categoria` | string | `nuevo`, `recurrente` o `vip` (se recalcula al cambiar estados de eventos) |
| `totalEventos` | int | Eventos Confirmados o Finalizados |
| `esVipManual` | bool | VIP marcado a mano por el dueño (opcional, v2.24; ausente = `false`; si es `true`, `categoria` = `vip`) |
| `direccionReferencia` | string | Dirección o referencia de entrega (opcional, máx. 200) |
| `latitud`, `longitud` | number | Coordenadas GPS opcionales; vacías si solo hay dirección |

**`Negocios/{uid}/Eventos/{id}`**
| Campo | Tipo | Detalle |
|---|---|---|
| `clienteId`, `clienteNombre` | string | Referencia y copia del nombre (para listados sin consultas extra) |
| `fecha` | Timestamp | Día del evento |
| `fechaClave` | string | `AAAA-MM-DD` en hora de Ecuador (ver 22.2) |
| `estado` | string | `borrador`, `enviado` (v2.8), `reservaParcial`, `confirmado`, `finalizado`, `cancelado`; coherente con `totalPagadoCentavos` (15) |
| `items` | array de map | `{inventarioId, nombre, cantidad, duracion, precioUnitarioCentavos, reglaCobro, control, subtotalCentavos}` (copia del precio al momento de cotizar; en una pieza nueva de la Maqueta (12.7, v2.29) `inventarioId` es `pieza:<id>` y no corresponde a ningún documento de `Inventario`; máx. 100; `subtotalCentavos` ya incluye el descuento por volumen, redondeado al centavo; `duracion` = horas (regla `hora`) o días (regla `dia`), 1 en las demás reglas. v2.9 sustituye `horas`; los eventos antiguos con `horas` se leen como `duracion`) |
| `descuentoCentavos`, `descuentoMotivo` | int, string | Descuento general |
| `totalCentavos` | int | Total de la proforma (incluye el envío cobrado, v2.23) |
| `costoEnvioCentavos` | int | Envío cobrado al cliente (opcional, v2.23; 0 a 100 000 000; 0 si `envioGratis`) |
| `conceptoEnvio` | string | Concepto o zona del envío (opcional, v2.23; máx. 80) |
| `envioGratis` | bool | Envío de cortesía (opcional, v2.23); ausente = evento sin envío |
| `pagos` | array de map | `{id, montoCentavos, fecha, nota, metodoPago}`; el monto puede ser negativo solo como ajuste (RN-06); `metodoPago` = `efectivo` o `transferencia` (opcional, v2.23) |
| `totalPagadoCentavos` | int | Suma de `pagos` |
| `lugar`, `notas` | string | Ficha logística |
| `direccionReferencia` | string | Dirección de entrega de este evento (copia editable de la del cliente) |
| `latitud`, `longitud` | number | Coordenadas GPS opcionales de este evento |

**`Negocios/{uid}/Eventos/{id}/Gastos/{id}`**: `concepto` (string), `tipo` (`insumo`, `transporte`, `dano`, `ayudante`, `otro`), `montoCentavos` (int), `fecha` (Timestamp), `nombreAyudante` (string, solo si `tipo` = `ayudante`).

**`Negocios/{uid}/Portafolio/{id}`**: `titulo` (string), `categoria` (string), `fotoPath` (string: URL HTTPS canónica del Worker para `negocios/{uid}/portafolio/{id}.jpg`, sin tokens ni firma).
*   **v2.15 (provisional, solo en el teléfono):** mientras no exista la ruta del Worker, la app **no escribe** en esta subcolección. Guarda en el dispositivo un índice local con los mismos nombres más dos campos que todavía **no** forman parte del contrato de Firestore: `titulo`, `categoria`, `fotoPath` (nombre del archivo local), `orden` (int, 0 = el más destacado) y `fechaClave` (string `AAAA-MM-DD` u `''`). Antes de sincronizarlo, se aprobará aquí el contrato definitivo (`orden`, fecha) y se actualizarán las reglas de `BACK`, que hoy solo aceptan `titulo`, `categoria` y `fotoPath`.
*   **Contrato aprobado (v2.31):** `titulo` (string, 1–60), `categoria` (string, hasta 40), `orden` (int, 0–999), `fechaClave` (string `AAAA-MM-DD` u `''`) y `fotoPath` = `negocios/{uid}/portafolio/{id}.jpg` (ruta relativa: la app la pide al Worker con su sesión). Hasta 60 trabajos por negocio, controlado por la app.

**`Negocios/{uid}/Maqueta/{id}`** (v2.30; **contrato aprobado en v2.31**): todos llevan `tipo` (`recorte`, `pieza`, `plantilla`), `creadoEn` y `actualizadoEn` (Timestamp, hora del servidor; `creadoEn` no cambia al editar), más los campos de su tipo:
*   `recorte` (id = `recorte_{inventarioId}`): `inventarioId` (string, 1–100), `proporcion` (number, 0,05–20) y `fotoPath` = `negocios/{uid}/maqueta/{id}.png`.
*   `pieza`: `nombre` (string, 1–60), `precioCentavos` (int, 1–100 000 000), `categoria` (string, hasta 40), `inventarioId` (string, opcional; ausente = pieza nueva), `tope` (int, 1–9999, opcional y solo sin `inventarioId`), `proporcion` (number, 0,05–20) y `fotoPath` = `negocios/{uid}/maqueta/{id}.png`.
*   `plantilla`: `nombre` (string, 1–40), `presupuestoCentavos` y `envioCentavos` (int ≥ 0) y `colocaciones` (lista de hasta 200 elementos `{id, x, y, escala, rotacion}`; `id` es el artículo o la pieza). **Nunca la foto del espacio.**
*   Topes (controlados por la app): 150 imágenes entre piezas y recortes, y 30 plantillas. Las fotos del espacio del cliente no tienen campo ni ruta.

**`Negocios/{uid}/Recordatorios/{id}`**: `eventoId` (string, opcional), `titulo` (string), `fechaHora` (Timestamp), `completado` (bool).

**Datos solo en el teléfono (v2.16):** el tope de la Caja del mes, la hoja de ruta de cada evento (tareas y hora de llegada) y las preferencias de bloqueo **no** son campos de Firestore. Se guardan con `shared_preferences` bajo claves separadas por uid (`caja.{uid}.topeCentavos`, `hojaRuta.{uid}.{eventoId}`, `seguridad.{uid}.bloqueoApp` y `seguridad.{uid}.bloqueoFinanzas`). Sincronizarlos requerirá aprobar antes su contrato aquí y actualizar las reglas de `BACK`. **(v2.17)** Los combos rápidos del Cotizador (13) siguen la misma regla: se guardan en `combos.{uid}` como JSON (`id`, `nombre` y `lineas` con `inventarioId`, `cantidad` y `duracion`), sin precios. **(v2.18)** La hoja de ruta guarda además `cerradoEn` (fecha y hora ISO del cierre rápido, 14.4; ausente si el evento sigue abierto). Las categorías de gasto por rubro (12.6) no son un campo: se guardan sobre los `tipo` existentes de `Gastos` con su nombre al inicio del `concepto`. **(v2.32)** El idioma de la interfaz se guarda en `apariencia.idioma` (19.8).

**`Soporte/{id}`**: `negocioId` (string, igual al uid; ausente en solicitudes pre-login), `nombreNegocio` (string, 2–80), `mensaje` (string, 10–500), `estado` (`abierto`, `respondido`, `cerrado`), `respuesta` (string), `respondidoEn` (Timestamp), `creadoEn` (Timestamp, hora del servidor). v2.11: `correoContacto` (string, 5–100), `telefonoContacto` (string, 7–20), `categoria` (`acceso`, `cobro`, `tecnico`, `consulta`), `prioridad` (`critica`, `media`, `baja`), `origen` (`pre_login`, `app_autenticada`). En las solicitudes pre-login los cinco campos v2.11 son obligatorios; en las del dueño autenticado son opcionales.

**`AlertasSeguridad/{id}`** (v2.21, alertas de intentos fallidos de acceso; el `id` es un SHA-256 de tipo, correo y ventana de 15 minutos, sin el correo en claro): `correo` (string, ≤ 100, normalizado en minúsculas; se vacía al atender), `tipoAcceso` (`app_dueno_negocio`, `panel_admin`), `estado` (`pendiente`, `atendida`), `reportes` (int ≥ 1, bloqueos agrupados), `creadaEn` y `actualizadaEn` (Timestamp, hora del servidor), `atendidaEn` (Timestamp, hora del servidor) y `atendidaPor` (string, uid del superadministrador). Solo la crea el Worker; nadie la borra.

**`Recuperaciones/{uid}`** (v2.27, privada): `codigoHash` (string, SHA-256 del código), `venceEn` (Timestamp, 30 minutos), `intentos` (int, máximo 5), `creadaEn` (hora del servidor) y `creadaPor` (uid del superadmin). Se borra al usarse, al vencer o al agotar los intentos. **`BloqueosAcceso/{id}`** (v2.27, privada; `id` = SHA-256 de tipo y correo, sin el correo en claro): `tipoAcceso` y `desbloqueadoEn` (hora del servidor). **`AuditoriaSoporte/{id}`** (v2.27): `accion` (`recuperacion`, `recuperacion_usada`, `correo`, `desbloquear`, `resincronizar`), `negocioId`, `adminUid` y `creadoEn`, sin correos ni códigos. Las tres las escribe solo el Worker; nadie las lee desde un cliente, salvo el superadmin, que lee `AuditoriaSoporte`. `Soporte` añade `subtipo` (opcional, solo con `categoria: tecnico`). **Recuperar por WhatsApp** (v2.27): en "¿Olvidaste tu contraseña?" el botón "No tengo acceso a mi correo (Recuperar por WhatsApp)" pide el correo o teléfono del registro y consulta `POST /cuenta/verificar-negocio` del Worker (límite por IP). El Worker responde solo `{ existe: true, whatsapp }` o `{ existe: false }`, nunca el nombre ni otro dato del negocio: es una excepción consciente a la regla de no enumerar cuentas (v2.21), aprobada por la responsable para no publicar el número de soporte, que vive en el secreto `SOPORTE_WHATSAPP` y no en la app. Si existe, el Worker crea en `Soporte` una solicitud por negocio y día con `origen: recuperacion_whatsapp`, `categoria: acceso` y `prioridad: critica`; ningún cliente puede crear ese origen. El panel la marca y abre desde ella la ficha del negocio para generar el código.

**`Eliminaciones/{uid}`** (v2.19, control del borrado total B4, **sin datos personales**): `estado` (`solicitada`, `en_proceso`, `completada`, `fallida`), `paso` (`inicio`, `imagenes`, `subcolecciones`, `soporte`, `auth`), `intentos` (int ≥ 0), `solicitadaEn` (Timestamp, hora del servidor) y `actualizadoEn` (Timestamp). No guarda nombre, correo, teléfono, datos de clientes ni motivos. Mientras exista con `estado` distinto de `fallida`, el negocio queda bloqueado para escribir y subir imágenes. Quién la crea y quién la avanza lo define B4 (ejecutor del Worker) y se refleja en las reglas antes de habilitar el botón.

Prioridad automática del formulario público: "Perdí acceso a mi cuenta/correo" → `acceso`/`critica`; "Error urgente en evento de hoy" → `tecnico`/`critica`; "Problema técnico" → `tecnico`/`media`; "Consulta general" → `consulta`/`baja`.

### 22.2. Convenciones de datos
*   **Dinero:** siempre enteros en centavos (`2550` = 25,50 USD). Solo se convierte a texto al mostrarlo (`$25,50`). Nunca se guardan `double` para dinero. **(v2.32)** En inglés se muestra `$25.50` (19.8); el valor guardado no cambia.
*   **Fechas y zona horaria:** `fecha` es un Timestamp; `fechaClave` es el texto `AAAA-MM-DD` del día elegido por el usuario en hora de Ecuador. Toda consulta de agenda y capacidad se hace por `fechaClave`, nunca comparando Timestamps (evita errores por zona horaria).
*   **IDs:** identificadores automáticos de Firestore, salvo `Negocios/{uid}`.
*   **Logo comercial (excepción v2.5):** la app sube el logo directamente a Cloudinary (`POST https://api.cloudinary.com/v1_1/gfbufvrk/image/upload`, preset unsigned `eventaflex_logos`, `folder` `eventaflex/logos`, `public_id` `{uid}_{milisegundos}`), PNG/JPG/WEBP de hasta 500 000 bytes redimensionado a 512 px, y guarda la `secure_url` en `logoPath`. El logo queda **público** (cualquiera con la URL lo ve), lo cual es aceptable porque se muestra a los clientes en proformas y catálogo. **Riesgo aceptado:** el nombre del preset viaja en la app, por lo que cualquiera podría subir imágenes a esa carpeta y consumir cuota; se mitiga configurando en Cloudinary el preset con formatos permitidos (png, jpg, webp), tamaño máximo y carpeta fija. Las reglas solo aceptan URLs de la cuenta `gfbufvrk` cuyo archivo empiece por el uid del negocio. **v2.6:** las fotos del catálogo usan el mismo preset (carpeta `eventaflex/catalogo`, `public_id` `{uid}_cat_{milisegundos}`, JPEG/PNG/WEBP hasta 1 000 000 bytes) y quedan igualmente públicas; el portafolio no usa esta excepción.
*   **Imágenes privadas:** conservar `logoPath`/`fotoPath`, sin añadir `logoUrl`/`fotoUrl`. Guardan URL estable del Worker, nunca URL pública/firmada de Cloudinary. Formato aceptado por las reglas para `logoPath`: `''` o `https://<host>/negocios/{uid}/logo/logo.png`, que es lo que devuelve el Worker (`ORIGEN_PUBLICO` + ruta). El host concreto aún no está fijado (el Worker no está desplegado): al desplegarlo se fijará `ORIGEN_PUBLICO`, se acotarán las reglas a ese host y la app solo enviará el token a ese origen configurado. `fotoPath` (catálogo/portafolio) mantiene su formato actual hasta definir su validación. `public_id` se deriva en servidor: `negocios/{uid}/logo/logo`, `negocios/{uid}/catalogo/{id}` y `negocios/{uid}/portafolio/{id}`, sin extensión. **v2.31 (aprobado):** se añade `negocios/{uid}/maqueta/{id}`. Rutas privadas del Worker `GET`, `PUT` y `DELETE` en `/negocios/{uid}/portafolio/{id}.jpg` (JPEG real, hasta 1 000 000 bytes) y `/negocios/{uid}/maqueta/{id}.png` (PNG real con transparencia, hasta 1 000 000 bytes), con las mismas comprobaciones que el logo: ID token del dueño, negocio activo, acceso web si la sesión es web, sin superadmin y sin borrado en curso. El borrado de cuenta (18) ya elimina todo lo que está bajo `negocios/{uid}/`. Antes de publicar estas rutas se fija `ORIGEN_PUBLICO` y se comprueban los límites de Workers Free y Cloudinary Free.
*   **Límites decimales:** logo PNG hasta **500 000 bytes**; catálogo/portafolio JPEG hasta **1 000 000 bytes**. Comprimir antes de subir. Para el logo, el Worker ejecuta un **prefiltro acotado de firma PNG, chunk IHDR, tamaño máximo de 500 000 bytes y dimensiones de 1–256 px por lado, sin descomprimir**. Cloudinary realiza la validación y el procesamiento final como imagen privada (`type=authenticated`). El prefiltro no certifica la integridad del PNG ni la expansión del contenido comprimido; no se presenta como decodificador completo ni como garantía de cumplimiento de Workers Free. No aceptar SVG ni URLs arbitrarias del cliente. Este criterio no habilita todavía catálogo ni portafolio: su validación se definirá antes de integrarlos.
*   **Ubicación:** `latitud` y `longitud` son `number` opcionales (grados decimales, WGS84). Nunca son obligatorias; si no hay coordenadas, `direccionReferencia` se usa para el *deep link*. No se guardan rutas ni historiales de ubicación.

## 23. Reglas de Seguridad de Base de Datos
Aislamiento Multi-tenant: se implementarán Reglas de Seguridad de Firestore que verifiquen que `request.auth.uid` coincida con el identificador del documento principal del negocio, **aplicado también a todas sus subcolecciones**, bloqueando de forma absoluta el acceso cruzado entre microempresas. Además:
*   El dueño no puede modificar el campo `estado` de su propio negocio.
*   Al crear `Negocios/{uid}`, `creadoEn`, `ultimoAcceso` y cada marca de `consentimientos` deben ser igual a `request.time` (hora del servidor). Después, el dueño no puede modificar `consentimientos`, `creadoEn` ni `correo`: las reglas lo validan comparando con el documento existente.
*   Un negocio con `estado` suspendido no puede leer ni escribir sus subcolecciones.
*   El superadministrador se identifica con un *custom claim* `admin: true` en Firebase Auth. Solo puede leer el documento principal, cambiar su `estado` y leer/responder `Soporte`. No accede a subcolecciones ni imágenes; el Worker rechaza admin incluso si coincide el uid.
*   Un dueño solo puede crear y leer sus propias solicitudes de `Soporte`.
*   Sin sesión solo se puede **crear** una solicitud con `origen` `pre_login`, `estado` `abierto`, sin `negocioId` ni respuesta y con todos los campos validados (v2.11). Nadie sin sesión lee, edita ni borra `Soporte`; solo el superadministrador lista, responde y cierra.
*   El borrado de un negocio no se permite desde el cliente; solo lo realiza el Worker de derecho al olvido. El cliente no accede a `Eliminaciones/{uid}`. Antes de B4 se añadirán y probarán reglas de bloqueo por eliminación en curso.
*   **`AlertasSeguridad` (v2.21):** solo el superadministrador lee. Ningún cliente crea ni borra. El superadministrador solo puede pasar una alerta `pendiente` a `atendida`, con `correo` vacío, `atendidaEn == request.time` y `atendidaPor == request.auth.uid`, sin tocar otros campos.
*   Las reglas validan tipos y valores permitidos de los campos críticos (por ejemplo, `estado` solo `activo` o `suspendido`).
*   **Auditoría (v2.19):** cuando el superadministrador cambia `estado`, debe escribir a la vez `estadoActualizadoEn == request.time` y `estadoActualizadoPor == request.auth.uid`. El dueño no puede crear ni modificar esos campos.
*   **App Web (v2.30):** una sesión con el claim `canal: 'web'` solo lee y escribe si el negocio está `activo` **y** tiene `accesoWeb == true`; se aplica al documento principal, a todas las subcolecciones y a `Soporte`. Una sesión web no puede crear `Negocios/{uid}`. Las sesiones de la app móvil no llevan ese claim y no cambian.
*   **`accesoWeb` (v2.30):** solo lo cambia el superadministrador, en una escritura separada del `estado`, con `accesoWebActualizadoEn == request.time` y `accesoWebActualizadoPor == request.auth.uid`. No puede venir en el registro.
*   **Portafolio y Maqueta (v2.31):** solo el dueño, con el negocio accesible, lee y escribe. Las reglas validan cada campo y tipo de 22.1, que `fotoPath` sea exactamente la ruta del propio documento, que `creadoEn` y `actualizadoEn` sean la hora del servidor y que una pieza con `inventarioId` no lleve `tope`.
*   Nota de costo: comprobar el estado de suspensión dentro de las reglas agrega una lectura por operación; es aceptable para la escala del proyecto.

## 24. Seguridad y Protección de la Información
Firebase Auth gestiona las contraseñas. Imágenes en Cloudinary `authenticated`, nunca `upload` público ni preset unsigned desde Flutter, **salvo el logo comercial del negocio y las fotos del catálogo** (excepciones v2.5 y v2.6, ver 22.2). El Worker valida criptográficamente el ID token de Firebase (firma, algoritmo, emisor, audiencia, vigencia y uid), comprueba negocio activo y propiedad en cada operación y rechaza admin. CORS o conocer la URL no autorizan.

El Worker sube/lee solo en el namespace derivado del uid. Devuelve bytes sin redirecciones ni URLs firmadas, y evita caché pública (`Cache-Control: private, no-store`). Flutter envía `Authorization: Bearer` y conserva copia local privada para offline, que se limpia al cerrar sesión/cambiar cuenta. Probar originales y derivados inaccesibles sin autorización, suspensión, tokens inválidos y agotamiento de cuotas.

Las APIs administrativas Firestore con OAuth/IAM omiten las reglas: el Worker reproduce explícitamente propietario, suspensión, admin y bloqueo de eliminación. Secretos Cloudinary, cuentas de servicio y claves privadas viven solo en secretos del Worker con privilegios mínimos; nunca en Flutter, Git, logs ni respuestas. `cloud_name` y el nombre del preset no sustituyen credenciales ni autorizan acceso. Los archivos sensibles (`google-services.json`, `GoogleService-Info.plist`, cuentas de servicio, `.env`) no se publican. Antes de producción validar el tratamiento por proveedores y los textos de privacidad, sin inventar asesoría legal.

### 24.1. Bloqueo opcional con huella o PIN (v2.16)
*   En Perfil > Seguridad, el dueño puede activar **"Bloquear al abrir la app"** y/o **"Proteger Finanzas"** (oculta la Ganancia del mes, la Caja del mes y la rentabilidad del evento hasta confirmar). Ambos vienen **apagados**.
*   Usa la huella, el rostro o el PIN/patrón ya configurado en el teléfono (`local_auth`); la app no guarda ni ve la huella ni el PIN. Activar un bloqueo exige confirmar la identidad primero.
*   La preferencia se guarda en el teléfono por usuario (uid). Tras 2 minutos en segundo plano, la app vuelve a pedir la huella o el PIN.
*   Si el sensor falla, el candado ofrece "Cerrar sesión y entrar con contraseña" (Firebase Auth). El bloqueo local es una capa adicional: la protección real de los datos siguen siendo las reglas de Firestore (23).

### 24.2. Intentos fallidos de acceso (v2.21)
*   La app y el panel cuentan en el dispositivo los intentos fallidos de inicio de sesión (credenciales incorrectas, cuenta deshabilitada, cuenta sin permisos en el panel o `too-many-requests`). Al quinto seguido, o con `too-many-requests`, el ingreso se bloquea 15 minutos y el contador vuelve a cero. Es una capa local que complementa el límite de Firebase Auth.
*   Al activarse el bloqueo se envía `POST /seguridad/alerta-intentos` al Worker con `{ correo, tipoAcceso }`. Como no hay sesión, el Worker aplica límite por IP (binding gratuito de Cloudflare; sin él, la ruta falla cerrada), acepta solo esos dos campos y un cuerpo de hasta 1 KB, agrupa repeticiones en el mismo documento y responde siempre `202` para no revelar si el correo existe. El panel web solo puede llamar desde los orígenes de `ORIGENES_WEB`.
*   Recuperación de contraseña con `sendPasswordResetEmail`, validando el formato del correo y con un mensaje neutro, exista o no la cuenta.

### 24.3. Sesión de la App Web y App Check (v2.30)
*   **Entrada:** la web inicia sesión con correo y contraseña y, **antes de leer ningún dato**, llama a `POST /cuenta/sesion-web` del Worker con ese ID token. El Worker solo acepta orígenes de `ORIGENES_WEB`, limita por IP, exige un inicio de sesión con contraseña de menos de 5 minutos y rechaza superadministradores, cuentas deshabilitadas y negocios en borrado.
*   **Resultado:** con el negocio `activo` y `accesoWeb == true`, entrega un *custom token* de 5 minutos con `canal: 'web'`; la web lo canjea y la marca se conserva al renovar la sesión. Si no, responde el motivo (`suspendido`, `sin_acceso_web`…) y el WhatsApp de soporte (secreto `SOPORTE_WHATSAPP`), sin datos del negocio; la web cierra la sesión.
*   **Orden obligatorio de publicación:** (1) reglas de Firestore; (2) Worker; (3) panel `ADMIN`; (4) activar `accesoWeb`; (5) App Web. Las reglas anteriores rechazan campos desconocidos: activar `accesoWeb` antes impediría al dueño guardar su perfil desde el teléfono.
*   **Límite conocido:** las reglas no identifican desde qué programa se abre una sesión. Alguien con conocimientos técnicos podría iniciar sesión con un cliente propio, sin la marca, y entrar como si usara el teléfono, **solo a los datos de su propio negocio**. El aislamiento entre negocios no depende de esta marca.
*   **App Check obligatorio al publicar en Play Store:** al distribuir la app móvil por Google Play se activará la aplicación obligatoria de App Check, con **Play Integrity** en Android. Hasta entonces no se exige, porque la app se instala por APK y Play Integrity podría rechazarla. Antes de activarla: registrar en Firebase la huella SHA-256 de la firma de Google Play, configurar App Check también en la App Web y en `ADMIN` (reCAPTCHA), revisar las métricas y confirmar que los usuarios ya tienen la versión de Play Store. App Check reduce los clientes no autorizados y complementa, no reemplaza, las reglas ni la sesión marcada; al activarlo se revisará si cierra por completo el límite anterior.

## 25. Criterios Generales de Aceptación
1. El sistema genera un PDF incluyendo el logotipo del dueño del negocio, los ítems sumados, la cláusula de garantía (segunda página) y el aviso de privacidad LOPDP.
2. El calendario bloquea una fecha de manera automática al superarse el límite de producción (pasteles) o stock físico configurado.
3. La app inicia, permite navegar por el calendario y generar proformas incluso sin conexión a internet (Modo Avión), y sincroniza al volver la red.
4. Las casillas legales del registro aparecen desmarcadas y el registro no avanza sin marcarlas.
5. Un negocio recibe error de permisos al intentar leer cualquier dato de otro negocio.
6. Un negocio suspendido no puede leer ni escribir sus datos; el superadministrador no puede leer subcolecciones de ningún negocio.
7. Una proforma en Borrador no bloquea agenda ni stock; al registrar un anticipo, sí.
8. El botón de eliminar cuenta borra subcolecciones, Soporte, imágenes Cloudinary y Auth al final; permite reanudar tras interrupción sin reabrir escrituras ni dejar subidas en vuelo sin resolver. No habilitar antes de verificar B4.
9. Los totales del cotizador y la Ganancia Neta Real son exactos al centavo (sin errores de redondeo).
10. La interfaz usa únicamente los colores definidos en 19.2 y 19.3, y la tipografía Montserrat.
11. El panel `ADMIN` rechaza cuentas sin el claim `admin`, permite activar/suspender negocios y responder o cerrar solicitudes de Soporte, y devuelve error al intentar leer subcolecciones o archivos de un negocio.
12. El catálogo PDF se genera con cualquiera de las 3 plantillas, con todo el catálogo activo o una selección, con o sin precios, con logo (o nombre), fotos o marcador de categoría y pie de contacto en todas las hojas, y se comparte por el menú nativo.
13. Las tarjetas 1:1 se generan para los tres casos con datos reales (fechas bloqueadas, semáforo y paquetes) usando plantillas cerradas.
13a. (v2.15) El Portafolio se reordena arrastrando y conserva el orden al volver a abrir la app. El catálogo PDF se genera con las 4 plantillas y puede incluir los trabajos del Portafolio. El flyer se exporta como un PNG de 1080 × 1350 con 1 a 4 fotos, el logo (o nombre) del negocio y la firma discreta "Creado con EventaFlex", y se comparte por el menú nativo.
14. Al elegir un cliente con ubicación guardada, el evento la autocompleta y el botón de ruta abre Google Maps o Waze.
15. Un comando de voz que cree o modifique datos muestra confirmación y no escribe en Firestore hasta que el dueño acepte.
16. (v2.16) La Caja del mes muestra gastado, disponible y desglose por categoría, y alerta en Coral al superar el 80 % del tope. Las indicaciones al ayudante no incluyen precios ni montos. Con el bloqueo activo, la app o las finanzas no se muestran sin huella o PIN.
17. (v2.17) Cada día con eventos muestra su etiqueta sin desbordar celdas de 360 dp, en modo claro y oscuro. Tocar ese día abre el panel del día con sus accesos. Las acciones rápidas miden al menos 48 dp. WhatsApp se abre con el mensaje prellenado y nunca se envía solo. Un combo se suma a la cotización con un toque y con los precios vigentes. "Hoy y mañana" lista las entregas y los retiros con el progreso del checklist.
18. (v2.18) Cada rubro ve sus modalidades y categorías de gasto, y todo se guarda con los valores de `reglaCobro` y `tipo` que aceptan las reglas de `BACK`. En la ficha, Total cobrado − Total gastos = Ganancia neta real, exacta al centavo y sincronizada con Clientes y Finanzas. "Marcar recogido" o "Marcar cerrado" se guarda en el teléfono sin cambiar el `estado`. Las categorías circulares, las tarjetas de artículo y las métricas del Dashboard funcionan a 360 dp, con áreas táctiles de al menos 48 dp y solo con la paleta 19.3.

19. (v2.30) La App Web no permite crear cuentas. Sin `accesoWeb`, o con el negocio suspendido, muestra el motivo con contacto por WhatsApp y no carga datos; las reglas rechazan esa sesión web. Quitar el acceso o suspender corta una sesión web abierta. La app móvil funciona igual con o sin `accesoWeb`. Los trabajos del Portafolio y las piezas, recortes y plantillas de la Maqueta se ven en el teléfono y en la computadora.
20. (v2.32) Al cambiar el idioma en Apariencia, la interfaz cambia al instante y se conserva al reabrir la app; "Igual que el teléfono" sigue el idioma del dispositivo; los datos del negocio no cambian; la voz y Flexi muestran su aviso en inglés; los textos legales se ven en español mientras estén pendientes de revisión; y un PDF puede generarse en el otro idioma desde la vista previa.

## 26. Restricciones del Sistema
El sistema se abstiene de realizar conciliación bancaria automática o procesamiento con pasarelas de pago (Stripe, Kushki). Todo flujo de caja es gestionado como registro manual administrativo. No se usan bases de datos relacionales.

## 27. Decisiones Definitivas del Proyecto
*   **Enfoque de Mercado:** B2B (Herramienta interna para dueños de negocios).
*   **Gestión de Capacidad:** Híbrida: control por ítem (`stock`, `produccion` o `ninguno`) con un límite diario de producción en el perfil.
*   **Personalización (White-Label):** El dueño puede incluir su logotipo en la cabecera de todas sus proformas.
*   **Protección LOPDP:** Extracción minimizada y bajo demanda del número de contacto (sin volcado de agenda).
*   **Soporte Offline:** Nativo, mediante persistencia de caché local en Firestore.
*   **Tematización UI:** Dinámica, sutil e inteligente por lectura de fecha del dispositivo.
*   **Control Financiero:** Módulo activo restando gastos e insumos de la venta bruta para obtener ganancia neta.
*   **Repositorios Git:** Tres (3): `FRONT_MOVIL`, `BACK`, `ADMIN`. Documentación centralizada en la carpeta raíz.
*   **App Web de clientes (v2.30):** función de pago activada a mano por el superadministrador, en un sitio de Hosting separado del panel, sin registro y con la misma cuenta del teléfono.
*   **Idiomas (v2.32):** Español (Ecuador) por defecto e Inglés en la app móvil y la App Web, con la preferencia guardada en el dispositivo. `ADMIN`, la voz y Flexi quedan en español.
*   **Panel de administración:** Flutter Web publicado en Firebase Hosting, mismo stack que la app móvil; solo superadministrador, sin datos operativos.
*   **Superadministrador:** acceso limitado al documento principal de cada negocio y a Soporte; nunca a datos operativos.
*   **Infraestructura sin tarjeta:** Auth/Firestore Spark, Cloudinary Free privado y Workers Free; sin R2 ni Cloud Functions. Aprobada condicionada a viabilidad B3 y protocolo B4, sin promesa de gratuidad ilimitada.
*   **Dinero en centavos y fechas por `fechaClave`:** convenciones obligatorias (22.2).
*   **Tipografía:** Montserrat, incluida en la app.
*   **Marketing rápido:** catálogo PDF con plantillas cerradas, flyer PNG 1080 × 1350 (v2.15) y tarjetas 1:1 para Estados, todos con plantillas cerradas y marca blanca; sin editor gráfico libre. La única marca de la plataforma es la firma de texto discreta "Creado con EventaFlex".
*   **Marca blanca del material promocional:** la identidad del negocio es su logo más las fotos de su portafolio sobre la paleta oficial; **no** existen campos de color por negocio.
*   **Tarjetas para Estados:** si ya se generó una tarjeta el mismo día, la app **avisa** y sugiere espaciarlas, pero **no bloquea** la generación.
*   **Ubicación y ruta:** dirección y GPS opcionales, autocompletado por cliente y *deep link* a mapas; sin APIs de pago. Si no hay coordenadas, el *deep link* usa `direccionReferencia` como texto de búsqueda.
*   **Voz:** comandos en español con confirmación obligatoria antes de escribir en Firestore (RN-07); la voz **reutiliza los formularios existentes** y añade un modal de confirmación, sin pantallas nuevas de escritura.
