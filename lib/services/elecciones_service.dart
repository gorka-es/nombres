import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/eleccion_nombre.dart';

class EleccionesService {
  static const String _claveEleccionesAntigua = 'elecciones_nombres';
  static const String _claveMigracion = 'elecciones_migradas_a_cuenta';
  static const String _prefijoElecciones = 'elecciones_nombres_';

  static final Map<String, EleccionNombre> _elecciones = {};

  static String? _usuarioIdActual;

  static String _claveEleccionesUsuario(String usuarioId) =>
      '$_prefijoElecciones$usuarioId';

  static String _crearClave(int partidaId, String nombreId) {
    return '${partidaId}_$nombreId';
  }

  static Future<void> cargarElecciones(String usuarioId) async {
    final preferencias = await SharedPreferences.getInstance();

    _usuarioIdActual = usuarioId;
    _elecciones.clear();

    // Migrar las elecciones antiguas a la primera cuenta.
    final migracionRealizada = preferencias.getBool(_claveMigracion) ?? false;

    if (!migracionRealizada) {
      final datosAntiguos = preferencias.getString(_claveEleccionesAntigua);

      if (datosAntiguos != null &&
          !preferencias.containsKey(_claveEleccionesUsuario(usuarioId))) {
        await preferencias.setString(
          _claveEleccionesUsuario(usuarioId),
          datosAntiguos,
        );
      }

      await preferencias.setBool(_claveMigracion, true);
    }

    final datos = preferencias.getString(_claveEleccionesUsuario(usuarioId));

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

  static List<EleccionNombre> obtenerTodas() {
    _comprobarUsuario();
    return List.unmodifiable(_elecciones.values);
  }

  static EstadoEleccion? obtenerEstado(int partidaId, String nombreId) {
    _comprobarUsuario();

    final clave = _crearClave(partidaId, nombreId);
    return _elecciones[clave]?.estado;
  }

  static Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    _comprobarUsuario();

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
    _comprobarUsuario();

    final clave = _crearClave(partidaId, nombreId);

    _elecciones.remove(clave);

    await _guardar();
  }

  static Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    _comprobarUsuario();

    final clave = _crearClave(partidaId, nombreId);

    _elecciones[clave] = EleccionNombre(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );

    await _guardar();
  }

  static Future<void> _guardar() async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final datos = _elecciones.values
        .map((eleccion) => eleccion.toJson())
        .toList();

    await preferencias.setString(
      _claveEleccionesUsuario(usuarioId),
      jsonEncode(datos),
    );
  }

  static String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null) {
      throw StateError(
        'Debes cargar las elecciones de una cuenta antes de utilizarlas.',
      );
    }

    return usuarioId;
  }
}
