import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'tema.dart';
import 'textos.dart';

/// Un servicio de emergencias del Perú y su número.
class ServicioEmergencia {
  const ServicioEmergencia(this.nombre, this.numero, this.para, this.icono);
  final String nombre;
  final String numero;
  final String para;
  final IconData icono;
}

/// Bomberos va primero: el 116 atiende todo el día en todo el país; el SAMU no llega a todas las
/// regiones. El 911 no está porque en 2026 sigue en pruebas en unos distritos de Lima.
const serviciosEmergencia = [
  ServicioEmergencia('Bomberos', '116', 'Incendios, accidentes y rescates', Icons.local_fire_department_rounded),
  ServicioEmergencia('Ambulancia (SAMU)', '106', 'Emergencias médicas', Icons.emergency_rounded),
  ServicioEmergencia('Policía', '105', 'Robos y violencia', Icons.local_police_rounded),
];

const _telefono = MethodChannel('quecubre/telefono');

/// Abre el teléfono con el número puesto. Android no deja que una app llame sola a un número de
/// emergencia (ACTION_CALL los rechaza), así que la persona toca el botón verde. No pide permisos,
/// no usa internet y no deja registro. Devuelve false si el equipo no tiene línea: una tableta sin
/// ella puede abrir `tel:` con una app que no llega a emergencias.
Future<bool> abrirTelefono(String numero) async {
  try {
    if (await _telefono.invokeMethod<bool>('tieneLinea') == false) return false;
  } catch (_) {
    // Sin respuesta, se intenta igual: es peor no abrir el teléfono en un equipo que sí llama.
  }
  try {
    return await launchUrl(Uri(scheme: 'tel', path: numero), mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// La hoja para elegir a quién llamar.
Future<void> elegirAQuienLlamar(BuildContext context, {Future<bool> Function(String numero) llamar = abrirTelefono}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Paleta.superficie,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => HojaEmergencia(llamar: llamar),
    );

/// «Emergencia» en la barra de abajo: siempre a la vista y sin tapar nada. No es una pestaña, abre
/// la hoja. En amarillo, porque el rojo está reservado para «no cubre».
class DestinoEmergencia extends StatelessWidget {
  const DestinoEmergencia({super.key});

  @override
  Widget build(BuildContext context) => NavigationDestination(
        tooltip: '',
        label: Textos.emergencia,
        icon: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(color: Paleta.amarillo, borderRadius: BorderRadius.circular(99)),
          child: const Icon(Icons.phone_in_talk_rounded, color: Paleta.texto),
        ),
      );
}

/// El botón flotante, para las pantallas sin barra: mientras carga, sin conexión o por actualizar.
class BotonEmergencia extends StatelessWidget {
  const BotonEmergencia({super.key, this.llamar = abrirTelefono});
  final Future<bool> Function(String numero) llamar;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: Paleta.amarillo,
        foregroundColor: Paleta.texto,
        icon: const Icon(Icons.phone_in_talk_rounded),
        label: const Text(Textos.emergencia, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        onPressed: () => elegirAQuienLlamar(context, llamar: llamar),
      );
}

class HojaEmergencia extends StatefulWidget {
  const HojaEmergencia({super.key, this.llamar = abrirTelefono});
  final Future<bool> Function(String numero) llamar;

  @override
  State<HojaEmergencia> createState() => _HojaEmergenciaState();
}

class _HojaEmergenciaState extends State<HojaEmergencia> {
  String? _sinTelefono; // el número que no se pudo abrir en este equipo

  Future<void> _llamar(ServicioEmergencia s) async {
    final abierto = await widget.llamar(s.numero);
    if (mounted) setState(() => _sinTelefono = abierto ? null : s.numero);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(Textos.aQuienLlamar, style: Theme.of(context).textTheme.titleLarge)),
          const SizedBox(height: 14),
          for (final s in serviciosEmergencia) ...[
            _FilaServicio(s, alTocar: () => _llamar(s)),
            const SizedBox(height: 12),
          ],
          if (_sinTelefono != null)
            Semantics(
              liveRegion: true,
              child: Text(Textos.equipoSinLlamadas(_sinTelefono!),
                  style: const TextStyle(color: Paleta.parcial, fontSize: 16, fontWeight: FontWeight.w700)),
            )
          else
            const Text(Textos.diDondeEstas, style: TextStyle(color: Paleta.textoSecundario, fontSize: 15)),
        ]),
      );
}

class _FilaServicio extends StatelessWidget {
  const _FilaServicio(this.servicio, {required this.alTocar});
  final ServicioEmergencia servicio;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        // El número cifra por cifra: TalkBack leería «ciento dieciséis».
        label: 'Llamar a ${servicio.nombre}, ${servicio.numero.split('').join(' ')}. ${servicio.para}',
        excludeSemantics: true,
        onTap: alTocar,
        child: Material(
          color: Paleta.accion,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: alTocar,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(children: [
                Icon(servicio.icono, color: Paleta.sobreAccion, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(servicio.nombre, style: const TextStyle(color: Paleta.sobreAccion, fontSize: 18, fontWeight: FontWeight.w800)),
                    Text(servicio.para, style: const TextStyle(color: Paleta.sobreAccion, fontSize: 14)),
                  ]),
                ),
                const SizedBox(width: 10),
                Text(servicio.numero, style: const TextStyle(color: Paleta.sobreAccion, fontSize: 28, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
        ),
      );
}
