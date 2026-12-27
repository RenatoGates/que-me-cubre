import 'package:material_ui/material_ui.dart';

import 'comun.dart';
import 'estado.dart';
import 'resultado.dart';
import 'tema.dart';
import 'textos.dart';

/// Tus pólizas guardadas, en «Tu póliza»: se elige una con un toque. Sin cuenta, bloqueada.
class TarjetaGuardadas extends StatelessWidget {
  const TarjetaGuardadas({super.key, required this.alElegir});
  final ValueChanged<PolizaActual> alElegir;

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.of(context);
    return Tarjeta(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Titulo('Tus pólizas guardadas', icono: Icons.bookmarks_rounded),
        const SizedBox(height: 12),
        if (!e.conCuenta)
          Bloqueada(cuentaGratis: true, texto: 'Crea una cuenta gratis para guardar tu póliza', alTocar: () => e.irA(Estado.pestanaCuenta))
        else if (e.guardadas.isEmpty)
          const Text('Ninguna todavía. Sube tu PDF y toca «Guardar en mi cuenta».', style: TextStyle(color: Paleta.textoSecundario))
        else
          for (final g in e.guardadas)
            _FilaGuardada(g, elegida: e.poliza?.id == '${g['poliza_id']}', alElegir: () => alElegir(polizaGuardada(g))),
      ]),
    );
  }
}

class _FilaGuardada extends StatelessWidget {
  const _FilaGuardada(this.g, {required this.elegida, required this.alElegir});
  final Mapa g;
  final bool elegida;
  final VoidCallback alElegir;

  Future<void> _borrar(BuildContext context) async {
    final e = EstadoScope.of(context);
    final si = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Borrar esta póliza?'),
        content: Text('Se borran de tu cuenta «${g['nombre']}» y todas sus consultas. No se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Conservarla')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: Paleta.texto), onPressed: () => Navigator.pop(c, true),
              child: const Text('Sí, borrarla')),
        ],
      ),
    );
    if (si != true) return;
    try {
      await e.api.delete('/polizas/${g['poliza_id']}');
      await e.olvidarPdfLocal('${g['poliza_id']}');
      if (e.poliza?.id == g['poliza_id']) e.elegir(null);
      await e.refrescarCuenta();
    } catch (err) {
      if (context.mounted) mostrarError(context, err);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: elegida ? Paleta.cianSuave : Paleta.fondo,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: alElegir,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: elegida ? Paleta.accion : Paleta.borde, width: elegida ? 1.6 : 1)),
              child: Row(children: [
                ExcludeSemantics(child: Icon(elegida ? Icons.check_circle_rounded : Icons.bookmark_rounded, color: Paleta.accion)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${g['nombre']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    g['borrado_automatico'] == null
                        ? const Pildora('No se borra sola', icono: Icons.all_inclusive_rounded)
                        : InsigniaBorrado('${g['borrado_automatico']}'),
                  ]),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Opciones de esta póliza',
                  icon: const Icon(Icons.more_vert_rounded, color: Paleta.textoSecundario),
                  onSelected: (_) => _borrar(context),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'borrar', child: ListTile(leading: Icon(Icons.delete_outline_rounded), title: Text('Borrar esta póliza'))),
                  ],
                ),
              ]),
            ),
          ),
        ),
      );
}

/// ¿Pagas doble?: coberturas que se repiten entre tus pólizas guardadas. Premium; si no, bloqueada.
/// Los tres pasos se ven siempre, para que se entienda antes de pagar o de guardar.
class PagasDoble extends StatefulWidget {
  const PagasDoble({super.key});

  @override
  State<PagasDoble> createState() => _PagasDobleState();
}

class _PagasDobleState extends State<PagasDoble> {
  Set<String>? _elegidas; // null: todavía no tocó nada, van todas las guardadas
  bool _cargando = false;
  Mapa? _r;

