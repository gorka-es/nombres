import '../models/eleccion_nombre.dart';
import '../models/eleccion_compartida.dart';

abstract class EleccionesRepository {
  Future<void> cargarElecciones(String usuarioId);

  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId);

  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  });

  /// Emite un aviso cuando cambia alguna elección de esta partida.
  Stream<void> escucharCambiosElecciones({required String partidaUuid});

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
