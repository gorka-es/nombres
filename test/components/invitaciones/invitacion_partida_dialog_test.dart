import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/invitacion_partida.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/screens/invitacion_partida_dialog.dart';
import 'package:flutter/services.dart';

import '../../support/fakes/fake_invitaciones_repository.dart';

void main() {
  group('InvitacionPartidaDialog', () {
    late FakeInvitacionesRepository invitacionesRepository;
    late Partida partida;

    setUp(() {
      invitacionesRepository = FakeInvitacionesRepository();

      partida = Partida(
        id: 1,
        uuid: 'uuid-1',
        nombre: 'Partida de prueba',
        genero: 'Masculino',
        creadorId: 'usuario-1',
      );

      invitacionesRepository.establecerInvitacion(
        partida.uuid,
        InvitacionPartida(
          codigo: 'TEST-1234',
          fechaCaducidad: DateTime.now().add(const Duration(days: 7)),
        ),
      );
    });

    testWidgets('INV-001 muestra una invitación activa', (tester) async {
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
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasObtenerInvitacion, 1);
      expect(invitacionesRepository.ultimoPartidaUuidObtener, partida.uuid);

      expect(find.text('Compartir Partida de prueba'), findsOneWidget);
      expect(find.text('TEST-1234'), findsOneWidget);
      expect(find.textContaining('Válido hasta el'), findsOneWidget);
      expect(find.text('Copiar'), findsOneWidget);
      expect(find.text('Revocar'), findsOneWidget);
      expect(find.text('Cerrar'), findsOneWidget);
    });

    testWidgets('INV-002 muestra error cuando falla la carga', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.errorObtenerInvitacion = Exception(
        'Error de prueba al cargar invitación',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasObtenerInvitacion, 1);
      expect(invitacionesRepository.ultimoPartidaUuidObtener, partida.uuid);

      expect(
        find.text('No se ha podido cargar la invitación.'),
        findsOneWidget,
      );
      expect(
        find.text('No se ha encontrado una invitación para esta partida.'),
        findsOneWidget,
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Nuevo código'), findsOneWidget);
      expect(find.text('Copiar'), findsNothing);
      expect(find.text('Revocar'), findsNothing);
    });

    testWidgets('INV-003 regenera una invitación inactiva', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Sustituimos la invitación activa por una caducada.
      invitacionesRepository.establecerInvitacion(
        partida.uuid,
        InvitacionPartida(
          codigo: 'CADUCADO',
          fechaCaducidad: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(find.text('Esta invitación ya no está activa.'), findsOneWidget);
      expect(find.text('Nuevo código'), findsOneWidget);
      expect(find.text('CADUCADO'), findsNothing);

      await tester.tap(find.text('Nuevo código'));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasRegenerarInvitacion, 1);
      expect(invitacionesRepository.ultimoPartidaUuidRegenerar, partida.uuid);

      expect(find.text('INV-0001'), findsOneWidget);
      expect(find.textContaining('Válido hasta el'), findsOneWidget);
      expect(find.text('Esta invitación ya no está activa.'), findsNothing);
      expect(find.text('Nuevo código'), findsNothing);
      expect(find.text('Copiar'), findsOneWidget);
      expect(find.text('Revocar'), findsOneWidget);
    });

    testWidgets('INV-004 muestra error cuando falla la regeneración', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.establecerInvitacion(
        partida.uuid,
        InvitacionPartida(
          codigo: 'CADUCADO',
          fechaCaducidad: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      invitacionesRepository.errorRegenerarInvitacion = Exception(
        'Error de prueba al regenerar invitación',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(find.text('Esta invitación ya no está activa.'), findsOneWidget);
      expect(find.text('Nuevo código'), findsOneWidget);

      await tester.tap(find.text('Nuevo código'));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasRegenerarInvitacion, 1);
      expect(invitacionesRepository.ultimoPartidaUuidRegenerar, partida.uuid);

      expect(find.text('No se ha podido regenerar el código.'), findsOneWidget);
      expect(find.text('Esta invitación ya no está activa.'), findsOneWidget);
      expect(find.text('Nuevo código'), findsOneWidget);
      expect(find.text('Copiar'), findsNothing);
      expect(find.text('Revocar'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('INV-005 revoca correctamente una invitación activa', (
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
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(find.text('TEST-1234'), findsOneWidget);
      expect(find.text('Revocar'), findsOneWidget);

      await tester.tap(find.text('Revocar'));
      await tester.pumpAndSettle();

      expect(find.text('Revocar invitación'), findsOneWidget);
      expect(
        find.textContaining('El código dejará de funcionar'),
        findsOneWidget,
      );

      // Confirmamos la revocación en el segundo diálogo.
      await tester.tap(find.text('Revocar').last);
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasRevocarInvitacion, 1);
      expect(invitacionesRepository.ultimoPartidaUuidRevocar, partida.uuid);

      expect(find.text('Esta invitación ya no está activa.'), findsOneWidget);
      expect(
        find.text('Puedes generar un nuevo código de invitación.'),
        findsOneWidget,
      );
      expect(find.text('TEST-1234'), findsNothing);
      expect(find.text('Nuevo código'), findsOneWidget);
      expect(find.text('Copiar'), findsNothing);
      expect(find.text('Revocar'), findsNothing);

      expect(
        invitacionesRepository.invitacionesActuales[partida.uuid]!.estaActiva,
        isFalse,
      );
    });

    testWidgets('INV-006 cancelar revocación mantiene activa la invitación', (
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
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(find.text('TEST-1234'), findsOneWidget);
      expect(find.text('Revocar'), findsOneWidget);

      await tester.tap(find.text('Revocar'));
      await tester.pumpAndSettle();

      expect(find.text('Revocar invitación'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // No debe haberse llamado al repositorio.
      expect(invitacionesRepository.llamadasRevocarInvitacion, 0);

      // La invitación sigue activa.
      expect(find.text('TEST-1234'), findsOneWidget);
      expect(find.text('Esta invitación ya no está activa.'), findsNothing);
      expect(find.text('Revocar'), findsOneWidget);
      expect(find.text('Copiar'), findsOneWidget);
      expect(find.text('Nuevo código'), findsNothing);

      expect(
        invitacionesRepository.invitacionesActuales[partida.uuid]!.estaActiva,
        isTrue,
      );
    });

    testWidgets('INV-007 muestra error cuando falla la revocación', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      invitacionesRepository.errorRevocarInvitacion = Exception(
        'Error de prueba al revocar invitación',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(find.text('TEST-1234'), findsOneWidget);
      expect(find.text('Revocar'), findsOneWidget);

      await tester.tap(find.text('Revocar'));
      await tester.pumpAndSettle();

      expect(find.text('Revocar invitación'), findsOneWidget);

      // Confirmamos la revocación.
      await tester.tap(find.text('Revocar').last);
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasRevocarInvitacion, 1);
      expect(invitacionesRepository.ultimoPartidaUuidRevocar, partida.uuid);

      expect(
        find.text('No se ha podido revocar la invitación.'),
        findsOneWidget,
      );

      // La invitación debe seguir activa porque el repositorio ha fallado.
      expect(find.text('TEST-1234'), findsOneWidget);
      expect(find.text('Esta invitación ya no está activa.'), findsNothing);
      expect(find.text('Revocar'), findsOneWidget);
      expect(find.text('Copiar'), findsOneWidget);
      expect(find.text('Nuevo código'), findsNothing);

      expect(
        invitacionesRepository.invitacionesActuales[partida.uuid]!.estaActiva,
        isTrue,
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('INV-008 copia el código al portapapeles', (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? textoCopiado;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall call,
          ) async {
            if (call.method == 'Clipboard.setData') {
              final argumentos = call.arguments as Map<dynamic, dynamic>;
              textoCopiado = argumentos['text'] as String;
            }
            return null;
          });

      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => InvitacionPartidaDialog(
                      partida: partida,
                      invitacionesRepository: invitacionesRepository,
                    ),
                  );
                },
                child: const Text('Abrir invitación'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir invitación'));
      await tester.pumpAndSettle();

      expect(find.text('TEST-1234'), findsOneWidget);

      await tester.tap(find.text('Copiar'));
      await tester.pumpAndSettle();

      expect(textoCopiado, 'TEST-1234');
      expect(find.text('Código copiado.'), findsOneWidget);
    });
  });
}