  Future<void> _comparar(Estado e, List<String> ids) async {
    setState(() {
      _cargando = true;
      _r = null;
    });
    try {
      final r = await e.api.post('/superposiciones', {'poliza_ids': ids});
      if (mounted) setState(() => _r = Map<String, dynamic>.from(r as Map));
    } catch (err) {
      if (mounted) mostrarError(context, err);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.of(context);
    final permitido = (e.cuenta?['funciones'] as Map?)?['superposiciones'] == true;
    final guardadas = e.guardadas;
    final todas = {for (final g in guardadas) '${g['poliza_id']}'};
    final elegidas = (_elegidas ?? todas).intersection(todas);
    return Tarjeta(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Titulo('¿Pagas doble?', icono: Icons.compare_arrows_rounded),
        const SizedBox(height: 6),
        const Text('Coberturas que se repiten entre tus pólizas: la de tu tarjeta, la que compraste, la del trabajo.',
            style: TextStyle(color: Paleta.textoSecundario)),
        const SizedBox(height: 12),
        _Pasos(guardadas: guardadas.length, elegidas: elegidas.length, permitido: permitido),
        const SizedBox(height: 12),
        if (!permitido)
          Bloqueada(texto: '${Textos.botonPremium} para comparar tus pólizas', alTocar: () => e.irA(Estado.pestanaCuenta))
        else if (guardadas.length < 2)
          Pildora(guardadas.isEmpty ? 'Guarda 2 pólizas para comparar' : 'Guarda 1 póliza más para comparar',
              icono: Icons.bookmark_add_rounded)
        else ...[
          for (final g in guardadas)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: elegidas.contains('${g['poliza_id']}'),
              title: Text('${g['nombre']}'),
              onChanged: (v) => setState(() {
                final nuevas = {...elegidas};
                v == true ? nuevas.add('${g['poliza_id']}') : nuevas.remove('${g['poliza_id']}');
                _elegidas = nuevas;
              }),
            ),
          const SizedBox(height: 4),
          FilledButton.icon(
            onPressed: elegidas.length < 2 || _cargando ? null : () => _comparar(e, elegidas.toList()),
            icon: const Icon(Icons.compare_arrows_rounded),
            label: Text(elegidas.length < 2 ? 'Elige al menos 2' : 'Comparar ${elegidas.length} pólizas'),
          ),
          if (_cargando) const Cargando('Leyendo las coberturas de cada póliza y comparándolas…'),
          if (_r != null) ...[
            const SizedBox(height: 12),
            ..._resultado(_r!),
          ],
        ],
      ]),
    );
  }

  List<Widget> _resultado(Mapa r) {
    final pares = lista(r['pares']);
    if (r['modo'] != 'superposicion') return [Aviso('${r['aviso']}')];
    return [
      Pildora(pares.isEmpty ? 'No se repite ninguna cobertura' : '${pares.length} ${pares.length == 1 ? 'cobertura se repite' : 'coberturas se repiten'}',
          icono: pares.isEmpty ? Icons.check_circle_rounded : Icons.content_copy_rounded,
          fondo: pares.isEmpty ? Paleta.cianSuave : Paleta.rosaSuave, color: pares.isEmpty ? Paleta.accion : Paleta.parcial),
      const SizedBox(height: 10),
      for (final p in pares) _Par(p),
      const SizedBox(height: 4),
      Aviso('${r['aviso']}'),
      const SizedBox(height: 12),
      const DescargoRespuesta(),
    ];
  }
}

/// Los tres pasos, con el que falta resaltado: guarda, elige, compara.
class _Pasos extends StatelessWidget {
  const _Pasos({required this.guardadas, required this.elegidas, required this.permitido});
  final int guardadas;
  final int elegidas;
  final bool permitido;

  @override
  Widget build(BuildContext context) {
    final hechos = [guardadas >= 2, permitido && guardadas >= 2 && elegidas >= 2];
    Widget paso(int n, String texto, bool hecho) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: hecho ? Paleta.cubierto : Paleta.accion, shape: BoxShape.circle),
            child: hecho
                ? const Icon(Icons.check_rounded, size: 16, color: Paleta.superficie)
                : Text('$n', style: const TextStyle(color: Paleta.superficie, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]);
    final cuenta = guardadas >= 2 ? '$guardadas guardadas' : '$guardadas de 2';
    return Semantics(
      label: 'Cómo se usa: 1, guarda tus pólizas ($cuenta). 2, elige dos o más. 3, toca Comparar.',
      excludeSemantics: true,
      child: Wrap(spacing: 14, runSpacing: 8, children: [
        paso(1, 'Guarda tus pólizas ($cuenta)', hechos[0]),
        paso(2, 'Elige dos o más', hechos[1]),
        paso(3, 'Compara', false),
      ]),
    );
  }
}

/// Un par de coberturas que se repiten: de qué póliza es cada una, su límite y por qué se parecen.
class _Par extends StatelessWidget {
  const _Par(this.p);
  final Mapa p;

  @override
  Widget build(BuildContext context) {
    Widget lado(Mapa x) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.description_rounded, size: 18, color: Paleta.accion)),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '${x['poliza']}: ', style: const TextStyle(color: Paleta.textoSecundario)),
                TextSpan(text: '${x['cobertura']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                if (x['limite'] != null) TextSpan(text: ' · ${hastaDe(x['limite'].toString())}', style: const TextStyle(color: Paleta.textoSecundario)),
              ])),
            ),
          ]),
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Paleta.fondo, borderRadius: BorderRadius.circular(14), border: Border.all(color: Paleta.borde)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        lado(Map<String, dynamic>.from(p['a'] as Map)),
        lado(Map<String, dynamic>.from(p['b'] as Map)),
        Text('${p['por_que']}', style: const TextStyle(color: Paleta.textoSecundario)),
      ]),
    );
  }
}


/// «hasta USD 500», sin repetir «hasta» si el límite ya lo trae («Hasta el número de eventos…»).
String hastaDe(String limite) =>
    limite.toLowerCase().startsWith('hasta') ? limite[0].toLowerCase() + limite.substring(1) : 'hasta $limite';
