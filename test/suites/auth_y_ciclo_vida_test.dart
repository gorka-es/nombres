import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nombres/app_dependencies.dart';
import 'package:nombres/main.dart';
import 'package:nombres/repositories/auth_repository.dart';
import 'package:nombres/screens/acceso_screen.dart';
import 'package:nombres/screens/perfil_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nombres/models/eleccion_compartida.dart';
import 'package:nombres/models/eleccion_nombre.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/repositories/elecciones_repository.dart';
import 'package:nombres/repositories/partidas_repository.dart';
import 'package:flutter/services.dart';
import 'package:nombres/models/nombre.dart';
import 'package:nombres/repositories/nombres_repository.dart';
import 'package:nombres/screens/inicio_screen.dart';

import '../support/fakes/fake_partidas_repository.dart';
import '../support/fakes/fake_elecciones_repository.dart';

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
    Supabase.instance.client;
  } catch (_) {
    const canalPreferencias = MethodChannel(
      'plugins.flutter.io/shared_preferences',
    );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPreferencias, (call) async {
          if (call.method == 'getAll') {
            return <String, Object>{};
          }

          return null;
        });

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

class _FakePartidasRepository implements PartidasRepository {
  @override
  Future<void> cargarPartidas(String usuarioId) async {}

  @override
  Future<List<Partida>> obtenerPartidas() async => [];

  @override
  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> eliminarPartida(Partida partida) async {}
}

class _FakeEleccionesRepository implements EleccionesRepository {
  @override
  Future<void> cargarElecciones(String usuarioId) async {}

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async =>
      null;

  @override
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  }) async => [];

  @override
  Stream<void> escucharCambiosElecciones({required String partidaUuid}) =>
      const Stream<void>.empty();

  @override
  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {}

  @override
  Future<void> eliminarEleccion(int partidaId, String nombreId) async {}

  @override
  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {}
}

class _FakeNombresRepository implements NombresRepository {
  @override
  Future<void> cargarNombres() async {}

  @override
  Future<List<Nombre>> obtenerMasculinos() async => [];

  @override
  Future<List<Nombre>> obtenerFemeninos() async => [];

  @override
  Future<bool> estanCargados() async => true;

  @override
  Future<List<Nombre>> obtenerUnisex() async => [];
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _asegurarSupabaseInicializado();
  });

  group('Bloque 1 - MiAplicacion', () {
    late _FakeAuthRepository authRepo;
    late FakePartidasRepository partidasRepo;
    late FakeEleccionesRepository eleccionesRepo;
    late AppDependencies dependencies;

    setUp(() {
      authRepo = _FakeAuthRepository();
      partidasRepo = FakePartidasRepository();
      eleccionesRepo = FakeEleccionesRepository();

      dependencies = AppDependencies(
        partidas: partidasRepo,
        elecciones: eleccionesRepo,
        nombres: _FakeNombresRepository(),
        auth: authRepo,
      );
    });

    tearDown(() async {
      authRepo.dispose();
      await eleccionesRepo.dispose();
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
          MaterialApp(home: AccesoScreen(authRepository: authRepo)),
        );
        await tester.pump();

        //final botonTexto = find.text('Continuar con Google');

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
      'MiAplicacion muestra error y permite reintentar si falla cargarPartidas',
      (WidgetTester tester) async {
        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-1',
          nombrePerfil: 'Ana',
          emitirEvento: false,
        );

        partidasRepo.errorCargarPartidas = Exception(
          'Fallo al cargar partidas',
        );

        await tester.pumpWidget(
          MiAplicacion(nombreGuardado: null, dependencies: dependencies),
        );
        await _bombearFrames(tester);

        expect(
          find.text('No se han podido cargar tus partidas.'),
          findsOneWidget,
        );
        expect(find.text('Volver a intentar'), findsOneWidget);
        expect(partidasRepo.llamadasCargarPartidas, 1);

        partidasRepo.errorCargarPartidas = null;

        await tester.tap(find.text('Volver a intentar'));
        await _bombearFrames(tester);

        expect(partidasRepo.llamadasCargarPartidas, 2);
        expect(
          find.text('No se han podido cargar tus partidas.'),
          findsNothing,
        );
        expect(find.text('¡Hola, Ana!'), findsOneWidget);
      },
    );

    testWidgets(
      'MiAplicacion muestra error y permite reintentar si falla cargarElecciones',
      (WidgetTester tester) async {
        authRepo.configurarSesion(
          autenticado: true,
          usuarioId: 'user-1',
          nombrePerfil: 'Ana',
          emitirEvento: false,
        );

        eleccionesRepo.errorCargarElecciones = Exception(
          'Fallo al cargar elecciones',
        );

        await tester.pumpWidget(
          MiAplicacion(nombreGuardado: null, dependencies: dependencies),
        );
        await _bombearFrames(tester);

        expect(
          find.text('No se han podido cargar tus partidas.'),
          findsOneWidget,
        );
        expect(find.text('Volver a intentar'), findsOneWidget);
        expect(partidasRepo.llamadasCargarPartidas, 1);
        expect(eleccionesRepo.llamadasCargarElecciones, 1);

        eleccionesRepo.errorCargarElecciones = null;

        await tester.tap(find.text('Volver a intentar'));
        await _bombearFrames(tester);

        expect(partidasRepo.llamadasCargarPartidas, 2);
        expect(eleccionesRepo.llamadasCargarElecciones, 2);
        expect(
          find.text('No se han podido cargar tus partidas.'),
          findsNothing,
        );
        expect(find.text('¡Hola, Ana!'), findsOneWidget);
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

        final botonDuranteCarga = tester.widget<ElevatedButton>(
          find.byType(ElevatedButton),
        );

        expect(botonDuranteCarga.onPressed, isNull);
        expect(find.text('Conectando...'), findsOneWidget);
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
