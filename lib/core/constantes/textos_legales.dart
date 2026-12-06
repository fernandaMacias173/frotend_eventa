/// Términos y Condiciones y Política de Privacidad de EventaFlex
/// (DERCAS 18, v2.19 · F8). Redactados para la Ley Orgánica de Protección de
/// Datos Personales del Ecuador (LOPDP) y los requisitos de Google Play.
///
/// La responsable del proyecto debe validarlos (idealmente con asesoría
/// legal) y publicarlos en una URL pública antes de distribuir la app.
/// Cualquier cambio de contenido se aprueba y se refleja en el DERCAS.
library;

/// Una sección con título y párrafos.
class SeccionLegal {
  const SeccionLegal(this.titulo, this.parrafos);
  final String titulo;
  final List<String> parrafos;
}

/// Documento legal completo.
class DocumentoLegal {
  const DocumentoLegal({required this.titulo, required this.introduccion, required this.secciones});
  final String titulo;
  final String introduccion;
  final List<SeccionLegal> secciones;

  /// Texto plano (para compartir o copiar).
  String get texto => [
        titulo,
        TextosLegales.actualizacion,
        introduccion,
        for (final s in secciones) ...['', s.titulo, ...s.parrafos],
      ].join('\n');
}

abstract final class TextosLegales {
  static const responsable = 'Fernanda Macias';
  static const correo = 'soporteeventaflex@gmail.com';
  static const version = '1.0';
  static const actualizacion = 'Versión 1.0 · Última actualización: 6 de diciembre de 2026';

  static const terminos = DocumentoLegal(
    titulo: 'Términos y Condiciones de uso',
    introduccion:
        'Estos Términos regulan el uso de la aplicación EventaFlex (la "App"), una herramienta de gestión para '
        'microempresas de eventos. Al crear una cuenta y marcar la casilla de aceptación, declaras que leíste y '
        'aceptas estos Términos. Si no estás de acuerdo, no uses la App.',
    secciones: [
      SeccionLegal('1. Quién presta el servicio', [
        'EventaFlex es un proyecto desarrollado por $responsable, en Chone, Manabí, Ecuador. '
            'Contacto: $correo.',
      ]),
      SeccionLegal('2. Para quién es la App', [
        'La App está dirigida a personas mayores de 18 años que administran un negocio de eventos (alquiler de '
            'mobiliario, repostería, catering, decoración u otros). No está dirigida a menores de edad.',
        'Eres responsable de que los datos de tu cuenta sean verdaderos y de mantener en secreto tu contraseña. '
            'Avísanos de inmediato si sospechas un uso no autorizado.',
      ]),
      SeccionLegal('3. Qué hace la App', [
        'La App te permite gestionar tu catálogo, clientes, cotizaciones, agenda, pagos anotados, gastos y '
            'materiales promocionales. Las cotizaciones y proformas son documentos informativos entre tú y tu '
            'cliente: no son facturas electrónicas ni comprobantes de venta autorizados por el SRI.',
        'La App no procesa pagos. Los pagos que registras son anotaciones manuales hechas por ti.',
        'Los precios, descuentos, garantías y condiciones que ofreces a tus clientes los defines tú, y eres el '
            'único responsable de ellos y de cumplir las obligaciones tributarias y comerciales de tu negocio.',
      ]),
      SeccionLegal('4. Datos de tus clientes', [
        'Cuando registras datos de tus clientes (nombre, WhatsApp, correo, cédula o RUC, dirección o ubicación), '
            'tú eres el responsable del tratamiento de esos datos según la LOPDP, y EventaFlex actúa como '
            'encargado: solo los almacena y procesa para prestarte el servicio, con aislamiento entre negocios.',
        'Te comprometes a registrar solo los datos que tus clientes te autorizaron a guardar, a usarlos únicamente '
            'para atender sus eventos y a atender sus solicitudes de acceso, rectificación o eliminación.',
      ]),
      SeccionLegal('5. Uso permitido', [
        'No debes usar la App para actividades ilegales, para enviar comunicaciones no solicitadas, para '
            'suplantar a otras personas ni para intentar acceder a datos de otros negocios o vulnerar la seguridad '
            'del servicio. Podemos suspender una cuenta que incumpla estos Términos, previo aviso cuando sea posible.',
      ]),
      SeccionLegal('6. Contenido que subes', [
        'Conservas los derechos sobre tu logo, fotos y textos. Nos autorizas a almacenarlos y mostrarlos solo para '
            'prestarte el servicio. El logo y las fotos del catálogo se guardan como imágenes accesibles mediante '
            'su enlace, porque se muestran a tus clientes en proformas y catálogos; no subas imágenes con datos '
            'personales de terceros.',
      ]),
      SeccionLegal('7. Disponibilidad y limitación de responsabilidad', [
        'La App se ofrece "tal cual", de forma gratuita y sobre servicios de terceros (Google Firebase, Cloudinary '
            'y Cloudflare). Procuramos que funcione de forma continua y segura, incluso sin conexión, pero no '
            'garantizamos que esté libre de interrupciones o errores.',
        'En la medida permitida por la ley, EventaFlex no responde por pérdidas de negocio, ganancias o datos '
            'derivadas del uso de la App, de cálculos basados en datos ingresados por ti o de fallas de servicios '
            'de terceros. Te recomendamos revisar tus cotizaciones antes de enviarlas.',
      ]),
      SeccionLegal('8. Cancelación de la cuenta', [
        'Puedes dejar de usar la App y solicitar la eliminación de tu cuenta y de tus datos en cualquier momento '
            'desde "Privacidad y cuenta" o escribiendo a $correo, como se explica en la Política de Privacidad.',
      ]),
      SeccionLegal('9. Cambios', [
        'Podemos actualizar estos Términos. Si el cambio es importante, te lo avisaremos en la App antes de que '
            'entre en vigor. Si sigues usando la App después, se entenderá que aceptas la nueva versión.',
      ]),
      SeccionLegal('10. Ley aplicable', [
        'Estos Términos se rigen por las leyes de la República del Ecuador. Cualquier controversia se intentará '
            'resolver primero de forma directa escribiendo a $correo.',
      ]),
    ],
  );

