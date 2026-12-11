import '../../models/nombre.dart';
import '../../repositories/nombres_repository.dart';
import '../../services/nombres_service.dart';

class NombresLocalRepository implements NombresRepository {
  @override
  Future<void> cargarNombres() {
    return NombresService.cargarNombres();
  }

  @override
  Future<List<Nombre>> obtenerMasculinos() async {
    return NombresService.obtenerMasculinos();
  }

  @override
  Future<List<Nombre>> obtenerFemeninos() async {
    return NombresService.obtenerFemeninos();
  }

  @override
  Future<bool> estanCargados() async {
    return NombresService.estanCargados;
  }

  @override
  Future<List<Nombre>> obtenerUnisex() async {
    return NombresService.obtenerUnisex();
  }
}
