import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'estado.dart';
import 'tema.dart';
import 'textos.dart';

class EstadoScope extends InheritedNotifier<Estado> {
  const EstadoScope({super.key, required Estado estado, required super.child}) : super(notifier: estado);

  static Estado of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EstadoScope>()!.notifier!;
}

class Tarjeta extends StatelessWidget {
  const Tarjeta({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.color, this.borde});
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borde;

  @override
  Widget build(BuildContext context) => Card(
        semanticContainer: false, // cada texto se recorre por separado con TalkBack
        color: color,
        shape: borde == null
            ? null
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: borde!, width: 1.4)),
        child: Padding(padding: padding, child: child),
      );
}

/// El encabezado de cada pestaña: banda azul marino en degradé, una píldora con la sección, el
/// título en blanco y una línea en cian. A la derecha, el logo en su recuadro blanco.
class Cabecera extends StatelessWidget {
  const Cabecera({super.key, required this.etiqueta, required this.titulo, this.subtitulo, this.destacado, this.conLogo = false});
  final String etiqueta;
  final String titulo;
  final String? subtitulo;
  final String? destacado; // la parte del subtítulo que va en cian
  final bool conLogo;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 18, 18, 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(colors: [Paleta.marino, Paleta.accion], begin: Alignment.centerLeft, end: Alignment.centerRight),
          boxShadow: const [BoxShadow(color: Paleta.sombra, blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: Paleta.accion, borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: Paleta.cian, width: 1.2)),
                child: Text(etiqueta.toUpperCase(),
                    style: const TextStyle(color: Paleta.sobreAccion, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
              ),
              const SizedBox(height: 10),
              Semantics(header: true, child: Text(titulo,
                  style: const TextStyle(color: Paleta.sobreAccion, fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.15))),
              if (subtitulo != null || destacado != null) ...[
                const SizedBox(height: 6),
                Text.rich(TextSpan(children: [
                  if (subtitulo != null) TextSpan(text: subtitulo, style: const TextStyle(color: Paleta.sobreAccion)),
                  if (destacado != null) TextSpan(text: '${subtitulo != null ? ' ' : ''}$destacado',
                      style: const TextStyle(color: Paleta.cian, fontWeight: FontWeight.w700)),
                ]), style: const TextStyle(fontSize: 14.5, height: 1.4)),
              ],
            ]),
          ),
          if (conLogo) ...[
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: Paleta.superficie, borderRadius: BorderRadius.circular(14)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset('assets/icono_512.png', width: 52, height: 52, semanticLabel: 'Logo de ¿Qué Cubre?'),
              ),
            ),
          ],
        ]),
      );
}

/// Una píldora redondeada con fondo suave, como las del tablero de referencia.
class Pildora extends StatelessWidget {
  const Pildora(this.texto, {super.key, this.fondo = Paleta.cianSuave, this.color = Paleta.accion, this.icono});
  final String texto;
  final Color fondo;
  final Color color;
  final IconData? icono;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icono != null) ...[ExcludeSemantics(child: Icon(icono, size: 14, color: color)), const SizedBox(width: 4)],
          Text(texto, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ]),
      );
}

/// La «G» de Google, dibujada con sus cuatro colores.
class LogoGoogle extends StatelessWidget {
  const LogoGoogle({super.key, this.tamano = 22});
  final double tamano;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(size: Size.square(tamano), painter: _PintorG()));
}

class _PintorG extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grosor = size.width * 0.2;
    final rect = Rect.fromLTWH(grosor / 2, grosor / 2, size.width - grosor, size.height - grosor);
    Paint trazo(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    const g = 3.14159265 / 180;
    canvas.drawArc(rect, -40 * g, 85 * g, false, trazo(Paleta.googleAzul)); // derecha
    canvas.drawArc(rect, 45 * g, 90 * g, false, trazo(Paleta.googleVerde)); // abajo
    canvas.drawArc(rect, 135 * g, 75 * g, false, trazo(Paleta.googleAmarillo)); // izquierda
    canvas.drawArc(rect, 210 * g, 110 * g, false, trazo(Paleta.googleRojo)); // arriba
    canvas.drawRect(Rect.fromLTWH(size.width / 2, size.height / 2 - grosor / 2, size.width / 2, grosor), Paint()..color = Paleta.googleAzul);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Titulo extends StatelessWidget {
  const Titulo(this.texto, {super.key, this.icono});
  final String texto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Row(children: [
          if (icono != null) ...[
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: Paleta.cianSuave, borderRadius: BorderRadius.circular(10)),
                child: Icon(icono, color: Paleta.accion, size: 20),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(texto, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Paleta.texto, fontWeight: FontWeight.w800))),
        ]),
      );
}

