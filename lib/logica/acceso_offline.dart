/// Decide si un snapshot del negocio habilita el acceso (DERCAS 16 y 23).
///
/// Un dato servido por el servidor siempre vale. Un dato procedente solo de
/// la caché local (sin red) únicamente habilita el acceso si el último estado
/// conocido fue `activo`; la revalidación con el servidor llega después y, si
/// el negocio fue suspendido, bloquea de inmediato.
bool accesoPermitidoDesdeCache({
  required bool desdeCache,
  required String? estado,
}) => !desdeCache || estado == 'activo';
