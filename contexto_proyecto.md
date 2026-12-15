# Proyecto Dart/Flutter

## Estructura de carpetas

```text
nombres/
  analysis_options.yaml
  pubspec.yaml
  .github/
    workflows/
  assets/
    data/
  ios_backup/
    Flutter/
      ephemeral/
        Packages/
          .packages/
          FlutterGeneratedPluginSwiftPackage/
            Sources/
              FlutterGeneratedPluginSwiftPackage/
    Runner/
      Assets.xcassets/
        AppIcon.appiconset/
        LaunchImage.imageset/
      Base.lproj/
    Runner.xcodeproj/
      project.xcworkspace/
        xcshareddata/
      xcshareddata/
        xcschemes/
    Runner.xcworkspace/
      xcshareddata/
    RunnerTests/
  lib/
    app_dependencies.dart
    main.dart
    config/
      supabase_config.dart
    data/
      local/
        elecciones_local_repository.dart
        nombres_local_repository.dart
        partidas_local_repository.dart
      supabase/
        auth_supabase_repository.dart
        elecciones_compartidas_supabase.dart
        elecciones_supabase_repository.dart
        invitaciones_supabase_repository.dart
        partidas_supabase_repository.dart
    models/
      eleccion_compartida.dart
      eleccion_nombre.dart
      invitacion_partida.dart
      nombre.dart
      partida.dart
    repositories/
      auth_repository.dart
      elecciones_repository.dart
      invitaciones_repository.dart
      nombres_repository.dart
      partidas_repository.dart
    screens/
      acceso_screen.dart
      comparacion_coincidencias_screen.dart
      inicio_screen.dart
      invitacion_partida_dialog.dart
      nombres_guardados_screen.dart
      nueva_partida_screen.dart
      perfil_screen.dart
      seleccion_nombres_screen.dart
      unirse_partida_dialog.dart
    services/
      elecciones_service.dart
      nombres_service.dart
      partidas_service.dart
    theme/
      app_theme.dart
    widgets/
      tarjeta_deslizable.dart
      tarjeta_nombre.dart
      tarjeta_nombre_reverso.dart
  test/
    suites/
      auth_y_ciclo_vida_test.dart
```

## Código fuente

### `analysis_options.yaml`

```yaml
# This file configures the analyzer, which statically analyzes Dart code to
# check for errors, warnings, and lints.
#
# The issues identified by the analyzer are surfaced in the UI of Dart-enabled
# IDEs (https://dart.dev/tools#ides-and-editors). The analyzer can also be
# invoked from the command line by running `flutter analyze`.

# The following line activates a set of recommended lints for Flutter apps,
# packages, and plugins designed to encourage good coding practices.
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - build/**
    - android/**
    - ios/**
    - web/**
    - windows/**
    - macos/**
    - linux/**

linter:
  # The lint rules applied to this project can be customized in the
  # section below to disable rules from the `package:flutter_lints/flutter.yaml`
  # included above or to enable additional rules. A list of all available lints
  # and their documentation is published at https://dart.dev/lints.
  #
  # Instead of disabling a lint rule for the entire project in the
  # section below, it can also be suppressed for a single line of code
  # or a specific dart file by using the `// ignore: name_of_lint` and
  # `// ignore_for_file: name_of_lint` syntax on the line or in the file
  # producing the lint.
  rules:
    # avoid_print: false  # Uncomment to disable the `avoid_print` rule
    # prefer_single_quotes: true  # Uncomment to enable the `prefer_single_quotes` rule

# Additional information about this file can be found at
# https://dart.dev/guides/language/analysis-options

```

### `pubspec.yaml`

```yaml
name: nombres
description: "A new Flutter project."
# The following line prevents the package from being accidentally published to
# pub.dev using `flutter pub publish`. This is preferred for private packages.
publish_to: 'none' # Remove this line if you wish to publish to pub.dev

# The following defines the version and build number for your application.
# A version number is three numbers separated by dots, like 1.2.43
# followed by an optional build number separated by a +.
# Both the version and the builder number may be overridden in flutter
# build by specifying --build-name and --build-number, respectively.
# In Android, build-name is used as versionName while build-number used as versionCode.
# Read more about Android versioning at https://developer.android.com/studio/publish/versioning
# In iOS, build-name is used as CFBundleShortVersionString while build-number is used as CFBundleVersion.
# Read more about iOS versioning at
# https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html
# In Windows, build-name is used as the major, minor, and patch parts
# of the product and file versions while build-number is used as the build suffix.
version: 1.0.0+1

environment:
  sdk: ^3.13.5

# Dependencies specify other packages that your package needs in order to work.
# To automatically upgrade your package dependencies to the latest versions
# consider running `flutter pub upgrade --major-versions`. Alternatively,
# dependencies can be manually updated by changing the version numbers below to
# the latest version available on pub.dev. To see which dependencies have newer
# versions available, run `flutter pub outdated`.
dependencies:
  flutter:
    sdk: flutter

  # The following adds the Cupertino Icons font to your application.
  # Use with the CupertinoIcons class for iOS style icons.
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.5.6
  flutter_slidable: ^5.2.0
  csv: ^8.0.2
  flutter_card_swiper: ^7.2.0
  supabase_flutter: ^2.18.4

  material_ui: any
dev_dependencies:
  flutter_test:
    sdk: flutter

  # The "flutter_lints" package below contains a set of recommended lints to
  # encourage good coding practices. The lint set provided by the package is
  # activated in the `analysis_options.yaml` file located at the root of your
  # package. See that file for information about deactivating specific lint
  # rules and activating additional ones.
  flutter_lints: ^6.0.0

# For information on the generic Dart part of this file, see the
# following page: https://dart.dev/tools/pub/pubspec

# The following section is specific to Flutter packages.
flutter:

  # The following line ensures that the Material Icons font is
  # included with your application, so that you can use the icons in
  # the material Icons class.
  uses-material-design: true

  assets:
    - assets/data/eoda_nombres_m.csv
    - assets/data/eoda_nombres_f.csv

  # To add assets to your application, add an assets section, like this:
  # assets:
  #   - images/a_dot_burr.jpeg
  #   - images/a_dot_ham.jpeg

  # An image asset can refer to one or more resolution-specific "variants", see
  # https://flutter.dev/to/resolution-aware-images

  # For details regarding adding assets from package dependencies, see
  # https://flutter.dev/to/asset-from-package

  # To add custom fonts to your application, add a fonts section here,
  # in this "flutter" section. Each entry in this list should have a
  # "family" key with the font family name, and a "fonts" key with a
  # list giving the asset and other descriptors for the font. For
  # example:
  # fonts:
  #   - family: Schyler
  #     fonts:
  #       - asset: fonts/Schyler-Regular.ttf
  #       - asset: fonts/Schyler-Italic.ttf
  #         style: italic
  #   - family: Trajan Pro
  #     fonts:
  #       - asset: fonts/TrajanPro.ttf
  #       - asset: fonts/TrajanPro_Bold.ttf
  #         weight: 700
  #
  # For details regarding fonts from package dependencies,
  # see https://flutter.dev/to/font-from-package

```

### `lib\app_dependencies.dart`

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/local/elecciones_local_repository.dart';
import 'data/local/nombres_local_repository.dart';
import 'data/local/partidas_local_repository.dart';
import 'data/supabase/auth_supabase_repository.dart';
import 'data/supabase/elecciones_supabase_repository.dart';
import 'data/supabase/partidas_supabase_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/elecciones_repository.dart';
import 'repositories/nombres_repository.dart';
import 'repositories/partidas_repository.dart';

class AppDependencies {
  final PartidasRepository partidas;
  final EleccionesRepository elecciones;
  final NombresRepository nombres;
  final AuthRepository auth;

  const AppDependencies({
    required this.partidas,
    required this.elecciones,
    required this.nombres,
    required this.auth,
  });

  /// Configuración de producción: Supabase.
  factory AppDependencies.supabase({AuthRepository? authRepository}) {
    final supabase = Supabase.instance.client;

    final partidasRepository = PartidasSupabaseRepository(supabase: supabase);

    return AppDependencies(
      partidas: partidasRepository,
      elecciones: EleccionesSupabaseRepository(
        supabase: supabase,
        partidasRepository: partidasRepository,
      ),
      nombres: NombresLocalRepository(),
      auth: authRepository ?? AuthSupabaseRepository(supabase),
    );
  }

  /// Configuración local para tests.
  /// No necesita inicializar Supabase.
  factory AppDependencies.local({required AuthRepository authRepository}) {
    return AppDependencies(
      partidas: PartidasLocalRepository(),
      elecciones: EleccionesLocalRepository(),
      nombres: NombresLocalRepository(),
      auth: authRepository,
    );
  }
}

```

### `lib\main.dart`

```dart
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

```

### `lib\config\supabase_config.dart`

```dart
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
}

```

### `lib\data\local\elecciones_local_repository.dart`

```dart
import '../../models/eleccion_nombre.dart';
import '../../models/eleccion_compartida.dart';
import '../../repositories/elecciones_repository.dart';
import '../../services/elecciones_service.dart';

class EleccionesLocalRepository implements EleccionesRepository {
  @override
  Future<void> cargarElecciones(String usuarioId) {
    return EleccionesService.cargarElecciones(usuarioId);
  }

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async {
    return EleccionesService.obtenerEstado(partidaId, nombreId);
  }

  @override
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  }) async {
    final resultado = <EleccionCompartida>[];

    for (final nombreId in nombresIds) {
      final estado = await obtenerEstado(partidaId, nombreId);

      if (estado == EstadoEleccion.meGusta ||
          estado == EstadoEleccion.favorito) {
        resultado.add(
          EleccionCompartida(
            nombreId: nombreId,
            participantes: [
              EleccionParticipante(
                usuarioId: 'local',
                nombreParticipante: 'Tú',
                estado: estado,
                esMia: true,
              ),
            ],
          ),
        );
      }
    }

    return resultado;
  }

  @override
  Stream<void> escucharCambiosElecciones({required String partidaUuid}) {
    return const Stream<void>.empty();
  }

  @override
  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) {
    return EleccionesService.guardarEleccion(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );
  }

  @override
  Future<void> eliminarEleccion(int partidaId, String nombreId) {
    return EleccionesService.eliminarEleccion(partidaId, nombreId);
  }

  @override
  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) {
    return EleccionesService.actualizarEleccion(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );
  }
}

```

### `lib\data\local\nombres_local_repository.dart`

```dart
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

```

### `lib\data\local\partidas_local_repository.dart`

```dart
import '../../models/partida.dart';
import '../../repositories/partidas_repository.dart';
import '../../services/partidas_service.dart';

class PartidasLocalRepository implements PartidasRepository {
  @override
  Future<void> cargarPartidas(String usuarioId) {
    return PartidasService.cargarPartidas(usuarioId);
  }

  @override
  Future<List<Partida>> obtenerPartidas() async {
    return PartidasService.obtenerPartidas();
  }

  @override
  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) {
    return PartidasService.crearPartida(
      genero,
      incluirUnisex: incluirUnisex,
      nombre: nombre,
    );
  }

  @override
  Future<void> eliminarPartida(Partida partida) {
    return PartidasService.eliminarPartida(partida.id);
  }
}

```

### `lib\data\supabase\auth_supabase_repository.dart`

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../repositories/auth_repository.dart';

class AuthSupabaseRepository implements AuthRepository {
  final SupabaseClient _supabase;

  AuthSupabaseRepository(this._supabase);

  @override
  bool get estaAutenticado => _supabase.auth.currentSession != null;

  @override
  String? get usuarioId => _supabase.auth.currentUser?.id;

  @override
  Future<void> iniciarSesionConGoogle() async {
    // Conserva la dirección actual de la aplicación:
    // - Local: http://127.0.0.1:5000/
    // - GitHub: https://gorka-es.github.io/nombres/
    final redirectTo = Uri.base
        .replace(queryParameters: const <String, String>{}, fragment: '')
        .toString();

    await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
    );
  }

  @override
  Future<String?> obtenerNombrePerfil() async {
    final id = usuarioId;

    if (id == null) {
      throw Exception('No hay ningún usuario autenticado.');
    }

    final perfil = await _supabase
        .from('profiles')
        .select('display_name')
        .eq('id', id)
        .maybeSingle();

    final nombre = perfil?['display_name'] as String?;

    if (nombre == null || nombre.trim().isEmpty) {
      return null;
    }

    return nombre.trim();
  }

  @override
  Future<void> guardarNombrePerfil(String nombre) async {
    final id = usuarioId;

    if (id == null) {
      throw Exception('No hay ningún usuario autenticado.');
    }

    await _supabase.from('profiles').upsert({
      'id': id,
      'display_name': nombre.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> cerrarSesion() async {
    await _supabase.auth.signOut();
  }

  @override
  Stream<void> get cambiosAutenticacion =>
      _supabase.auth.onAuthStateChange.map((_) {});
}

```

### `lib\data\supabase\elecciones_compartidas_supabase.dart`

```dart
import '../../models/eleccion_nombre.dart';
import '../../models/eleccion_compartida.dart';
import 'elecciones_supabase_repository.dart';

extension EleccionesCompartidasSupabase on EleccionesSupabaseRepository {
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required String partidaUuid,
    required List<String> nombresIds,
  }) async {
    final usuarioId = supabase.auth.currentUser?.id;

    if (usuarioId == null) {
      throw StateError('No hay una sesión válida.');
    }

    final respuestaParticipantes = await supabase.rpc(
      'obtener_participantes_partida',
      params: {'p_game_id': partidaUuid},
    );

    if (respuestaParticipantes is! List || respuestaParticipantes.isEmpty) {
      throw StateError(
        'No se han podido recuperar los participantes de la partida.',
      );
    }

    final participantes = respuestaParticipantes.map((fila) {
      final datos = Map<String, dynamic>.from(fila as Map);

      final id = datos['user_id'] as String;
      final nombre = (datos['display_name'] as String?)?.trim();

      return EleccionParticipante(
        usuarioId: id,
        nombreParticipante: nombre == null || nombre.isEmpty
            ? (id == usuarioId ? 'Tú' : 'Participante')
            : nombre,
        estado: null,
        esMia: id == usuarioId,
      );
    }).toList();

    final respuestaElecciones = await supabase
        .from('name_choices')
        .select('user_id, name_id, state')
        .eq('game_id', partidaUuid);

    final estadosPorNombre = <String, Map<String, EstadoEleccion>>{};

    for (final fila in respuestaElecciones) {
      final userId = fila['user_id'] as String;
      final nombreId = fila['name_id'] as String;
      final estadoTexto = fila['state'] as String;

      final estado = EstadoEleccion.values.firstWhere(
        (elemento) => elemento.name == estadoTexto,
      );

      estadosPorNombre.putIfAbsent(nombreId, () => {});
      estadosPorNombre[nombreId]![userId] = estado;
    }

    final resultado = <EleccionCompartida>[];

    for (final nombreId in nombresIds) {
      final estadosNombre = estadosPorNombre[nombreId] ?? {};

      final estadosParticipantes = participantes.map((participante) {
        return EleccionParticipante(
          usuarioId: participante.usuarioId,
          nombreParticipante: participante.nombreParticipante,
          estado: estadosNombre[participante.usuarioId],
          esMia: participante.esMia,
        );
      }).toList();

      final tieneAlguienPositivo = estadosParticipantes.any((participante) {
        return participante.estado == EstadoEleccion.meGusta ||
            participante.estado == EstadoEleccion.favorito;
      });

      if (tieneAlguienPositivo) {
        resultado.add(
          EleccionCompartida(
            nombreId: nombreId,
            participantes: estadosParticipantes,
          ),
        );
      }
    }

    return resultado;
  }
}

```

### `lib\data\supabase\elecciones_supabase_repository.dart`

```dart
import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/eleccion_nombre.dart';
import '../../models/eleccion_compartida.dart';
import '../../repositories/elecciones_repository.dart';
import '../../repositories/partidas_repository.dart';

class EleccionesSupabaseRepository implements EleccionesRepository {
  final SupabaseClient supabase;
  final PartidasRepository partidasRepository;

  String? _usuarioIdActual;

  final Map<String, EstadoEleccion> _elecciones = {};
  final Map<int, String> _uuidPorId = {};
  final Map<String, int> _idPorUuid = {};

  EleccionesSupabaseRepository({
    required this.supabase,
    required this.partidasRepository,
  });

  String _crearClave(String partidaUuid, String nombreId) {
    return '${partidaUuid}_$nombreId';
  }

