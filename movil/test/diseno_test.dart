import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quecubre/api.dart';
import 'package:quecubre/comun.dart';
import 'package:quecubre/estado.dart';
import 'package:quecubre/pantalla_historial.dart';
import 'package:quecubre/pantalla_mapa.dart';
import 'package:quecubre/pantalla_poliza.dart';
import 'package:quecubre/polizas_guardadas.dart';
import 'package:quecubre/resultado.dart';
import 'package:quecubre/tema.dart';
import 'package:quecubre/textos.dart';

Map<String, dynamic> leer(String id) => jsonDecode(File('../pruebas/salidas/$id.json').readAsStringSync()) as Map<String, dynamic>;

/// Un backend falso para las pantallas que piden datos al abrirse (el mapa).
Api apiFalsa() => Api('prueba-diseno', cliente: MockClient((pedido) async {
      final cuerpo = switch (pedido.url.path) {
        '/v1/mapa/departamentos' => [
            {'id': 'LIMA', 'nombre': 'Lima'},
            {'id': 'SAN MARTIN', 'nombre': 'San Martín'},
          ],
        '/v1/mapa/distritos-todos' => [
            {'departamento': 'SAN MARTIN', 'provincia': 'SAN MARTIN', 'distrito': 'TARAPOTO', 'nombre': 'Tarapoto',
             'nombre_provincia': 'San Martín', 'nombre_departamento': 'San Martín'},
          ],
        _ => <String, dynamic>{},
      };
      return http.Response.bytes(utf8.encode(jsonEncode(cuerpo)), 200, headers: {'content-type': 'application/json'});
    }));

Estado estado() => Estado()
  ..api = apiFalsa()
  ..config = {'cuentas_disponibles': true}
  ..ejemplos = [
    {'poliza_id': 'chubb_viajes_jetsmart', 'aseguradora': 'Chubb Seguros Perú', 'producto': 'Seguro de Viajes JetSmart', 'ejemplos': <String>[]},
  ];

