// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../catalogo/widgets/icono_categoria.dart';
import '../maqueta_controlador.dart';
import 'vista_articulo.dart';

/// Panel inferior de la maqueta: categorías del negocio, artículos reales
/// con su disponibilidad del día y acciones (DERCAS 12.7).
class PanelArticulos extends StatelessWidget {
  const PanelArticulos({
    super.key,
    required this.controlador,
    required this.categorias,
    required this.rubro,
    required this.exportando,
    this.vertical = false,
    required this.alColocar,
    required this.alOpcionesArticulo,
    required this.alAgregar,
    required this.alGuardar,
    required this.alExportar,
    required this.alCotizar,
    this.alNuevoAdorno,
  });

  final MaquetaControlador controlador;
  final List<String> categorias;
  final String rubro;
  final bool exportando;

  /// Escritorio: columna lateral con scroll vertical en lugar del panel inferior.
  final bool vertical;

  /// Colocar un artículo (la pantalla avisa si no hay unidades).
  final ValueChanged<ArticuloMaqueta> alColocar;

  /// Mantener presionado: recortar su foto o quitar el recorte.
  final ValueChanged<ArticuloMaqueta> alOpcionesArticulo;
  final VoidCallback alAgregar;
  final VoidCallback alGuardar;
  final VoidCallback alExportar;
  final VoidCallback alCotizar;

  /// Nivel completo (12.7, v2.36): pestaña "Adornos rápidos" y su "+ Nuevo".
  /// Null en la Maqueta ligera.
  final VoidCallback? alNuevoAdorno;

  bool get _enAdornos => controlador.categoria == MaquetaControlador.categoriaAdornos;

  /// En la pestaña de adornos, el botón "+" crea un adorno nuevo.
  VoidCallback get _alMas => _enAdornos && alNuevoAdorno != null ? alNuevoAdorno! : alAgregar;

  Widget _pestanaAdornos(BuildContext context, MaquetaControlador c) => _Pestana(
        etiqueta: context.textos.maquetaAdornos,
        icono: Icons.celebration_outlined,
        clave: 'adornos',
        activa: _enAdornos,
        alTocar: () => c.cambiarCategoria(MaquetaControlador.categoriaAdornos),
      );

  List<Widget> _pestanas(BuildContext context, MaquetaControlador c) => [
        _Pestana(etiqueta: context.textos.maquetaTodas, icono: Icons.apps_outlined, clave: 'todas', activa: c.categoria == null, alTocar: () => c.cambiarCategoria(null)),
        if (c.piezas.isNotEmpty)
          _Pestana(
            etiqueta: context.textos.maquetaMisPiezas,
            icono: Icons.sell_outlined,
            clave: 'piezas',
            activa: c.categoria == MaquetaControlador.categoriaPiezas,
            alTocar: () => c.cambiarCategoria(MaquetaControlador.categoriaPiezas),
          ),
        for (final cat in categorias)
          _Pestana(
            etiqueta: cat,
            icono: iconoCategoria(cat, rubro: rubro),
            clave: cat,
            activa: cat == c.categoria,
            alTocar: () => c.cambiarCategoria(cat),
          ),
        // Después de las categorías del negocio: el catálogo real va primero.
        if (alNuevoAdorno != null) _pestanaAdornos(context, c),
      ];

  Widget _articulo(MaquetaControlador c, ArticuloMaqueta a) => _Articulo(
        a,
        disponible: c.disponible(a),
        modoRapido: c.modoRapido,
        rubro: rubro,
        alTocar: () => alColocar(a),
        alMantener: () => alOpcionesArticulo(a),
      );

