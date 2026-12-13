import '../../models/eleccion_nombre.dart';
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
