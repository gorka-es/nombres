
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/partida.dart';

class PartidasService {
  static const String _clavePartidas = 'partidas_guardadas';
  static const String _claveSiguienteId = 'siguiente_id_partida';

  static final List<Partida> _partidas = [];

  static int _siguienteId = 1;

  // Cargar las partidas guardadas.
  // Las partidas antiguas reciben un UUID automáticamente.
  static Future<void> cargarPartidas() async {
    final preferencias = await SharedPreferences.getInstance();

    final datos = preferencias.getString(_clavePartidas);

    _partidas.clear();

    bool necesitaMigracion = false;

    if (datos != null) {
      final List<dynamic> lista = jsonDecode(datos);

      for (final elemento in lista) {
        final uuidGuardado = elemento['uuid'];

        final String? uuid = uuidGuardado is String &&
                uuidGuardado.trim().isNotEmpty
            ? uuidGuardado
            : null;

        if (uuid == null) {
          necesitaMigracion = true;
        }

        _partidas.add(
          Partida(
            id: elemento['id'],
            uuid: uuid,
            nombre: elemento['nombre'],
            genero: elemento['genero'],
          ),
        );
      }
    }

    // Mantener los identificadores internos únicos.
    final siguienteGuardado =
        preferencias.getInt(_claveSiguienteId) ?? 1;

    final maxId = _partidas.isEmpty
        ? 0
        : _partidas
            .map((partida) => partida.id)
            .reduce((a, b) => a > b ? a : b);

    _siguienteId = siguienteGuardado > maxId
        ? siguienteGuardado
        : maxId + 1;

    // Guardar los UUID nuevos sin alterar las partidas existentes.
    if (necesitaMigracion) {
      await _guardarPartidas();
    }
  }

  // Buscar el primer número de partida que esté libre.
  static int _obtenerSiguienteNumero() {
    final numerosUsados = <int>{};

    for (final partida in _partidas) {
      final coincidencia =
          RegExp(r'^Nombre (\d+)$').firstMatch(partida.nombre);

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

  // Obtener todas las partidas.
  static List<Partida> obtenerPartidas() {
    return List.unmodifiable(_partidas);
  }

  // Crear una partida.
  static Future<Partida> crearPartida(String genero) async {
    final numeroNombre = _obtenerSiguienteNumero();

    final partida = Partida(
      id: _siguienteId,
      nombre: 'Nombre $numeroNombre',
      genero: genero,
    );

    _partidas.add(partida);
    _siguienteId++;

    await _guardarPartidas();

    return partida;
  }

  // Eliminar una partida.
  static Future<void> eliminarPartida(int id) async {
    _partidas.removeWhere((partida) => partida.id == id);

    await _guardarPartidas();
  }

  // Guardar las partidas y el siguiente identificador.
  static Future<void> _guardarPartidas() async {
    final preferencias = await SharedPreferences.getInstance();

    final datos = _partidas.map((partida) {
      return {
        'id': partida.id,
        'uuid': partida.uuid,
        'nombre': partida.nombre,
        'genero': partida.genero,
      };
    }).toList();

    await preferencias.setString(
      _clavePartidas,
      jsonEncode(datos),
    );

    await preferencias.setInt(
      _claveSiguienteId,
      _siguienteId,
    );
  }
}