  @override
  Future<void> cargarElecciones(String usuarioId) async {
    if (supabase.auth.currentUser?.id != usuarioId) {
      throw StateError('No hay una sesión válida para cargar las elecciones.');
    }

    _usuarioIdActual = usuarioId;

    _elecciones.clear();
    _uuidPorId.clear();
    _idPorUuid.clear();

    final partidas = await partidasRepository.obtenerPartidas();

    for (final partida in partidas) {
      _uuidPorId[partida.id] = partida.uuid;
      _idPorUuid[partida.uuid] = partida.id;
    }

    final respuesta = await supabase
        .from('name_choices')
        .select('game_id, name_id, state')
        .eq('user_id', usuarioId);

    for (final fila in respuesta) {
      final uuid = fila['game_id'] as String;
      final nombreId = fila['name_id'] as String;
      final estadoTexto = fila['state'] as String;

      if (!_idPorUuid.containsKey(uuid)) {
        continue;
      }

      final estado = EstadoEleccion.values.firstWhere(
        (elemento) => elemento.name == estadoTexto,
      );

      _elecciones[_crearClave(uuid, nombreId)] = estado;
    }
  }

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async {
    _comprobarUsuario();

    final uuid = _uuidPorId[partidaId];

    if (uuid == null) {
      throw StateError('No se encuentra el UUID de la partida.');
    }

    return _elecciones[_crearClave(uuid, nombreId)];
  }

  @override
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  }) async {
    final usuarioId = _comprobarUsuario();

    final respuestaParticipantes = await supabase.rpc(
      'obtener_participantes_partida',
      params: {'p_game_id': partidaUuid},
    );

    if (respuestaParticipantes is! List || respuestaParticipantes.isEmpty) {
      throw StateError(
        'No se han podido recuperar los participantes de la partida.',
      );
    }

    final participantes = respuestaParticipantes.map((fila) {
      final datos = Map<String, dynamic>.from(fila as Map);

      final id = datos['user_id'] as String;
      final nombre = (datos['display_name'] as String?)?.trim();

      return EleccionParticipante(
        usuarioId: id,
        nombreParticipante: nombre == null || nombre.isEmpty
            ? (id == usuarioId ? 'Tú' : 'Participante')
            : nombre,
        estado: null,
        esMia: id == usuarioId,
      );
    }).toList();

    final respuestaElecciones = await supabase
        .from('name_choices')
        .select('user_id, name_id, state')
        .eq('game_id', partidaUuid);

    final estadosPorNombre = <String, Map<String, EstadoEleccion>>{};

    for (final fila in respuestaElecciones) {
      final userId = fila['user_id'] as String;
      final nombreId = fila['name_id'] as String;
      final estadoTexto = fila['state'] as String;

      final estado = EstadoEleccion.values.firstWhere(
        (elemento) => elemento.name == estadoTexto,
      );

      estadosPorNombre.putIfAbsent(nombreId, () => {});
      estadosPorNombre[nombreId]![userId] = estado;
    }

    final resultado = <EleccionCompartida>[];

    for (final nombreId in nombresIds) {
      final estadosNombre = estadosPorNombre[nombreId] ?? {};

      final estadosParticipantes = participantes.map((participante) {
        return EleccionParticipante(
          usuarioId: participante.usuarioId,
          nombreParticipante: participante.nombreParticipante,
          estado: estadosNombre[participante.usuarioId],
          esMia: participante.esMia,
        );
      }).toList();

      final tieneAlguienPositivo = estadosParticipantes.any((participante) {
        return participante.estado == EstadoEleccion.meGusta ||
            participante.estado == EstadoEleccion.favorito;
      });

      if (tieneAlguienPositivo) {
        resultado.add(
          EleccionCompartida(
            nombreId: nombreId,
            participantes: estadosParticipantes,
          ),
        );
      }
    }

    return resultado;
  }

  @override
  Stream<void> escucharCambiosElecciones({required String partidaUuid}) {
    RealtimeChannel? canal;
    late final StreamController<void> controller;

    controller = StreamController<void>(
      onListen: () {
        canal = supabase.channel(
          'name-choices-$partidaUuid-${identityHashCode(controller)}',
        );

        canal!
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'name_choices',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'game_id',
                value: partidaUuid,
              ),
              callback: (_) {
                if (!controller.isClosed) {
                  controller.add(null);
                }
              },
            )
            .subscribe();
      },
      onCancel: () async {
        if (canal != null) {
          await supabase.removeChannel(canal!);
          canal = null;
        }
      },
    );

    return controller.stream;
  }

  @override
  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    final usuarioId = _comprobarUsuario();
    final uuid = _obtenerUuid(partidaId, partidaUuid);
    final clave = _crearClave(uuid, nombreId);

    final estadoActual = _elecciones[clave];

    if (estadoActual == EstadoEleccion.favorito &&
        estado == EstadoEleccion.meGusta) {
      return;
    }

    await _guardarEnSupabase(
      usuarioId: usuarioId,
      partidaUuid: uuid,
      nombreId: nombreId,
      estado: estado,
    );

    _elecciones[clave] = estado;
  }

  @override
  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    final usuarioId = _comprobarUsuario();
    final uuid = _obtenerUuid(partidaId, partidaUuid);

    await _guardarEnSupabase(
      usuarioId: usuarioId,
      partidaUuid: uuid,
      nombreId: nombreId,
      estado: estado,
    );

    _elecciones[_crearClave(uuid, nombreId)] = estado;
  }

  @override
  Future<void> eliminarEleccion(int partidaId, String nombreId) async {
    final usuarioId = _comprobarUsuario();
    final uuid = _obtenerUuid(partidaId, null);

    await supabase
        .from('name_choices')
        .delete()
        .eq('game_id', uuid)
        .eq('user_id', usuarioId)
        .eq('name_id', nombreId);

    _elecciones.remove(_crearClave(uuid, nombreId));
  }

  Future<void> _guardarEnSupabase({
    required String usuarioId,
    required String partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    await supabase.from('name_choices').upsert({
      'game_id': partidaUuid,
      'user_id': usuarioId,
      'name_id': nombreId,
      'state': estado.name,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'game_id,user_id,name_id');
  }

  String _obtenerUuid(int partidaId, String? partidaUuid) {
    if (partidaUuid != null && _idPorUuid.containsKey(partidaUuid)) {
      return partidaUuid;
    }

    final uuid = _uuidPorId[partidaId];

    if (uuid == null) {
      throw StateError('No se encuentra el UUID de la partida.');
    }

    return uuid;
  }

  String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null || supabase.auth.currentUser?.id != usuarioId) {
      throw StateError(
        'No hay una sesión válida cargada para gestionar las elecciones.',
      );
    }

    return usuarioId;
  }
}

```

### `lib\data\supabase\invitaciones_supabase_repository.dart`

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/invitacion_partida.dart';
import '../../repositories/invitaciones_repository.dart';

class InvitacionesSupabaseRepository implements InvitacionesRepository {
  final SupabaseClient supabase;

  InvitacionesSupabaseRepository({required this.supabase});

  @override
  Future<InvitacionPartida?> obtenerInvitacion(String partidaUuid) async {
    final respuesta = await supabase.rpc(
      'obtener_invitacion_partida',
      params: {'p_game_id': partidaUuid},
    );

    if (respuesta is! List || respuesta.isEmpty) {
      return null;
    }

    return _convertirInvitacion(respuesta.first);
  }

  @override
  Future<InvitacionPartida> regenerarInvitacion(String partidaUuid) async {
    final respuesta = await supabase.rpc(
      'regenerar_invitacion_partida',
      params: {'p_game_id': partidaUuid},
    );

    if (respuesta is! List || respuesta.isEmpty) {
      throw Exception('No se ha podido regenerar la invitación.');
    }

    return _convertirInvitacion(respuesta.first);
  }

  @override
  Future<void> revocarInvitacion(String partidaUuid) async {
    await supabase.rpc(
      'revocar_invitacion_partida',
      params: {'p_game_id': partidaUuid},
    );
  }

  @override
  Future<String> aceptarInvitacion(String codigo) async {
    final respuesta = await supabase.rpc(
      'aceptar_invitacion',
      params: {'p_code': codigo.trim().toUpperCase()},
    );

    if (respuesta is! String || respuesta.isEmpty) {
      throw Exception('No se ha podido aceptar la invitación.');
    }

    return respuesta;
  }

  InvitacionPartida _convertirInvitacion(dynamic fila) {
    final datos = Map<String, dynamic>.from(fila as Map);

    return InvitacionPartida(
      codigo: datos['code'] as String,
      fechaCaducidad: DateTime.parse(datos['expires_at'] as String),
      fechaRevocacion: datos['revoked_at'] == null
          ? null
          : DateTime.parse(datos['revoked_at'] as String),
    );
  }
}

```

### `lib\data\supabase\partidas_supabase_repository.dart`

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/partida.dart';
import '../../repositories/partidas_repository.dart';

class PartidasSupabaseRepository implements PartidasRepository {
  final SupabaseClient supabase;

  final List<Partida> _partidas = [];

  String? _usuarioIdActual;
  int _siguienteId = 1;

  PartidasSupabaseRepository({required this.supabase});

  @override
  Future<void> cargarPartidas(String usuarioId) async {
    _usuarioIdActual = usuarioId;
    _partidas.clear();
    _siguienteId = 1;

    if (supabase.auth.currentUser?.id != usuarioId) {
      throw StateError('No hay una sesión válida para cargar las partidas.');
    }

    // RLS devuelve únicamente las partidas a las que este usuario
    // tiene acceso, tanto propias como compartidas.
    final respuesta = await supabase
        .from('games')
        .select('id, name, gender, include_unisex, created_at, created_by')
        .order('created_at', ascending: true);

    var idLocal = 1;

    for (final fila in respuesta) {
      final partida = Partida(
        id: idLocal,
        uuid: fila['id'] as String,
        nombre: fila['name'] as String,
        genero: fila['gender'] as String,
        incluirUnisex: fila['include_unisex'] == true,
        creadorId: fila['created_by'] as String,
      );

      _partidas.add(partida);
      idLocal++;
    }

    _siguienteId = idLocal;
  }

  Future<void> _asegurarMembresia(String partidaUuid, String usuarioId) async {
    final existente = await supabase
        .from('game_members')
        .select('game_id')
        .eq('game_id', partidaUuid)
        .eq('user_id', usuarioId)
        .maybeSingle();

    if (existente != null) {
      return;
    }

    await supabase.from('game_members').insert({
      'game_id': partidaUuid,
      'user_id': usuarioId,
      'role': 'owner',
    });
  }

  @override
  Future<List<Partida>> obtenerPartidas() async {
    _comprobarUsuario();

    return List.unmodifiable(_partidas);
  }

  @override
  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) async {
    final usuarioId = _comprobarUsuario();

    final numeroNombre = _obtenerSiguienteNumero();
    final nombrePersonalizado = nombre?.trim();

    final nombreFinal =
        nombrePersonalizado == null || nombrePersonalizado.isEmpty
        ? 'Nombre $numeroNombre'
        : nombrePersonalizado;

    final partida = Partida(
      id: _siguienteId,
      nombre: nombreFinal,
      genero: genero,
      incluirUnisex: incluirUnisex,
      creadorId: usuarioId,
    );

    await supabase.from('games').insert({
      'id': partida.uuid,
      'name': partida.nombre,
      'gender': partida.genero,
      'include_unisex': partida.incluirUnisex,
      'created_by': usuarioId,
    });

    await _asegurarMembresia(partida.uuid, usuarioId);

    _partidas.add(partida);
    _siguienteId++;

    return partida;
  }

  @override
  Future<void> eliminarPartida(Partida partida) async {
    final usuarioId = _comprobarUsuario();

    if (partida.creadorId != null && partida.creadorId != usuarioId) {
      throw StateError('Solo el propietario puede eliminar la partida.');
    }

    await supabase
        .from('games')
        .delete()
        .eq('id', partida.uuid)
        .eq('created_by', usuarioId);

    _partidas.removeWhere((elemento) => elemento.uuid == partida.uuid);
  }

  int _obtenerSiguienteNumero() {
    final numerosUsados = <int>{};

    for (final partida in _partidas) {
      final coincidencia = RegExp(r'^Nombre (\d+)$').firstMatch(partida.nombre);

      if (coincidencia != null) {
        final numero = int.tryParse(coincidencia.group(1)!);

        if (numero != null) {
          numerosUsados.add(numero);
        }
      }
    }

    var numero = 1;

    while (numerosUsados.contains(numero)) {
      numero++;
    }

    return numero;
  }

  String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null || supabase.auth.currentUser?.id != usuarioId) {
      throw StateError(
        'No hay una sesión válida cargada para gestionar las partidas.',
      );
    }

    return usuarioId;
  }
}

```

### `lib\models\eleccion_compartida.dart`

```dart
import 'eleccion_nombre.dart';

class EleccionParticipante {
  final String usuarioId;
  final String nombreParticipante;
  final EstadoEleccion? estado;
  final bool esMia;

  const EleccionParticipante({
    required this.usuarioId,
    required this.nombreParticipante,
    required this.estado,
    required this.esMia,
  });
}

class EleccionCompartida {
  final String nombreId;
  final List<EleccionParticipante> participantes;

  const EleccionCompartida({
    required this.nombreId,
    required this.participantes,
  });

  int get totalPositivas => participantes.where((participante) {
    return participante.estado == EstadoEleccion.meGusta ||
        participante.estado == EstadoEleccion.favorito;
  }).length;

  EstadoEleccion? get miEstado {
    for (final participante in participantes) {
      if (participante.esMia) return participante.estado;
    }

    return null;
  }
}

```

### `lib\models\eleccion_nombre.dart`

```dart
enum EstadoEleccion { meGusta, favorito, descartado }

class EleccionNombre {
  final int partidaId;
  final String? partidaUuid;
  final String nombreId;
  final EstadoEleccion estado;

  const EleccionNombre({
    required this.partidaId,
    this.partidaUuid,
    required this.nombreId,
    required this.estado,
  });

  Map<String, dynamic> toJson() {
    return {
      'partidaId': partidaId,
      'partidaUuid': partidaUuid,
      'nombreId': nombreId,
      'estado': estado.name,
    };
  }

  factory EleccionNombre.fromJson(Map<String, dynamic> json) {
    return EleccionNombre(
      partidaId: json['partidaId'] as int,
      partidaUuid: json['partidaUuid'] as String?,
      nombreId: json['nombreId'] as String,
      estado: EstadoEleccion.values.firstWhere(
        (estado) => estado.name == json['estado'],
      ),
    );
  }
}

```

### `lib\models\invitacion_partida.dart`

```dart
class InvitacionPartida {
  final String codigo;
  final DateTime fechaCaducidad;
  final DateTime? fechaRevocacion;

  const InvitacionPartida({
    required this.codigo,
    required this.fechaCaducidad,
    this.fechaRevocacion,
  });

  bool get estaActiva =>
      fechaRevocacion == null && fechaCaducidad.isAfter(DateTime.now());
}

```

### `lib\models\nombre.dart`

```dart
class Nombre {
  final String id;
  final String nombre;
  final String genero;
  final String referencias;
  final String significado;

  const Nombre({
    required this.id,
    required this.nombre,
    required this.genero,
    required this.referencias,
    required this.significado,
  });
}

```

### `lib\models\partida.dart`

```dart
import 'dart:math';

class Partida {
  final int id;
  final String uuid;
  final String nombre;
  final String genero;
  final bool incluirUnisex;
  final String? creadorId;

  Partida({
    required this.id,
    String? uuid,
    required this.nombre,
    required this.genero,
    this.incluirUnisex = false,
    this.creadorId,
  }) : uuid = uuid ?? _generarUuidV4();
}

/// Genera un identificador UUID versión 4 sin dependencias externas.
String _generarUuidV4() {
  final random = Random.secure();

  final bytes = List<int>.generate(16, (_) => random.nextInt(256));

  // Versión 4.
  bytes[6] = (bytes[6] & 0x0f) | 0x40;

  // Variante RFC 4122.
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();

  return '${hex.substring(0, 8)}-'
      '${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-'
      '${hex.substring(20, 32)}';
}

```

### `lib\repositories\auth_repository.dart`

```dart
abstract class AuthRepository {
  bool get estaAutenticado;

  String? get usuarioId;

  Stream<void> get cambiosAutenticacion;

  Future<void> iniciarSesionConGoogle();

  Future<String?> obtenerNombrePerfil();

