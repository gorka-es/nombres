import 'package:shared_preferences/shared_preferences.dart';

class AlmacenamientoService {
  static const String _claveNombre = 'nombre_usuario';

  static Future<String?> obtenerNombre() async {
    final preferencias = await SharedPreferences.getInstance();
    return preferencias.getString(_claveNombre);
  }

  static Future<void> guardarNombre(String nombre) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(_claveNombre, nombre);
  }
}
