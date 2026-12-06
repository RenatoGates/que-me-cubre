import 'package:flutter/gestures.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'comun.dart';
import 'compras.dart';
import 'tema.dart';
import 'textos.dart';

/// Mi cuenta. Sin contadores: ni consultas, ni pólizas usadas de un total.
class PantallaCuenta extends StatelessWidget {
  const PantallaCuenta({super.key, required this.compras});
  final Compras compras;

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.of(context);
    final ancho = MediaQuery.sizeOf(context).width;
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: ancho > 900 ? 32 : 16, vertical: 16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Cabecera(etiqueta: 'Tu cuenta', titulo: 'Mi cuenta', destacado: 'Tu acceso, tu plan y tus datos.'),
                  const SizedBox(height: 16),
                  if (!e.cuentasDisponibles)
                    const Tarjeta(child: Aviso('Las cuentas todavía no están disponibles.'))
                  else if (!e.conCuenta)
                    const _Acceso()
                  else ...[
                    _Resumen(compras: compras),
                    const SizedBox(height: 16),
                    const _ZonaBorrado(),
                  ],
                  const SizedBox(height: 16),
                  _Privacidad(politica: e.politica, terminos: e.terminos),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Privacidad extends StatelessWidget {
  const _Privacidad({required this.politica, required this.terminos});
  final String politica;
  final String terminos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(Textos.privacidadCorta, style: TextStyle(color: Paleta.textoSecundario, fontSize: 13.5)),
      Wrap(
        spacing: 20,
        children: [
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
            onPressed: () => launchUrl(Uri.parse(politica), mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.privacy_tip_outlined),
            label: const Text('Política de privacidad'),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
            onPressed: () => launchUrl(Uri.parse(terminos), mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Términos y condiciones'),
          ),
        ],
      ),
    ],
  );
}

class _Casilla extends StatelessWidget {
  const _Casilla({required this.valor, required this.alCambiar, required this.politica});
  final bool valor;
  final ValueChanged<bool> alCambiar;
  final String politica;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Checkbox(
        value: valor,
        onChanged: (v) => alCambiar(v ?? false),
        semanticLabel: 'Acepto la política de privacidad y que se guarde el texto de mi póliza y mis consultas',
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Acepto la '),
                TextSpan(
                  text: 'política de privacidad',
                  style: const TextStyle(color: Paleta.accion, decoration: TextDecoration.underline, decorationColor: Paleta.accion),
                  recognizer: TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse(politica), mode: LaunchMode.externalApplication),
                ),
                const TextSpan(text: ' y que se guarde el texto de mi póliza y mis consultas, que pueden incluir datos de salud.'),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _Acceso extends StatefulWidget {
  const _Acceso();

  @override
  State<_Acceso> createState() => _AccesoState();
}

class _AccesoState extends State<_Acceso> {
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _crear = false;
  bool _acepto = false;
  bool _ocupado = false;
  bool _pideCasillaGoogle = false;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _hacer(Future<void> Function() accion) async {
    setState(() => _ocupado = true);
    try {
      await accion();
    } on GoogleSignInException catch (err) {
      if (err.code != GoogleSignInExceptionCode.canceled && mounted) mostrarError(context, ErrorApi('No pude entrar con Google.'));
    } catch (err) {
      if (mounted) mostrarError(context, err);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.of(context);
    if (_pideCasillaGoogle) {
      return Tarjeta(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Titulo('Crea tu cuenta con Google', icono: Icons.person_add_alt_1_rounded),
            const SizedBox(height: 12),
            _Casilla(valor: _acepto, alCambiar: (v) => setState(() => _acepto = v), politica: e.politica),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _ocupado
                  ? null
                  : () => _hacer(() async {
                      if (!_acepto) throw ErrorApi('Marca la casilla para crear tu cuenta.');
                      await e.entrarConGoogle(acepto: true);
                    }),
              child: const Text('Crear mi cuenta'),
            ),
            TextButton(
              onPressed: () => setState(() {
                _pideCasillaGoogle = false;
                e.cancelarGoogle();
              }),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      );
    }
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Guarda tu póliza para no subirla cada vez y vuelve a tus consultas.',
            style: TextStyle(color: Paleta.textoSecundario),
          ),
          const SizedBox(height: 16),
          if (e.config['google_server_client_id'] != null) ...[
            OutlinedButton.icon(
              onPressed: _ocupado
                  ? null
                  : () => _hacer(() async {
                      final listo = await e.entrarConGoogle();
                      if (!listo && mounted) setState(() => _pideCasillaGoogle = true);
                    }),
              icon: const LogoGoogle(),
              label: const Text('Continuar con Google'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                foregroundColor: Paleta.texto,
                backgroundColor: Paleta.superficie,
                side: const BorderSide(color: Paleta.googleBorde, width: 1.4),
                textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('o con tu correo', style: TextStyle(color: Paleta.textoSecundario)),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 14),
          ],
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Entrar')),
              ButtonSegment(value: true, label: Text('Crear cuenta')),
            ],
            selected: {_crear},
            onSelectionChanged: (s) => setState(() => _crear = s.first),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _correo,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Correo'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _clave,
            obscureText: true,
            autofillHints: [_crear ? AutofillHints.newPassword : AutofillHints.password],
            decoration: InputDecoration(labelText: _crear ? 'Contraseña (8 caracteres o más)' : 'Contraseña'),
          ),
          if (_crear) ...[
            const SizedBox(height: 8),
            _Casilla(valor: _acepto, alCambiar: (v) => setState(() => _acepto = v), politica: e.politica),
          ],
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: _ocupado
                ? null
                : () => _hacer(() async {
                    if (_crear) {
                      if (!_acepto) throw ErrorApi('Marca la casilla para crear tu cuenta.');
                      await e.registrar(_correo.text.trim(), _clave.text, true);
                    } else {
                      await e.entrar(_correo.text.trim(), _clave.text);
                    }
                  }),
            child: Text(_crear ? 'Crear mi cuenta' : 'Entrar'),
          ),
          if (!_crear) TextButton(onPressed: () => setState(() => _crear = true), child: const Text('¿Olvidaste tu contraseña?')),
        ],
      ),
    );
  }
}

