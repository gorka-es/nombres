import '../models/partida.dart';

abstract class PartidasRepository {
  Future<void> cargarPartidas();

  Future<List<Partida>> obtenerPartidas();

  Future<Partida> crearPartida(String genero, {bool incluirUnisex = false});

  Future<void> eliminarPartida(Partida partida);
}
