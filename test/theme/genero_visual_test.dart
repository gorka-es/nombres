import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/theme/app_theme.dart';
import 'package:nombres/theme/genero_visual.dart';

void main() {
  group('GeneroVisual', () {
    test('GV-001: devuelve el icono y colores masculinos', () {
      expect(GeneroVisual.icono('Masculino'), Icons.face_rounded);
      expect(GeneroVisual.color('Masculino'), AppTheme.verdeOliva);
      expect(GeneroVisual.fondo('Masculino'), AppTheme.verdeClaro);
    });

    test('GV-002: devuelve el icono y colores femeninos', () {
      expect(GeneroVisual.icono('Femenino'), Icons.face_3_rounded);
      expect(GeneroVisual.color('Femenino'), const Color(0xFFAD8C78));
      expect(GeneroVisual.fondo('Femenino'), const Color(0xFFF0E5DC));
    });

    test('GV-003: devuelve el icono y colores unisex', () {
      expect(GeneroVisual.icono('Unisex'), Icons.person_rounded);
      expect(GeneroVisual.color('Unisex'), const Color(0xFF858477));
      expect(GeneroVisual.fondo('Unisex'), const Color(0xFFEAE8DE));
    });

    test('GV-004: utiliza los valores neutros para un género desconocido', () {
      expect(GeneroVisual.icono('Desconocido'), Icons.person_rounded);
      expect(GeneroVisual.color('Desconocido'), const Color(0xFF858477));
      expect(GeneroVisual.fondo('Desconocido'), const Color(0xFFEAE8DE));
    });
  });
}
