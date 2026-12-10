
import '../../models/eleccion_nombre.dart';
import '../../repositories/elecciones_repository.dart';
import '../../services/elecciones_service.dart';

class EleccionesLocalRepository implements EleccionesRepository {
  @override
  Future<void> cargarElecciones() {
    return EleccionesService.cargarElecciones();
  }

  @override
  Future<EstadoEleccion?> obtenerEstado(
    int partidaId,
    String nombreId,
  ) async {
    return EleccionesService.obtenerEstado(partidaId, nombreId);
  }

  @override
  Future<void> guardarEleccion({
    required int partidaId,
    required String nombreId,
    required EstadoEleccion estado,
  }) {
    return EleccionesService.guardarEleccion(
      partidaId: partidaId,
      nombreId: nombreId,
      estado: estado,
    );
  }
}
