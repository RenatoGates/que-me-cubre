import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quecubre/api.dart';
import 'package:quecubre/comun.dart';
import 'package:quecubre/compras.dart';
import 'package:quecubre/emergencia.dart';
import 'package:quecubre/estado.dart';
import 'package:quecubre/main.dart';
import 'package:quecubre/tema.dart';
import 'package:quecubre/textos.dart';

Future<void> montar(WidgetTester tester, Widget pantalla, {Size tamano = const Size(411, 890), double letra = 1}) async {
  tester.view.physicalSize = tamano * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: temaQueCubre(),
    builder: (context, hijo) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(letra)), child: hijo!),
    home: pantalla,
  ));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  test('los números son los del Perú, con Bomberos primero, y el 911 no está', () {
    expect(serviciosEmergencia.map((s) => (s.nombre, s.numero)),
        [('Bomberos', '116'), ('Ambulancia (SAMU)', '106'), ('Policía', '105')]);
  });

  testWidgets('dos toques: «Emergencia» y el servicio abren el teléfono con ese número', (tester) async {
    final marcados = <String>[];
    await montar(tester, Scaffold(floatingActionButton: BotonEmergencia(llamar: (n) async {
      marcados.add(n);
      return true;
    })));
    for (final s in serviciosEmergencia) {
      await tester.tap(find.text(Textos.emergencia));
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.nombre));
      await tester.pumpAndSettle();
      expect(find.textContaining('no hace llamadas'), findsNothing);
      await tester.tapAt(const Offset(200, 20)); // cierra la hoja
      await tester.pumpAndSettle();
    }
    expect(marcados, ['116', '106', '105']);
  });

  testWidgets('en un equipo que no llama, muestra el número para marcarlo desde otro', (tester) async {
    await montar(tester, Scaffold(body: HojaEmergencia(llamar: (_) async => false)));
    await tester.tap(find.text('Bomberos'));
    await tester.pumpAndSettle();
    expect(find.text('Este equipo no hace llamadas. Marca 116 desde un teléfono.'), findsOneWidget);
  });

  testWidgets('abrirTelefono usa tel:, y no lo abre en un equipo sin línea', (tester) async {
    final urls = <String>[];
    bool? linea; // null: el equipo no contesta
    var falla = false;
    final mensajero = tester.binding.defaultBinaryMessenger;
    const telefono = MethodChannel('quecubre/telefono');
    const enlaces = MethodChannel('plugins.flutter.io/url_launcher');
    mensajero.setMockMethodCallHandler(telefono, (l) async => linea ?? (throw PlatformException(code: 'nada')));
    mensajero.setMockMethodCallHandler(enlaces, (l) async {
      urls.add('${(l.arguments as Map)['url']}');
      if (falla) throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
      return true;
    });
    addTearDown(() {
      mensajero.setMockMethodCallHandler(telefono, null);
      mensajero.setMockMethodCallHandler(enlaces, null);
    });
    expect(await abrirTelefono('116'), isTrue, reason: 'sin respuesta, se intenta igual');
    linea = true;
    expect(await abrirTelefono('106'), isTrue);
    expect(urls, ['tel:116', 'tel:106']);
    linea = false;
    expect(await abrirTelefono('116'), isFalse);
    expect(urls, hasLength(2), reason: 'en una tableta sin línea no abre otra app');
    linea = true;
    falla = true;
    expect(await abrirTelefono('116'), isFalse);
  });

  testWidgets('en la barra de todas las pestañas, sin cambiar de pestaña ni llamar al servidor', (tester) async {
    final pedidos = <String>[];
    final e = Estado()
      ..api = Api('prueba-emergencia', cliente: MockClient((p) async {
        pedidos.add(p.url.path);
        return http.Response('[]', 200, headers: {'content-type': 'application/json'});
      }))
      ..config = {'cuentas_disponibles': true};
    await montar(tester, EstadoScope(estado: e, child: Principal(compras: Compras(e))), tamano: const Size(800, 1280));
    final barra = find.byType(NavigationBar);
    for (final (i, nombre) in ['Tu póliza', 'Historial', 'Cerca de ti', 'Mi cuenta'].indexed) {
      await tester.tap(find.descendant(of: barra, matching: find.text(nombre)));
      await tester.pumpAndSettle();
      expect(e.pestana, i, reason: '«$nombre» abre su pestaña');
      pedidos.clear();
      await tester.tap(find.descendant(of: barra, matching: find.text(Textos.emergencia)));
      await tester.pumpAndSettle();
      expect(find.text('116'), findsOneWidget);
      expect(e.pestana, i, reason: 'la emergencia no cambia de pestaña');
      expect(pedidos, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(400, 20));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('sale también si la app debe actualizarse', (tester) async {
    await montar(tester, const PantallaActualizar());
    expect(find.text(Textos.emergencia).hitTestable(), findsOneWidget);
  });

  test('el flotante está en carga, sin conexión y actualizar', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect('floatingActionButton: const BotonEmergencia()'.allMatches(main), hasLength(3));
  });

  testWidgets('las etiquetas de la barra entran en una línea, también con letra grande', (tester) async {
    // Con la letra de verdad: la de los tests es mucho más ancha.
    final fuentes = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      final roboto = FontLoader('Roboto');
      for (final peso in ['regular', 'medium', 'bold']) {
        roboto.addFont(File('$fuentes/roboto-$peso.ttf').readAsBytes().then((b) => ByteData.sublistView(b)));
      }
      await roboto.load();
    });
    final e = Estado()
      ..api = Api('prueba-barra', cliente: MockClient((_) async => http.Response('[]', 200)))
      ..config = {'cuentas_disponibles': true};
    for (final ancho in [320.0, 360.0, 411.0]) {
      for (final letra in [1.0, 1.3, 2.0]) {
        await montar(tester, EstadoScope(estado: e, child: Principal(compras: Compras(e))), tamano: Size(ancho, 800), letra: letra);
        await tester.pumpAndSettle();
        for (final nombre in ['Tu póliza', 'Historial', Textos.emergencia, 'Cerca de ti', 'Mi cuenta']) {
          final parrafo = tester.renderObject<RenderParagraph>(
              find.descendant(of: find.byType(NavigationBar), matching: find.text(nombre)));
          final lineas = parrafo
              .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: nombre.length))
              .map((caja) => caja.top.round())
              .toSet();
          expect(lineas, hasLength(1), reason: '«$nombre» a $ancho de ancho y letra x$letra');
        }
      }
    }
  });

  for (final (nombre, tamano, letra) in [
    ('teléfono', const Size(411, 890), 1.0),
    ('teléfono chico con letra al doble', const Size(320, 568), 2.0),
    ('teléfono echado', const Size(890, 411), 1.0),
    ('tableta', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('accesible y sin desbordes: $nombre', (tester) async {
      final semantica = tester.ensureSemantics();
      await montar(tester, const Scaffold(floatingActionButton: BotonEmergencia()), tamano: tamano, letra: letra);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(RegExp(r'Llamar a Bomberos, 1 1 6\.')), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantica.dispose();
    });
  }

  test('no pide permiso para llamar', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync().contains('CALL_PHONE'), isFalse);
  });
}
