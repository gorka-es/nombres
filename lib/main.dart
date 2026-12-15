import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_dependencies.dart';
import 'data/supabase/invitaciones_supabase_repository.dart';
import 'screens/acceso_screen.dart';
import 'screens/perfil_screen.dart';
import 'screens/inicio_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.url.isEmpty || SupabaseConfig.publishableKey.isEmpty) {
    throw Exception('Faltan las credenciales de Supabase.');
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final dependencies = AppDependencies.supabase();

  // El catálogo de nombres continúa cargándose desde los CSV incluidos
  // en la aplicación. Las partidas y elecciones se cargan desde Supabase.
  await dependencies.nombres.cargarNombres();

  runApp(MiAplicacion(dependencies: dependencies));
}

class MiAplicacion extends StatefulWidget {
  final AppDependencies dependencies;

  // Se conserva por compatibilidad con el test existente.
  // La aplicación ya no obtiene este valor del almacenamiento local.
  final String? nombreGuardado;

  const MiAplicacion({
    super.key,
    required this.dependencies,
    this.nombreGuardado,
  });

  @override
  State<MiAplicacion> createState() => _MiAplicacionState();
}

class _MiAplicacionState extends State<MiAplicacion> {
  String? _usuarioIdPerfil;
  Future<String?>? _perfilFuture;

  String? _usuarioIdPartidas;
  Future<void>? _partidasFuture;

  Future<String?> _obtenerFuturePerfil(String usuarioId) {
    if (_usuarioIdPerfil != usuarioId || _perfilFuture == null) {
      _usuarioIdPerfil = usuarioId;
      _perfilFuture = widget.dependencies.auth.obtenerNombrePerfil();
    }

    return _perfilFuture!;
  }

  Future<void> _obtenerFuturePartidas(String usuarioId) {
    if (_usuarioIdPartidas != usuarioId || _partidasFuture == null) {
      _usuarioIdPartidas = usuarioId;
      _partidasFuture = _cargarDatosUsuario(usuarioId);
    }

    return _partidasFuture!;
  }

  Future<void> _cargarDatosUsuario(String usuarioId) async {
    await widget.dependencies.partidas.cargarPartidas(usuarioId);
    await widget.dependencies.elecciones.cargarElecciones(usuarioId);
  }

  void _perfilGuardado() {
    setState(() {
      _perfilFuture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nombres',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: StreamBuilder<void>(
        stream: widget.dependencies.auth.cambiosAutenticacion,
        builder: (context, snapshot) {
          if (!widget.dependencies.auth.estaAutenticado) {
            _usuarioIdPerfil = null;
            _perfilFuture = null;
            _usuarioIdPartidas = null;
            _partidasFuture = null;

            return AccesoScreen(authRepository: widget.dependencies.auth);
          }

          final usuarioId = widget.dependencies.auth.usuarioId;

          if (usuarioId == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return FutureBuilder<String?>(
            future: _obtenerFuturePerfil(usuarioId),
            builder: (context, perfilSnapshot) {
              if (perfilSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  backgroundColor: AppTheme.marfil,
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (perfilSnapshot.hasError) {
                return Scaffold(
                  backgroundColor: AppTheme.marfil,
                  body: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'No se ha podido cargar tu perfil.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.textoPrincipal,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _perfilFuture = null;
                              });
                            },
                            child: const Text('Volver a intentar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final nombrePerfil = perfilSnapshot.data?.trim();

              if (nombrePerfil == null || nombrePerfil.isEmpty) {
                return PerfilScreen(
                  authRepository: widget.dependencies.auth,
                  nombreInicial: widget.nombreGuardado,
                  onPerfilGuardado: _perfilGuardado,
                );
              }

              return FutureBuilder<void>(
                future: _obtenerFuturePartidas(usuarioId),
                builder: (context, partidasSnapshot) {
                  if (partidasSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Scaffold(
                      backgroundColor: AppTheme.marfil,
                      body: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (partidasSnapshot.hasError) {
                    return Scaffold(
                      backgroundColor: AppTheme.marfil,
                      body: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'No se han podido cargar tus partidas.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppTheme.textoPrincipal,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _partidasFuture = null;
                                  });
                                },
                                child: const Text('Volver a intentar'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return InicioScreen(
                    nombre: nombrePerfil,
                    partidasRepository: widget.dependencies.partidas,
                    nombresRepository: widget.dependencies.nombres,
                    eleccionesRepository: widget.dependencies.elecciones,
                    authRepository: widget.dependencies.auth,
                    invitacionesRepository: InvitacionesSupabaseRepository(
                      supabase: Supabase.instance.client,
                    ),
                  );
                },
              );
            },
          );
        },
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
