import '../../models/eleccion_nombre.dart';
import '../../models/eleccion_compartida.dart';
import 'elecciones_supabase_repository.dart';

extension EleccionesCompartidasSupabase on EleccionesSupabaseRepository {
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required String partidaUuid,
    required List<String> nombresIds,
  }) async {
    final usuarioId = supabase.auth.currentUser?.id;

    if (usuarioId == null) {
      throw StateError('No hay una sesión válida.');
    }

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
}
