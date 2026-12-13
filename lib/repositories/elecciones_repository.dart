import '../models/eleccion_nombre.dart';

abstract class EleccionesRepository {
  Future<void> cargarElecciones(String usuarioId);

  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId);

  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  });

  Future<void> eliminarEleccion(int partidaId, String nombreId);

  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  });
}
