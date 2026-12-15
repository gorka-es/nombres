import '../../models/eleccion_nombre.dart';
import '../../models/eleccion_compartida.dart';
import '../../repositories/elecciones_repository.dart';
import '../../services/elecciones_service.dart';

class EleccionesLocalRepository implements EleccionesRepository {
  @override
  Future<void> cargarElecciones(String usuarioId) {
    return EleccionesService.cargarElecciones(usuarioId);
  }

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async {
    return EleccionesService.obtenerEstado(partidaId, nombreId);
  }

  @override
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  }) async {
    final resultado = <EleccionCompartida>[];

    for (final nombreId in nombresIds) {
      final estado = await obtenerEstado(partidaId, nombreId);

      if (estado == EstadoEleccion.meGusta ||
          estado == EstadoEleccion.favorito) {
        resultado.add(
          EleccionCompartida(
            nombreId: nombreId,
            participantes: [
              EleccionParticipante(
                usuarioId: 'local',
                nombreParticipante: 'Tú',
                estado: estado,
                esMia: true,
              ),
            ],
          ),
        );
      }
    }

    return resultado;
  }

  @override
  Stream<void> escucharCambiosElecciones({required String partidaUuid}) {
    return const Stream<void>.empty();
  }

  @override
  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) {
    return EleccionesService.guardarEleccion(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );
  }

  @override
  Future<void> eliminarEleccion(int partidaId, String nombreId) {
    return EleccionesService.eliminarEleccion(partidaId, nombreId);
  }

  @override
  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) {
    return EleccionesService.actualizarEleccion(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );
  }
}
