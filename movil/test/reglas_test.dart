import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quecubre/tema.dart';

String _codigo() => Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))
    .map((f) => f.readAsStringSync()).join('\n');

void main() {
  test('la paleta es la del tablero de referencia (marino, cian, rosado y amarillo, clara)', () {
    expect(Paleta.fondo, const Color(0xFFEEF2F8));
    expect(Paleta.superficie, const Color(0xFFFFFFFF));
    expect(Paleta.texto, const Color(0xFF121C4A));
    expect(Paleta.accion, const Color(0xFF1434A4));
    expect(Paleta.marino, const Color(0xFF0A1A6B));
    expect(Paleta.cian, const Color(0xFF45C2EC));
    expect(Paleta.amarillo, const Color(0xFFFFD21F));
    expect(Paleta.noCubierto, const Color(0xFFC2185B));
    expect(Paleta.parcial, const Color(0xFF9A5C00));
    expect(temaQueCubre().brightness, Brightness.light);
  });

  test('no quedan restos de la paleta oscura ni colores sueltos fuera de tema.dart', () {
    final codigo = _codigo().toUpperCase();
    for (final viejo in ['0F1729', '1A2338', 'E8EDF7', '9AA7BF', '3DBFB0', '35C77A', 'FF6B5A', 'F5B544', '16304A', 'FBF7F2', '2D6BE5']) {
      expect(codigo.contains(viejo), isFalse, reason: 'queda el color #$viejo');
    }
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => !f.path.endsWith('tema.dart'))) {
      final opacos = RegExp(r'Color\(0xFF[0-9A-Fa-f]{6}\)').allMatches(f.readAsStringSync()).map((m) => m[0]).toList();
      expect(opacos, isEmpty, reason: '${f.path} usa colores fuera de la paleta: $opacos');
    }
    expect(_codigo().contains('Brightness.dark'), isFalse);
  });

  test('el rosado fuerte se usa solo para el veredicto «no cubre»', () {
    final usos = RegExp(r'Paleta\.noCubierto').allMatches(_codigo()).length;
    expect(usos, 1, reason: 'el rosado fuerte queda reservado para «no cubierto»');
    expect(_codigo().contains("'no' => const Veredicto(Paleta.noCubierto"), isTrue);
  });

  test('sin Google Analytics en la app, y Crashlytics sin breadcrumbs, registros ni datos propios', () {
    expect(File('pubspec.yaml').readAsStringSync().contains('firebase_analytics'), isFalse);
    final codigo = _codigo();
    for (final prohibido in ['FirebaseAnalytics', '.log(', 'setCustomKey', 'setUserIdentifier', 'recordFlutterError']) {
      expect(codigo.contains(prohibido), isFalse, reason: 'aparece $prohibido');
    }
  });
}