  static const privacidad = DocumentoLegal(
    titulo: 'Política de Privacidad',
    introduccion:
        'Esta Política explica qué datos personales trata EventaFlex, para qué, con quién se comparten y cómo '
        'puedes ejercer tus derechos, conforme a la Ley Orgánica de Protección de Datos Personales del Ecuador '
        '(LOPDP).',
    secciones: [
      SeccionLegal('1. Responsable del tratamiento', [
        'Responsable de los datos de tu cuenta: $responsable, EventaFlex, Chone, Manabí, Ecuador. '
            'Correo de contacto para privacidad: $correo.',
        'Los datos de tus clientes que tú registras son responsabilidad tuya como dueño del negocio; EventaFlex '
            'los trata como encargado, solo para prestarte el servicio.',
      ]),
      SeccionLegal('2. Qué datos tratamos', [
        'Datos de tu cuenta: nombre del negocio, correo, teléfono, rubro, logo y la fecha y hora en que aceptaste '
            'estos documentos.',
        'Datos de operación que tú ingresas: catálogo, precios, clientes (nombre, WhatsApp y, si los agregas, '
            'correo, cédula o RUC, dirección y coordenadas GPS), eventos, pagos anotados, gastos y recordatorios.',
        'Datos técnicos mínimos: identificador de usuario y la fecha de tu último acceso.',
        'Datos que quedan solo en tu teléfono y no se envían a nuestros servidores: preferencias de apariencia, '
            'bloqueo con huella o PIN, hojas de ruta, combos rápidos, presupuesto mensual y fotos del portafolio.',
      ]),
      SeccionLegal('3. Permisos del teléfono', [
        'Ubicación: solo cuando tocas "Usar mi ubicación", para guardar el punto de entrega; nunca en segundo plano '
            'ni para rastrearte.',
        'Micrófono: solo mientras usas el asistente por voz. El reconocimiento lo hace el servicio de voz de tu '
            'teléfono; EventaFlex no graba ni guarda audio.',
        'Fotos y cámara: solo cuando eliges una imagen. Notificaciones: para tus recordatorios, generadas en el '
            'propio teléfono. Huella o PIN: la verificación la hace tu teléfono; la App nunca recibe tu huella.',
      ]),
      SeccionLegal('4. Para qué usamos los datos y base legal', [
        'Para prestarte el servicio que solicitaste (ejecución del contrato): guardar y sincronizar tus datos, '
            'generar cotizaciones y materiales, enviarte recordatorios y darte soporte.',
        'Para la seguridad del servicio (interés legítimo): verificar que las solicitudes provienen de la App '
            'auténtica y evitar abusos.',
        'Con tu consentimiento, que otorgas al marcar las casillas del registro y que puedes retirar eliminando '
            'tu cuenta. No vendemos tus datos, no los usamos para publicidad ni para perfiles automatizados.',
      ]),
      SeccionLegal('5. Con quién se comparten (encargados)', [
        'Google Firebase (Google LLC): autenticación, base de datos y verificación de la App (App Check).',
        'Cloudinary: almacenamiento del logo y de las fotos del catálogo. Esas imágenes son accesibles para '
            'quien tenga su enlace, porque se muestran en tus proformas y catálogos.',
        'Cloudflare: servicio intermedio para imágenes privadas y para el borrado de cuentas.',
        'Estos proveedores pueden almacenar datos en servidores fuera del Ecuador (por ejemplo, en Estados Unidos) '
            'y aplican sus propias medidas de seguridad y cláusulas de protección de datos. Fuera de ellos, solo '
            'compartimos datos cuando una autoridad competente lo exija conforme a la ley.',
        'Lo que tú compartes desde la App (proformas, catálogos, tarjetas o indicaciones por WhatsApp u otras '
            'apps) sale por decisión tuya mediante el menú de compartir del teléfono.',
      ]),
      SeccionLegal('6. Seguridad', [
        'Cada negocio solo puede acceder a sus propios datos mediante reglas de seguridad en el servidor; el '
            'administrador de la plataforma no puede ver tus clientes, eventos, inventario ni finanzas. Las '
            'conexiones viajan cifradas y las contraseñas las gestiona Firebase Authentication. La App no copia sus '
            'datos en los respaldos automáticos del teléfono.',
      ]),
      SeccionLegal('7. Cuánto tiempo los conservamos', [
        'Mientras tu cuenta esté activa. Al eliminar tu cuenta se borran tu documento de negocio, tus clientes, '
            'eventos, gastos, recordatorios, solicitudes de soporte, imágenes y tu usuario. Solo se conserva un '
            'registro técnico sin datos personales (fechas y estado del proceso) para acreditar que la eliminación '
            'se realizó.',
      ]),
      SeccionLegal('8. Tus derechos', [
        'Según la LOPDP puedes solicitar el acceso, la rectificación y actualización, la eliminación, la oposición, '
            'la portabilidad y la suspensión del tratamiento de tus datos, así como no ser objeto de decisiones '
            'basadas únicamente en tratamientos automatizados.',
        'Puedes corregir la mayoría de tus datos directamente en la App. Para cualquier otra solicitud, escribe a '
            '$correo desde el correo de tu cuenta; responderemos en los plazos que establece la LOPDP. Si no estás '
            'conforme con la respuesta, puedes acudir a la Superintendencia de Protección de Datos Personales.',
      ]),
      SeccionLegal('9. Eliminar tu cuenta', [
        'Desde la App: menú del perfil → "Privacidad y cuenta" → "Eliminar mi cuenta y datos", con doble '
            'confirmación y tu contraseña. También puedes solicitarlo escribiendo a $correo.',
      ]),
      SeccionLegal('10. Menores de edad', [
        'La App no está dirigida a menores de 18 años y no recopilamos a sabiendas sus datos como usuarios.',
      ]),
      SeccionLegal('11. Cambios a esta Política', [
        'Si cambiamos esta Política de forma importante, te lo avisaremos en la App antes de que entre en vigor.',
      ]),
    ],
  );
}
