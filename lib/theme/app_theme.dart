import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF7868A6),
      ),
      scaffoldBackgroundColor: const Color(0xFFFAF8FC),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: Color(0xFFFAF8FC),
      ),
    );
  }
}