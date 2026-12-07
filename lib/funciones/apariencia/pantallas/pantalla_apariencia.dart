// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../logica/apariencia.dart';
import '../widgets/cabecera_viva.dart' show iconoTemporada;
import '../widgets/escena_viva.dart';

/// Perfil > Apariencia (v2.14): modo claro/oscuro/automático, estilo de la
/// escena según el rubro, tema de temporada (19.5) y animaciones. Todo se
/// guarda en el teléfono.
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
    return Scaffold(
      appBar: AppBar(title: const Text('Apariencia')),
      body: StreamBuilder<Negocio?>(
        stream: _negocio,
        builder: (context, perfil) {
          final rubro = perfil.data?.rubro ?? '';
          final estilo = a.estiloPara(rubro);
          return ListView(
            padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioM, Medidas.espacioM, Medidas.espacioL),
            children: [
              Text('Modo', style: textos.titleMedium),
              const SizedBox(height: Medidas.espacioS),
              SegmentedButton<ModoApariencia>(
                segments: [
                  for (final m in ModoApariencia.values)
                    ButtonSegment(
                      value: m,
                      label: Text(m.etiqueta, key: ValueKey('modo-${m.name}')),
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
              const Text('Automático sigue la configuración de tu teléfono.'),
              const Divider(height: Medidas.espacioL * 2),
              Text('Estilo de tu escena', style: textos.titleMedium),
              const SizedBox(height: Medidas.espacioXs),
              Text(rubro.isEmpty ? 'Figuras que se mueven detrás de tu pantalla de Inicio.' : 'Sugerido para "$rubro": ${EstilosRubro.deRubro(rubro).nombre}.'),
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
                      child: Text('${estilo.nombre}: ${estilo.descripcion}', style: textos.bodyMedium),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Medidas.espacioS),
              Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
                ChoiceChip(
                  key: const ValueKey('estilo-auto'),
                  label: const Text('Según mi rubro'),
                  selected: a.estilo == null,
                  onSelected: (_) => c.cambiarEstilo(null),
                ),
                for (final e in EstiloRubro.values)
                  ChoiceChip(
                    key: ValueKey('estilo-${e.name}'),
                    label: Text(e.nombre),
                    selected: a.estilo == e,
                    onSelected: (_) => c.cambiarEstilo(e),
                  ),
              ]),
              const Divider(height: Medidas.espacioL * 2),
              SwitchListTile(
                key: const ValueKey('temporada-activa'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Tema de temporada'),
                subtitle: Text(
                  sugerida == null ? 'Detalles festivos en tu pantalla de Inicio en Navidad, San Valentín y Día de la Madre.' : 'Sugerido ahora: ${sugerida.nombre}.',
                  key: const ValueKey('temporada-sugerida'),
                ),
                value: a.temporadaActiva,
                onChanged: c.activarTemporada,
              ),
              if (a.temporadaActiva)
                Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
                  ChoiceChip(
                    key: const ValueKey('temporada-auto'),
                    label: const Text('Según la fecha'),
                    selected: a.temporada == null,
                    onSelected: (_) => c.elegirTemporada(null),
                  ),
                  for (final t in Temporada.values)
                    ChoiceChip(
                      key: ValueKey('temporada-${t.name}'),
                      avatar: Icon(iconoTemporada(t), size: 18),
                      label: Text(t.nombre),
                      selected: a.temporada == t,
                      onSelected: (_) => c.elegirTemporada(t),
                    ),
                ]),
              const Divider(height: Medidas.espacioL * 2),
              SwitchListTile(
                key: const ValueKey('animaciones-fondo'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Animaciones del fondo'),
                subtitle: const Text('Si tu teléfono tiene activado "Quitar animaciones", la escena se queda quieta igual.'),
                value: a.animaciones,
                onChanged: c.activarAnimaciones,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('restablecer-microfono'),
                  onPressed: () => c.moverMicrofono(derecha: PosicionMicrofono.derechaInicial, altura: PosicionMicrofono.alturaInicial),
                  icon: const Icon(Icons.mic_none),
                  label: const Text('Devolver el micrófono a su lugar'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
