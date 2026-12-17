import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/screens/unirse_partida_dialog.dart';

import '../../support/fakes/fake_invitaciones_repository.dart';

import 'dart:async';

void main() {
  group('UnirsePartidaDialog', () {
    late FakeInvitacionesRepository invitacionesRepository;

    setUp(() {
      invitacionesRepository = FakeInvitacionesRepository(
        resultadoAceptarInvitacion: 'uuid-partida-123',
      );
    });

    testWidgets('UNR-001 acepta un código válido y devuelve la partida', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? resultado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      expect(find.text('Unirme a una partida'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'abcd1234efgh5678ijkl',
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(
        invitacionesRepository.ultimoCodigoAceptado,
        'ABCD1234EFGH5678IJKL',
      );
      expect(resultado, 'uuid-partida-123');
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-002 rechaza un código con longitud incorrecta', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'CODIGO-CORTO',
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(
        find.text('El código debe tener exactamente 20 caracteres.'),
        findsOneWidget,
      );
      expect(invitacionesRepository.llamadasAceptarInvitacion, 0);
      expect(find.text('Unirme a una partida'), findsOneWidget);
      expect(find.byKey(const ValueKey('unirse_confirmar')), findsOneWidget);
    });

    testWidgets('UNR-003 muestra error si falla la aceptación', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.errorAceptarInvitacion = Exception(
        'Error de prueba',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'ABCD1234EFGH5678IJKL',
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(
        find.text(
          'No se ha podido aceptar la invitación. '
          'Comprueba que el código sea correcto y que siga vigente.',
        ),
        findsOneWidget,
      );
      expect(find.text('Unirme a una partida'), findsOneWidget);
      expect(find.byKey(const ValueKey('unirse_codigo')), findsOneWidget);
      expect(find.byKey(const ValueKey('unirse_confirmar')), findsOneWidget);
    });

    testWidgets('UNR-004 permite reintentar tras un error', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.errorAceptarInvitacion = Exception(
        'Error de prueba',
      );

      String? resultado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      // Primer intento: debe fallar.
      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'ABCD1234EFGH5678IJKL',
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(
        find.text(
          'No se ha podido aceptar la invitación. '
          'Comprueba que el código sea correcto y que siga vigente.',
        ),
        findsOneWidget,
      );

      // Corregimos el problema del repositorio.
      invitacionesRepository.errorAceptarInvitacion = null;

      // Segundo intento: debe funcionar.
      final campoCodigo = find.byKey(const ValueKey('unirse_codigo'));

      await tester.tap(campoCodigo);
      await tester.enterText(campoCodigo, 'WXYZ1234ABCD5678EFGH');
      await tester.pump();

      expect(
        find.text(
          'No se ha podido aceptar la invitación. '
          'Comprueba que el código sea correcto y que siga vigente.',
        ),
        findsNothing,
      );

      expect(
        find.text(
          'No se ha podido aceptar la invitación. '
          'Comprueba que el código sea correcto y que siga vigente.',
        ),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 2);
      expect(
        invitacionesRepository.ultimoCodigoAceptado,
        'WXYZ1234ABCD5678EFGH',
      );
      expect(resultado, 'uuid-partida-123');
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-005 bloquea nuevos envíos mientras procesa', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.aceptarInvitacionPendiente = Completer<void>();

      String? resultado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'ABCD1234EFGH5678IJKL',
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pump();

      // La petición sigue pendiente y solo debe haberse iniciado una vez.
      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);

      // El campo queda deshabilitado.
      final campo = tester.widget<TextField>(
        find.byKey(const ValueKey('unirse_codigo')),
      );
      expect(campo.enabled, isFalse);

      // El botón queda deshabilitado y muestra el indicador de carga.
      final boton = tester.widget<FilledButton>(
        find.byKey(const ValueKey('unirse_confirmar')),
      );
      expect(boton.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Finalizamos la operación pendiente.
      invitacionesRepository.aceptarInvitacionPendiente!.complete();
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(resultado, 'uuid-partida-123');
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-006 permite cancelar sin aceptar la invitación', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? resultado = 'sin-cancelar';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      expect(find.text('Unirme a una partida'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'ABCD1234EFGH5678IJKL',
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(resultado, isNull);
      expect(invitacionesRepository.llamadasAceptarInvitacion, 0);
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-007 rechaza un código vacío', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(
        find.text('El código debe tener exactamente 20 caracteres.'),
        findsOneWidget,
      );
      expect(invitacionesRepository.llamadasAceptarInvitacion, 0);
      expect(find.text('Unirme a una partida'), findsOneWidget);
    });

    testWidgets('UNR-008 permite aceptar desde el teclado', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? resultado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'abcd1234efgh5678ijkl',
      );

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(
        invitacionesRepository.ultimoCodigoAceptado,
        'ABCD1234EFGH5678IJKL',
      );
      expect(resultado, 'uuid-partida-123');
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-009 deshabilita cancelar mientras procesa', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.aceptarInvitacionPendiente = Completer<void>();

      String? resultado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'ABCD1234EFGH5678IJKL',
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pump();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);

      final botonCancelar = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Cancelar'),
      );

      expect(botonCancelar.onPressed, isNull);
      expect(find.text('Unirme a una partida'), findsOneWidget);

      invitacionesRepository.aceptarInvitacionPendiente!.complete();
      await tester.pumpAndSettle();

      expect(resultado, 'uuid-partida-123');
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-010 limpia el error de validación al corregir el código', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? resultado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      final campoCodigo = find.byKey(const ValueKey('unirse_codigo'));

      await tester.enterText(campoCodigo, 'CODIGO-CORTO');
      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(
        find.text('El código debe tener exactamente 20 caracteres.'),
        findsOneWidget,
      );
      expect(invitacionesRepository.llamadasAceptarInvitacion, 0);

      await tester.tap(campoCodigo);
      await tester.enterText(campoCodigo, 'ABCD1234EFGH5678IJKL');
      await tester.pump();

      expect(
        find.text('El código debe tener exactamente 20 caracteres.'),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(
        invitacionesRepository.ultimoCodigoAceptado,
        'ABCD1234EFGH5678IJKL',
      );
      expect(resultado, 'uuid-partida-123');
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-011 conserva el código cuando falla la aceptación', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.errorAceptarInvitacion = Exception(
        'Error de prueba',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      final campoCodigo = find.byKey(const ValueKey('unirse_codigo'));

      await tester.enterText(campoCodigo, 'ABCD1234EFGH5678IJKL');
      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);

      expect(
        find.text(
          'No se ha podido aceptar la invitación. '
          'Comprueba que el código sea correcto y que siga vigente.',
        ),
        findsOneWidget,
      );

      expect(
        tester.widget<TextField>(campoCodigo).controller!.text,
        'ABCD1234EFGH5678IJKL',
      );

      expect(tester.widget<TextField>(campoCodigo).enabled, isTrue);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('unirse_confirmar')),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('UNR-012 limita el código a 20 caracteres', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? resultado;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  resultado = await showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      final campoCodigo = find.byKey(const ValueKey('unirse_codigo'));

      await tester.enterText(campoCodigo, 'ABCD1234EFGH5678IJKLM');

      expect(tester.widget<TextField>(campoCodigo).controller!.text.length, 20);

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(
        invitacionesRepository.ultimoCodigoAceptado,
        'ABCD1234EFGH5678IJKL',
      );
      expect(resultado, 'uuid-partida-123');
      expect(find.text('Unirme a una partida'), findsNothing);
    });

    testWidgets('UNR-013 configura correctamente la entrada del código', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      final campo = tester.widget<TextField>(
        find.byKey(const ValueKey('unirse_codigo')),
      );

      expect(campo.maxLength, 20);
      expect(campo.textCapitalization, TextCapitalization.characters);
      expect(campo.autocorrect, isFalse);
      expect(campo.enableSuggestions, isFalse);
      expect(campo.enabled, isTrue);
    });

    testWidgets('UNR-014 valida la longitud después de eliminar espacios', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      final campoCodigo = find.byKey(const ValueKey('unirse_codigo'));

      await tester.enterText(campoCodigo, ' ABCDEFGHIJKLMNOPQR ');

      expect(tester.widget<TextField>(campoCodigo).controller!.text.length, 20);

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pumpAndSettle();

      expect(
        find.text('El código debe tener exactamente 20 caracteres.'),
        findsOneWidget,
      );
      expect(invitacionesRepository.llamadasAceptarInvitacion, 0);
      expect(find.text('Unirme a una partida'), findsOneWidget);
    });

    testWidgets('UNR-015 permite desmontar el diálogo durante la aceptación', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final navegacion = GlobalKey<NavigatorState>();
      final aceptacionPendiente = Completer<void>();

      invitacionesRepository.aceptarInvitacionPendiente = aceptacionPendiente;

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navegacion,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<String>(
                    context: context,
                    builder: (_) => UnirsePartidaDialog(
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir diálogo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('unirse_codigo')),
        'ABCD1234EFGH5678IJKL',
      );

      await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
      await tester.pump();

      expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Cerramos la ruta desde el Navigator, aunque el diálogo esté procesando.
      navegacion.currentState!.pop();
      await tester.pumpAndSettle();

      expect(find.text('Unirme a una partida'), findsNothing);

      // La operación termina después de que el diálogo ya se ha desmontado.
      aceptacionPendiente.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Abrir diálogo'), findsOneWidget);
    });
  });
}
