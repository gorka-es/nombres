import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/screens/acceso_screen.dart';

import '../../support/fakes/fake_auth_repository.dart';

void main() {
  group('AccesoScreen', () {
    late FakeAuthRepository authRepository;

    setUp(() {
      authRepository = FakeAuthRepository();
    });

    tearDown(() async {
      await authRepository.dispose();
    });

    Future<void> mostrarPantalla(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(home: AccesoScreen(authRepository: authRepository)),
      );
    }

    testWidgets('muestra el contenido inicial de acceso', (tester) async {
      await mostrarPantalla(tester);

      expect(find.text('Nombres'), findsOneWidget);
      expect(find.text('Bienvenido'), findsOneWidget);
      expect(find.text('Cada nombre tiene una historia.'), findsOneWidget);
      expect(find.text('Continuar con Google'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(authRepository.llamadasIniciarSesionConGoogle, 0);
    });

    testWidgets('inicia sesión al pulsar el botón', (tester) async {
      await mostrarPantalla(tester);

      await tester.tap(find.text('Continuar con Google'));
      await tester.pump();

      expect(authRepository.llamadasIniciarSesionConGoogle, 1);
      expect(find.text('Conectando...'), findsOneWidget);
    });

    testWidgets('muestra carga y deshabilita el botón mientras espera', (
      tester,
    ) async {
      final pendiente = Completer<void>();
      authRepository.iniciarSesionConGooglePendiente = pendiente;

      await mostrarPantalla(tester);

      await tester.tap(find.text('Continuar con Google'));
      await tester.pump();

      expect(find.text('Conectando...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final boton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

      expect(boton.onPressed, isNull);
      expect(authRepository.llamadasIniciarSesionConGoogle, 1);

      pendiente.complete();
      await tester.pump();
      await tester.pump();

      // La pantalla mantiene el estado de carga si el inicio de sesión
      // termina correctamente: normalmente el flujo OAuth redirige.
      expect(find.text('Conectando...'), findsOneWidget);
    });

    testWidgets('no inicia dos operaciones con pulsaciones repetidas', (
      tester,
    ) async {
      final pendiente = Completer<void>();
      authRepository.iniciarSesionConGooglePendiente = pendiente;

      await mostrarPantalla(tester);

      await tester.tap(find.text('Continuar con Google'));
      await tester.pump();

      await tester.tap(find.text('Conectando...'), warnIfMissed: false);
      await tester.pump();

      expect(authRepository.llamadasIniciarSesionConGoogle, 1);

      pendiente.complete();
      await tester.pump();
    });

    testWidgets('muestra un mensaje si falla el inicio de sesión', (
      tester,
    ) async {
      authRepository.errorIniciarSesionConGoogle = Exception('Error OAuth');

      await mostrarPantalla(tester);

      await tester.tap(find.text('Continuar con Google'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text(
          'No se ha podido iniciar sesión con Google. '
          'Inténtalo de nuevo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Continuar con Google'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('permite volver a intentar después de un error', (
      tester,
    ) async {
      authRepository.errorIniciarSesionConGoogle = Exception('Error OAuth');

      await mostrarPantalla(tester);

      await tester.tap(find.text('Continuar con Google'));
      await tester.pump();
      await tester.pump();

      expect(authRepository.llamadasIniciarSesionConGoogle, 1);

      authRepository.errorIniciarSesionConGoogle = null;

      await tester.tap(find.text('Continuar con Google'));
      await tester.pump();

      expect(authRepository.llamadasIniciarSesionConGoogle, 2);
      expect(find.text('Conectando...'), findsOneWidget);
    });
  });
}
