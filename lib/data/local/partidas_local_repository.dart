import '../../models/partida.dart';
import '../../repositories/partidas_repository.dart';
import '../../services/partidas_service.dart';

class PartidasLocalRepository implements PartidasRepository {
  @override
  Future<void> cargarPartidas(String usuarioId) {
    return PartidasService.cargarPartidas(usuarioId);
  }

  @override
  Future<List<Partida>> obtenerPartidas() async {
    return PartidasService.obtenerPartidas();
  }

  @override
  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) {
    return PartidasService.crearPartida(
      genero,
      incluirUnisex: incluirUnisex,
      nombre: nombre,
    );
  }

  @override
  Future<void> eliminarPartida(Partida partida) {
    return PartidasService.eliminarPartida(partida.id);
  }
}
