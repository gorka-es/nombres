import 'package:flutter/material.dart';
import 'screens/bienvenida_screen.dart';
import 'screens/inicio_screen.dart';
import 'services/almacenamiento_service.dart';
import 'theme/app_theme.dart';
import 'services/partidas_service.dart';
import 'services/nombres_service.dart';
import 'services/elecciones_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final nombre = await AlmacenamientoService.obtenerNombre();

  await PartidasService.cargarPartidas();

  await NombresService.cargarNombres();

  await EleccionesService.cargarElecciones();

  runApp(MiAplicacion(nombreGuardado: nombre));
}

class MiAplicacion extends StatelessWidget {
  final String? nombreGuardado;

  const MiAplicacion({
    super.key,
    this.nombreGuardado,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nombres',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: nombreGuardado == null || nombreGuardado!.isEmpty
          ? const BienvenidaScreen()
          : InicioScreen(nombre: nombreGuardado!),
    );
  }
}