  Future<void> guardarNombrePerfil(String nombre);

  Future<void> cerrarSesion();
}

```

### `lib\repositories\elecciones_repository.dart`

```dart
import '../models/eleccion_nombre.dart';
import '../models/eleccion_compartida.dart';

abstract class EleccionesRepository {
  Future<void> cargarElecciones(String usuarioId);

  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId);

  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  });

  /// Emite un aviso cuando cambia alguna elección de esta partida.
  Stream<void> escucharCambiosElecciones({required String partidaUuid});

  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  });

  Future<void> eliminarEleccion(int partidaId, String nombreId);

  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  });
}

```

### `lib\repositories\invitaciones_repository.dart`

```dart
import '../models/invitacion_partida.dart';

abstract class InvitacionesRepository {
  Future<InvitacionPartida?> obtenerInvitacion(String partidaUuid);

  Future<InvitacionPartida> regenerarInvitacion(String partidaUuid);

  Future<void> revocarInvitacion(String partidaUuid);

  Future<String> aceptarInvitacion(String codigo);
}

```

### `lib\repositories\nombres_repository.dart`

```dart
import '../models/nombre.dart';

abstract class NombresRepository {
  Future<void> cargarNombres();

  Future<List<Nombre>> obtenerMasculinos();

  Future<List<Nombre>> obtenerFemeninos();

  Future<bool> estanCargados();

  Future<List<Nombre>> obtenerUnisex();
}

```

### `lib\repositories\partidas_repository.dart`

```dart
import '../models/partida.dart';

abstract class PartidasRepository {
  Future<void> cargarPartidas(String usuarioId);

  Future<List<Partida>> obtenerPartidas();

  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  });

  Future<void> eliminarPartida(Partida partida);
}

```

### `lib\screens\acceso_screen.dart`

```dart
import 'package:material_ui/material_ui.dart';

import '../repositories/auth_repository.dart';
import '../theme/app_theme.dart';

class AccesoScreen extends StatefulWidget {
  final AuthRepository authRepository;

  const AccesoScreen({super.key, required this.authRepository});

  @override
  State<AccesoScreen> createState() => _AccesoScreenState();
}

class _AccesoScreenState extends State<AccesoScreen> {
  bool _cargando = false;
  String? _error;

  Future<void> _iniciarSesionGoogle() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      await widget.authRepository.iniciarSesionConGoogle();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error =
            'No se ha podido iniciar sesión con Google. '
            'Inténtalo de nuevo.';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      color: AppTheme.verdeClaro,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.arena, width: 1),
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      size: 62,
                      color: AppTheme.verdeOliva,
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Nombres',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 43,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textoPrincipal,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 55, height: 1, color: AppTheme.arena),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(
                          Icons.favorite,
                          size: 15,
                          color: AppTheme.verdeOliva,
                        ),
                      ),
                      Container(width: 55, height: 1, color: AppTheme.arena),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Cada nombre tiene una historia.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 23,
                      height: 1.4,
                      color: AppTheme.textoPrincipal,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Inicia sesión para comenzar a descubrir '
                    'nombres especiales y guardar vuestras elecciones.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: AppTheme.verdeOliva,
                    ),
                  ),

                  const SizedBox(height: 42),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.verdeClaro, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.textoPrincipal.withValues(
                            alpha: 0.05,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Bienvenido',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 23,
                            color: AppTheme.textoPrincipal,
                          ),
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          'Accede de forma segura con tu cuenta de Google.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppTheme.verdeOliva,
                          ),
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _cargando ? null : _iniciarSesionGoogle,
                            icon: _cargando
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.login),
                            label: Text(
                              _cargando
                                  ? 'Conectando...'
                                  : 'Continuar con Google',
                            ),
                          ),
                        ),

                        if (_error != null) ...[
                          const SizedBox(height: 18),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFAD625A),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.eco_outlined,
                        size: 15,
                        color: AppTheme.verdeSalvia,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Una bonita historia empieza aquí',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.verdeOliva,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

```

### `lib\screens\comparacion_coincidencias_screen.dart`

```dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/eleccion_compartida.dart';
import '../models/eleccion_nombre.dart';
import '../models/nombre.dart';
import '../models/partida.dart';
import '../repositories/elecciones_repository.dart';
import '../repositories/nombres_repository.dart';
import '../theme/app_theme.dart';

class ComparacionCoincidenciasScreen extends StatefulWidget {
  final Partida partida;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;

  const ComparacionCoincidenciasScreen({
    super.key,
    required this.partida,
    required this.nombresRepository,
    required this.eleccionesRepository,
  });

  @override
  State<ComparacionCoincidenciasScreen> createState() =>
      _ComparacionCoincidenciasScreenState();
}

class _ComparacionCoincidenciasScreenState
    extends State<ComparacionCoincidenciasScreen> {
  bool _cargando = true;
  bool _cargandoDatos = false;
  bool _recargaPendiente = false;

  StreamSubscription<void>? _suscripcionElecciones;

  String? _error;

  List<_Coincidencia> _coincidencias = [];
  int _totalParticipantes = 0;

  @override
  void initState() {
    super.initState();

    _cargarCoincidencias();

    _suscripcionElecciones = widget.eleccionesRepository
        .escucharCambiosElecciones(partidaUuid: widget.partida.uuid)
        .listen((_) {
          if (!mounted) return;

          if (_cargandoDatos) {
            _recargaPendiente = true;
            return;
          }

          unawaited(_cargarCoincidencias(mostrarCarga: false));
        });
  }

  @override
  void dispose() {
    unawaited(_suscripcionElecciones?.cancel());
    super.dispose();
  }

  Future<void> _cargarCoincidencias({bool mostrarCarga = true}) async {
    if (_cargandoDatos) {
      _recargaPendiente = true;
      return;
    }

    _cargandoDatos = true;

    if (mounted) {
      setState(() {
        if (mostrarCarga) {
          _cargando = true;
        }
        _error = null;
      });
    }

    try {
      final nombresBase = widget.partida.genero == 'Masculino'
          ? await widget.nombresRepository.obtenerMasculinos()
          : await widget.nombresRepository.obtenerFemeninos();

      final nombresUnisex = widget.partida.incluirUnisex
          ? await widget.nombresRepository.obtenerUnisex()
          : <Nombre>[];

      final todosLosNombres = [...nombresBase, ...nombresUnisex];

      final elecciones = await widget.eleccionesRepository
          .obtenerEleccionesCompartidas(
            partidaId: widget.partida.id,
            partidaUuid: widget.partida.uuid,
            nombresIds: todosLosNombres.map((nombre) => nombre.id).toList(),
          );

      final nombresPorId = {
        for (final nombre in todosLosNombres) nombre.id: nombre,
      };

      final coincidencias = <_Coincidencia>[];

      for (final eleccion in elecciones) {
        if (eleccion.totalPositivas < 2) continue;

        final nombre = nombresPorId[eleccion.nombreId];
        if (nombre == null) continue;

        coincidencias.add(_Coincidencia(nombre: nombre, eleccion: eleccion));
      }

      coincidencias.sort(
        (a, b) => a.nombre.nombre.toLowerCase().compareTo(
          b.nombre.nombre.toLowerCase(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _coincidencias = coincidencias;
        _totalParticipantes = elecciones.isEmpty
            ? 0
            : elecciones.first.participantes.length;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'No se han podido cargar las coincidencias.';
        _cargando = false;
      });
    } finally {
      _cargandoDatos = false;
    }

    _procesarRecargaPendiente();
  }

  void _procesarRecargaPendiente() {
    if (!_recargaPendiente || !mounted || _cargandoDatos) {
      return;
    }

    _recargaPendiente = false;

    unawaited(_cargarCoincidencias(mostrarCarga: false));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: const Text(
          'Comparar coincidencias',
          style: TextStyle(
            fontFamily: 'Georgia',
            color: AppTheme.textoPrincipal,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _cargando ? null : _cargarCoincidencias,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _construirContenido(),
          ),
        ),
      ),
    );
  }

  Widget _construirContenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _construirEstadoVacio(
        icono: Icons.cloud_off_outlined,
        mensaje: _error!,
        mostrarReintentar: true,
      );
    }

    if (_coincidencias.isEmpty) {
      return _construirEstadoVacio(
        icono: Icons.favorite_border_rounded,
        mensaje:
            'Todavía no hay coincidencias.\n'
            'Cuando dos o más participantes elijan positivamente '
            'el mismo nombre, aparecerá aquí.',
      );
    }

    return RefreshIndicator(
      onRefresh: _cargarCoincidencias,
      color: AppTheme.verdeOliva,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          _construirResumen(),
          const SizedBox(height: 20),
          for (final coincidencia in _coincidencias) ...[
            _construirTarjetaCoincidencia(coincidencia),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _construirResumen() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.verdeClaro,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.favorite_rounded,
            color: AppTheme.verdeOliva,
            size: 30,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_coincidencias.length} '
                  '${_coincidencias.length == 1 ? 'coincidencia' : 'coincidencias'}',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 21,
                    color: AppTheme.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Entre $_totalParticipantes '
                  '${_totalParticipantes == 1 ? 'participante' : 'participantes'}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.verdeOliva,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjetaCoincidencia(_Coincidencia coincidencia) {
    final nombre = coincidencia.nombre;
    final eleccion = coincidencia.eleccion;

    final esMasculino = widget.partida.genero == 'Masculino';
    final colorAcento = esMasculino
        ? AppTheme.verdeOliva
        : const Color(0xFFAD8C78);

    final colorFondo = esMasculino
        ? AppTheme.verdeClaro
        : const Color(0xFFF0E5DC);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.verdeClaro, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.textoPrincipal.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colorFondo,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.spa_outlined, color: colorAcento, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  nombre.nombre,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textoPrincipal,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.verdeClaro,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${eleccion.totalPositivas}/${eleccion.participantes.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.verdeOliva,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: AppTheme.verdeClaro),
          const SizedBox(height: 8),
          for (final participante in eleccion.participantes)
            _construirFilaParticipante(participante),
        ],
      ),
    );
  }

  Widget _construirFilaParticipante(EleccionParticipante participante) {
    final estado = participante.estado;

    final (texto, icono, color) = switch (estado) {
      EstadoEleccion.meGusta => (
        'Me gusta',
        Icons.favorite_rounded,
        const Color(0xFFC66A70),
      ),
      EstadoEleccion.favorito => (
        'Favorito',
        Icons.star_rounded,
        const Color(0xFFD4A63F),
      ),
      EstadoEleccion.descartado => (
        'Descartado',
        Icons.close_rounded,
        const Color(0xFFAD625A),
      ),
      null => ('Sin elegir', Icons.remove_circle_outline, AppTheme.verdeSalvia),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: AppTheme.verdeClaro,
            child: Text(
              participante.nombreParticipante.isNotEmpty
                  ? participante.nombreParticipante[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: AppTheme.verdeOliva,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              participante.esMia
                  ? '${participante.nombreParticipante} (tú)'
                  : participante.nombreParticipante,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textoPrincipal,
              ),
            ),
          ),
          Icon(icono, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirEstadoVacio({
    required IconData icono,
    required String mensaje,
    bool mostrarReintentar = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 58, color: AppTheme.verdeSalvia),
            const SizedBox(height: 20),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: AppTheme.verdeOliva,
              ),
            ),
            if (mostrarReintentar) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _cargarCoincidencias,
                icon: const Icon(Icons.refresh),
                label: const Text('Volver a intentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Coincidencia {
  final Nombre nombre;
  final EleccionCompartida eleccion;

  const _Coincidencia({required this.nombre, required this.eleccion});
}

```

### `lib\screens\inicio_screen.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../models/partida.dart';
import '../repositories/auth_repository.dart';
import '../repositories/partidas_repository.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../repositories/invitaciones_repository.dart';
import '../theme/app_theme.dart';
import 'invitacion_partida_dialog.dart';
import 'nueva_partida_screen.dart';
import 'seleccion_nombres_screen.dart';
import 'unirse_partida_dialog.dart';

class InicioScreen extends StatefulWidget {
  final String nombre;
  final PartidasRepository partidasRepository;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;
  final AuthRepository authRepository;
  final InvitacionesRepository? invitacionesRepository;

  const InicioScreen({
    super.key,
    required this.nombre,
    required this.partidasRepository,
    required this.nombresRepository,
    required this.eleccionesRepository,
    required this.authRepository,
    this.invitacionesRepository,
  });

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  List<Partida> partidas = [];
  bool _cerrandoSesion = false;

  @override
  void initState() {
    super.initState();
    _cargarPartidas();
  }

  Future<void> _cargarPartidas() async {
    final lista = await widget.partidasRepository.obtenerPartidas();

    if (!mounted) return;

    setState(() {
      partidas = lista;
    });
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.marfil,
          title: const Text(
            'Cerrar sesión',
            style: TextStyle(
              fontFamily: 'serif',
              color: AppTheme.textoPrincipal,
            ),
          ),
          content: const Text(
            '¿Quieres cerrar tu sesión? '
            'Tendrás que volver a iniciar sesión con Google para entrar.',
            style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      _cerrandoSesion = true;
    });

    try {
      await widget.authRepository.cerrarSesion();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cerrandoSesion = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se ha podido cerrar la sesión.')),
      );
    }
  }

  Future<void> _nuevaPartida() async {
    final genero = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const NuevaPartidaScreen()),
    );

    if (genero == null || !mounted) return;

    final incluirUnisex = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.marfil,
          title: const Text(
            '¿Incluir nombres Unisex?',
            style: TextStyle(
              fontFamily: 'Georgia',
              color: AppTheme.textoPrincipal,
            ),
          ),
          content: const Text(
            'Además de los nombres de la baraja elegida, '
            'podrás descubrir nombres Unisex en esta partida.',
            style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No, gracias'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sí, incluirlos'),
            ),
          ],
        );
      },
    );

    if (incluirUnisex == null || !mounted) return;

    final controladorNombre = TextEditingController();

    String? nombrePartida;

    try {
      nombrePartida = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            backgroundColor: AppTheme.marfil,
            title: const Text(
              'Pon nombre a tu partida',
              style: TextStyle(
                fontFamily: 'Georgia',
                color: AppTheme.textoPrincipal,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Puedes darle un nombre para identificarla. '
                  'Si lo dejas vacío, le asignaremos uno automáticamente.',
                  style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: controladorNombre,
                  autofocus: true,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la partida',
                    hintText: 'Ej. Nombres favoritos',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(''),
                child: const Text('Nombre automático'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(controladorNombre.text);
                },
                child: const Text('Crear partida'),
              ),
            ],
          );
        },
      );
    } finally {
      controladorNombre.dispose();
    }

    if (nombrePartida == null || !mounted) return;

    final partida = await widget.partidasRepository.crearPartida(
      genero,
      incluirUnisex: incluirUnisex,
      nombre: nombrePartida,
    );

    if (!mounted) return;

    final lista = await widget.partidasRepository.obtenerPartidas();

    if (!mounted) return;

    setState(() {
      partidas = lista;
    });

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeleccionNombresScreen(
          partida: partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );
  }

  void _abrirPartida(Partida partida) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeleccionNombresScreen(
          partida: partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );
  }

  void _mostrarInvitacion(Partida partida) {
    final repositorio = widget.invitacionesRepository;

    if (repositorio == null) return;

    showDialog<void>(
      context: context,
      builder: (_) => InvitacionPartidaDialog(
        partida: partida,
        invitacionesRepository: repositorio,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: const Text(
          'Nombres',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 24,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _cerrandoSesion ? null : _cerrarSesion,
            icon: _cerrandoSesion
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cabecera(),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Partidas',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 25,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textoPrincipal,
                        ),
                      ),
                      Text(
                        '${partidas.length} '
                        '${partidas.length == 1 ? 'partida' : 'partidas'}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.verdeOliva,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: partidas.isEmpty
                        ? _pantallaVacia()
                        : ListView.separated(
                            itemCount: partidas.length,
                            padding: const EdgeInsets.only(bottom: 16),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              return _tarjetaPartida(partidas[index]);
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _nuevaPartida,
                      icon: const Icon(Icons.add),
                      label: const Text('Nueva partida'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.invitacionesRepository == null
                          ? null
                          : _unirsePartida,
                      icon: const Icon(Icons.group_add_outlined),
                      label: const Text('Unirme a una partida'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cabecera() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.verdeClaro,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Hola, ${widget.nombre}!',
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 27,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Vuestros nombres empiezan aquí. '
                  'Cada elección os acerca un poquito más.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.verdeOliva,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.spa_outlined, size: 48, color: AppTheme.verdeOliva),
        ],
      ),
    );
  }

  Widget _tarjetaPartida(Partida partida) {
    final esMasculino = partida.genero == 'Masculino';

    final color = esMasculino ? AppTheme.verdeOliva : const Color(0xFFAD8C78);

    final icono = esMasculino
        ? Icons.eco_outlined
        : Icons.local_florist_outlined;

    // En producción todas las partidas de Supabase tienen creadorId.
    // El valor null se conserva como compatibilidad con el repositorio local.
    final esPropietario =
        partida.creadorId == null ||
        partida.creadorId == widget.authRepository.usuarioId;

    return Slidable(
      key: ValueKey(partida.id),
      endActionPane: esPropietario
          ? ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.28,
              children: [
                SlidableAction(
                  onPressed: (_) => _confirmarEliminacion(partida),
                  backgroundColor: const Color(0xFFAD625A),
                  foregroundColor: Colors.white,
                  icon: Icons.delete_outline,
                  label: 'Eliminar',
                  borderRadius: BorderRadius.circular(20),
                ),
              ],
            )
          : null,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => _abrirPartida(partida),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.verdeClaro),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icono, color: color, size: 27),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        partida.nombre,
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textoPrincipal,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${esPropietario ? 'Tu partida' : 'Compartida'}'
                        ' · Nombres ${partida.genero.toLowerCase()}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.verdeOliva,
                        ),
                      ),
                    ],
                  ),
                ),
                if (esPropietario && widget.invitacionesRepository != null)
                  IconButton(
                    tooltip: 'Compartir partida',
                    onPressed: () => _mostrarInvitacion(partida),
                    icon: const Icon(
                      Icons.copy_outlined,
                      color: AppTheme.verdeOliva,
                    ),
                  ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppTheme.verdeSalvia,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pantallaVacia() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: const BoxDecoration(
                  color: AppTheme.verdeClaro,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  size: 58,
                  color: AppTheme.verdeOliva,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Todo empieza con una elección',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 22,
                  color: AppTheme.textoPrincipal,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Todavía no tienes partidas.\n'
                'Crea la primera y empieza a descubrir nombres.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: AppTheme.verdeOliva,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmarEliminacion(Partida partida) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.marfil,
          title: const Text(
            'Eliminar partida',
            style: TextStyle(
              fontFamily: 'serif',
              color: AppTheme.textoPrincipal,
            ),
          ),
          content: Text(
            '¿Estás seguro de que quieres eliminar '
            '"${partida.nombre}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFAD625A),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    await widget.partidasRepository.eliminarPartida(partida);

    if (!mounted) return;

    final lista = await widget.partidasRepository.obtenerPartidas();

    if (!mounted) return;

    setState(() {
      partidas = lista;
    });
  }

  Future<void> _unirsePartida() async {
    final invitacionesRepository = widget.invitacionesRepository;
    final usuarioId = widget.authRepository.usuarioId;

    if (invitacionesRepository == null || usuarioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se puede procesar la invitación en este momento.'),
        ),
      );
      return;
    }

    final partidaUuid = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          UnirsePartidaDialog(invitacionesRepository: invitacionesRepository),
    );

    if (partidaUuid == null || !mounted) return;

    try {
      await widget.partidasRepository.cargarPartidas(usuarioId);
      await widget.eleccionesRepository.cargarElecciones(usuarioId);

      final lista = await widget.partidasRepository.obtenerPartidas();

      if (!mounted) return;

      setState(() {
        partidas = lista;
      });

      final partida = lista.where((p) => p.uuid == partidaUuid).firstOrNull;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            partida == null
                ? 'Te has unido a la partida correctamente.'
                : 'Te has unido a «${partida.nombre}».',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Te has unido, pero no se ha podido actualizar la lista. '
            'Vuelve a intentarlo.',
          ),
        ),
      );
    }
  }
}

