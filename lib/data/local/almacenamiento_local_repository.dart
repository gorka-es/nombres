
import '../../repositories/almacenamiento_repository.dart';
import '../../services/almacenamiento_service.dart';

class AlmacenamientoLocalRepository
    implements AlmacenamientoRepository {
  @override
  Future<String?> obtenerNombre() {
    return AlmacenamientoService.obtenerNombre();
  }

  @override
  Future<void> guardarNombre(String nombre) {
    return AlmacenamientoService.guardarNombre(nombre);
  }
}
