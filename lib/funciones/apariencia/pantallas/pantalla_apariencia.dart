// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/textos_app.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../logica/apariencia.dart';
import '../widgets/cabecera_viva.dart' show iconoTemporada;
import '../widgets/escena_viva.dart';
import '../widgets/textos_apariencia.dart';

/// Perfil > Apariencia (v2.14): modo claro/oscuro/automático, estilo de la
/// escena según el rubro, tema de temporada (19.5), animaciones e idioma
/// (v2.32, 19.8). Todo se guarda en el teléfono.
class PantallaApariencia extends ConsumerStatefulWidget {
  const PantallaApariencia({super.key});

  @override
  ConsumerState<PantallaApariencia> createState() => _PantallaAparienciaState();
}

class _PantallaAparienciaState extends ConsumerState<PantallaApariencia> {
  late final Stream<Negocio?> _negocio = ref.read(proveedorPerfilRepositorio).observar();

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(proveedorApariencia);
    final c = ref.read(proveedorApariencia.notifier);
    final hoy = Fechas.ahora();
    final textos = Theme.of(context).textTheme;
    final sugerida = Temporadas.sugerida(hoy);
    final t = context.textos;
    return Scaffold(
      appBar: AppBar(title: Text(t.aparienciaTitulo)),
      body: StreamBuilder<Negocio?>(
        stream: _negocio,
        builder: (context, perfil) {
          final rubro = perfil.data?.rubro ?? '';
          final estilo = a.estiloPara(rubro);
          return ListView(
            padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioM, Medidas.espacioM, Medidas.espacioL),
            children: [
              Text(t.aparienciaModo, style: textos.titleMedium),
              const SizedBox(height: Medidas.espacioS),
              SegmentedButton<ModoApariencia>(
                segments: [
                  for (final m in ModoApariencia.values)
                    ButtonSegment(
                      value: m,
                      label: Text(m.etiquetaTraducida(t), key: ValueKey('modo-${m.name}')),
                      icon: Icon(switch (m) {
                        ModoApariencia.claro => Icons.light_mode_outlined,
                        ModoApariencia.oscuro => Icons.dark_mode_outlined,
                        ModoApariencia.sistema => Icons.brightness_auto_outlined,
                      }),
                    ),
                ],
                selected: {a.modo},
                showSelectedIcon: false,
                onSelectionChanged: (s) => c.cambiarModo(s.first),
              ),
              const SizedBox(height: Medidas.espacioXs),
              Text(t.aparienciaModoAyuda),
              const Divider(height: Medidas.espacioL * 2),
              Text(t.aparienciaEstiloTitulo, style: textos.titleMedium),
              const SizedBox(height: Medidas.espacioXs),
              Text(rubro.isEmpty
                  ? t.aparienciaEstiloSinRubro
                  : t.aparienciaEstiloSugerido(rubro, EstilosRubro.deRubro(rubro).nombreTraducido(t))),
              const SizedBox(height: Medidas.espacioS),
              Container(
                key: const ValueKey('vista-estilo'),
                height: 130,
                decoration: BoxDecoration(
                  color: context.colorTarjeta,
                  borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
                  border: Border.all(color: context.colorBorde),
                ),
                child: EscenaViva(
                  estilo: estilo,
                  temporada: a.temporadaPara(hoy),
                  radio: Medidas.radioTarjeta,
                  child: Padding(
                    padding: const EdgeInsets.all(Medidas.espacioM),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(t.aparienciaEstiloVista(estilo.nombreTraducido(t), estilo.descripcionTraducida(t)), style: textos.bodyMedium),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Medidas.espacioS),
              Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
                ChoiceChip(
                  key: const ValueKey('estilo-auto'),
                  label: Text(t.aparienciaSegunRubro),
                  selected: a.estilo == null,
                  onSelected: (_) => c.cambiarEstilo(null),
                ),
                for (final e in EstiloRubro.values)
                  ChoiceChip(
                    key: ValueKey('estilo-${e.name}'),
                    label: Text(e.nombreTraducido(t)),
                    selected: a.estilo == e,
                    onSelected: (_) => c.cambiarEstilo(e),
                  ),
              ]),
              const Divider(height: Medidas.espacioL * 2),
              SwitchListTile(
                key: const ValueKey('temporada-activa'),
                contentPadding: EdgeInsets.zero,
                title: Text(t.aparienciaTemporada),
                subtitle: Text(
                  sugerida == null ? t.aparienciaTemporadaAyuda : t.aparienciaTemporadaSugerida(sugerida.nombreTraducido(t)),
                  key: const ValueKey('temporada-sugerida'),
                ),
                value: a.temporadaActiva,
                onChanged: c.activarTemporada,
              ),
              if (a.temporadaActiva)
                Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
                  ChoiceChip(
                    key: const ValueKey('temporada-auto'),
                    label: Text(t.aparienciaSegunFecha),
                    selected: a.temporada == null,
                    onSelected: (_) => c.elegirTemporada(null),
                  ),
                  for (final tp in Temporada.values)
                    ChoiceChip(
                      key: ValueKey('temporada-${tp.name}'),
                      avatar: Icon(iconoTemporada(tp), size: 18),
                      label: Text(tp.nombreTraducido(t)),
                      selected: a.temporada == tp,
                      onSelected: (_) => c.elegirTemporada(tp),
                    ),
                ]),
              const Divider(height: Medidas.espacioL * 2),
              SwitchListTile(
                key: const ValueKey('animaciones-fondo'),
                contentPadding: EdgeInsets.zero,
                title: Text(t.aparienciaAnimaciones),
                subtitle: Text(t.aparienciaAnimacionesAyuda),
                value: a.animaciones,
                onChanged: c.activarAnimaciones,
              ),
              // v2.32 (19.8): el idioma reemplaza al botón "Devolver el
              // micrófono a su lugar"; el micrófono se reubica arrastrándolo.
              const Divider(height: Medidas.espacioL * 2),
              Row(children: [
                const Icon(Icons.translate, size: 20),
                const SizedBox(width: Medidas.espacioS),
                Text(t.idiomaTitulo, style: textos.titleMedium),
              ]),
              const SizedBox(height: Medidas.espacioS),
              Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
                for (final i in IdiomaApp.values)
                  ChoiceChip(
                    key: ValueKey('idioma-${i.name}'),
                    label: Text(i.etiquetaTraducida(t)),
                    selected: a.idioma == i,
                    onSelected: (_) => c.cambiarIdioma(i),
                  ),
              ]),
              const SizedBox(height: Medidas.espacioXs),
              Text(t.idiomaAyuda, key: const ValueKey('idioma-ayuda')),
            ],
          );
        },
      ),
    );
  }
}