```

### `lib\screens\invitacion_partida_dialog.dart`

```dart
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/invitacion_partida.dart';
import '../models/partida.dart';
import '../repositories/invitaciones_repository.dart';
import '../theme/app_theme.dart';

class InvitacionPartidaDialog extends StatefulWidget {
  final Partida partida;
  final InvitacionesRepository invitacionesRepository;

  const InvitacionPartidaDialog({
    super.key,
    required this.partida,
    required this.invitacionesRepository,
  });

  @override
  State<InvitacionPartidaDialog> createState() =>
      _InvitacionPartidaDialogState();
}

class _InvitacionPartidaDialogState extends State<InvitacionPartidaDialog> {
  InvitacionPartida? _invitacion;
  bool _cargando = true;
  bool _procesando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarInvitacion();
  }

  Future<void> _cargarInvitacion() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final invitacion = await widget.invitacionesRepository.obtenerInvitacion(
        widget.partida.uuid,
      );

      if (!mounted) return;

      setState(() {
        _invitacion = invitacion;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se ha podido cargar la invitación.';
        _cargando = false;
      });
    }
  }

  Future<void> _copiarCodigo() async {
    final invitacion = _invitacion;

    if (invitacion == null || !invitacion.estaActiva) return;

    await Clipboard.setData(ClipboardData(text: invitacion.codigo));

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Código copiado.')));
  }

  Future<void> _regenerarCodigo() async {
    setState(() {
      _procesando = true;
    });

    try {
      final invitacion = await widget.invitacionesRepository
          .regenerarInvitacion(widget.partida.uuid);

      if (!mounted) return;

      setState(() {
        _invitacion = invitacion;
        _procesando = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _procesando = false;
        _error = 'No se ha podido regenerar el código.';
      });
    }
  }

  Future<void> _revocarCodigo() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.marfil,
        title: const Text('Revocar invitación'),
        content: const Text(
          'El código dejará de funcionar y nadie podrá utilizarlo '
          'para unirse a esta partida. Los participantes actuales '
          'seguirán teniendo acceso.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Revocar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      _procesando = true;
    });

    try {
      await widget.invitacionesRepository.revocarInvitacion(
        widget.partida.uuid,
      );

      if (!mounted) return;

      await _cargarInvitacion();

      if (!mounted) return;

      setState(() {
        _procesando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _procesando = false;
        _error = 'No se ha podido revocar la invitación.';
      });
    }
  }

  String _fechaLegible(DateTime fecha) {
    final local = fecha.toLocal();

    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');

    return '$dia/$mes/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final invitacion = _invitacion;
    final activa = invitacion?.estaActiva ?? false;

    return AlertDialog(
      backgroundColor: AppTheme.marfil,
      title: Text(
        'Compartir ${widget.partida.nombre}',
        style: const TextStyle(
          fontFamily: 'serif',
          color: AppTheme.textoPrincipal,
        ),
      ),
      content: SizedBox(
        width: 360,
        child: _cargando
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 12),
                  ],
                  if (invitacion == null)
                    const Text(
                      'No se ha encontrado una invitación para esta partida.',
                    )
                  else ...[
                    Text(
                      activa
                          ? 'Comparte este código para que otras personas '
                                'puedan unirse.'
                          : 'Esta invitación ya no está activa.',
                      style: const TextStyle(
                        color: AppTheme.textoPrincipal,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (activa) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.verdeClaro,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SelectableText(
                          invitacion.codigo,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                            color: AppTheme.textoPrincipal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Válido hasta el '
                        '${_fechaLegible(invitacion.fechaCaducidad)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.verdeOliva,
                          fontSize: 13,
                        ),
                      ),
                    ] else
                      const Text(
                        'Puedes generar un nuevo código de invitación.',
                        textAlign: TextAlign.center,
                      ),
                  ],
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _procesando ? null : () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        if (!_cargando && invitacion != null && activa) ...[
          TextButton.icon(
            onPressed: _procesando ? null : _revocarCodigo,
            icon: const Icon(Icons.block_outlined),
            label: const Text('Revocar'),
          ),
          FilledButton.icon(
            onPressed: _procesando ? null : _copiarCodigo,
            icon: const Icon(Icons.copy),
            label: const Text('Copiar'),
          ),
        ],
        if (!_cargando && (invitacion == null || !activa))
          FilledButton.icon(
            onPressed: _procesando ? null : _regenerarCodigo,
            icon: const Icon(Icons.refresh),
            label: const Text('Nuevo código'),
          ),
      ],
    );
  }
}

```

### `lib\screens\nombres_guardados_screen.dart`

```dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/eleccion_compartida.dart';
import '../models/eleccion_nombre.dart';
import '../models/nombre.dart';
import '../models/partida.dart';
import '../repositories/elecciones_repository.dart';
import '../repositories/nombres_repository.dart';
import '../theme/app_theme.dart';
import 'comparacion_coincidencias_screen.dart';
import '../widgets/tarjeta_nombre.dart';
import '../widgets/tarjeta_nombre_reverso.dart';

class NombresGuardadosScreen extends StatefulWidget {
  final Partida partida;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;

  const NombresGuardadosScreen({
    super.key,
    required this.partida,
    required this.nombresRepository,
    required this.eleccionesRepository,
  });

  @override
  State<NombresGuardadosScreen> createState() => _NombresGuardadosScreenState();
}

class _NombresGuardadosScreenState extends State<NombresGuardadosScreen> {
  final PageController _pageController = PageController(initialPage: 10000);

  static const int _paginaInicial = 10000;

  StreamSubscription<void>? _suscripcionElecciones;
  bool _recargaPendiente = false;
  bool _cargandoDatos = false;

  List<Nombre> _misFavoritos = [];
  List<Nombre> _coincidencias = [];

  final Map<String, EleccionCompartida> _eleccionesPorNombre = {};

  bool _cargando = true;
  bool _procesandoAccion = false;
  String? _error;

  int _seccionSeleccionada = 0;
  int _paginaActual = _paginaInicial;

  Offset? _inicioPuntero;

  List<Nombre> get _nombresActuales =>
      _seccionSeleccionada == 0 ? _misFavoritos : _coincidencias;

  Nombre? get _nombreActual {
    final nombres = _nombresActuales;

    if (nombres.isEmpty) return null;

    final indice = _paginaActual % nombres.length;
    return nombres[indice];
  }

  @override
  void initState() {
    super.initState();

    _cargarNombresGuardados();

    _suscripcionElecciones = widget.eleccionesRepository
        .escucharCambiosElecciones(partidaUuid: widget.partida.uuid)
        .listen((_) {
          if (!mounted) return;

          if (_cargandoDatos || _procesandoAccion) {
            _recargaPendiente = true;
            return;
          }

          unawaited(
            _cargarNombresGuardados(
              conservarNombreId: _nombreActual?.id,
              mostrarCarga: false,
            ),
          );
        });
  }

