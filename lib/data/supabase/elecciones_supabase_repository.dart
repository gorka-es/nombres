import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/eleccion_nombre.dart';
import '../../repositories/elecciones_repository.dart';
import '../../repositories/partidas_repository.dart';

class EleccionesSupabaseRepository implements EleccionesRepository {
  final SupabaseClient supabase;
  final PartidasRepository partidasRepository;

  String? _usuarioIdActual;

  final Map<String, EstadoEleccion> _elecciones = {};
  final Map<int, String> _uuidPorId = {};
  final Map<String, int> _idPorUuid = {};

  EleccionesSupabaseRepository({
    required this.supabase,
    required this.partidasRepository,
  });

  String _crearClave(String partidaUuid, String nombreId) {
    return '${partidaUuid}_$nombreId';
  }

  @override
  Future<void> cargarElecciones(String usuarioId) async {
    if (supabase.auth.currentUser?.id != usuarioId) {
      throw StateError('No hay una sesión válida para cargar las elecciones.');
    }

    _usuarioIdActual = usuarioId;

    _elecciones.clear();
    _uuidPorId.clear();
    _idPorUuid.clear();

    await _actualizarMapaPartidas();

    final respuesta = await supabase
        .from('name_choices')
        .select('game_id, name_id, state')
        .eq('user_id', usuarioId);

    for (final fila in respuesta) {
      final uuid = fila['game_id'] as String;
      final nombreId = fila['name_id'] as String;
      final estadoTexto = fila['state'] as String;

      if (!_idPorUuid.containsKey(uuid)) {
        continue;
      }

      final estado = EstadoEleccion.values.firstWhere(
        (elemento) => elemento.name == estadoTexto,
      );

      _elecciones[_crearClave(uuid, nombreId)] = estado;
    }
  }

  Future<void> _actualizarMapaPartidas() async {
    final partidas = await partidasRepository.obtenerPartidas();

    for (final partida in partidas) {
      _uuidPorId[partida.id] = partida.uuid;
      _idPorUuid[partida.uuid] = partida.id;
    }
  }

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async {
    _comprobarUsuario();

    final uuid = await _obtenerUuid(partidaId, null);

    return _elecciones[_crearClave(uuid, nombreId)];
  }

  @override
  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    final usuarioId = _comprobarUsuario();
    final uuid = await _obtenerUuid(partidaId, partidaUuid);
    final clave = _crearClave(uuid, nombreId);

    final estadoActual = _elecciones[clave];

    // Un "Me gusta" nunca debe rebajar un favorito.
    if (estadoActual == EstadoEleccion.favorito &&
        estado == EstadoEleccion.meGusta) {
      return;
    }

    await _guardarEnSupabase(
      usuarioId: usuarioId,
      partidaUuid: uuid,
      nombreId: nombreId,
      estado: estado,
    );

    _elecciones[clave] = estado;
  }

  @override
  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    final usuarioId = _comprobarUsuario();
    final uuid = await _obtenerUuid(partidaId, partidaUuid);

    await _guardarEnSupabase(
      usuarioId: usuarioId,
      partidaUuid: uuid,
      nombreId: nombreId,
      estado: estado,
    );

    _elecciones[_crearClave(uuid, nombreId)] = estado;
  }

  @override
  Future<void> eliminarEleccion(int partidaId, String nombreId) async {
    final usuarioId = _comprobarUsuario();
    final uuid = await _obtenerUuid(partidaId, null);

    await supabase
        .from('name_choices')
        .delete()
        .eq('game_id', uuid)
        .eq('user_id', usuarioId)
        .eq('name_id', nombreId);

    _elecciones.remove(_crearClave(uuid, nombreId));
  }

  Future<void> _guardarEnSupabase({
    required String usuarioId,
    required String partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    await supabase.from('name_choices').upsert({
      'game_id': partidaUuid,
      'user_id': usuarioId,
      'name_id': nombreId,
      'state': estado.name,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'game_id,user_id,name_id');
  }

  Future<String> _obtenerUuid(int partidaId, String? partidaUuid) async {
    if (partidaUuid != null) {
      _uuidPorId[partidaId] = partidaUuid;
      _idPorUuid[partidaUuid] = partidaId;
      return partidaUuid;
    }

    var uuid = _uuidPorId[partidaId];

    if (uuid == null) {
      await _actualizarMapaPartidas();
      uuid = _uuidPorId[partidaId];
    }

    if (uuid == null) {
      throw StateError('No se encuentra el UUID de la partida.');
    }

    return uuid;
  }

  String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null || supabase.auth.currentUser?.id != usuarioId) {
      throw StateError(
        'No hay una sesión válida cargada para gestionar las elecciones.',
      );
    }

    return usuarioId;
  }
}
