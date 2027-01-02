// Textos de Clientes y Finanzas en el idioma elegido (DERCAS 19.8, v2.32).
// La lógica conserva sus textos en español (voz y pruebas); aquí se muestran
// los de los .arb. Lo que se guarda (categorías de gasto al inicio del
// concepto, categoría del cliente) no cambia.
import '../../l10n/textos.dart';
import '../../logica/clientes.dart';
import '../../logica/finanzas.dart';
import '../../logica/perfil_rubro.dart';
import '../../logica/presupuesto_mensual.dart';

/// Normal, Recurrente o VIP (DERCAS 11).
String categoriaCliente(Textos t, String? categoria) => switch (categoria) {
      'vip' => t.categoriaVip,
      'recurrente' => t.categoriaRecurrente,
      _ => t.categoriaNormal,
    };

/// Nombre de cada tipo de gasto dentro de la Caja del mes.
String categoriaCaja(Textos t, String tipo) => switch (tipo) {
      TiposGasto.dano => t.cajaReposicion,
      TiposGasto.transporte => t.cajaPasajes,
      TiposGasto.ayudante => t.cajaAyudantes,
      TiposGasto.insumo => t.cajaInsumos,
      _ => t.cajaOtros,
    };

/// Categoría de gasto del rubro. Se guarda en español; se muestra traducida.
String categoriaGasto(Textos t, String etiqueta) => switch (etiqueta) {
      'Flete / Transporte' => t.gastoFlete,
      'Personal / Montaje' => t.gastoPersonalMontaje,
      'Daños / Reposición' => t.gastoDanos,
      'Lavandería / Limpieza' => t.gastoLavanderia,
      'Otros' => t.gastoOtros,
      'Harina e ingredientes' => t.gastoHarina,
      'Empaques / Cajas' => t.gastoEmpaques,
      'Gas / Servicios' => t.gastoGas,
      'Delivery / Pasaje' => t.gastoDelivery,
      'Ayudantes' => t.gastoAyudantes,
      'Insumos / Alimentos' => t.gastoInsumosAlimentos,
      'Bebidas / Hielo' => t.gastoBebidas,
      'Menaje / Desechables' => t.gastoMenaje,
      'Personal / Meseros' => t.gastoMeseros,
      'Transporte' => t.gastoTransporte,
      'Globos / Flores / Insumos' => t.gastoGlobos,
      'Personal de montaje' => t.gastoPersonalDeMontaje,
      'Reposición' => t.gastoReposicion,
      'Limpieza / Mantenimiento' => t.gastoLimpieza,
      'Servicios / Piscina' => t.gastoServicios,
      'Insumos / Comida' => t.gastoInsumosComida,
      'Personal / Seguridad' => t.gastoSeguridad,
      // Gastos anteriores a v2.18: el nombre de su tipo.
      'Insumos' => t.gastoTipoInsumos,
      'Daños' => t.gastoTipoDanos,
      'Otro' => t.gastoTipoOtro,
      'Ayudante' => t.gastoTipoAyudante,
      final otra => otra,
    };

/// Categoría visible de un gasto guardado (como PerfilRubro.leerConcepto).
String categoriaDeGasto(Textos t, String concepto, String tipo) =>
    categoriaGasto(t, PerfilRubro.leerConcepto(concepto, tipo).categoria);

/// "Flete / Transporte · camión" con la categoría traducida.
String conceptoGasto(Textos t, String concepto, String tipo) {
  final l = PerfilRubro.leerConcepto(concepto, tipo);
  return l.concepto == concepto ? concepto : '${categoriaGasto(t, l.categoria)}${PerfilRubro.separador}${l.concepto}';
}

// ------------------------------------------------ Validaciones (mismas reglas)

String? validarNombreCliente(Textos t, String? v) => switch (ReglasClientes.validarNombre(v)) {
      null => null,
      _ when (v ?? '').trim().isEmpty => t.clienteSinNombre,
      _ => t.maximoCaracteres('${ReglasClientes.maxNombre}'),
    };

String? validarWhatsappCliente(Textos t, String? v) =>
    ReglasClientes.validarWhatsapp(v) == null ? null : t.telefonoInvalido;

String? validarCorreoCliente(Textos t, String? v) => ReglasClientes.validarCorreo(v) == null ? null : t.revisaCorreo;

String? validarIdentificacionCliente(Textos t, String? v) =>
    ReglasClientes.validarIdentificacion(v) == null ? null : t.identificacionInvalida;

String? validarLargoCliente(Textos t, String? v, int maximo) =>
    ReglasClientes.validarLargo(v, maximo) == null ? null : t.maximoCaracteres('$maximo');

String? validarTope(Textos t, int? centavos) => switch (ValidacionPresupuesto.tope(centavos)) {
      null => null,
      _ when centavos == null || centavos <= 0 => t.topeMayorCero,
      _ => t.topeAlto,
    };

String? validarConceptoGasto(Textos t, String v) => switch (ValidacionGasto.concepto(v)) {
      null => null,
      _ when v.trim().isEmpty => t.gastoSinConcepto,
      _ => t.recordatorioMaximo('${ValidacionGasto.maxConcepto}'),
    };

String? validarNombreAyudante(Textos t, String v) => switch (ValidacionGasto.nombreAyudante(v)) {
      null => null,
      _ when v.trim().isEmpty => t.ayudanteSinNombre,
      _ => t.recordatorioMaximo('${ValidacionGasto.maxNombreAyudante}'),
    };

String? validarMotivoAnulacion(Textos t, String v) => switch (ValidacionGasto.motivoAnulacion(v)) {
      null => null,
      _ when v.trim().length < ValidacionGasto.minMotivo => t.motivoAnulacionCorto,
      _ => t.maximoCaracteres('${ValidacionGasto.maxMotivo}'),
    };

String? validarMontoGasto(Textos t, int? centavos) => switch (ValidacionGasto.monto(centavos)) {
      null => null,
      _ when centavos == null || centavos <= 0 => t.montoMayorCero,
      _ => t.montoAlto,
    };

/// Concepto con su categoría (como PerfilRubro.validarConcepto).
String? validarConceptoConCategoria(Textos t, CategoriaGasto c, String v) {
  final base = validarConceptoGasto(t, v);
  if (base != null || PerfilRubro.validarConcepto(c, v) == null) return base;
  final total = PerfilRubro.conceptoConCategoria(c, v).length;
  return t.conceptoConCategoria('${ValidacionGasto.maxConcepto - (total - v.trim().length)}');
}