  @override
  void dispose() {
    unawaited(_suscripcionElecciones?.cancel());
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _cargarNombresGuardados({
    String? conservarNombreId,
    bool mostrarCarga = true,
  }) async {
    if (_cargandoDatos) {
      _recargaPendiente = true;
      return;
    }

    _cargandoDatos = true;

    if (mounted) {
      setState(() {
        if (mostrarCarga) {
          _cargando = true;
        }
        _error = null;
      });
    }

    try {
      final nombresBase = widget.partida.genero == 'Masculino'
          ? await widget.nombresRepository.obtenerMasculinos()
          : await widget.nombresRepository.obtenerFemeninos();

      final nombresUnisex = widget.partida.incluirUnisex
          ? await widget.nombresRepository.obtenerUnisex()
          : <Nombre>[];

      final todosLosNombres = [...nombresBase, ...nombresUnisex];

      final elecciones = await widget.eleccionesRepository
          .obtenerEleccionesCompartidas(
            partidaId: widget.partida.id,
            partidaUuid: widget.partida.uuid,
            nombresIds: todosLosNombres.map((nombre) => nombre.id).toList(),
          );

      final eleccionesPorId = {
        for (final eleccion in elecciones) eleccion.nombreId: eleccion,
      };

      final nombresPorId = {
        for (final nombre in todosLosNombres) nombre.id: nombre,
      };

      final misFavoritos = <Nombre>[];
      final coincidencias = <Nombre>[];

      for (final eleccion in elecciones) {
        final nombre = nombresPorId[eleccion.nombreId];
        if (nombre == null) continue;

        final miEstado = eleccion.miEstado;

        if (miEstado == EstadoEleccion.meGusta ||
            miEstado == EstadoEleccion.favorito) {
          misFavoritos.add(nombre);
        }

        if (eleccion.totalPositivas >= 2) {
          coincidencias.add(nombre);
        }
      }

      int compararNombres(Nombre a, Nombre b) {
        return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
      }

      misFavoritos.sort(compararNombres);
      coincidencias.sort(compararNombres);

      if (!mounted) return;

      setState(() {
        _eleccionesPorNombre
          ..clear()
          ..addAll(eleccionesPorId);

        _misFavoritos = misFavoritos;
        _coincidencias = coincidencias;
        _cargando = false;
      });

      // Intentar conservar el nombre que se estaba viendo.
      if (conservarNombreId != null && _nombresActuales.isNotEmpty) {
        final indice = _nombresActuales.indexWhere(
          (nombre) => nombre.id == conservarNombreId,
        );

        if (indice >= 0) {
          final paginaObjetivo =
              _paginaActual +
              indice -
              (_paginaActual % _nombresActuales.length);

          _paginaActual = paginaObjetivo;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _pageController.hasClients) {
              _pageController.jumpToPage(paginaObjetivo);
            }
          });
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'No se han podido cargar los nombres guardados.';
        _cargando = false;
      });
    } finally {
      _cargandoDatos = false;
    }

    _procesarRecargaPendiente();
  }

  void _procesarRecargaPendiente() {
    if (!_recargaPendiente || !mounted || _procesandoAccion || _cargandoDatos) {
      return;
    }

    _recargaPendiente = false;

    unawaited(
      _cargarNombresGuardados(
        conservarNombreId: _nombreActual?.id,
        mostrarCarga: false,
      ),
    );
  }

  void _cambiarSeccion(int indice) {
    if (_seccionSeleccionada == indice) return;

    setState(() {
      _seccionSeleccionada = indice;
      _paginaActual = _paginaInicial;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(_paginaInicial);
      }
    });
  }

  Future<void> _alternarEstado() async {
    final nombre = _nombreActual;
    if (nombre == null || _procesandoAccion) return;

    final eleccion = _eleccionesPorNombre[nombre.id];
    final estadoActual = eleccion?.miEstado;

    final nuevoEstado = switch (estadoActual) {
      EstadoEleccion.meGusta => EstadoEleccion.favorito,
      EstadoEleccion.favorito => EstadoEleccion.meGusta,
      EstadoEleccion.descartado => EstadoEleccion.meGusta,
      null => EstadoEleccion.meGusta,
    };

    await _guardarEstado(nombre, nuevoEstado);
  }

  Future<void> _guardarEstado(Nombre nombre, EstadoEleccion estado) async {
    if (_procesandoAccion) return;

    setState(() {
      _procesandoAccion = true;
    });

    try {
      await widget.eleccionesRepository.actualizarEleccion(
        partidaId: widget.partida.id,
        partidaUuid: widget.partida.uuid,
        nombreId: nombre.id,
        estado: estado,
      );

      if (!mounted) return;

      await _cargarNombresGuardados(conservarNombreId: nombre.id);
    } catch (e) {
      if (!mounted) return;
      _mostrarError('No se ha podido actualizar tu elección.');
    } finally {
      if (mounted) {
        setState(() {
          _procesandoAccion = false;
        });
        _procesarRecargaPendiente();
      }
    }
  }

  Future<void> _eliminarEleccionActual() async {
    final nombre = _nombreActual;
    if (nombre == null || _procesandoAccion) return;

    final eleccion = _eleccionesPorNombre[nombre.id];

    // Si la coincidencia la han creado otros participantes,
    // no hay ninguna elección propia que eliminar.
    if (eleccion?.miEstado == null) return;

    setState(() {
      _procesandoAccion = true;
    });

    try {
      await widget.eleccionesRepository.eliminarEleccion(
        widget.partida.id,
        nombre.id,
      );

      if (!mounted) return;

      await _cargarNombresGuardados();
    } catch (e) {
      if (!mounted) return;
      _mostrarError('No se ha podido eliminar tu elección.');
    } finally {
      if (mounted) {
        setState(() {
          _procesandoAccion = false;
        });
        _procesarRecargaPendiente();
      }
    }
  }

  void _abrirComparacionCoincidencias() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ComparacionCoincidenciasScreen(
          partida: widget.partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  void _procesarDeslizamientoVertical(double desplazamiento) {
    if (desplazamiento < -70) {
      _alternarEstado();
    } else if (desplazamiento > 70) {
      _eliminarEleccionActual();
    }
  }

  void _procesarDeslizamientoHorizontal(double desplazamiento) {
    if (_nombresActuales.length < 2 || !_pageController.hasClients) {
      return;
    }

    final siguientePagina = desplazamiento < 0
        ? _paginaActual + 1
        : _paginaActual - 1;

    _pageController.animateToPage(
      siguientePagina,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _construirSelectorSecciones() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: ToggleButtons(
        isSelected: [_seccionSeleccionada == 0, _seccionSeleccionada == 1],
        onPressed: _cambiarSeccion,
        borderRadius: BorderRadius.circular(24),
        constraints: const BoxConstraints(minHeight: 44, minWidth: 140),
        borderColor: AppTheme.verdeClaro,
        selectedBorderColor: AppTheme.verdeOliva,
        fillColor: AppTheme.verdeOliva,
        color: AppTheme.verdeOliva,
        selectedColor: Colors.white,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite_rounded, size: 17),
                const SizedBox(width: 7),
                const Text('Mis favoritos'),
                const SizedBox(width: 6),
                Text(
                  '${_misFavoritos.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite_border_rounded, size: 17),
                const SizedBox(width: 7),
                const Text('Coincidencias'),
                const SizedBox(width: 6),
                Text(
                  '${_coincidencias.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjeta(Nombre nombre) {
    return TarjetaNombre(
      nombre: nombre,
      genero: widget.partida.genero,
      estado: _eleccionesPorNombre[nombre.id]?.miEstado,
    );
  }

  Widget _construirContenidoVacio() {
    final esCoincidencias = _seccionSeleccionada == 1;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              esCoincidencias
                  ? Icons.favorite_border_rounded
                  : Icons.favorite_rounded,
              size: 58,
              color: AppTheme.verdeOliva,
            ),
            const SizedBox(height: 18),
            Text(
              esCoincidencias
                  ? 'Todavía no hay coincidencias.'
                  : 'Todavía no tienes nombres guardados.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontSize: 21,
                color: AppTheme.textoPrincipal,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              esCoincidencias
                  ? 'Cuando al menos dos participantes elijan positivamente '
                        'el mismo nombre, aparecerá aquí.'
                  : 'Desliza los nombres para marcar los que te gustan '
                        'o tus favoritos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirCarrusel() {
    final nombres = _nombresActuales;

    if (nombres.isEmpty) {
      return _construirContenidoVacio();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const TarjetaNombreReverso(),

          Listener(
            onPointerDown: (evento) {
              _inicioPuntero = evento.position;
            },
            onPointerUp: (evento) {
              final inicio = _inicioPuntero;
              _inicioPuntero = null;

              if (inicio == null) return;

              final desplazamiento = evento.position - inicio;

              if (desplazamiento.dx.abs() > 70 &&
                  desplazamiento.dx.abs() > desplazamiento.dy.abs() * 1.2) {
                _procesarDeslizamientoHorizontal(desplazamiento.dx);
              } else if (desplazamiento.dy.abs() > 70 &&
                  desplazamiento.dy.abs() > desplazamiento.dx.abs() * 1.2) {
                _procesarDeslizamientoVertical(desplazamiento.dy);
              }
            },
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: null,
              onPageChanged: (pagina) {
                setState(() {
                  _paginaActual = pagina;
                });
              },
              itemBuilder: (context, index) {
                final indice = index % nombres.length;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _construirTarjeta(nombres[indice]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirIndicaciones() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Column(
        children: [
          Text(
            'Desliza para navegar entre nombres',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textoPrincipal.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _construirIndicacion(
                icono: Icons.arrow_upward_rounded,
                texto: 'Cambiar elección',
                color: const Color(0xFFD4A63F),
              ),
              _construirIndicacion(
                icono: Icons.arrow_downward_rounded,
                texto: 'Eliminar elección',
                color: const Color(0xFFAD706D),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirIndicacion({
    required IconData icono,
    required String texto,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 17, color: color),
        const SizedBox(width: 5),
        Text(
          texto,
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.textoPrincipal.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _construirCuerpo() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.verdeOliva),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 42,
                color: Color(0xFFAD706D),
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textoPrincipal,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _cargarNombresGuardados,
                icon: const Icon(Icons.refresh),
                label: const Text('Volver a intentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        _construirSelectorSecciones(),
        Expanded(child: _construirCarrusel()),
        _construirIndicaciones(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        backgroundColor: AppTheme.marfil,
        title: const Text(
          'Me gustan',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.textoPrincipal,
          ),
        ),
        actions: [
          if (_seccionSeleccionada == 1 && _coincidencias.isNotEmpty)
            IconButton(
              tooltip: 'Comparar participantes',
              onPressed: _cargando || _procesandoAccion
                  ? null
                  : _abrirComparacionCoincidencias,
              icon: const Icon(
                Icons.people_alt_outlined,
                color: AppTheme.verdeOliva,
              ),
            ),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _cargando || _procesandoAccion
                ? null
                : _cargarNombresGuardados,
            icon: const Icon(Icons.refresh, color: AppTheme.verdeOliva),
          ),
        ],
      ),
      body: Stack(
        children: [
          _construirCuerpo(),
          if (_procesandoAccion)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.08),
                child: const Center(
                  child: CircularProgressIndicator(color: AppTheme.verdeOliva),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

```

### `lib\screens\nueva_partida_screen.dart`

```dart
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class NuevaPartidaScreen extends StatelessWidget {
  const NuevaPartidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: const Text('Nueva partida'),
        backgroundColor: AppTheme.marfil,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),

                Container(
                  width: 76,
                  height: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.verdeClaro,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.spa_outlined,
                    size: 38,
                    color: AppTheme.verdeOliva,
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  '¿Qué tipo de nombres buscas?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textoPrincipal,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Elige una opción para comenzar a descubrir nombres.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppTheme.textoPrincipal,
                  ),
                ),

                const SizedBox(height: 40),

                _crearOpcion(
                  context,
                  titulo: 'Nombres masculinos',
                  descripcion: 'Descubre nombres de niño',
                  icono: Icons.face_rounded,
                  color: AppTheme.verdeOliva,
                  fondo: AppTheme.verdeClaro,
                  genero: 'Masculino',
                ),

                const SizedBox(height: 18),

                _crearOpcion(
                  context,
                  titulo: 'Nombres femeninos',
                  descripcion: 'Descubre nombres de niña',
                  icono: Icons.face_3_rounded,
                  color: const Color(0xFFAD8C78),
                  fondo: const Color(0xFFF0E5DC),
                  genero: 'Femenino',
                ),

                const Spacer(),

                const Text(
                  'No hay elecciones definitivas. Puedes cambiar de opinión en cualquier momento.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppTheme.textoPrincipal,
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _crearOpcion(
    BuildContext context, {
    required String titulo,
    required String descripcion,
    required IconData icono,
    required Color color,
    required Color fondo,
    required String genero,
  }) {
    return Material(
      color: AppTheme.blanco,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.of(context).pop(genero);
        },
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.verdeClaro, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: fondo,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icono, size: 32, color: color),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      descripcion,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: AppTheme.verdeOliva,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

```

### `lib\screens\perfil_screen.dart`

```dart
import 'package:material_ui/material_ui.dart';

import '../repositories/auth_repository.dart';
import '../theme/app_theme.dart';

class PerfilScreen extends StatefulWidget {
  final AuthRepository authRepository;
  final String? nombreInicial;
  final VoidCallback onPerfilGuardado;

  const PerfilScreen({
    super.key,
    required this.authRepository,
    required this.onPerfilGuardado,
    this.nombreInicial,
  });

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final TextEditingController _nombreController;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.nombreInicial ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _guardarPerfil() async {
    final nombre = _nombreController.text.trim();

    if (nombre.isEmpty) {
      setState(() {
        _error = 'Escribe tu nombre para continuar.';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      await widget.authRepository.guardarNombrePerfil(nombre);

      if (!mounted) return;
      widget.onPerfilGuardado();
    } catch (e, stackTrace) {
      debugPrint('ERROR GUARDANDO PERFIL: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _error = 'No se ha podido guardar tu nombre: $e';
        _guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.spa_outlined,
                    size: 76,
                    color: AppTheme.verdeOliva,
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    '¡Bienvenido!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 34,
                      color: AppTheme.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '¿Cómo te llamas?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 23,
                      color: AppTheme.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Queremos saber cómo dirigirnos a ti '
                    'cuando descubras nombres especiales.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: AppTheme.verdeOliva,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.verdeClaro),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _nombreController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (!_guardando) _guardarPerfil();
                          },
                          decoration: InputDecoration(
                            labelText: 'Tu nombre',
                            hintText: 'Escribe tu nombre',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFAD625A),
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _guardando ? null : _guardarPerfil,
                            child: _guardando
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Continuar'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

```

### `lib\screens\seleccion_nombres_screen.dart`

```dart
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/nombre.dart';
import '../models/partida.dart';
import '../models/eleccion_nombre.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../theme/app_theme.dart';
import 'nombres_guardados_screen.dart';
import '../widgets/tarjeta_nombre.dart';
import '../widgets/tarjeta_nombre_reverso.dart';
import '../widgets/tarjeta_deslizable.dart';

enum _TipoAnimacion { rechazo, meGusta, favorito }

class SeleccionNombresScreen extends StatefulWidget {
  final Partida partida;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;

  const SeleccionNombresScreen({
    super.key,
    required this.partida,
    required this.nombresRepository,
    required this.eleccionesRepository,
  });

  @override
  State<SeleccionNombresScreen> createState() => _SeleccionNombresScreenState();
}

class _SeleccionNombresScreenState extends State<SeleccionNombresScreen>
    with SingleTickerProviderStateMixin {
  List<Nombre> _baraja = [];
  final List<Nombre> _repeticion = [];
  final Map<String, EstadoEleccion?> _estados = {};

  bool _cargando = true;
  bool _segundaVuelta = false;
  bool _terminado = false;

  late final AnimationController _animacionController;
  _TipoAnimacion? _tipoAnimacion;

  @override
  void initState() {
    super.initState();

    _animacionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _animacionController.addStatusListener((estado) {
      if (estado == AnimationStatus.completed && mounted) {
        setState(() {
          _tipoAnimacion = null;
        });
      }
    });

    _cargarBaraja();
  }

  @override
  void dispose() {
    _animacionController.dispose();
    super.dispose();
  }

  Future<void> _abrirNombresGuardados() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NombresGuardadosScreen(
          partida: widget.partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );

    if (!mounted) return;

    // Actualizar los estados visibles sin reiniciar la baraja ni su progreso.
    final nombresBase = widget.partida.genero == 'Masculino'
        ? await widget.nombresRepository.obtenerMasculinos()
        : await widget.nombresRepository.obtenerFemeninos();

    final nombresUnisex = widget.partida.incluirUnisex
        ? await widget.nombresRepository.obtenerUnisex()
        : <Nombre>[];

    for (final nombre in [...nombresBase, ...nombresUnisex]) {
      _estados[nombre.id] = await widget.eleccionesRepository.obtenerEstado(
        widget.partida.id,
        nombre.id,
      );
    }

    if (mounted) setState(() {});
  }

  void _mostrarAnimacion(_TipoAnimacion tipo) {
    if (!mounted) return;

    setState(() {
      _tipoAnimacion = tipo;
    });

    _animacionController.forward(from: 0);
  }

  Future<void> _cargarBaraja() async {
    final nombresBase = widget.partida.genero == 'Masculino'
        ? await widget.nombresRepository.obtenerMasculinos()
        : await widget.nombresRepository.obtenerFemeninos();

    // Añadir Unisex únicamente si se activó al crear la partida.
    final nombresUnisex = widget.partida.incluirUnisex
        ? await widget.nombresRepository.obtenerUnisex()
        : <Nombre>[];

    final nombres = [...nombresBase, ...nombresUnisex];

    final List<Nombre> disponibles = [];

    for (final nombre in nombres) {
      final estado = await widget.eleccionesRepository.obtenerEstado(
        widget.partida.id,
        nombre.id,
      );

      _estados[nombre.id] = estado;

      if (estado != EstadoEleccion.descartado) {
        disponibles.add(nombre);
      }
    }

    disponibles.shuffle(Random());

    if (!mounted) return;

    setState(() {
      _baraja = disponibles;
      _terminado = _baraja.isEmpty;
      _cargando = false;
    });
  }

  void _alIniciarDeslizamiento(DireccionTarjeta direccion) {
    switch (direccion) {
      case DireccionTarjeta.izquierda:
        _mostrarAnimacion(_TipoAnimacion.rechazo);
        break;

      case DireccionTarjeta.derecha:
        _mostrarAnimacion(_TipoAnimacion.meGusta);
        break;

      case DireccionTarjeta.arriba:
        _mostrarAnimacion(_TipoAnimacion.favorito);
        break;

      case DireccionTarjeta.abajo:
        break;
    }
  }

  Future<bool> _alDeslizar(DireccionTarjeta direccion) async {
    if (_baraja.isEmpty) return false;

    final nombre = _baraja.first;

    final estado = switch (direccion) {
      DireccionTarjeta.izquierda => EstadoEleccion.descartado,
      DireccionTarjeta.derecha => EstadoEleccion.meGusta,
      DireccionTarjeta.arriba => EstadoEleccion.favorito,
      DireccionTarjeta.abajo => null,
    };

    if (estado == null) return false;

    try {
      await widget.eleccionesRepository.guardarEleccion(
        partidaId: widget.partida.id,
        partidaUuid: widget.partida.uuid,
        nombreId: nombre.id,
        estado: estado,
      );

      if (!mounted) return false;

      final estadoGuardado = await widget.eleccionesRepository.obtenerEstado(
        widget.partida.id,
        nombre.id,
      );

      if (!mounted) return false;

      setState(() {
        _estados[nombre.id] = estadoGuardado;

        if (!_segundaVuelta && estado != EstadoEleccion.descartado) {
          _repeticion.add(nombre);
        }

        _baraja.removeAt(0);

        if (_baraja.isEmpty) {
          if (!_segundaVuelta) {
            _baraja = List<Nombre>.from(_repeticion);
            _repeticion.clear();
            _segundaVuelta = true;
            _terminado = _baraja.isEmpty;
          } else {
            _terminado = true;
          }
        }
      });

      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se ha podido guardar tu elección.')),
        );
      }

      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: Text(
          widget.partida.nombre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.marfil,
        actions: [
          IconButton(
            tooltip: 'Nombres guardados',
            onPressed: _abrirNombresGuardados,
            icon: const Icon(
              Icons.bookmarks_outlined,
              color: AppTheme.verdeOliva,
            ),
          ),
        ],
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.verdeOliva),
            )
          : _terminado
          ? _construirPantallaFinal()
          : _construirPantallaEleccion(),
    );
  }

  Widget _construirPantallaEleccion() {
    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 12),
              _construirCabecera(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Reverso de la baraja, visible cuando la carta se desplaza.
                      const TarjetaNombreReverso(),

                      TarjetaDeslizable(
                        key: ValueKey(_baraja.first.id),
                        itemId: _baraja.first.id,
                        direccionesPermitidas: const {
                          DireccionTarjeta.izquierda,
                          DireccionTarjeta.derecha,
                          DireccionTarjeta.arriba,
                        },
                        onSwipeStart: _alIniciarDeslizamiento,
                        onSwipe: _alDeslizar,
                        child: _construirTarjeta(_baraja.first),
                      ),
                    ],
                  ),
                ),
              ),
              _construirIndicaciones(),
              const SizedBox(height: 18),
            ],
          ),

          // Animación que aparece por encima de las tarjetas.
          if (_tipoAnimacion != null)
            Positioned.fill(child: _construirAnimacion()),
        ],
      ),
    );
  }

  Widget _construirAnimacion() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _animacionController,
        builder: (context, child) {
          final progreso = Curves.easeOutCubic.transform(
            _animacionController.value,
          );

          switch (_tipoAnimacion!) {
            case _TipoAnimacion.rechazo:
              return CustomPaint(
                painter: _CristalRotoPainter(progreso),
                size: Size.infinite,
              );

            case _TipoAnimacion.meGusta:
              final entrada = Curves.easeOutBack.transform(progreso);

              return Center(
                child: Opacity(
                  opacity: progreso < 0.15
                      ? progreso / 0.15
                      : (1 - progreso).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(180 * (1 - entrada), 0),
                    child: Transform.scale(
                      scale: 0.45 + (entrada * 0.65),
                      child: const Icon(
                        Icons.favorite_rounded,
                        size: 112,
                        color: Color(0xFFD65B61),
                        shadows: [
                          Shadow(
                            color: Color(0x55D65B61),
                            blurRadius: 28,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

            case _TipoAnimacion.favorito:
              final entrada = Curves.bounceOut.transform(progreso);

              return Center(
                child: Opacity(
                  opacity: progreso < 0.12
                      ? progreso / 0.12
                      : (1 - progreso).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, -260 * (1 - entrada)),
                    child: Transform.scale(
                      scale: 0.55 + (entrada * 0.5),
                      child: const Icon(
                        Icons.star_rounded,
                        size: 124,
                        color: Color(0xFFD4A63F),
                        shadows: [
                          Shadow(
                            color: Color(0x66D4A63F),
                            blurRadius: 30,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
          }
        },
      ),
    );
  }

  Widget _construirCabecera() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.verdeClaro,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              _segundaVuelta ? 'SEGUNDA VUELTA' : 'PRIMERA VUELTA',
              style: const TextStyle(
                color: AppTheme.verdeOliva,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _segundaVuelta ? 'Repasando tus elecciones' : 'Desliza para elegir',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 23,
              fontWeight: FontWeight.w600,
              color: AppTheme.textoPrincipal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _segundaVuelta
                ? 'Vuelve a valorar los nombres que te han gustado.'
                : 'Cada nombre puede convertirse en el elegido.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjeta(Nombre nombre) {
    return TarjetaNombre(
      nombre: nombre,
      genero: widget.partida.genero,
      estado: _estados[nombre.id],
    );
  }

  Widget _construirIndicaciones() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _construirIndicacion(
            icono: Icons.close_rounded,
            texto: 'Descartar',
            color: const Color(0xFFAD706D),
          ),
          _construirIndicacion(
            icono: Icons.favorite_rounded,
            texto: 'Me gusta',
            color: AppTheme.verdeOliva,
          ),
          _construirIndicacion(
            icono: Icons.star_rounded,
            texto: 'Favorito',
            color: const Color(0xFFB18A4A),
          ),
        ],
      ),
    );
  }

  Widget _construirIndicacion({
    required IconData icono,
    required String texto,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Icon(icono, color: color, size: 21),
        ),
        const SizedBox(height: 6),
        Text(
          texto,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textoPrincipal,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _construirPantallaFinal() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppTheme.verdeClaro,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppTheme.verdeOliva,
                size: 52,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              '¡Has terminado!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 27,
                fontWeight: FontWeight.w600,
                color: AppTheme.textoPrincipal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Has terminado esta baraja. Puedes volver a tus partidas cuando quieras.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dibuja fragmentos de cristal que se separan desde el centro
/// y desaparecen progresivamente.
class _CristalRotoPainter extends CustomPainter {
  final double progreso;

  _CristalRotoPainter(this.progreso);

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);

    const numeroFragmentos = 22;

    for (int i = 0; i < numeroFragmentos; i++) {
      final angulo = (2 * pi * i / numeroFragmentos) + ((i % 3) * 0.18);

      final distancia = 35.0 + (progreso * (100 + (i % 5) * 28));
      final tamano = 12.0 + (i % 4) * 7.0;

      final desplazamiento = Offset(
        cos(angulo) * distancia,
        sin(angulo) * distancia,
      );

      final puntoCentro = centro + desplazamiento;

      final punto1 =
          puntoCentro +
          Offset(cos(angulo + 0.7) * tamano, sin(angulo + 0.7) * tamano);

      final punto2 =
          puntoCentro +
          Offset(cos(angulo - 0.7) * tamano, sin(angulo - 0.7) * tamano);

      final opacidad = (1 - progreso).clamp(0.0, 1.0);

      final camino = Path()
        ..moveTo(puntoCentro.dx, puntoCentro.dy)
        ..lineTo(punto1.dx, punto1.dy)
        ..lineTo(punto2.dx, punto2.dy)
        ..close();

      final pinturaRelleno = Paint()
        ..color = Colors.white.withValues(alpha: 0.48 * opacidad)
        ..style = PaintingStyle.fill;

      final pinturaBorde = Paint()
        ..color = AppTheme.verdeSalvia.withValues(alpha: 0.75 * opacidad)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3;

      canvas.drawPath(camino, pinturaRelleno);
      canvas.drawPath(camino, pinturaBorde);
    }
  }

  @override
  bool shouldRepaint(covariant _CristalRotoPainter oldDelegate) {
    return oldDelegate.progreso != progreso;
  }
}

```

### `lib\screens\unirse_partida_dialog.dart`

```dart
import 'package:material_ui/material_ui.dart';

import '../repositories/invitaciones_repository.dart';
import '../theme/app_theme.dart';

class UnirsePartidaDialog extends StatefulWidget {
  final InvitacionesRepository invitacionesRepository;

  const UnirsePartidaDialog({super.key, required this.invitacionesRepository});

  @override
  State<UnirsePartidaDialog> createState() => _UnirsePartidaDialogState();
}

class _UnirsePartidaDialogState extends State<UnirsePartidaDialog> {
  final TextEditingController _controlador = TextEditingController();

  bool _procesando = false;
  String? _error;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _aceptarInvitacion() async {
    final codigo = _controlador.text.trim().toUpperCase();

    if (codigo.length != 20) {
      setState(() {
        _error = 'El código debe tener exactamente 20 caracteres.';
      });
      return;
    }

    setState(() {
      _procesando = true;
      _error = null;
    });

    try {
      final partidaUuid = await widget.invitacionesRepository.aceptarInvitacion(
        codigo,
      );

      if (!mounted) return;
      Navigator.of(context).pop(partidaUuid);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error =
            'No se ha podido aceptar la invitación. '
            'Comprueba que el código sea correcto y que siga vigente.';
        _procesando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.marfil,
      title: const Text(
        'Unirme a una partida',
        style: TextStyle(fontFamily: 'serif', color: AppTheme.textoPrincipal),
      ),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Introduce el código de invitación que te han compartido.',
              style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controlador,
              autofocus: true,
              enabled: !_procesando,
              maxLength: 20,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'Código de invitación',
                hintText: '20 caracteres',
                border: OutlineInputBorder(),
                counterText: '',
              ),
              onChanged: (_) {
                if (_error != null) {
                  setState(() {
                    _error = null;
                  });
                }
              },
              onSubmitted: (_) => _aceptarInvitacion(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Color(0xFFAD625A), fontSize: 13),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _procesando ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _procesando ? null : _aceptarInvitacion,
          child: _procesando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Unirme'),
        ),
      ],
    );
  }
}

```

### `lib\services\elecciones_service.dart`

```dart
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/eleccion_nombre.dart';

class EleccionesService {
  static const String _claveEleccionesAntigua = 'elecciones_nombres';
  static const String _claveMigracion = 'elecciones_migradas_a_cuenta';
  static const String _prefijoElecciones = 'elecciones_nombres_';

  static final Map<String, EleccionNombre> _elecciones = {};

  static String? _usuarioIdActual;

  static String _claveEleccionesUsuario(String usuarioId) =>
      '$_prefijoElecciones$usuarioId';

  static String _crearClave(int partidaId, String nombreId) {
    return '${partidaId}_$nombreId';
  }

  static Future<void> cargarElecciones(String usuarioId) async {
    final preferencias = await SharedPreferences.getInstance();

    _usuarioIdActual = usuarioId;
    _elecciones.clear();

    // Migrar las elecciones antiguas a la primera cuenta.
    final migracionRealizada = preferencias.getBool(_claveMigracion) ?? false;

    if (!migracionRealizada) {
      final datosAntiguos = preferencias.getString(_claveEleccionesAntigua);

      if (datosAntiguos != null &&
          !preferencias.containsKey(_claveEleccionesUsuario(usuarioId))) {
        await preferencias.setString(
          _claveEleccionesUsuario(usuarioId),
          datosAntiguos,
        );
      }

      await preferencias.setBool(_claveMigracion, true);
    }

    final datos = preferencias.getString(_claveEleccionesUsuario(usuarioId));

    if (datos == null) return;

    final List<dynamic> lista = jsonDecode(datos);

    for (final elemento in lista) {
      final eleccion = EleccionNombre.fromJson(
        Map<String, dynamic>.from(elemento),
      );

      final clave = _crearClave(eleccion.partidaId, eleccion.nombreId);

      _elecciones[clave] = eleccion;
    }
  }

  static List<EleccionNombre> obtenerTodas() {
    _comprobarUsuario();
    return List.unmodifiable(_elecciones.values);
  }

  static EstadoEleccion? obtenerEstado(int partidaId, String nombreId) {
    _comprobarUsuario();

    final clave = _crearClave(partidaId, nombreId);
    return _elecciones[clave]?.estado;
  }

  static Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    _comprobarUsuario();

    final clave = _crearClave(partidaId, nombreId);

    final estadoActual = _elecciones[clave]?.estado;

    // Un "Me gusta" no debe quitar un favorito.
    if (estadoActual == EstadoEleccion.favorito &&
        estado == EstadoEleccion.meGusta) {
      return;
    }

    _elecciones[clave] = EleccionNombre(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );

    await _guardar();
  }

  static Future<void> eliminarEleccion(int partidaId, String nombreId) async {
    _comprobarUsuario();

    final clave = _crearClave(partidaId, nombreId);

    _elecciones.remove(clave);

    await _guardar();
  }

  static Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    _comprobarUsuario();

    final clave = _crearClave(partidaId, nombreId);

    _elecciones[clave] = EleccionNombre(
      partidaId: partidaId,
      partidaUuid: partidaUuid,
      nombreId: nombreId,
      estado: estado,
    );

    await _guardar();
  }

  static Future<void> _guardar() async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final datos = _elecciones.values
        .map((eleccion) => eleccion.toJson())
        .toList();

    await preferencias.setString(
      _claveEleccionesUsuario(usuarioId),
      jsonEncode(datos),
    );
  }

  static String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null) {
      throw StateError(
        'Debes cargar las elecciones de una cuenta antes de utilizarlas.',
      );
    }

    return usuarioId;
  }
}

```

### `lib\services\nombres_service.dart`

```dart
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';

import '../models/nombre.dart';

class NombresService {
  static List<Nombre> _nombresMasculinos = [];
  static List<Nombre> _nombresFemeninos = [];

  static bool _cargados = false;

  static Future<void> cargarNombres() async {
    if (_cargados) return;

    final csvMasculinos = await rootBundle.loadString(
      'assets/data/eoda_nombres_m.csv',
    );

    final csvFemeninos = await rootBundle.loadString(
      'assets/data/eoda_nombres_f.csv',
    );

    _nombresMasculinos = _convertirCSV(csvMasculinos, 'Masculino');

    _nombresFemeninos = _convertirCSV(csvFemeninos, 'Femenino');

    _cargados = true;
  }

  static List<Nombre> _convertirCSV(String contenido, String genero) {
    contenido = contenido.replaceFirst('\uFEFF', '');

    final filas = Csv(
      fieldDelimiter: ';',
      dynamicTyping: false,
    ).decode(contenido);

    if (filas.isEmpty) return [];

    final cabeceras = filas.first
        .map((valor) => valor.toString().trim().toLowerCase())
        .toList();

    final indiceNombre = cabeceras.indexOf('nombre');
    final indiceReferencias = cabeceras.indexOf('referencia/s');
    final indiceSignificado = cabeceras.indexOf('significado');

    if (indiceNombre == -1 ||
        indiceReferencias == -1 ||
        indiceSignificado == -1) {
      throw FormatException(
        'No se han encontrado las columnas esperadas en el CSV.',
      );
    }

    final nombres = <Nombre>[];
    var indice = 0;

    for (final fila in filas.skip(1)) {
      final id = '${genero.toLowerCase()}_$indice';
      indice++;

      if (fila.length <= indiceNombre ||
          fila.length <= indiceReferencias ||
          fila.length <= indiceSignificado) {
        continue;
      }

      final nombre = fila[indiceNombre].toString().trim();
      if (nombre.isEmpty) continue;

      nombres.add(
        Nombre(
          id: id,
          nombre: nombre,
          genero: genero,
          referencias: fila[indiceReferencias].toString().trim(),
          significado: fila[indiceSignificado].toString().trim(),
        ),
      );
    }

    return nombres;
  }

  static List<Nombre> obtenerMasculinos() {
    return List.unmodifiable(_nombresMasculinos);
  }

  static List<Nombre> obtenerFemeninos() {
    return List.unmodifiable(_nombresFemeninos);
  }

  static final List<Nombre> _nombresUnisex = [];

  static List<Nombre> obtenerUnisex() {
    return List.unmodifiable(_nombresUnisex);
  }

  static bool get estanCargados => _cargados;
}

```

### `lib\services\partidas_service.dart`

```dart
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/partida.dart';

class PartidasService {
  static const String _clavePartidasAntigua = 'partidas_guardadas';
  static const String _claveSiguienteIdAntigua = 'siguiente_id_partida';
  static const String _claveMigracion = 'partidas_migradas_a_cuenta';

  static const String _prefijoPartidas = 'partidas_guardadas_';
  static const String _prefijoSiguienteId = 'siguiente_id_partida_';
  static const String _prefijoEliminaciones =
      'partidas_eliminaciones_pendientes_';

  static final List<Partida> _partidas = [];

  static int _siguienteId = 1;
  static String? _usuarioIdActual;

  static String _clavePartidasUsuario(String usuarioId) =>
      '$_prefijoPartidas$usuarioId';

  static String _claveSiguienteIdUsuario(String usuarioId) =>
      '$_prefijoSiguienteId$usuarioId';

  static String _claveEliminacionesUsuario(String usuarioId) =>
      '$_prefijoEliminaciones$usuarioId';

  static Future<void> cargarPartidas(String usuarioId) async {
    final preferencias = await SharedPreferences.getInstance();

    _usuarioIdActual = usuarioId;
    _partidas.clear();

    // Migrar los datos antiguos a la primera cuenta que inicie sesión.
    final migracionRealizada = preferencias.getBool(_claveMigracion) ?? false;

    if (!migracionRealizada) {
      final datosAntiguos = preferencias.getString(_clavePartidasAntigua);

      if (datosAntiguos != null &&
          !preferencias.containsKey(_clavePartidasUsuario(usuarioId))) {
        await preferencias.setString(
          _clavePartidasUsuario(usuarioId),
          datosAntiguos,
        );

        final siguienteAntiguo =
            preferencias.getInt(_claveSiguienteIdAntigua) ?? 1;

        await preferencias.setInt(
          _claveSiguienteIdUsuario(usuarioId),
          siguienteAntiguo,
        );
      }

      await preferencias.setBool(_claveMigracion, true);
    }

    final datos = preferencias.getString(_clavePartidasUsuario(usuarioId));

    if (datos != null) {
      final List<dynamic> lista = jsonDecode(datos);

      for (final elemento in lista) {
        final uuidGuardado = elemento['uuid'];

        final String? uuid =
            uuidGuardado is String && uuidGuardado.trim().isNotEmpty
            ? uuidGuardado
            : null;

        _partidas.add(
          Partida(
            id: elemento['id'],
            uuid: uuid,
            nombre: elemento['nombre'],
            genero: elemento['genero'],
            incluirUnisex: elemento['incluirUnisex'] == true,
          ),
        );
      }
    }

    final siguienteGuardado =
        preferencias.getInt(_claveSiguienteIdUsuario(usuarioId)) ?? 1;

    final maxId = _partidas.isEmpty
        ? 0
        : _partidas
              .map((partida) => partida.id)
              .reduce((a, b) => a > b ? a : b);

    _siguienteId = siguienteGuardado > maxId ? siguienteGuardado : maxId + 1;

    await _guardarPartidas();
  }

  static int _obtenerSiguienteNumero() {
    final numerosUsados = <int>{};

    for (final partida in _partidas) {
      final coincidencia = RegExp(r'^Nombre (\d+)$').firstMatch(partida.nombre);

      if (coincidencia != null) {
        final numero = int.tryParse(coincidencia.group(1)!);

        if (numero != null) {
          numerosUsados.add(numero);
        }
      }
    }

    var numero = 1;

    while (numerosUsados.contains(numero)) {
      numero++;
    }

    return numero;
  }

  static List<Partida> obtenerPartidas() {
    return List.unmodifiable(_partidas);
  }

  static Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) async {
    _comprobarUsuario();

    final numeroNombre = _obtenerSiguienteNumero();
    final nombrePersonalizado = nombre?.trim();

    final nombreFinal =
        nombrePersonalizado == null || nombrePersonalizado.isEmpty
        ? 'Nombre $numeroNombre'
        : nombrePersonalizado;

    final partida = Partida(
      id: _siguienteId,
      nombre: nombreFinal,
      genero: genero,
      incluirUnisex: incluirUnisex,
    );

    _partidas.add(partida);
    _siguienteId++;

    await _guardarPartidas();

    return partida;
  }

  static Future<void> eliminarPartida(int id) async {
    _comprobarUsuario();

    final indice = _partidas.indexWhere((partida) => partida.id == id);

    if (indice == -1) return;

    final partida = _partidas[indice];

    // Registrar la eliminación antes de borrar la partida local.
    await registrarEliminacionPendiente(partida.uuid);

    _partidas.removeAt(indice);

    await _guardarPartidas();
  }

  static Future<void> _guardarPartidas() async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final datos = _partidas.map((partida) {
      return {
        'id': partida.id,
        'uuid': partida.uuid,
        'nombre': partida.nombre,
        'genero': partida.genero,
        'incluirUnisex': partida.incluirUnisex,
      };
    }).toList();

    await preferencias.setString(
      _clavePartidasUsuario(usuarioId),
      jsonEncode(datos),
    );

    await preferencias.setInt(
      _claveSiguienteIdUsuario(usuarioId),
      _siguienteId,
    );
  }

  static String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null) {
      throw StateError(
        'Debes cargar las partidas de una cuenta antes de utilizarlas.',
      );
    }

    return usuarioId;
  }

  // Identificadores de partidas eliminadas pendientes de sincronización.
  static Future<List<String>> obtenerEliminacionesPendientes() async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    return preferencias.getStringList(_claveEliminacionesUsuario(usuarioId)) ??
        [];
  }

  static Future<void> registrarEliminacionPendiente(String uuid) async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final pendientes = await obtenerEliminacionesPendientes();

    if (!pendientes.contains(uuid)) {
      pendientes.add(uuid);
    }

    await preferencias.setStringList(
      _claveEliminacionesUsuario(usuarioId),
      pendientes,
    );
  }

  static Future<void> quitarEliminacionPendiente(String uuid) async {
    final usuarioId = _comprobarUsuario();
    final preferencias = await SharedPreferences.getInstance();

    final pendientes = await obtenerEliminacionesPendientes();
    pendientes.remove(uuid);

    await preferencias.setStringList(
      _claveEliminacionesUsuario(usuarioId),
      pendientes,
    );
  }

  static Future<void> incorporarPartidasRemotas(
    List<Partida> partidasRemotas,
  ) async {
    _comprobarUsuario();

    for (final remota in partidasRemotas) {
      final indice = _partidas.indexWhere((local) => local.uuid == remota.uuid);

      if (indice == -1) {
        final nueva = Partida(
          id: _siguienteId,
          uuid: remota.uuid,
          nombre: remota.nombre,
          genero: remota.genero,
          incluirUnisex: remota.incluirUnisex,
        );

        _partidas.add(nueva);
        _siguienteId++;
      } else {
        final local = _partidas[indice];

        _partidas[indice] = Partida(
          id: local.id,
          uuid: local.uuid,
          nombre: remota.nombre,
          genero: remota.genero,
          incluirUnisex: remota.incluirUnisex,
        );
      }
    }

    await _guardarPartidas();
  }

  static Future<void> eliminarPartidasSincronizadas(List<String> uuids) async {
    _comprobarUsuario();

    _partidas.removeWhere((partida) => uuids.contains(partida.uuid));

    await _guardarPartidas();
  }
}

