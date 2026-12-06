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
          Bloqueada(texto: 'Crea una cuenta gratis para guardar tu póliza', alTocar: () => e.irA(Estado.pestanaCuenta))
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
class PagasDoble extends StatefulWidget {
  const PagasDoble({super.key});

  @override
  State<PagasDoble> createState() => _PagasDobleState();
}

class _PagasDobleState extends State<PagasDoble> {
  final Set<String> _elegidas = {};
  bool _cargando = false;
  Mapa? _r;

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.of(context);
    final permitido = (e.cuenta?['funciones'] as Map?)?['superposiciones'] == true;
    return Tarjeta(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Titulo('¿Pagas doble?', icono: Icons.compare_arrows_rounded),
        const SizedBox(height: 6),
        const Text('Coberturas que se repiten entre tus pólizas.', style: TextStyle(color: Paleta.textoSecundario)),
        const SizedBox(height: 12),
        if (!permitido)
          Bloqueada(texto: '${Textos.botonPremium} para comparar tus pólizas', alTocar: () => e.irA(Estado.pestanaCuenta))
        else if (e.guardadas.length < 2)
          const Text('Guarda al menos dos pólizas para compararlas.', style: TextStyle(color: Paleta.textoSecundario))
        else ...[
          for (final g in e.guardadas)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _elegidas.contains(g['poliza_id']),
              title: Text('${g['nombre']}'),
              onChanged: (v) => setState(() => v == true ? _elegidas.add('${g['poliza_id']}') : _elegidas.remove(g['poliza_id'])),
            ),
          FilledButton.icon(
            onPressed: _elegidas.length < 2 || _cargando
                ? null
                : () async {
                    setState(() => _cargando = true);
                    try {
                      final r = await e.api.post('/superposiciones', {'poliza_ids': _elegidas.toList()});
                      setState(() => _r = Map<String, dynamic>.from(r as Map));
                    } catch (err) {
                      if (context.mounted) mostrarError(context, err);
                    } finally {
                      if (mounted) setState(() => _cargando = false);
                    }
                  },
            icon: const Icon(Icons.compare_arrows_rounded),
            label: const Text('Comparar'),
          ),
          if (_cargando) const Cargando('Comparando tus pólizas…'),
          if (_r != null) ...[
            const SizedBox(height: 12),
            Aviso('${_r!['aviso']}'),
            Lista('Coincidencias', [
              for (final p in (_r!['pares'] as List))
                '${p['a']['poliza']}: ${p['a']['cobertura']} y ${p['b']['poliza']}: ${p['b']['cobertura']}. ${p['por_que']}',
            ]),
            const SizedBox(height: 12),
            const DescargoRespuesta(),
          ],
        ],
      ]),
    );
  }
}
