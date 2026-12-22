import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/widgets/tarjeta_fragmentada.dart';

void main() {
  late ui.Image imagenA;
  late ui.Image imagenB;

  setUpAll(() async {
    imagenA = await _crearImagen(const Color(0xFFFF0000));
    imagenB = await _crearImagen(const Color(0xFF0000FF));
  });

  tearDownAll(() {
    imagenA.dispose();
    imagenB.dispose();
  });

  group('TarjetaFragmentadaPainter', () {
    test('TFR-001: pinta correctamente con progreso inicial', () {
      final painter = TarjetaFragmentadaPainter(imagen: imagenA, progreso: 0);

      expect(() => _pintar(painter), returnsNormally);
    });

    test('TFR-002: pinta correctamente con fragmentación intermedia', () {
      final painter = TarjetaFragmentadaPainter(imagen: imagenA, progreso: 0.5);

      expect(() => _pintar(painter), returnsNormally);
    });

    test('TFR-003: pinta correctamente con fragmentación completa', () {
      final painter = TarjetaFragmentadaPainter(imagen: imagenA, progreso: 1);

      expect(() => _pintar(painter), returnsNormally);
    });

    test('TFR-004: detecta cambios en el progreso', () {
      final painterOriginal = TarjetaFragmentadaPainter(
        imagen: imagenA,
        progreso: 0,
      );

      final painterProgresoDistinto = TarjetaFragmentadaPainter(
        imagen: imagenA,
        progreso: 0.5,
      );

      final painterMismoProgreso = TarjetaFragmentadaPainter(
        imagen: imagenA,
        progreso: 0,
      );

      expect(painterProgresoDistinto.shouldRepaint(painterOriginal), isTrue);

      expect(painterMismoProgreso.shouldRepaint(painterOriginal), isFalse);
    });

    test('TFR-005: detecta cambios en la imagen', () {
      final painterOriginal = TarjetaFragmentadaPainter(
        imagen: imagenA,
        progreso: 0.5,
      );

      final painterImagenDistinta = TarjetaFragmentadaPainter(
        imagen: imagenB,
        progreso: 0.5,
      );

      final painterMismaImagen = TarjetaFragmentadaPainter(
        imagen: imagenA,
        progreso: 0.5,
      );

      expect(painterImagenDistinta.shouldRepaint(painterOriginal), isTrue);

      expect(painterMismaImagen.shouldRepaint(painterOriginal), isFalse);
    });
  });
}

Future<ui.Image> _crearImagen(Color color) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);

  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, 4, 4),
    ui.Paint()..color = color,
  );

  final picture = recorder.endRecording();

  try {
    return await picture.toImage(4, 4);
  } finally {
    picture.dispose();
  }
}

void _pintar(TarjetaFragmentadaPainter painter) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);

  painter.paint(canvas, const Size(320, 520));

  final picture = recorder.endRecording();
  picture.dispose();
}
