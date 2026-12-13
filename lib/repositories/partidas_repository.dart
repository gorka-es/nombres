import '../models/partida.dart';

abstract class PartidasRepository {
  Future<void> cargarPartidas(String usuarioId);

  Future<List<Partida>> obtenerPartidas();

  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  });

  Future<void> eliminarPartida(Partida partida);
}
