import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/eleccion_nombre.dart';
import '../../repositories/elecciones_repository.dart';
import '../../repositories/partidas_repository.dart';
import '../../services/elecciones_service.dart';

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
    _usuarioIdActual = usuarioId;
    _elecciones.clear();
    _uuidPorId.clear();
    _idPorUuid.clear();

    // Cargar las elecciones locales existentes.
    await EleccionesService.cargarElecciones(usuarioId);
    final eleccionesLocales = EleccionesService.obtenerTodas();

    // Obtener las partidas y sus identificadores UUID.
    final partidas = await partidasRepository.obtenerPartidas();

    for (final partida in partidas) {
      _uuidPorId[partida.id] = partida.uuid;
      _idPorUuid[partida.uuid] = partida.id;
    }

    // Recuperar las elecciones que ya existen en Supabase.
    final respuestaInicial = await supabase
        .from('name_choices')
        .select('game_id, name_id, state')
        .eq('user_id', usuarioId);

    final clavesRemotas = <String>{};

    for (final fila in respuestaInicial) {
      final clave = _crearClave(
        fila['game_id'] as String,
        fila['name_id'] as String,
      );
      clavesRemotas.add(clave);
    }

    // Migrar únicamente las elecciones locales que no existan
    // todavía en Supabase.
    for (final eleccion in eleccionesLocales) {
      String? uuid = eleccion.partidaUuid;

      if (uuid != null) {
        // Si el UUID no corresponde a una partida cargada,
        // no migramos esa elección a otra partida por accidente.
        if (!_idPorUuid.containsKey(uuid)) continue;
      } else {
        uuid = _uuidPorId[eleccion.partidaId];
      }

      if (uuid == null) continue;

      final clave = _crearClave(uuid, eleccion.nombreId);

      if (clavesRemotas.contains(clave)) continue;

      await supabase.from('name_choices').insert({
        'game_id': uuid,
        'user_id': usuarioId,
        'name_id': eleccion.nombreId,
        'state': eleccion.estado.name,
      });

      clavesRemotas.add(clave);
    }

    // Volver a consultar para construir el estado definitivo
    // utilizando Supabase como fuente de datos.
    final respuestaFinal = await supabase
        .from('name_choices')
        .select('game_id, name_id, state')
        .eq('user_id', usuarioId);

    for (final fila in respuestaFinal) {
      final uuid = fila['game_id'] as String;
      final nombreId = fila['name_id'] as String;
      final estadoTexto = fila['state'] as String;

      final estado = EstadoEleccion.values.firstWhere(
        (elemento) => elemento.name == estadoTexto,
      );

      _elecciones[_crearClave(uuid, nombreId)] = estado;
    }
  }

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async {
    _comprobarUsuario();

    final uuid = _uuidPorId[partidaId];

    if (uuid == null) {
      throw StateError('No se encuentra el UUID de la partida.');
    }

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
    final uuid = _obtenerUuid(partidaId, partidaUuid);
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
    final uuid = _obtenerUuid(partidaId, partidaUuid);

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
    final uuid = _obtenerUuid(partidaId, null);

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

  String _obtenerUuid(int partidaId, String? partidaUuid) {
    if (partidaUuid != null && _idPorUuid.containsKey(partidaUuid)) {
      return partidaUuid;
    }

    final uuid = _uuidPorId[partidaId];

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