/// El veredicto: color, ícono y texto. Nunca solo color.
class Veredicto {
  const Veredicto(this.color, this.icono);
  final Color color;
  final IconData icono;

  static Veredicto de(String? cubre) => switch (cubre) {
        'si' => const Veredicto(Paleta.cubierto, Icons.check_circle),
        'con_limites' => const Veredicto(Paleta.parcial, Icons.rule),
        'no' => const Veredicto(Paleta.noCubierto, Icons.cancel),
        _ => const Veredicto(Paleta.textoSecundario, Icons.help_outline),
      };
}

class InsigniaVeredicto extends StatelessWidget {
  const InsigniaVeredicto({super.key, required this.cubre, required this.etiqueta});
  final String? cubre;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final v = Veredicto.de(cubre);
    return Semantics(
      label: 'Veredicto: $etiqueta',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Paleta.fondo,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: v.color, width: 2),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(v.icono, color: v.color, size: 28),
          const SizedBox(width: 10),
          Flexible(child: Text(etiqueta, style: TextStyle(color: v.color, fontSize: 21, fontWeight: FontWeight.w800))),
        ]),
      ),
    );
  }
}

/// Junto a cada respuesta, visible y en letra normal.
class DescargoRespuesta extends StatelessWidget {
  const DescargoRespuesta({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Paleta.fondo,
          borderRadius: BorderRadius.circular(14),
          border: const Border(left: BorderSide(color: Paleta.parcial, width: 4)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const ExcludeSemantics(child: Icon(Icons.gavel_rounded, color: Paleta.parcial, size: 22)),
          const SizedBox(width: 10),
          Expanded(child: Text(Textos.descargoRespuesta, style: Theme.of(context).textTheme.bodyMedium)),
        ]),
      );
}

class InsigniaBorrado extends StatelessWidget {
  const InsigniaBorrado(this.fecha, {super.key});
  final String fecha;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Se borra el $fecha',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: Paleta.superficie, borderRadius: BorderRadius.circular(99), border: Border.all(color: Paleta.parcial)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.schedule, size: 14, color: Paleta.parcial),
            const SizedBox(width: 4),
            Text('se borra el $fecha', style: const TextStyle(color: Paleta.parcial, fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}

/// Una función premium bloqueada: se muestra, no se oculta.
/// Una fila que lleva a Mi cuenta. Con candado amarillo, lo premium; con [cuentaGratis], lo
/// que solo pide crear una cuenta (gratis): otro ícono, para que no se confunda con pagar.
class Bloqueada extends StatelessWidget {
  const Bloqueada({super.key, required this.texto, this.alTocar, this.cuentaGratis = false});
  final String texto;
  final VoidCallback? alTocar;
  final bool cuentaGratis;

  @override
  Widget build(BuildContext context) => Semantics(
        button: alTocar != null,
        label: cuentaGratis ? 'Necesita una cuenta gratis. $texto' : 'Función premium bloqueada. $texto',
        excludeSemantics: true,
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Paleta.cianSuave, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: cuentaGratis ? Paleta.accion : Paleta.marino, borderRadius: BorderRadius.circular(10)),
                child: cuentaGratis
                    ? const Icon(Icons.person_add_alt_1_rounded, color: Paleta.superficie, size: 18)
                    : const Icon(Icons.lock_rounded, color: Paleta.amarillo, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(texto, style: const TextStyle(color: Paleta.texto, fontWeight: FontWeight.w600))),
              if (alTocar != null) const Icon(Icons.chevron_right, color: Paleta.accion),
            ]),
          ),
        ),
      );
}

class Cargando extends StatelessWidget {
  const Cargando(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        label: texto,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(children: [
            const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: Paleta.accion)),
            const SizedBox(width: 14),
            Expanded(child: Text(texto, style: const TextStyle(color: Paleta.textoSecundario))),
          ]),
        ),
      );
}

class Aviso extends StatelessWidget {
  const Aviso(this.texto, {super.key, this.icono = Icons.info_outline, this.color = Paleta.accion});
  final String texto;
  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Paleta.fondo, borderRadius: BorderRadius.circular(14), border: Border.all(color: color)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExcludeSemantics(child: Icon(icono, color: color)),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
        ]),
      );
}

void mostrarError(BuildContext context, Object e) {
  final texto = e is ErrorApi ? e.mensaje : 'Algo falló. Vuelve a intentar.';
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}
