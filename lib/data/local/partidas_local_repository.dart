
import '../../models/partida.dart';
import '../../repositories/partidas_repository.dart';
import '../../services/partidas_service.dart';

class PartidasLocalRepository implements PartidasRepository {
  @override
  Future<void> cargarPartidas() {
    return PartidasService.cargarPartidas();
  }

  @override
  Future<List<Partida>> obtenerPartidas() async {
    return PartidasService.obtenerPartidas();
  }

  @override
  Future<Partida> crearPartida(String genero) {
    return PartidasService.crearPartida(genero);
  }

  @override
  Future<void> eliminarPartida(Partida partida) {
    return PartidasService.eliminarPartida(partida.id);
  }
}
