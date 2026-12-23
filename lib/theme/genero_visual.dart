import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Centraliza los iconos y colores asociados a cada género.
class GeneroVisual {
  GeneroVisual._();

  // Masculino: mismo icono y colores que NuevaPartidaScreen.
  static const Color masculinoColor = AppTheme.verdeOliva;
  static const Color masculinoFondo = AppTheme.verdeClaro;
  static const IconData masculinoIcono = Icons.face_rounded;

  // Femenino: mismo icono y colores que NuevaPartidaScreen.
  static const Color femeninoColor = Color(0xFFAD8C78);
  static const Color femeninoFondo = Color(0xFFF0E5DC);
  static const IconData femeninoIcono = Icons.face_3_rounded;

  // Unisex: icono y colores neutros.
  static const Color unisexColor = Color(0xFF858477);
  static const Color unisexFondo = Color(0xFFEAE8DE);
  static const IconData unisexIcono = Icons.person_rounded;

  static IconData icono(String genero) {
    switch (genero) {
      case 'Masculino':
        return masculinoIcono;
      case 'Femenino':
        return femeninoIcono;
      case 'Unisex':
        return unisexIcono;
      default:
        return unisexIcono;
    }
  }

  static Color color(String genero) {
    switch (genero) {
      case 'Masculino':
        return masculinoColor;
      case 'Femenino':
        return femeninoColor;
      case 'Unisex':
        return unisexColor;
      default:
        return unisexColor;
    }
  }

  static Color fondo(String genero) {
    switch (genero) {
      case 'Masculino':
        return masculinoFondo;
      case 'Femenino':
        return femeninoFondo;
      case 'Unisex':
        return unisexFondo;
      default:
        return unisexFondo;
    }
  }
}