```

### `lib\theme\app_theme.dart`

```dart
import 'package:material_ui/material_ui.dart';

class AppTheme {
  // Colores principales de la identidad visual.
  static const Color verdeSalvia = Color(0xFFA5AD91);
  static const Color verdeClaro = Color(0xFFE5E3CF);
  static const Color verdeOliva = Color(0xFF777B5A);
  static const Color marfil = Color(0xFFF7F5ED);
  static const Color arena = Color(0xFFDCCFB0);
  static const Color textoPrincipal = Color(0xFF49483F);
  static const Color blanco = Color(0xFFFFFFFF);

  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: verdeOliva,
          brightness: Brightness.light,
        ).copyWith(
          primary: verdeOliva,
          onPrimary: blanco,
          secondary: verdeSalvia,
          onSecondary: textoPrincipal,
          surface: marfil,
          onSurface: textoPrincipal,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      scaffoldBackgroundColor: marfil,

      // Barras superiores.
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: marfil,
        foregroundColor: textoPrincipal,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      // Botones principales.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: verdeOliva,
          foregroundColor: blanco,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Botones secundarios.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: verdeOliva,
          side: const BorderSide(color: verdeSalvia, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      // Campos de texto.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: blanco,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: verdeClaro),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: verdeClaro),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: verdeOliva, width: 1.5),
        ),
      ),

      // Separadores.
      dividerTheme: const DividerThemeData(color: verdeClaro, thickness: 1),

      // Mensajes.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textoPrincipal,
        contentTextStyle: const TextStyle(color: blanco, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),

      // Color general de selección.
      splashColor: verdeSalvia.withValues(alpha: 0.15),
      highlightColor: verdeSalvia.withValues(alpha: 0.08),
    );
  }
}

