
abstract class AlmacenamientoRepository {
  Future<String?> obtenerNombre();

  Future<void> guardarNombre(String nombre);
}
