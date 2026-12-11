import 'package:material_ui/material_ui.dart';

import 'app_dependencies.dart';
import 'screens/bienvenida_screen.dart';
import 'screens/inicio_screen.dart';
import 'theme/app_theme.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.url.isEmpty || SupabaseConfig.publishableKey.isEmpty) {
    throw Exception('Faltan las credenciales de Supabase.');
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final dependencies = AppDependencies.local();

  final nombre = await dependencies.almacenamiento.obtenerNombre();

  await dependencies.partidas.cargarPartidas();
  await dependencies.nombres.cargarNombres();
  await dependencies.elecciones.cargarElecciones();

  runApp(MiAplicacion(nombreGuardado: nombre, dependencies: dependencies));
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

class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
}
