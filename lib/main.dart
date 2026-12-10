
import 'package:material_ui/material_ui.dart';

import 'app_dependencies.dart';
import 'screens/bienvenida_screen.dart';
import 'screens/inicio_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dependencies = AppDependencies.local();

  final nombre = await dependencies.almacenamiento.obtenerNombre();

  await dependencies.partidas.cargarPartidas();
  await dependencies.nombres.cargarNombres();
  await dependencies.elecciones.cargarElecciones();

  runApp(
    MiAplicacion(
      nombreGuardado: nombre,
      dependencies: dependencies,
    ),
  );
}

class MiAplicacion extends StatelessWidget {
  final String? nombreGuardado;
  final AppDependencies dependencies;

  const MiAplicacion({
    super.key,
    this.nombreGuardado,
    required this.dependencies,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nombres',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: nombreGuardado == null || nombreGuardado!.isEmpty
          ? BienvenidaScreen(
              almacenamiento: dependencies.almacenamiento,
              partidasRepository: dependencies.partidas,
              nombresRepository: dependencies.nombres,
              eleccionesRepository: dependencies.elecciones,
            )
          : InicioScreen(
              nombre: nombreGuardado!,
              partidasRepository: dependencies.partidas,
              nombresRepository: dependencies.nombres,
              eleccionesRepository: dependencies.elecciones,
            ),
    );
  }
}
