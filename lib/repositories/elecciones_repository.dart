
import '../models/eleccion_nombre.dart';

abstract class EleccionesRepository {
  Future<void> cargarElecciones();

  Future<EstadoEleccion?> obtenerEstado(
    int partidaId,
    String nombreId,
  );

  Future<void> guardarEleccion({
    required int partidaId,
    required String nombreId,
    required EstadoEleccion estado,
  });
}