class _Resumen extends StatefulWidget {
  const _Resumen({required this.compras});
  final Compras compras;

  @override
  State<_Resumen> createState() => _ResumenState();
}

class _ResumenState extends State<_Resumen> {
  bool _comprando = false;

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.of(context);
    final c = e.cuenta!;
    final ofrecer = !e.premium || c['volver_a_comprar'] == true;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Paleta.cianSuave,
                child: c['acceso'] == 'google' ? const LogoGoogle(tamano: 24) : const Icon(Icons.mail_outline_rounded, color: Paleta.accion),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${c['correo']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        e.premium
                            ? const Pildora('PREMIUM', fondo: Paleta.amarillo, color: Paleta.texto)
                            : const Text('Plan gratuito', style: TextStyle(color: Paleta.textoSecundario)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(tooltip: 'Cerrar sesión', icon: const Icon(Icons.logout_rounded), onPressed: () => e.salir()),
            ],
          ),
          if (ofrecer) ...[
            const Divider(height: 32),
            if (!e.premium) ...[
              for (final f in Textos.funcionesPremium)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const ExcludeSemantics(child: Icon(Icons.check_rounded, color: Paleta.cubierto)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(f)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],
            FilledButton.icon(
              onPressed: _comprando
                  ? null
                  : () async {
                      setState(() => _comprando = true);
                      try {
                        await widget.compras.comprar();
                      } catch (err) {
                        if (context.mounted) mostrarError(context, err);
                      } finally {
                        if (mounted) setState(() => _comprando = false);
                      }
                    },
              icon: const Icon(Icons.workspace_premium_rounded),
              label: const Text(Textos.botonPremium),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ZonaBorrado extends StatefulWidget {
  const _ZonaBorrado();

  @override
  State<_ZonaBorrado> createState() => _ZonaBorradoState();
}

class _ZonaBorradoState extends State<_ZonaBorrado> {
  final _clave = TextEditingController();
  bool _seguro = false;

  @override
  void dispose() {
    _clave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.of(context);
    final conClave = e.cuenta?['acceso'] != 'google';
    return Tarjeta(
      borde: Paleta.textoSecundario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Titulo('Borrar mi cuenta', icono: Icons.delete_forever_rounded),
          const SizedBox(height: 10),
          const Text('Se borra para siempre, al instante:', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          for (final (icono, texto) in [
            (Icons.alternate_email_rounded, 'Tu cuenta: tu correo y tu acceso.'),
            (Icons.bookmarks_rounded, 'Tus pólizas guardadas y todas sus consultas.'),
            (Icons.workspace_premium_rounded, 'Tu plan premium y las consultas pagadas que te queden.'),
            (Icons.phone_android_rounded, 'En este teléfono: tu historial y las copias de tus PDF.'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                ExcludeSemantics(child: Icon(icono, size: 18, color: Paleta.textoSecundario)),
                const SizedBox(width: 10),
                Expanded(child: Text(texto)),
              ]),
            ),
          const SizedBox(height: 4),
          const Text('Tus recibos de compra siguen en Google Play. Nosotros no guardamos ninguna copia.',
              style: TextStyle(color: Paleta.textoSecundario, fontSize: 13.5)),
          const SizedBox(height: 12),
          if (conClave)
            TextField(
              controller: _clave,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Tu contraseña'),
            ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _seguro,
            title: const Text('Entiendo que no se puede deshacer'),
            onChanged: (v) => setState(() => _seguro = v ?? false),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Paleta.texto),
            onPressed: () async {
              if (!_seguro || (conClave && _clave.text.isEmpty)) {
                return mostrarError(
                  context,
                  ErrorApi(conClave ? 'Escribe tu contraseña y marca la casilla.' : 'Marca la casilla para borrar todo.'),
                );
              }
              try {
                await e.borrarCuenta(_clave.text);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tu cuenta, tus pólizas, tus consultas y tu historial se borraron.')));
                }
              } catch (err) {
                if (context.mounted) mostrarError(context, err);
              }
            },
            child: const Text('Borrar mi cuenta'),
          ),
        ],
      ),
    );
  }
}