  /// Columna lateral de escritorio: categorías arriba, artículos en
  /// cuadrícula con scroll vertical y las tres acciones abajo, a lo ancho.
  Widget _vertical(BuildContext context) {
    final c = controlador;
    final articulos = c.deCategoria(c.categoria);
    return Container(
      decoration: BoxDecoration(
        color: context.colorTarjeta,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colorBorde),
        boxShadow: [BoxShadow(color: ColoresEventa.primario.withValues(alpha: .08), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Text(context.textos.maquetaArticulos, style: Theme.of(context).textTheme.titleMedium),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 128),
          child: SingleChildScrollView(
            key: const ValueKey('maqueta-categorias'),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(children: [for (final p in _pestanas(context, c)) SizedBox(height: 40, child: p)]),
          ),
        ),
        Divider(height: 1, thickness: 1, color: ColoresEventa.secundario.withValues(alpha: .5)),
        Expanded(
          child: articulos.isEmpty
              ? ListView(
                  key: const ValueKey('maqueta-articulos'),
                  padding: const EdgeInsets.all(14),
                  children: [
                    Align(alignment: Alignment.centerLeft, child: _BotonAgregar(alTocar: _alMas, adorno: _enAdornos)),
                    if (!_enAdornos) const _SinArticulos(ancho: null),
                  ],
                )
              : GridView.builder(
                  key: const ValueKey('maqueta-articulos'),
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 100,
                    // La celda crece con el texto grande del sistema (132 px con letra normal).
                    mainAxisExtent: 82 + 50 * MediaQuery.textScalerOf(context).scale(1),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: articulos.length + 1,
                  itemBuilder: (_, i) => Align(
                    alignment: Alignment.topCenter,
                    child: i == articulos.length ? _BotonAgregar(alTocar: _alMas, adorno: _enAdornos) : _articulo(c, articulos[i]),
                  ),
                ),
        ),
        Divider(height: 1, thickness: 1, color: ColoresEventa.secundario.withValues(alpha: .5)),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            OutlinedButton.icon(
              key: const ValueKey('maqueta-guardar'),
              onPressed: alGuardar,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: Text(context.textos.maquetaGuardarPlantilla),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('maqueta-exportar'),
              onPressed: exportando ? null : alExportar,
              icon: exportando
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.share_outlined, size: 18),
              label: Text(context.textos.maquetaExportarWhatsapp),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('maqueta-cotizar'),
              onPressed: alCotizar,
              icon: const Icon(Icons.request_quote_outlined, size: 18),
              label: Text(context.textos.maquetaAnadirCotizacion),
            ),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (vertical) return _vertical(context);
    final c = controlador;
    final articulos = c.deCategoria(c.categoria);
    return Container(
      decoration: BoxDecoration(
        color: context.colorTarjeta,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: ColoresEventa.primario.withValues(alpha: .08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          margin: const EdgeInsets.only(top: 8, bottom: 2),
          width: 36,
          height: 4,
          decoration: BoxDecoration(color: ColoresEventa.secundario, borderRadius: BorderRadius.circular(2)),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            key: const ValueKey('maqueta-categorias'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              _Pestana(etiqueta: context.textos.maquetaTodas, icono: Icons.apps_outlined, clave: 'todas', activa: c.categoria == null, alTocar: () => c.cambiarCategoria(null)),
              if (c.piezas.isNotEmpty)
                _Pestana(
                  etiqueta: context.textos.maquetaMisPiezas,
                  icono: Icons.sell_outlined,
                  clave: 'piezas',
                  activa: c.categoria == MaquetaControlador.categoriaPiezas,
                  alTocar: () => c.cambiarCategoria(MaquetaControlador.categoriaPiezas),
                ),
              for (final cat in categorias)
                _Pestana(
                  etiqueta: cat,
                  icono: iconoCategoria(cat, rubro: rubro),
                  clave: cat,
                  activa: cat == c.categoria,
                  alTocar: () => c.cambiarCategoria(cat),
                ),
              if (alNuevoAdorno != null) _pestanaAdornos(context, c),
            ],
          ),
        ),
        Divider(height: 1, thickness: 1, color: ColoresEventa.secundario.withValues(alpha: .5)),
        SizedBox(
          height: 140,
          child: ListView.separated(
            key: const ValueKey('maqueta-articulos'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            itemCount: articulos.length + (articulos.isEmpty && !_enAdornos ? 2 : 1),
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => i == articulos.length
                ? _BotonAgregar(alTocar: _alMas, adorno: _enAdornos)
                : i > articulos.length
                    ? const _SinArticulos()
                    : _Articulo(
                        articulos[i],
                        disponible: c.disponible(articulos[i]),
                        modoRapido: c.modoRapido,
                        rubro: rubro,
                        alTocar: () => alColocar(articulos[i]),
                        alMantener: () => alOpcionesArticulo(articulos[i]),
                      ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('maqueta-guardar'),
                onPressed: alGuardar,
                icon: const Icon(Icons.save_outlined, size: 16),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(context.textos.maquetaGuardarPlantilla)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('maqueta-exportar'),
                onPressed: exportando ? null : alExportar,
                icon: exportando
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.share_outlined, size: 16),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(context.textos.maquetaExportarWhatsapp)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('maqueta-cotizar'),
                onPressed: alCotizar,
                icon: const Icon(Icons.request_quote_outlined, size: 16),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(context.textos.maquetaAnadirCotizacion)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Pestana extends StatefulWidget {
  const _Pestana({required this.etiqueta, required this.icono, required this.clave, required this.activa, required this.alTocar});
  final String etiqueta;
  final IconData icono;
  final String clave;
  final bool activa;
  final VoidCallback alTocar;

  @override
  State<_Pestana> createState() => _PestanaState();
}

/// La pestaña activa se desliza a la vista: no caben todas en pantalla.
class _PestanaState extends State<_Pestana> {
  @override
  void initState() {
    super.initState();
    if (widget.activa) _mostrar(animado: false);
  }

  @override
  void didUpdateWidget(_Pestana anterior) {
    super.didUpdateWidget(anterior);
    if (widget.activa && !anterior.activa) _mostrar(animado: true);
  }

  void _mostrar({required bool animado}) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(context, alignment: 0.5, duration: animado ? const Duration(milliseconds: 250) : Duration.zero);
      });

  @override
  Widget build(BuildContext context) {
    final activa = widget.activa;
    final color = activa ? context.colorTexto : context.colorTexto.withValues(alpha: .62);
    return Semantics(
      selected: activa,
      button: true,
      child: InkWell(
        key: ValueKey('maqueta-categoria-${widget.clave}'),
        onTap: widget.alTocar,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: activa ? ColoresEventa.secundario : Colors.transparent, width: 3)),
          ),
          // Con letra grande, una etiqueta larga se recorta en vez de desbordar.
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icono, size: 17, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(widget.etiqueta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: color, fontWeight: activa ? FontWeight.w700 : FontWeight.w500)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Articulo extends StatelessWidget {
  const _Articulo(
    this.articulo, {
    required this.disponible,
    required this.modoRapido,
    required this.rubro,
    required this.alTocar,
    required this.alMantener,
  });
  final ArticuloMaqueta articulo;

  /// Null = sin límite.
  final int? disponible;
  final bool modoRapido;
  final String rubro;
  final VoidCallback alTocar;
  final VoidCallback alMantener;

  /// Gris para la foto o el dibujo de un artículo sin unidades.
  static const _gris = ColorFilter.matrix(<double>[
    0.33, 0.59, 0.08, 0, 0, //
    0.33, 0.59, 0.08, 0, 0, //
    0.33, 0.59, 0.08, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final item = articulo.item;
    final agotado = disponible == 0;
    final produccion = item.control == 'produccion';
    final circulo = Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        color: ColoresEventa.fondo,
        shape: BoxShape.circle,
        border: Border.all(color: agotado ? ColoresEventa.coral : ColoresEventa.secundario, width: 1.5),
      ),
      child: ClipOval(child: VistaArticulo(articulo, modoRapido: modoRapido, miniatura: true, rubro: rubro)),
    );
    // Insignia: precio propio (pieza) o recorte guardado en el teléfono.
    final conRecorte = articulo.recorte != null && !modoRapido;
    return Semantics(
      button: true,
      label: agotado
          ? (produccion ? context.textos.maquetaDiaLlenoDe(articulo.nombre) : context.textos.maquetaAgotadoDe(articulo.nombre))
          : '${context.textos.maquetaColocar(articulo.nombre, Dinero.formatear(articulo.precioCentavos))}'
              '${disponible == null ? '' : context.textos.maquetaQuedan('$disponible')}',
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('maqueta-articulo-${articulo.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: alTocar,
        onLongPress: alMantener,
        child: SizedBox(
          width: 78,
          child: Column(children: [
            Stack(clipBehavior: Clip.none, children: [
              agotado ? Opacity(opacity: 0.5, child: ColorFiltered(colorFilter: _gris, child: circulo)) : circulo,
              if (conRecorte || articulo.esPieza)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: articulo.esPieza ? ColoresEventa.secundario : ColoresEventa.terciario,
                    child: Icon(articulo.esPieza ? Icons.sell : Icons.content_cut,
                        size: 12, color: ColoresEventa.primario, semanticLabel: articulo.esPieza ? context.textos.maquetaPrecioPropio : context.textos.maquetaConRecorte),
                  ),
                ),
            ]),
            const SizedBox(height: 5),
            Text(articulo.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.colorTexto.withValues(alpha: agotado ? .6 : 1))),
            // Agotado: la insignia ocupa el lugar del precio (cabe con letra grande).
            if (!agotado)
              Text(
                articulo.soloVisual ? context.textos.adornoSoloVisual : Dinero.formatear(articulo.precioCentavos),
                maxLines: 1,
                style: TextStyle(fontSize: 11, color: context.colorTexto.withValues(alpha: .7)),
              ),
            if (agotado)
              Container(
                key: ValueKey('maqueta-agotado-${articulo.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: ColoresEventa.coral, borderRadius: BorderRadius.circular(6)),
                child: Text(produccion ? context.textos.maquetaDiaLleno : context.textos.maquetaAgotadoEtiqueta,
                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ColoresEventa.primario)),
              )
            else if (disponible != null)
              Container(
                key: ValueKey('maqueta-disp-${articulo.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: disponible! <= 3
                    ? BoxDecoration(color: ColoresEventa.ambar, borderRadius: BorderRadius.circular(6))
                    : null,
                child: Text(context.textos.maquetaDisponible('$disponible'),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: disponible! <= 3 ? FontWeight.w700 : FontWeight.w500,
                      color: disponible! <= 3 ? ColoresEventa.primario : context.colorTexto.withValues(alpha: .7),
                    )),
              ),
          ]),
        ),
      ),
    );
  }
}

class _BotonAgregar extends StatelessWidget {
  const _BotonAgregar({required this.alTocar, this.adorno = false});
  final VoidCallback alTocar;

