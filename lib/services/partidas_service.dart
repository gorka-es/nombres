import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/partida.dart';

class PartidasService {
  static const String _clavePartidasAntigua = 'partidas_guardadas';
  static const String _claveSiguienteIdAntigua = 'siguiente_id_partida';
  static const String _claveMigracion = 'partidas_migradas_a_cuenta';

  static const String _prefijoPartidas = 'partidas_guardadas_';
  static const String _prefijoSiguienteId = 'siguiente_id_partida_';
  static const String _prefijoEliminaciones =
      'partidas_eliminaciones_pendientes_';

  static final List<Partida> _partidas = [];

  static int _siguienteId = 1;
  static String? _usuarioIdActual;

  static String _clavePartidasUsuario(String usuarioId) =>
      '$_prefijoPartidas$usuarioId';

  static String _claveSiguienteIdUsuario(String usuarioId) =>
      '$_prefijoSiguienteId$usuarioId';

  static String _claveEliminacionesUsuario(String usuarioId) =>
      '$_prefijoEliminaciones$usuarioId';

  static Future<void> cargarPartidas(String usuarioId) async {
    final preferencias = await SharedPreferences.getInstance();

    _usuarioIdActual = usuarioId;
    _partidas.clear();

    // Migrar los datos antiguos a la primera cuenta que inicie sesión.
    final migracionRealizada = preferencias.getBool(_claveMigracion) ?? false;

    if (!migracionRealizada) {
      final datosAntiguos = preferencias.getString(_clavePartidasAntigua);

      if (datosAntiguos != null &&
          !preferencias.containsKey(_clavePartidasUsuario(usuarioId))) {
        await preferencias.setString(
          _clavePartidasUsuario(usuarioId),
          datosAntiguos,
        );

        final siguienteAntiguo =
            preferencias.getInt(_claveSiguienteIdAntigua) ?? 1;

        await preferencias.setInt(
          _claveSiguienteIdUsuario(usuarioId),
          siguienteAntiguo,
        );
      }

      await preferencias.setBool(_claveMigracion, true);
    }

    final datos = preferencias.getString(_clavePartidasUsuario(usuarioId));

    if (datos != null) {
      final List<dynamic> lista = jsonDecode(datos);

      for (final elemento in lista) {
        final uuidGuardado = elemento['uuid'];

        final String? uuid =
            uuidGuardado is String && uuidGuardado.trim().isNotEmpty
            ? uuidGuardado
            : null;

        _partidas.add(
          Partida(
            id: elemento['id'],
            uuid: uuid,
            nombre: elemento['nombre'],
            genero: elemento['genero'],
            incluirUnisex: elemento['incluirUnisex'] == true,
          ),
        );
      }
    }

    final siguienteGuardado =
        preferencias.getInt(_claveSiguienteIdUsuario(usuarioId)) ?? 1;

    final maxId = _partidas.isEmpty
        ? 0
        : _partidas
              .map((partida) => partida.id)
              .reduce((a, b) => a > b ? a : b);

    _siguienteId = siguienteGuardado > maxId ? siguienteGuardado : maxId + 1;

    await _guardarPartidas();
  }

  static int _obtenerSiguienteNumero() {
    final numerosUsados = <int>{};

    for (final partida in _partidas) {
      final coincidencia = RegExp(r'^Nombre (\d+)$').firstMatch(partida.nombre);

      if (coincidencia != null) {
        final numero = int.tryParse(coincidencia.group(1)!);

        if (numero != null) {
          numerosUsados.add(numero);
        }
      }
    }

    var numero = 1;

    while (numerosUsados.contains(numero)) {
      numero++;
    }

    return numero;
  }

  static List<Partida> obtenerPartidas() {
    return List.unmodifiable(_partidas);
  }

  static Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) async {
    _comprobarUsuario();

    final numeroNombre = _obtenerSiguienteNumero();
    final nombrePersonalizado = nombre?.trim();

    final nombreFinal =
        nombrePersonalizado == null || nombrePersonalizado.isEmpty
        ? 'Nombre $numeroNombre'
        : nombrePersonalizado;

    final partida = Partida(
      id: _siguienteId,
      nombre: nombreFinal,
      genero: genero,
      incluirUnisex: incluirUnisex,
    );

    _partidas.add(partida);
    _siguienteId++;

    await _guardarPartidas();

    return partida;
  }

  static Future<void> eliminarPartida(int id) async {
    _comprobarUsuario();

    final indice = _partidas.indexWhere((partida) => partida.id == id);

    if (indice == -1) return;

    final partida = _partidas[indice];

    // Registrar la eliminación antes de borrar la partida local.
    await registrarEliminacionPendiente(partida.uuid);

    _partidas.removeAt(indice);

    await _guardarPartidas();
  }

  static Future<void> _guardarPartidas() async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final datos = _partidas.map((partida) {
      return {
        'id': partida.id,
        'uuid': partida.uuid,
        'nombre': partida.nombre,
        'genero': partida.genero,
        'incluirUnisex': partida.incluirUnisex,
      };
    }).toList();

    await preferencias.setString(
      _clavePartidasUsuario(usuarioId),
      jsonEncode(datos),
    );

    await preferencias.setInt(
      _claveSiguienteIdUsuario(usuarioId),
      _siguienteId,
    );
  }

  static String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null) {
      throw StateError(
        'Debes cargar las partidas de una cuenta antes de utilizarlas.',
      );
    }

    return usuarioId;
  }

  // Identificadores de partidas eliminadas pendientes de sincronización.
  static Future<List<String>> obtenerEliminacionesPendientes() async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    return preferencias.getStringList(_claveEliminacionesUsuario(usuarioId)) ??
        [];
  }

  static Future<void> registrarEliminacionPendiente(String uuid) async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final pendientes = await obtenerEliminacionesPendientes();

    if (!pendientes.contains(uuid)) {
      pendientes.add(uuid);
    }

    await preferencias.setStringList(
      _claveEliminacionesUsuario(usuarioId),
      pendientes,
    );
  }

  static Future<void> quitarEliminacionPendiente(String uuid) async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final pendientes = await obtenerEliminacionesPendientes();
    pendientes.remove(uuid);

    await preferencias.setStringList(
      _claveEliminacionesUsuario(usuarioId),
      pendientes,
    );
  }

  static Future<void> incorporarPartidasRemotas(
    List<Partida> partidasRemotas,
  ) async {
    _comprobarUsuario();

    for (final remota in partidasRemotas) {
      final indice = _partidas.indexWhere((local) => local.uuid == remota.uuid);

      if (indice == -1) {
        final nueva = Partida(
          id: _siguienteId,
          uuid: remota.uuid,
          nombre: remota.nombre,
          genero: remota.genero,
          incluirUnisex: remota.incluirUnisex,
        );

        _partidas.add(nueva);
        _siguienteId++;
      } else {
        final local = _partidas[indice];

        _partidas[indice] = Partida(
          id: local.id,
          uuid: local.uuid,
          nombre: remota.nombre,
          genero: remota.genero,
          incluirUnisex: remota.incluirUnisex,
        );
      }
    }

    await _guardarPartidas();
  }

  static Future<void> eliminarPartidasSincronizadas(List<String> uuids) async {
    _comprobarUsuario();

    _partidas.removeWhere((partida) => uuids.contains(partida.uuid));

    await _guardarPartidas();
  }
}
