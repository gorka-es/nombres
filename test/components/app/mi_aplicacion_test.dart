import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/app_dependencies.dart';
import 'package:nombres/main.dart';
import 'package:nombres/screens/acceso_screen.dart';
import 'package:nombres/screens/inicio_screen.dart';
import 'package:nombres/screens/perfil_screen.dart';

import '../../support/fakes/fake_auth_repository.dart';
import '../../support/fakes/fake_elecciones_repository.dart';
import '../../support/fakes/fake_nombres_repository.dart';
import '../../support/fakes/fake_partidas_repository.dart';

void main() {
  late FakeAuthRepository authRepository;
  late FakePartidasRepository partidasRepository;
  late FakeEleccionesRepository eleccionesRepository;
  late FakeNombresRepository nombresRepository;
  late AppDependencies dependencies;

  setUp(() {
    authRepository = FakeAuthRepository();
    partidasRepository = FakePartidasRepository();
    eleccionesRepository = FakeEleccionesRepository();
    nombresRepository = FakeNombresRepository();

    dependencies = AppDependencies(
      partidas: partidasRepository,
      elecciones: eleccionesRepository,
      nombres: nombresRepository,
      auth: authRepository,
    );
  });

  tearDown(() async {
    await authRepository.dispose();
    await eleccionesRepository.dispose();
  });

  group('MiAplicacion', () {
    testWidgets('APP-001: muestra AccesoScreen cuando no hay sesión activa', (
      tester,
    ) async {
      await tester.pumpWidget(MiAplicacion(dependencies: dependencies));
      await tester.pumpAndSettle();

      expect(find.byType(AccesoScreen), findsOneWidget);
      expect(find.text('Continuar con Google'), findsOneWidget);
      expect(authRepository.llamadasObtenerNombrePerfil, 0);
      expect(partidasRepository.llamadasCargarPartidas, 0);
      expect(eleccionesRepository.llamadasCargarElecciones, 0);
    });

    testWidgets(
      'APP-002: muestra carga cuando hay sesión pero no hay identificador de usuario',
      (tester) async {
        authRepository.establecerSesionSinUsuarioId();

        await tester.pumpWidget(MiAplicacion(dependencies: dependencies));
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(AccesoScreen), findsNothing);
        expect(find.byType(PerfilScreen), findsNothing);
        expect(find.byType(InicioScreen), findsNothing);
        expect(authRepository.llamadasObtenerNombrePerfil, 0);
      },
    );

    testWidgets('APP-003: dirige a PerfilScreen cuando el perfil está vacío', (
      tester,
    ) async {
      authRepository.establecerSesion(usuarioId: 'user-1', nombrePerfil: '   ');

      await tester.pumpWidget(MiAplicacion(dependencies: dependencies));
      await tester.pumpAndSettle();

      expect(find.byType(PerfilScreen), findsOneWidget);
      expect(authRepository.llamadasObtenerNombrePerfil, 1);
      expect(partidasRepository.llamadasCargarPartidas, 0);
      expect(eleccionesRepository.llamadasCargarElecciones, 0);
    });

    testWidgets(
      'APP-004: carga partidas y elecciones y muestra InicioScreen con perfil válido',
      (tester) async {
        authRepository.establecerSesion(
          usuarioId: 'user-1',
          nombrePerfil: 'Ana',
        );

        await tester.pumpWidget(MiAplicacion(dependencies: dependencies));
        await tester.pumpAndSettle();

        expect(find.byType(InicioScreen), findsOneWidget);
        expect(find.text('¡Hola, Ana!'), findsOneWidget);
        expect(authRepository.llamadasObtenerNombrePerfil, 1);
        expect(partidasRepository.llamadasCargarPartidas, 1);
        expect(eleccionesRepository.llamadasCargarElecciones, 1);
        expect(partidasRepository.usuariosCargados, ['user-1']);
        expect(eleccionesRepository.usuariosCargados, ['user-1']);
      },
    );

    testWidgets(
      'APP-005: no repite las cargas al reconstruirse con el mismo usuario',
      (tester) async {
        authRepository.establecerSesion(
          usuarioId: 'user-1',
          nombrePerfil: 'Ana',
        );

        await tester.pumpWidget(MiAplicacion(dependencies: dependencies));
        await tester.pumpAndSettle();

        await tester.pumpWidget(MiAplicacion(dependencies: dependencies));
        await tester.pumpAndSettle();

        expect(authRepository.llamadasObtenerNombrePerfil, 1);
        expect(partidasRepository.llamadasCargarPartidas, 1);
        expect(eleccionesRepository.llamadasCargarElecciones, 1);
      },
    );

    testWidgets(
      'APP-006: actualiza los datos al cambiar de usuario y limpia las cargas al cerrar sesión',
      (tester) async {
        authRepository.establecerSesion(
          usuarioId: 'user-1',
          nombrePerfil: 'Ana',
        );

        await tester.pumpWidget(MiAplicacion(dependencies: dependencies));
        await tester.pumpAndSettle();

        expect(find.text('¡Hola, Ana!'), findsOneWidget);

        authRepository.establecerSesion(
          usuarioId: 'user-2',
          nombrePerfil: 'Carlos',
        );
        await tester.pumpAndSettle();

        expect(find.text('¡Hola, Carlos!'), findsOneWidget);
        expect(authRepository.llamadasObtenerNombrePerfil, 2);
        expect(partidasRepository.usuariosCargados, ['user-1', 'user-2']);
        expect(eleccionesRepository.usuariosCargados, ['user-1', 'user-2']);

        authRepository.limpiarSesion();
        await tester.pumpAndSettle();

        expect(find.byType(AccesoScreen), findsOneWidget);

        authRepository.establecerSesion(
          usuarioId: 'user-2',
          nombrePerfil: 'Carlos',
        );
        await tester.pumpAndSettle();

        expect(find.text('¡Hola, Carlos!'), findsOneWidget);
        expect(authRepository.llamadasObtenerNombrePerfil, 3);
        expect(partidasRepository.llamadasCargarPartidas, 3);
        expect(eleccionesRepository.llamadasCargarElecciones, 3);
      },
    );
  });
}
