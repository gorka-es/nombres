import '../models/nombre.dart';

abstract class NombresRepository {
  Future<void> cargarNombres();

  Future<List<Nombre>> obtenerMasculinos();

  Future<List<Nombre>> obtenerFemeninos();

  Future<bool> estanCargados();

  Future<List<Nombre>> obtenerUnisex();
}
