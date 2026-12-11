import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/eleccion_nombre.dart';

class EleccionesService {
  static const String _claveElecciones = 'elecciones_nombres';

  static final Map<String, EleccionNombre> _elecciones = {};

  static String _crearClave(int partidaId, String nombreId) {
    return '${partidaId}_$nombreId';
  }

  static Future<void> cargarElecciones() async {
    final preferencias = await SharedPreferences.getInstance();
    final datos = preferencias.getString(_claveElecciones);

    _elecciones.clear();

    if (datos == null) return;

    final List<dynamic> lista = jsonDecode(datos);

    for (final elemento in lista) {
      final eleccion = EleccionNombre.fromJson(
        Map<String, dynamic>.from(elemento),
      );

      final clave = _crearClave(eleccion.partidaId, eleccion.nombreId);

      _elecciones[clave] = eleccion;
    }
  }

  static EstadoEleccion? obtenerEstado(int partidaId, String nombreId) {
    final clave = _crearClave(partidaId, nombreId);
    return _elecciones[clave]?.estado;
  }

  static Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    final clave = _crearClave(partidaId, nombreId);

    final estadoActual = _elecciones[clave]?.estado;

    // Un "Me gusta" no debe quitar un favorito.
    if (estadoActual == EstadoEleccion.favorito &&
        estado == EstadoEleccion.meGusta) {
      return;
    }

    _elecciones[clave] = EleccionNombre(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );

    await _guardar();
  }

  static Future<void> eliminarEleccion(int partidaId, String nombreId) async {
    final clave = _crearClave(partidaId, nombreId);

    _elecciones.remove(clave);

    await _guardar();
  }

  static Future<void> _guardar() async {
    final preferencias = await SharedPreferences.getInstance();

    final datos = _elecciones.values
        .map((eleccion) => eleccion.toJson())
        .toList();

    await preferencias.setString(_claveElecciones, jsonEncode(datos));
  }

  static Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    final clave = _crearClave(partidaId, nombreId);

    _elecciones[clave] = EleccionNombre(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );

    await _guardar();
  }
}
