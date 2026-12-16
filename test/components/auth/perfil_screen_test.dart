import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/screens/perfil_screen.dart';

import '../../support/fakes/fake_auth_repository.dart';

void main() {
  group('PerfilScreen', () {
    late FakeAuthRepository authRepository;
    late int llamadasPerfilGuardado;

    setUp(() {
      authRepository = FakeAuthRepository();
      llamadasPerfilGuardado = 0;
    });

    tearDown(() async {
      await authRepository.dispose();
    });

    Future<void> mostrarPantalla(
      WidgetTester tester, {
      String? nombreInicial,
    }) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: PerfilScreen(
            authRepository: authRepository,
            nombreInicial: nombreInicial,
            onPerfilGuardado: () {
              llamadasPerfilGuardado++;
            },
          ),
        ),
      );
    }

    testWidgets('muestra el contenido inicial y el nombre recibido', (
      tester,
    ) async {
      await mostrarPantalla(tester, nombreInicial: 'Laura');

      expect(find.text('¡Bienvenido!'), findsOneWidget);
      expect(find.text('¿Cómo te llamas?'), findsOneWidget);
      expect(find.text('Tu nombre'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);

      final campo = tester.widget<TextField>(find.byType(TextField));

      expect(campo.controller!.text, 'Laura');
      expect(authRepository.llamadasGuardarNombrePerfil, 0);
      expect(llamadasPerfilGuardado, 0);
    });

    testWidgets('rechaza un nombre vacío sin llamar al repositorio', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.tap(find.text('Continuar'));
      await tester.pump();

      expect(find.text('Escribe tu nombre para continuar.'), findsOneWidget);
      expect(authRepository.llamadasGuardarNombrePerfil, 0);
      expect(llamadasPerfilGuardado, 0);
    });

    testWidgets('rechaza un nombre compuesto solo por espacios', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.text('Continuar'));
      await tester.pump();

      expect(find.text('Escribe tu nombre para continuar.'), findsOneWidget);
      expect(authRepository.llamadasGuardarNombrePerfil, 0);
      expect(authRepository.nombresGuardados, isEmpty);
    });

    testWidgets('guarda el nombre recortado y avisa al completar', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.enterText(find.byType(TextField), '  Laura  ');
      await tester.tap(find.text('Continuar'));
      await tester.pump();
      await tester.pump();

      expect(authRepository.llamadasGuardarNombrePerfil, 1);
      expect(authRepository.nombresGuardados, ['Laura']);
      expect(authRepository.nombrePerfil, 'Laura');
      expect(llamadasPerfilGuardado, 1);
    });

    testWidgets('muestra carga y bloquea el botón mientras guarda', (
      tester,
    ) async {
      final pendiente = Completer<void>();
      authRepository.guardarNombrePerfilPendiente = pendiente;

      await mostrarPantalla(tester);

      await tester.enterText(find.byType(TextField), 'Laura');
      await tester.tap(find.text('Continuar'));
      await tester.pump();

      // Mientras el guardado está pendiente, debe mostrarse la carga.
      expect(authRepository.llamadasGuardarNombrePerfil, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final botonDuranteCarga = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );

      expect(botonDuranteCarga.onPressed, isNull);
      expect(llamadasPerfilGuardado, 0);

      // Finalizamos la operación pendiente.
      pendiente.complete();
      await tester.pump();
      await tester.pump();

      // Al terminar, desaparece la carga y se ejecuta el callback.
      expect(llamadasPerfilGuardado, 1);
    });

    testWidgets('muestra un error y permite volver a guardar', (tester) async {
      authRepository.errorGuardarNombrePerfil = Exception('Error al guardar');

      await mostrarPantalla(tester);

      await tester.enterText(find.byType(TextField), 'Laura');
      await tester.tap(find.text('Continuar'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text(
          'No se ha podido guardar tu nombre: '
          'Exception: Error al guardar',
        ),
        findsOneWidget,
      );
      expect(authRepository.llamadasGuardarNombrePerfil, 1);
      expect(llamadasPerfilGuardado, 0);
      expect(find.text('Continuar'), findsOneWidget);

      authRepository.errorGuardarNombrePerfil = null;

      await tester.tap(find.text('Continuar'));
      await tester.pump();
      await tester.pump();

      expect(authRepository.llamadasGuardarNombrePerfil, 2);
      expect(authRepository.nombrePerfil, 'Laura');
      expect(llamadasPerfilGuardado, 1);
    });
  });
}
