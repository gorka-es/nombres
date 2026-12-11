import 'package:material_ui/material_ui.dart';

class AppTheme {
  // Colores principales de la identidad visual.
  static const Color verdeSalvia = Color(0xFFA5AD91);
  static const Color verdeClaro = Color(0xFFE5E3CF);
  static const Color verdeOliva = Color(0xFF777B5A);
  static const Color marfil = Color(0xFFF7F5ED);
  static const Color arena = Color(0xFFDCCFB0);
  static const Color textoPrincipal = Color(0xFF49483F);
  static const Color blanco = Color(0xFFFFFFFF);

  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: verdeOliva,
          brightness: Brightness.light,
        ).copyWith(
          primary: verdeOliva,
          onPrimary: blanco,
          secondary: verdeSalvia,
          onSecondary: textoPrincipal,
          surface: marfil,
          onSurface: textoPrincipal,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      scaffoldBackgroundColor: marfil,

      // Barras superiores.
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: marfil,
        foregroundColor: textoPrincipal,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      // Botones principales.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: verdeOliva,
          foregroundColor: blanco,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Botones secundarios.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: verdeOliva,
          side: const BorderSide(color: verdeSalvia, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      // Campos de texto.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: blanco,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: verdeClaro),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: verdeClaro),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: verdeOliva, width: 1.5),
        ),
      ),

      // Separadores.
      dividerTheme: const DividerThemeData(color: verdeClaro, thickness: 1),

      // Mensajes.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textoPrincipal,
        contentTextStyle: const TextStyle(color: blanco, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),

      // Color general de selección.
      splashColor: verdeSalvia.withValues(alpha: 0.15),
      highlightColor: verdeSalvia.withValues(alpha: 0.08),
    );
  }
}