  /// En la pestaña de adornos: "Nuevo adorno".
  final bool adorno;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: adorno ? context.textos.adornoNuevo : context.textos.maquetaAgregarAyuda,
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey(adorno ? 'maqueta-nuevo-adorno' : 'maqueta-agregar'),
          borderRadius: BorderRadius.circular(14),
          onTap: alTocar,
          child: SizedBox(
            width: 78,
            child: Column(children: [
              const CircleAvatar(
                radius: 31,
                backgroundColor: ColoresEventa.secundario,
                child: Icon(Icons.add, size: 30, color: ColoresEventa.primario),
              ),
              const SizedBox(height: 5),
              Text(adorno ? context.textos.adornoNuevo : context.textos.maquetaAgregar,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.colorTexto)),
            ]),
          ),
        ),
      );
}

/// Categoría sin artículos activos.
class _SinArticulos extends StatelessWidget {
  const _SinArticulos({this.ancho = 200});

  /// Null: todo el ancho disponible (columna de escritorio).
  final double? ancho;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: ancho,
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(
            context.textos.maquetaSinArticulos,
            key: const ValueKey('maqueta-sin-articulos'),
            style: TextStyle(fontSize: 11.5, color: context.colorTexto.withValues(alpha: .7), height: 1.35),
          ),
        ),
      );
}