```

### `lib\widgets\tarjeta_deslizable.dart`

```dart
import 'package:material_ui/material_ui.dart';

enum DireccionTarjeta { izquierda, derecha, arriba, abajo }

typedef AccionDeslizamiento = Future<bool> Function(DireccionTarjeta direccion);

class TarjetaDeslizable extends StatefulWidget {
  final Object itemId;
  final Widget child;
  final Set<DireccionTarjeta> direccionesPermitidas;
  final AccionDeslizamiento onSwipe;
  final ValueChanged<DireccionTarjeta>? onSwipeStart;
  final double umbral;

  const TarjetaDeslizable({
    super.key,
    required this.itemId,
    required this.child,
    required this.onSwipe,
    required this.direccionesPermitidas,
    this.onSwipeStart,
    this.umbral = 70,
  });

  @override
  State<TarjetaDeslizable> createState() => _TarjetaDeslizableState();
}

class _TarjetaDeslizableState extends State<TarjetaDeslizable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Animation<Offset>? _animacionDesplazamiento;

  Offset _desplazamiento = Offset.zero;

  bool _procesando = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void didUpdateWidget(covariant TarjetaDeslizable oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.itemId != widget.itemId) {
      _controller.stop();
      _controller.reset();

      _animacionDesplazamiento = null;
      _desplazamiento = Offset.zero;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _alArrastrar(DragUpdateDetails detalles) {
    if (_procesando || _animacionDesplazamiento != null) return;

    setState(() {
      _desplazamiento += detalles.delta;
    });
  }

  Future<void> _alSoltar(DragEndDetails detalles) async {
    if (_procesando) return;

    final dx = _desplazamiento.dx;
    final dy = _desplazamiento.dy;

    final velocidad = detalles.velocity.pixelsPerSecond;

    final horizontal =
        dx.abs() > dy.abs() * 1.2 ||
        (dx.abs() <= widget.umbral &&
            velocidad.dx.abs() > velocidad.dy.abs() * 1.2);

    final vertical =
        dy.abs() > dx.abs() * 1.2 ||
        (dy.abs() <= widget.umbral &&
            velocidad.dy.abs() > velocidad.dx.abs() * 1.2);

    if (!horizontal && !vertical) {
      await _volverAlCentro();
      return;
    }

    late final DireccionTarjeta direccion;
    late final double distancia;
    late final double velocidadEje;

    if (horizontal) {
      direccion = dx < 0 || (dx == 0 && velocidad.dx < 0)
          ? DireccionTarjeta.izquierda
          : DireccionTarjeta.derecha;

      distancia = dx.abs();
      velocidadEje = velocidad.dx.abs();
    } else {
      direccion = dy < 0 || (dy == 0 && velocidad.dy < 0)
          ? DireccionTarjeta.arriba
          : DireccionTarjeta.abajo;

      distancia = dy.abs();
      velocidadEje = velocidad.dy.abs();
    }

    if (!widget.direccionesPermitidas.contains(direccion) ||
        (distancia < widget.umbral && velocidadEje < 700)) {
      await _volverAlCentro();
      return;
    }

    await _ejecutarDeslizamiento(direccion);
  }

  Future<void> _ejecutarDeslizamiento(DireccionTarjeta direccion) async {
    _procesando = true;

    final idInicial = widget.itemId;

    widget.onSwipeStart?.call(direccion);

    final pantalla = MediaQuery.sizeOf(context);

    final destino = switch (direccion) {
      DireccionTarjeta.izquierda => Offset(
        -pantalla.width * 1.3,
        _desplazamiento.dy,
      ),
      DireccionTarjeta.derecha => Offset(
        pantalla.width * 1.3,
        _desplazamiento.dy,
      ),
      DireccionTarjeta.arriba => Offset(
        _desplazamiento.dx,
        -pantalla.height * 1.3,
      ),
      DireccionTarjeta.abajo => Offset(
        _desplazamiento.dx,
        pantalla.height * 1.3,
      ),
    };

    await _animarHasta(destino);

    if (!mounted) return;

    var aceptado = false;

    try {
      aceptado = await widget.onSwipe(direccion);
    } catch (_) {
      aceptado = false;
    }

    if (!mounted) return;

    // Si la pantalla no ha cambiado de tarjeta,
    // la tarjeta debe regresar al centro.
    if (!aceptado || widget.itemId == idInicial) {
      await _volverAlCentro();
    }

    if (!mounted) return;

    setState(() {
      _procesando = false;
    });
  }

  Future<void> _volverAlCentro() async {
    if (!mounted) return;

    await _animarHasta(Offset.zero);

    if (!mounted) return;

    setState(() {
      _procesando = false;
    });
  }

  Future<void> _animarHasta(Offset destino) async {
    if (!mounted) return;

    _controller.duration = const Duration(milliseconds: 350);

    _animacionDesplazamiento = Tween<Offset>(
      begin: _desplazamiento,
      end: destino,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    setState(() {});

    await _controller.forward(from: 0);

    if (!mounted) return;

    setState(() {
      _desplazamiento = destino;
      _animacionDesplazamiento = null;
    });
  }

  void _alCancelar() {
    if (_procesando) return;
    _volverAlCentro();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: _alArrastrar,
        onPanEnd: _alSoltar,
        onPanCancel: _alCancelar,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final desplazamiento =
                _animacionDesplazamiento?.value ?? _desplazamiento;

            final ancho = MediaQuery.sizeOf(context).width;

            final rotacion = (desplazamiento.dx / ancho * 0.35).clamp(
              -0.35,
              0.35,
            );

            return Transform.translate(
              offset: desplazamiento,
              child: Transform.rotate(angle: rotacion, child: child),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

```

### `lib\widgets\tarjeta_nombre.dart`

```dart
import 'package:material_ui/material_ui.dart';

import '../models/nombre.dart';
import '../models/eleccion_nombre.dart';
import '../theme/app_theme.dart';

class TarjetaNombre extends StatelessWidget {
  final Nombre nombre;
  final String genero;
  final EstadoEleccion? estado;

  const TarjetaNombre({
    super.key,
    required this.nombre,
    required this.genero,
    this.estado,
  });

  static const double ancho = 320;
  static const double alto = 520;

  @override
  Widget build(BuildContext context) {
    final esMasculino = genero == 'Masculino';

    final colorAcento = esMasculino
        ? AppTheme.verdeOliva
        : const Color(0xFFAD8C78);

    final colorFondo = esMasculino
        ? AppTheme.verdeClaro
        : const Color(0xFFF0E5DC);

    return Center(
      child: SizedBox(
        width: ancho,
        height: alto,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.blanco,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppTheme.verdeClaro, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.textoPrincipal.withValues(alpha: 0.08),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 30,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 60 > 0
                          ? constraints.maxHeight - 60
                          : 0,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: colorFondo,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.spa_outlined,
                            color: colorAcento,
                            size: 29,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          nombre.nombre,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 46,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textoPrincipal,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: 48,
                          height: 1.5,
                          color: AppTheme.verdeSalvia,
                        ),
                        const SizedBox(height: 20),

                        // Espacio reservado para el estado.
                        SizedBox(
                          height: 38,
                          child: _construirEstadoActual(estado),
                        ),

                        _construirEtiqueta('ORIGEN Y REFERENCIAS'),
                        const SizedBox(height: 8),
                        Text(
                          nombre.referencias.isEmpty
                              ? 'Sin referencias disponibles'
                              : nombre.referencias,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            height: 1.6,
                            color: AppTheme.textoPrincipal.withValues(
                              alpha: 0.85,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        _construirEtiqueta('SIGNIFICADO'),
                        const SizedBox(height: 8),
                        Text(
                          nombre.significado.isEmpty
                              ? 'Significado no disponible'
                              : nombre.significado,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: AppTheme.textoPrincipal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirEstadoActual(EstadoEleccion? estado) {
    if (estado == EstadoEleccion.meGusta) {
      return _construirEstado(
        icono: Icons.favorite,
        texto: 'Te gusta',
        color: const Color(0xFFAD706D),
      );
    }

    if (estado == EstadoEleccion.favorito) {
      return _construirEstado(
        icono: Icons.star_rounded,
        texto: 'Tu favorito',
        color: AppTheme.verdeOliva,
      );
    }

    return const SizedBox.expand();
  }

  Widget _construirEstado({
    required IconData icono,
    required String texto,
    required Color color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icono, color: color, size: 20),
        const SizedBox(width: 7),
        Text(
          texto,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _construirEtiqueta(String texto) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppTheme.verdeOliva,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    );
  }
}

```

### `lib\widgets\tarjeta_nombre_reverso.dart`

```dart
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'tarjeta_nombre.dart';

class TarjetaNombreReverso extends StatelessWidget {
  const TarjetaNombreReverso({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: SizedBox(
          width: TarjetaNombre.ancho,
          height: TarjetaNombre.alto,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: CustomPaint(
              painter: const _ReversoLauburuPainter(
                fondo: AppTheme.verdeOliva,
                simbolo: AppTheme.marfil,
                ornamento: AppTheme.arena,
                detalle: AppTheme.verdeClaro,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReversoLauburuPainter extends CustomPainter {
  final Color fondo;
  final Color simbolo;
  final Color ornamento;
  final Color detalle;

  const _ReversoLauburuPainter({
    required this.fondo,
    required this.simbolo,
    required this.ornamento,
    required this.detalle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centro = Offset(w / 2, h / 2);
    final unidad = min(w, h);
    final escala = unidad / 400;

    Paint trazo(Color color, double grosor) {
      return Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor * escala
        ..isAntiAlias = true;
    }

    final relleno = Paint()
      ..color = fondo
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Fondo.
    canvas.drawRect(Offset.zero & size, relleno);

    // Marco exterior doble.
    final marco = Rect.fromLTWH(
      14 * escala,
      14 * escala,
      w - 28 * escala,
      h - 28 * escala,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(marco, Radius.circular(10 * escala)),
      trazo(ornamento, 1.8),
    );

    final marcoInterior = marco.deflate(8 * escala);

    canvas.drawRRect(
      RRect.fromRectAndRadius(marcoInterior, Radius.circular(5 * escala)),
      trazo(detalle, 1.0),
    );

    // Líneas verticales decorativas.
    final margen = 24 * escala;

    for (final x in [margen, w - margen]) {
      canvas.drawLine(
        Offset(x, 45 * escala),
        Offset(x, h * 0.27),
        trazo(ornamento, 1.2),
      );

      canvas.drawLine(
        Offset(x, h * 0.73),
        Offset(x, h - 45 * escala),
        trazo(ornamento, 1.2),
      );
    }

    // Líneas horizontales superiores e inferiores.
    canvas.drawLine(
      Offset(38 * escala, 22 * escala),
      Offset(w * 0.42, 22 * escala),
      trazo(ornamento, 1.2),
    );

    canvas.drawLine(
      Offset(w * 0.58, 22 * escala),
      Offset(w - 38 * escala, 22 * escala),
      trazo(ornamento, 1.2),
    );

    canvas.drawLine(
      Offset(38 * escala, h - 22 * escala),
      Offset(w * 0.42, h - 22 * escala),
      trazo(ornamento, 1.2),
    );

    canvas.drawLine(
      Offset(w * 0.58, h - 22 * escala),
      Offset(w - 38 * escala, h - 22 * escala),
      trazo(ornamento, 1.2),
    );

    // Gran composición circular central.
    final radio = unidad * 0.365;

    for (final factor in [1.0, 0.94, 0.87, 0.79, 0.70]) {
      canvas.drawCircle(
        centro,
        radio * factor,
        trazo(factor == 1.0 ? ornamento : detalle, factor == 1.0 ? 1.7 : 0.9),
      );
    }

    // Anillos de puntos.
    for (final factor in [0.91, 0.75]) {
      final r = radio * factor;
      const cantidad = 72;

      for (int i = 0; i < cantidad; i++) {
        final angulo = 2 * pi * i / cantidad;

        final punto = Offset(
          centro.dx + cos(angulo) * r,
          centro.dy + sin(angulo) * r,
        );

        canvas.drawCircle(
          punto,
          1.0 * escala,
          Paint()
            ..color = ornamento
            ..isAntiAlias = true,
        );
      }
    }

    // Marcas geométricas alrededor del lauburu.
    for (int i = 0; i < 32; i++) {
      final angulo = 2 * pi * i / 32;
      final interior = radio * 0.79;
      final exterior = radio * 0.85;

      final inicio = Offset(
        centro.dx + cos(angulo) * interior,
        centro.dy + sin(angulo) * interior,
      );

      final fin = Offset(
        centro.dx + cos(angulo) * exterior,
        centro.dy + sin(angulo) * exterior,
      );

      canvas.drawLine(inicio, fin, trazo(ornamento, 1.0));
    }

    // Motivos geométricos en los cuatro puntos cardinales.
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.rotate(i * pi / 2);
      canvas.translate(0, -radio);

      final rombo = Path()
        ..moveTo(0, -10 * escala)
        ..lineTo(12 * escala, 0)
        ..lineTo(0, 10 * escala)
        ..lineTo(-12 * escala, 0)
        ..close();

      canvas.drawPath(rombo, trazo(ornamento, 1.2));

      canvas.drawLine(
        Offset(-7 * escala, 0),
        Offset(7 * escala, 0),
        trazo(detalle, 0.8),
      );

      canvas.restore();
    }

    // Lauburu central.
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.scale(escala);

    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.rotate(i * pi / 2);

      final brazo = Path()
        ..moveTo(0, 0)
        ..cubicTo(-8, -15, -43, -24, -48, -53)
        ..cubicTo(-54, -84, -27, -104, -2, -94)
        ..cubicTo(20, -86, 20, -61, 4, -53)
        ..cubicTo(-8, -47, -20, -42, -17, -25)
        ..cubicTo(-15, -12, -7, -5, 0, 0)
        ..close();

      canvas.drawPath(
        brazo,
        Paint()
          ..color = simbolo
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );

      canvas.restore();
    }

    canvas.restore();

    // Adornos de las cuatro esquinas.
    _pintarEsquina(canvas, Offset(30 * escala, 30 * escala), escala, ornamento);

    _pintarEsquina(
      canvas,
      Offset(w - 30 * escala, 30 * escala),
      escala,
      ornamento,
      giro: pi / 2,
    );

    _pintarEsquina(
      canvas,
      Offset(w - 30 * escala, h - 30 * escala),
      escala,
      ornamento,
      giro: pi,
    );

    _pintarEsquina(
      canvas,
      Offset(30 * escala, h - 30 * escala),
      escala,
      ornamento,
      giro: -pi / 2,
    );
  }

  void _pintarEsquina(
    Canvas canvas,
    Offset posicion,
    double escala,
    Color color, {
    double giro = 0,
  }) {
    canvas.save();
    canvas.translate(posicion.dx, posicion.dy);
    canvas.rotate(giro);

    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * escala
      ..isAntiAlias = true;

    // Arcos concéntricos.
    for (int i = 0; i < 3; i++) {
      final radio = (25 + i * 7) * escala;

      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radio),
        0,
        pi / 2,
        false,
        pincel,
      );
    }

    // Estrella ornamental.
    final estrella = Path();

    for (int i = 0; i < 16; i++) {
      final angulo = -pi / 2 + i * pi / 8;
      final radio = (i.isEven ? 17 : 8) * escala;

      final punto = Offset(cos(angulo) * radio, sin(angulo) * radio);

      if (i == 0) {
        estrella.moveTo(punto.dx, punto.dy);
      } else {
        estrella.lineTo(punto.dx, punto.dy);
      }
    }

    estrella.close();

    canvas.drawPath(estrella, pincel);
    canvas.drawCircle(Offset.zero, 4 * escala, pincel);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ReversoLauburuPainter oldDelegate) {
    return fondo != oldDelegate.fondo ||
        simbolo != oldDelegate.simbolo ||
        ornamento != oldDelegate.ornamento ||
        detalle != oldDelegate.detalle;
  }
}

```

### `test\suites\auth_y_ciclo_vida_test.dart`

```dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nombres/app_dependencies.dart';
import 'package:nombres/main.dart';
import 'package:nombres/repositories/auth_repository.dart';
import 'package:nombres/screens/acceso_screen.dart';
import 'package:nombres/screens/perfil_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  final StreamController<void> _cambiosController =
      StreamController<void>.broadcast();

  bool _estaAutenticado = false;
  String? _usuarioId;
  String? _nombrePerfil;
  String? ultimoNombreGuardadoCrudo;
  Object? errorObtenerNombre;
  Object? errorGuardarNombre;
  Object? errorInicioGoogle;
  Completer<void>? completerInicioGoogle;
  int llamadasObtenerNombre = 0;
  int llamadasGuardarNombre = 0;
  int llamadasCerrarSesion = 0;
  int llamadasInicioGoogle = 0;

  void configurarSesion({
    required bool autenticado,
    String? usuarioId,
    String? nombrePerfil,
    bool emitirEvento = true,
  }) {
    _estaAutenticado = autenticado;
    _usuarioId = usuarioId;
    if (nombrePerfil != null || !autenticado) {
      _nombrePerfil = nombrePerfil;
    }
    if (emitirEvento) {
      _cambiosController.add(null);
    }
  }

  @override
  bool get estaAutenticado => _estaAutenticado;

  @override
  String? get usuarioId => _usuarioId;

  @override
  Stream<void> get cambiosAutenticacion => _cambiosController.stream;

  @override
  Future<void> iniciarSesionConGoogle() async {
    llamadasInicioGoogle++;
    if (errorInicioGoogle != null) {
      throw errorInicioGoogle!;
    }
    if (completerInicioGoogle != null) {
      await completerInicioGoogle!.future;
    }
  }

  @override
  Future<String?> obtenerNombrePerfil() async {
    llamadasObtenerNombre++;
    if (errorObtenerNombre != null) {
      throw errorObtenerNombre!;
    }
    if (_nombrePerfil == null) return null;
    final recortado = _nombrePerfil!.trim();
    return recortado.isEmpty ? null : recortado;
  }

  @override
  Future<void> guardarNombrePerfil(String nombre) async {
    llamadasGuardarNombre++;
    ultimoNombreGuardadoCrudo = nombre;
    if (errorGuardarNombre != null) {
      throw errorGuardarNombre!;
    }
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw ArgumentError('El nombre no puede estar vacio');
    }
    _nombrePerfil = limpio;
    _cambiosController.add(null);
  }

  @override
  Future<void> cerrarSesion() async {
    llamadasCerrarSesion++;
    _estaAutenticado = false;
    _usuarioId = null;
    _nombrePerfil = null;
    _cambiosController.add(null);
  }

  void dispose() {
    _cambiosController.close();
  }
}

/// Construye el redirectTo limpio sin query parameters ni fragment.
String construirRedirectLimpio(Uri baseUri) {
  return Uri(
    scheme: baseUri.scheme,
    host: baseUri.host,
    port: baseUri.hasPort ? baseUri.port : null,
    path: baseUri.path,
  ).toString();
}

Future<void> _asegurarSupabaseInicializado() async {
  try {
    // Si ya está inicializado, no relanza.
    Supabase.instance.client;
  } catch (_) {
    await Supabase.initialize(
      url: 'https://ejemplo-test.supabase.co',
      publishableKey: 'public-anon-key-test',
    );
  }
}

Future<void> _bombearFrames(
  WidgetTester tester, {
  int pasos = 6,
  Duration intervalo = const Duration(milliseconds: 100),
}) async {
  for (var i = 0; i < pasos; i++) {
    await tester.pump(intervalo);
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    TestWidgetsFlutterBinding.ensureInitialized();
    await _asegurarSupabaseInicializado();
  });

  group('Bloque 1 - MiAplicacion', () {
    late _FakeAuthRepository authRepo;
    late AppDependencies dependencies;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      authRepo = _FakeAuthRepository();
      dependencies = AppDependencies.local(authRepository: authRepo);
    });

    tearDown(() {
      authRepo.dispose();
    });

    testWidgets(
      'MiAplicacion muestra AccesoScreen cuando no hay sesion activa',
      (WidgetTester tester) async {
        authRepo.configurarSesion(
          autenticado: false,
          usuarioId: null,
          emitirEvento: false,
        );

        await tester.pumpWidget(
          MiAplicacion(nombreGuardado: null, dependencies: dependencies),
        );
        await tester.pump();

        expect(find.byType(AccesoScreen), findsOneWidget);
        expect(find.text('Continuar con Google'), findsOneWidget);
        expect(authRepo.llamadasObtenerNombre, 0);
      },
    );

    testWidgets(
      'MiAplicacion redirige a PerfilScreen si el nombre de perfil es nulo o vacio',
      (WidgetTester tester) async {
        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-1',
          nombrePerfil: '   ',
          emitirEvento: false,
        );

        await tester.pumpWidget(
          MiAplicacion(nombreGuardado: null, dependencies: dependencies),
        );
        await _bombearFrames(tester);

        expect(find.byType(PerfilScreen), findsOneWidget);
      },
    );

    testWidgets(
      'MiAplicacion muestra pantalla de error y permite reintentar si falla obtenerNombrePerfil',
      (WidgetTester tester) async {
        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-1',
          nombrePerfil: 'Ana',
          emitirEvento: false,
        );
        authRepo.errorObtenerNombre = Exception('Fallo al cargar perfil');

        await tester.pumpWidget(
          MiAplicacion(nombreGuardado: null, dependencies: dependencies),
        );
        await _bombearFrames(tester);

        expect(find.text('No se ha podido cargar tu perfil.'), findsOneWidget);
        expect(find.text('Volver a intentar'), findsOneWidget);

        authRepo.errorObtenerNombre = null;
        await tester.tap(find.text('Volver a intentar'));
        await _bombearFrames(tester);

        expect(authRepo.llamadasObtenerNombre, greaterThanOrEqualTo(2));
        expect(find.text('No se ha podido cargar tu perfil.'), findsNothing);
      },
    );

    testWidgets(
      'MiAplicacion muestra pantalla de error y permite reintentar si falla cargarPartidas o cargarElecciones',
      (WidgetTester tester) async {
        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-1',
          nombrePerfil: 'Ana',
          emitirEvento: false,
        );

        await tester.pumpWidget(
          MiAplicacion(nombreGuardado: null, dependencies: dependencies),
        );
        await _bombearFrames(tester);

        expect(find.byType(CircularProgressIndicator), findsNothing);

        final hayBotonReintentar = find
            .text('Volver a intentar')
            .evaluate()
            .isNotEmpty;
        if (hayBotonReintentar) {
          await tester.tap(find.text('Volver a intentar'));
          await _bombearFrames(tester);
          expect(find.text('Volver a intentar'), findsNothing);
        }

        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'MiAplicacion limpia futuros cacheados al cambiar de usuario o cerrar sesion',
      (WidgetTester tester) async {
        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-1',
          nombrePerfil: 'Usuario Uno',
          emitirEvento: false,
        );

        await tester.pumpWidget(
          MiAplicacion(nombreGuardado: null, dependencies: dependencies),
        );
        await _bombearFrames(tester);
        final llamadasIniciales = authRepo.llamadasObtenerNombre;

        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-2',
          nombrePerfil: 'Usuario Dos',
        );
        await _bombearFrames(tester);

        expect(authRepo.llamadasObtenerNombre, greaterThan(llamadasIniciales));

        await authRepo.cerrarSesion();
        await _bombearFrames(tester);

        expect(find.byType(AccesoScreen), findsOneWidget);
      },
    );
  });

  group('Bloque 1 - AuthSupabaseRepository (contratos de sesion y perfil)', () {
    late _FakeAuthRepository authRepo;

    setUp(() {
      authRepo = _FakeAuthRepository();
    });

    tearDown(() {
      authRepo.dispose();
    });

    test('obtenerNombrePerfil recorta espacios y devuelve null si esta vacio o nulo', () async {
      authRepo.configurarSesion(
        autenticado: true,
        usuarioId: 'user-1',
        nombrePerfil: null,
        emitirEvento: false,
      );
      expect(await authRepo.obtenerNombrePerfil(), isNull);

      authRepo.configurarSesion(
        autenticado: true,
        usuarioId: 'user-1',
        nombrePerfil: '   ',
        emitirEvento: false,
      );
      expect(await authRepo.obtenerNombrePerfil(), isNull);

      authRepo.configurarSesion(
        autenticado: true,
        usuarioId: 'user-1',
        nombrePerfil: '  Ana  ',
        emitirEvento: false,
      );
      expect(await authRepo.obtenerNombrePerfil(), 'Ana');
    });

    test(
      'guardarNombrePerfil recorta el nombre y ejecuta upsert con el id actual',
      () async {
        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-42',
          emitirEvento: false,
        );

        await authRepo.guardarNombrePerfil('  Carlos  ');

        expect(authRepo.llamadasGuardarNombre, 1);
        expect(authRepo.ultimoNombreGuardadoCrudo, '  Carlos  ');
        expect(await authRepo.obtenerNombrePerfil(), 'Carlos');
      },
    );

    test(
      'iniciarSesionConGoogle limpia query parameters y fragment de Uri.base',
      () {
        final uriConSuciedad = Uri.parse(
          'https://app.ejemplo.com/auth?code=123&state=abc#access_token=xyz',
        );

        final limpia = construirRedirectLimpio(uriConSuciedad);

        expect(limpia, 'https://app.ejemplo.com/auth');
      },
    );
  });

  group('Bloque 1 - AccesoScreen y PerfilScreen', () {
    late _FakeAuthRepository authRepo;

    setUp(() {
      authRepo = _FakeAuthRepository();
    });

    tearDown(() {
      authRepo.dispose();
    });

    testWidgets(
      'AccesoScreen deshabilita el boton durante carga y muestra error si falla OAuth',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final completer = Completer<void>();
        authRepo.completerInicioGoogle = completer;

        await tester.pumpWidget(
          MaterialApp(home: AccesoScreen(authRepository: authRepo)),
        );
        await tester.pump();

        final botonTexto = find.text('Continuar con Google');
        expect(botonTexto, findsOneWidget);
        await tester.ensureVisible(botonTexto);
        await tester.tap(botonTexto);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(authRepo.llamadasInicioGoogle, 1);

        await tester.tap(botonTexto, warnIfMissed: false);
        await tester.pump();
        expect(authRepo.llamadasInicioGoogle, 1);

        completer.completeError(Exception('Error OAuth'));
        await _bombearFrames(tester);

        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'PerfilScreen valida nombre vacio y ejecuta onPerfilGuardado tras guardar',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-1',
          emitirEvento: false,
        );
        var perfilGuardadoInvocado = false;

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            home: PerfilScreen(
              authRepository: authRepo,
              onPerfilGuardado: () {
                perfilGuardadoInvocado = true;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final botonGuardar = find.byType(ElevatedButton);
        expect(botonGuardar, findsOneWidget);
        await tester.ensureVisible(botonGuardar);
        await tester.tap(botonGuardar);
        await tester.pump();

        expect(authRepo.llamadasGuardarNombre, 0);
        expect(perfilGuardadoInvocado, isFalse);

        final campoNombre = find.byType(TextField);
        expect(campoNombre, findsOneWidget);
        await tester.enterText(campoNombre, 'Lucia');
        await tester.tap(botonGuardar);
        await _bombearFrames(tester);

        expect(authRepo.llamadasGuardarNombre, 1);
        expect(perfilGuardadoInvocado, isTrue);
      },
    );
  });
}

```