/// Tamaños en puntos de la tableta de prueba (Galaxy Tab S7 FE: 2560×1600 px a densidad 2).
Future<void> montar(WidgetTester tester, Widget pantalla, Estado e, {Size tamano = const Size(1280, 800)}) async {
  tester.view.physicalSize = tamano * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(EstadoScope(estado: e, child: MaterialApp(theme: temaQueCubre(), home: Scaffold(body: pantalla))));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('la respuesta: veredicto y por qué a la vista; detalle y citas plegados', (tester) async {
    final r = leer('P01');
    await montar(tester, SingleChildScrollView(child: VistaRespuesta(r, null)), estado(), tamano: const Size(800, 1280));
    expect(find.bySemanticsLabel('Veredicto: ${r['etiqueta_veredicto']}'), findsOneWidget);
    expect(find.text('${r['razonamiento']}'), findsOneWidget);
    expect(find.text('Ver el detalle y las citas'), findsOneWidget);
    final cita = '${(r['citas'] as List).first['texto_literal']}';
    expect(find.text(cita), findsNothing, reason: 'las citas van plegadas');
    await tester.tap(find.text('Ver el detalle y las citas'));
    await tester.pumpAndSettle();
    expect(find.text(cita), findsOneWidget);
  });

  testWidgets('«con límites» siempre nombra el límite y su cita', (tester) async {
    final r = {
      ...leer('P01'),
      'cubre': 'con_limites',
      'etiqueta_veredicto': 'Cubre con límites',
      'limite': {'descripcion': 'hasta USD 30 000 por gastos médicos', 'cita': 1},
    };
    await montar(tester, SingleChildScrollView(child: VistaRespuesta(r, null)), estado());
    expect(find.text('Límite: hasta USD 30 000 por gastos médicos (cita 1)'), findsOneWidget);
  });

  testWidgets('si la cifra del tope está en otro documento, dice dónde buscarla', (tester) async {
    const aviso = 'El tope existe, pero la cifra está en tus Condiciones Particulares. '
        'Búscala ahí, o súbelas junto con esta póliza y te digo el monto.';
    final r = {
      ...leer('P01'),
      'cubre': 'con_limites',
      'etiqueta_veredicto': 'Cubre con límites',
      'limite': {
        'descripcion': 'hasta el tope que indiquen las Condiciones Particulares',
        'cita': 1,
        'cifra_en_otro_documento': {'documento': 'Condiciones Particulares', 'aviso': aviso},
      },
    };
    await montar(tester, SingleChildScrollView(child: VistaRespuesta(r, null)), estado());
    expect(find.text(aviso), findsOneWidget);
  });

  for (final (nombre, tamano) in [('vertical', const Size(800, 1280)), ('horizontal', const Size(1280, 800))]) {
    testWidgets('inicio en tableta $nombre: sin desbordes, sin «prueba con un ejemplo», descargo al final', (tester) async {
      final e = estado()..poliza = PolizaActual(id: 'chubb_viajes_jetsmart', nombre: 'Chubb', tipo: 'ejemplo');
      await montar(tester, const PantallaPoliza(), e, tamano: tamano);
      expect(tester.takeException(), isNull);
      expect(find.textContaining(RegExp('prueba con un ejemplo', caseSensitive: false)), findsNothing);
      // El ejemplo de pregunta se ve sin tocar el campo (antes quedaba tapado por la etiqueta).
      expect(find.text(Textos.ejemploPregunta), findsOneWidget);
      expect(find.text(Textos.masDetalles), findsOneWidget);
      expect(find.text('Preguntar'), findsOneWidget);
      expect(find.text(Textos.descargoInicio), findsOneWidget);
      // El texto no se estira de borde a borde: la tarjeta de la pregunta tiene un ancho máximo.
      final tarjeta = tester.getRect(find.ancestor(of: find.text(Textos.masDetalles), matching: find.byType(Tarjeta)).first);
      expect(tarjeta.width, lessThanOrEqualTo(760));
      // El descargo queda debajo del botón de preguntar.
      expect(tester.getRect(find.text(Textos.descargoInicio)).top, greaterThan(tester.getRect(find.text('Preguntar')).top));
    });
  }

  testWidgets('el mapa no elige un lugar por su cuenta: pide elegir o usar la ubicación', (tester) async {
    await montar(tester, const PantallaMapa(), estado(), tamano: const Size(800, 1280));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Elige tu departamento y distrito'), findsOneWidget);
    expect(find.text('Clínicas cerca de mí'), findsOneWidget);
    expect(find.text('Farmacias cerca de mí'), findsOneWidget);
    expect(find.textContaining('Otros establecimientos'), findsNothing);
    expect(find.text('Buscar un distrito'), findsOneWidget);
    expect(find.textContaining('Tarapoto'), findsNothing);
  });

  testWidgets('la búsqueda de distritos encuentra sin tildes', (tester) async {
    await montar(tester, const PantallaMapa(), estado(), tamano: const Size(1280, 800));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField).first, 'tarap');
    await tester.pumpAndSettle();
    expect(find.text('Tarapoto'), findsOneWidget);
    expect(sinTildes('San Martín'), 'san martin');
  });

  test('el mapa dibuja un solo alfiler por sitio, aunque el registro lo tenga dos veces', () {
    final rp = Lugar('CLINICA RICARDO PALMA', '', const LatLng(-12.090368, -77.018137), internamiento: true);
    final rpSa = Lugar('Clínica Ricardo Palma S.A.', '', const LatLng(-12.090400, -77.018200), internamiento: true);
    final laser = Lugar('LASER VISION CENTER', '', const LatLng(-12.090558, -77.018334), internamiento: true);
    final lejos = Lugar('CLINICA SAN BORJA', '', const LatLng(-12.092, -77.009), internamiento: true);
    final sitios = unoPorSitio([rp, rpSa, laser, lejos]);
    expect(sitios.length, 2);
    expect(sitios.first.nombres, ['CLINICA RICARDO PALMA', 'LASER VISION CENTER']);
    expect(sitios.first.etiqueta, 'CLINICA RICARDO PALMA y 1 más en la misma cuadra');
    expect(mismoNombre('CLINICA RICARDO PALMA SA', 'Clínica Ricardo Palma'), isTrue);
    expect(mismoNombre('Clínica San Borja', 'Clínica Internacional'), isFalse);
  });

  test('al alejar el mapa, las clínicas que se taparían van en un grupo; al acercar se separan', () {
    final a = Sitio(Lugar('A', '', const LatLng(-12.0900, -77.0300)));
    final b = Sitio(Lugar('B', '', const LatLng(-12.0935, -77.0300))); // ~390 m al sur
    double metros(double zoom) => separacionPx * metrosPorPixel(-12.09, zoom);
    expect(agrupar([a, b], metros(13)).length, 1);
    expect(agrupar([a, b], metros(16)).length, 2);
  });

  testWidgets('historial vacío: lo dice con texto', (tester) async {
    await montar(tester, const PantallaHistorial(), estado());
    expect(find.textContaining('Todavía no preguntaste nada'), findsOneWidget);
  });

  test('la conversación guarda como máximo 3 turnos y se puede empezar otra', () {
    final e = estado();
    final p = PolizaActual(id: 'x', nombre: 'X', tipo: 'ejemplo', documento: 'doc');
    for (var i = 0; i < 5; i++) {
      e.registrarRespuesta(p, {'modo': 'completo', 'pregunta': 'p$i', 'etiqueta_veredicto': 'Cubre', 'razonamiento': 'r$i'});
    }
    expect(e.turnos(p).map((t) => t['pregunta']), ['p2', 'p3', 'p4']);
    expect(e.sesion, hasLength(5));
    e.nuevaConversacion(p);
    expect(e.turnos(p), isEmpty);
    expect(e.sesion, hasLength(5), reason: 'el historial no se borra al empezar otra conversación');
  });

  test('desde el historial se retoma la conversación para seguir preguntando', () {
    final e = estado();
    final p = PolizaActual(id: 'x', nombre: 'X', tipo: 'ejemplo', documento: 'doc');
    final r1 = {'modo': 'completo', 'pregunta': 'p1', 'etiqueta_veredicto': 'Cubre', 'razonamiento': 'r1'};
    final r2 = {'modo': 'completo', 'pregunta': 'p2', 'etiqueta_veredicto': 'No cubre', 'razonamiento': 'r2'};
    e.registrarRespuesta(p, r1);
    e.registrarRespuesta(p, r2);
    e.elegir(null);
    e.irA(Estado.pestanaHistorial);
    expect(e.retomar(p, r1), isNull);
    expect(e.poliza?.id, 'x');
    expect(e.pestana, Estado.pestanaPoliza);
    expect(e.turnos(p).map((t) => t['pregunta']), ['p1', 'p2'], reason: 'vuelve la conversación entera');
    expect(e.retomada?['pregunta'], 'p2', reason: 'arriba, su última respuesta');

    // Una subida sin guardar: el servidor ya la olvidó, hay que volver a subir el PDF.
    final s = PolizaActual(id: 's_1', nombre: 'mi.pdf', tipo: 'subida', documento: 'huella');
    final falta = e.retomar(s, {'modo': 'completo', 'pregunta': 'q', 'etiqueta_veredicto': 'Cubre', 'razonamiento': 'x'});
    expect(falta, contains('Vuelve a subir el PDF de «mi.pdf»'));
    expect(e.poliza, isNull);
    expect(e.turnos(s).map((t) => t['pregunta']), ['q'], reason: 'la conversación espera al mismo PDF');
  });

  test('el historial y la conversación siguen al volver a abrir la app; lo de más de 30 días no', () async {
    final carpeta = await Directory.systemTemp.createTemp('qmc_historial');
    addTearDown(() => carpeta.delete(recursive: true));
    final archivo = File('${carpeta.path}/historial.json');
    final p = PolizaActual(id: 'chubb_viajes_jetsmart', nombre: 'Chubb', tipo: 'ejemplo', documento: 'chubb_viajes_jetsmart');

    final antes = estado()..archivoHistorial = () async => archivo;
    antes.elegir(p);
    antes.registrarRespuesta(p, {'modo': 'completo', 'pregunta': 'a las 2', 'etiqueta_veredicto': 'Cubre con límites', 'razonamiento': 'r1'});
    antes.registrarRespuesta(p, {'modo': 'completo', 'pregunta': 'y otra', 'etiqueta_veredicto': 'No cubre', 'razonamiento': 'r2'});
    await antes.escrituraPendiente;

    final despues = estado()..archivoHistorial = () async => archivo; // la app se cerró y se abrió
    await despues.cargarHistorial();
    expect(despues.sesion.map((h) => h.respuesta['pregunta']), ['y otra', 'a las 2']);
    expect(despues.sesion.first.poliza.nombre, 'Chubb');
    expect(despues.turnos(p).map((t) => t['pregunta']), ['a las 2', 'y otra'], reason: 'la conversación se puede seguir');

    final datos = jsonDecode(archivo.readAsStringSync()) as Map<String, dynamic>;
    (datos['historial'] as List).last['hora'] = DateTime.now().subtract(const Duration(days: 31)).toIso8601String();
    archivo.writeAsStringSync(jsonEncode(datos));
    await despues.cargarHistorial();
    expect(despues.sesion.map((h) => h.respuesta['pregunta']), ['y otra']);

    await despues.borrarHistorial();
    await despues.escrituraPendiente;
    final vacio = estado()..archivoHistorial = () async => archivo;
    await vacio.cargarHistorial();
    expect(vacio.sesion, isEmpty);
    expect(vacio.turnos(p), isEmpty);
  });

  test('¿Pagas doble?: el tope no repite «hasta» si ya lo trae', () {
    expect(hastaDe('USD 500'), 'hasta USD 500');
    expect(hastaDe('Hasta el número de eventos del Condicionado Particular'), 'hasta el número de eventos del Condicionado Particular');
  });
}
