
import 'data/local/almacenamiento_local_repository.dart';
import 'data/local/elecciones_local_repository.dart';
import 'data/local/nombres_local_repository.dart';
import 'data/local/partidas_local_repository.dart';
import 'repositories/almacenamiento_repository.dart';
import 'repositories/elecciones_repository.dart';
import 'repositories/nombres_repository.dart';
import 'repositories/partidas_repository.dart';

class AppDependencies {
  final PartidasRepository partidas;
  final EleccionesRepository elecciones;
  final NombresRepository nombres;
  final AlmacenamientoRepository almacenamiento;

  const AppDependencies({
    required this.partidas,
    required this.elecciones,
    required this.nombres,
    required this.almacenamiento,
  });

  factory AppDependencies.local() {
    return AppDependencies(
      partidas: PartidasLocalRepository(),
      elecciones: EleccionesLocalRepository(),
      nombres: NombresLocalRepository(),
      almacenamiento: AlmacenamientoLocalRepository(),
    );
  }
}
