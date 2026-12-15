import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/eleccion_nombre.dart';
import '../../models/eleccion_compartida.dart';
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

    final partidas = await partidasRepository.obtenerPartidas();

    for (final partida in partidas) {
      _uuidPorId[partida.id] = partida.uuid;
      _idPorUuid[partida.uuid] = partida.id;
    }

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

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async {
    _comprobarUsuario();

    var uuid = _uuidPorId[partidaId];

    // Si la partida se ha creado durante esta sesión,
    // puede que todavía no esté registrada en este repositorio.
    if (uuid == null) {
      final partidas = await partidasRepository.obtenerPartidas();

      for (final partida in partidas) {
        _uuidPorId[partida.id] = partida.uuid;
        _idPorUuid[partida.uuid] = partida.id;
      }

      uuid = _uuidPorId[partidaId];
    }

    if (uuid == null) {
      throw StateError('No se encuentra el UUID de la partida.');
    }

    return _elecciones[_crearClave(uuid, nombreId)];
  }

  @override
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  }) async {
    final usuarioId = _comprobarUsuario();

    final respuestaParticipantes = await supabase.rpc(
      'obtener_participantes_partida',
      params: {'p_game_id': partidaUuid},
    );

    if (respuestaParticipantes is! List || respuestaParticipantes.isEmpty) {
      throw StateError(
        'No se han podido recuperar los participantes de la partida.',
      );
    }

    final participantes = respuestaParticipantes.map((fila) {
      final datos = Map<String, dynamic>.from(fila as Map);

      final id = datos['user_id'] as String;
      final nombre = (datos['display_name'] as String?)?.trim();

      return EleccionParticipante(
        usuarioId: id,
        nombreParticipante: nombre == null || nombre.isEmpty
            ? (id == usuarioId ? 'Tú' : 'Participante')
            : nombre,
        estado: null,
        esMia: id == usuarioId,
      );
    }).toList();

    final respuestaElecciones = await supabase
        .from('name_choices')
        .select('user_id, name_id, state')
        .eq('game_id', partidaUuid);

    final estadosPorNombre = <String, Map<String, EstadoEleccion>>{};

    for (final fila in respuestaElecciones) {
      final userId = fila['user_id'] as String;
      final nombreId = fila['name_id'] as String;
      final estadoTexto = fila['state'] as String;

      final estado = EstadoEleccion.values.firstWhere(
        (elemento) => elemento.name == estadoTexto,
      );

      estadosPorNombre.putIfAbsent(nombreId, () => {});
      estadosPorNombre[nombreId]![userId] = estado;
    }

    final resultado = <EleccionCompartida>[];

    for (final nombreId in nombresIds) {
      final estadosNombre = estadosPorNombre[nombreId] ?? {};

      final estadosParticipantes = participantes.map((participante) {
        return EleccionParticipante(
          usuarioId: participante.usuarioId,
          nombreParticipante: participante.nombreParticipante,
          estado: estadosNombre[participante.usuarioId],
          esMia: participante.esMia,
        );
      }).toList();

      final tieneAlguienPositivo = estadosParticipantes.any((participante) {
        return participante.estado == EstadoEleccion.meGusta ||
            participante.estado == EstadoEleccion.favorito;
      });

      if (tieneAlguienPositivo) {
        resultado.add(
          EleccionCompartida(
            nombreId: nombreId,
            participantes: estadosParticipantes,
          ),
        );
      }
    }

    return resultado;
  }

  @override
  Stream<void> escucharCambiosElecciones({required String partidaUuid}) {
    RealtimeChannel? canal;
    late final StreamController<void> controller;

    controller = StreamController<void>(
      onListen: () {
        canal = supabase.channel(
          'name-choices-$partidaUuid-${identityHashCode(controller)}',
        );

        canal!
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'name_choices',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'game_id',
                value: partidaUuid,
              ),
              callback: (_) {
                if (!controller.isClosed) {
                  controller.add(null);
                }
              },
            )
            .subscribe();
      },
      onCancel: () async {
        if (canal != null) {
          await supabase.removeChannel(canal!);
          canal = null;
        }
      },
    );

    return controller.stream;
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
    if (partidaUuid != null) {
      _uuidPorId[partidaId] = partidaUuid;
      _idPorUuid[partidaUuid] = partidaId;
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
