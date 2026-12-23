import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/screens/inicio_screen.dart';
import 'package:nombres/models/invitacion_partida.dart';
import 'package:nombres/theme/genero_visual.dart';

import '../../support/fakes/fake_auth_repository.dart';
import '../../support/fakes/fake_elecciones_repository.dart';
import '../../support/fakes/fake_invitaciones_repository.dart';
import '../../support/fakes/fake_nombres_repository.dart';
import '../../support/fakes/fake_partidas_repository.dart';

void main() {
  group('InicioScreen', () {
    late FakeAuthRepository authRepository;
    late FakePartidasRepository partidasRepository;
    late FakeNombresRepository nombresRepository;
    late FakeEleccionesRepository eleccionesRepository;
    late FakeInvitacionesRepository invitacionesRepository;

    const usuarioId = 'usuario-1';

    Partida crearPartida({
      int id = 1,
      String nombre = 'Partida de prueba',
      String genero = 'Masculino',
      String? creadorId = usuarioId,
    }) {
      return Partida(
        id: id,
        uuid: 'uuid-$id',
        nombre: nombre,
        genero: genero,
        creadorId: creadorId,
      );
    }

    setUp(() {
      authRepository = FakeAuthRepository();
      authRepository.establecerSesion(usuarioId: usuarioId);

      partidasRepository = FakePartidasRepository(
        creadorIdPorDefecto: usuarioId,
      );

      nombresRepository = FakeNombresRepository();
      eleccionesRepository = FakeEleccionesRepository();
      invitacionesRepository = FakeInvitacionesRepository();
    });

    tearDown(() async {
      await authRepository.dispose();
      await eleccionesRepository.dispose();
    });

    Future<void> mostrarPantalla(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: InicioScreen(
            nombre: 'Ana',
            partidasRepository: partidasRepository,
            nombresRepository: nombresRepository,
            eleccionesRepository: eleccionesRepository,
            authRepository: authRepository,
            invitacionesRepository: invitacionesRepository,
          ),
        ),
      );

      await tester.pumpAndSettle();
    }

    testWidgets('INI-001 muestra el estado vacío cuando no hay partidas', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      expect(find.text('¡Hola, Ana!'), findsOneWidget);
      expect(find.text('Partidas'), findsOneWidget);
      expect(find.text('0 partidas'), findsOneWidget);
      expect(find.text('Todo empieza con una elección'), findsOneWidget);
      expect(
        find.text(
          'Todavía no tienes partidas.\n'
          'Crea la primera y empieza a descubrir nombres.',
        ),
        findsOneWidget,
      );
      expect(partidasRepository.llamadasObtenerPartidas, 1);
    });

    testWidgets('INI-002 muestra una partida y su contador', (tester) async {
      partidasRepository.agregarPartida(crearPartida(nombre: 'Partida de Ana'));

      await mostrarPantalla(tester);

      expect(find.text('Partida de Ana'), findsOneWidget);
      expect(find.text('1 partida'), findsOneWidget);
      expect(find.text('Tu partida · Nombres masculino'), findsOneWidget);
    });

    testWidgets('INI-003 muestra todas las partidas y el contador correcto', (
      tester,
    ) async {
      partidasRepository
        ..agregarPartida(crearPartida(id: 1, nombre: 'Primera partida'))
        ..agregarPartida(
          crearPartida(id: 2, nombre: 'Segunda partida', genero: 'Femenino'),
        )
        ..agregarPartida(crearPartida(id: 3, nombre: 'Tercera partida'));

      await mostrarPantalla(tester);

      expect(find.text('Primera partida'), findsOneWidget);
      expect(find.text('Segunda partida'), findsOneWidget);
      expect(find.text('Tercera partida'), findsOneWidget);
      expect(find.text('3 partidas'), findsOneWidget);
    });

    testWidgets('INI-004 distingue partidas propias y compartidas', (
      tester,
    ) async {
      partidasRepository
        ..agregarPartida(
          crearPartida(id: 1, nombre: 'Mi partida', creadorId: usuarioId),
        )
        ..agregarPartida(
          crearPartida(
            id: 2,
            nombre: 'Partida compartida',
            creadorId: 'otro-usuario',
          ),
        );

      await mostrarPantalla(tester);

      expect(find.text('Tu partida · Nombres masculino'), findsOneWidget);
      expect(find.text('Compartida · Nombres masculino'), findsOneWidget);
    });

    testWidgets('INI-005 no ofrece eliminar ni compartir una partida ajena', (
      tester,
    ) async {
      partidasRepository.agregarPartida(
        crearPartida(nombre: 'Partida compartida', creadorId: 'otro-usuario'),
      );

      await mostrarPantalla(tester);

      expect(find.text('Partida compartida'), findsOneWidget);
      expect(find.text('Compartida · Nombres masculino'), findsOneWidget);
      expect(find.byTooltip('Compartir partida'), findsNothing);

      // Intentamos deslizar la tarjeta para comprobar que tampoco
      // aparece la acción de eliminar.
      await tester.drag(find.text('Partida compartida'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Eliminar'), findsNothing);
    });

    testWidgets('INI-006 abre la pantalla de selección de la partida', (
      tester,
    ) async {
      partidasRepository.agregarPartida(
        crearPartida(nombre: 'Partida para abrir'),
      );

      await mostrarPantalla(tester);

      await tester.tap(find.text('Partida para abrir'));
      await tester.pumpAndSettle();

      expect(find.text('Partida para abrir'), findsOneWidget);
      expect(find.text('¡Has terminado!'), findsOneWidget);

      expect(nombresRepository.llamadasObtenerMasculinos, 1);
    });

    testWidgets('INI-007 no elimina la partida si se cancela', (tester) async {
      final partida = crearPartida(nombre: 'Partida que conservar');

      partidasRepository.agregarPartida(partida);

      await mostrarPantalla(tester);

      await tester.drag(
        find.text('Partida que conservar'),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Eliminar'), findsOneWidget);

      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();

      expect(find.text('Eliminar partida'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(partidasRepository.llamadasEliminarPartida, 0);
      expect(find.text('Partida que conservar'), findsOneWidget);
      expect(find.text('1 partida'), findsOneWidget);
    });

    testWidgets('INI-008 elimina la partida después de confirmar', (
      tester,
    ) async {
      final partida = crearPartida(nombre: 'Partida para eliminar');

      partidasRepository.agregarPartida(partida);

      await mostrarPantalla(tester);

      await tester.drag(
        find.text('Partida para eliminar'),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();

      expect(find.text('Eliminar partida'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      expect(partidasRepository.llamadasEliminarPartida, 1);
      expect(partidasRepository.partidasEliminadas.single, same(partida));
      expect(find.text('Partida para eliminar'), findsNothing);
      expect(find.text('0 partidas'), findsOneWidget);
    });

    testWidgets('INI-009 no cierra sesión si se cancela la confirmación', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_cerrar_sesion')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          '¿Quieres cerrar tu sesión? '
          'Tendrás que volver a iniciar sesión con Google para entrar.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(authRepository.llamadasCerrarSesion, 0);
      expect(authRepository.estaAutenticado, isTrue);
    });

    testWidgets('INI-010 cierra sesión después de confirmar', (tester) async {
      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_cerrar_sesion')));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));

      // No usamos pumpAndSettle porque el indicador de carga
      // continúa animándose después del cierre correcto.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(authRepository.llamadasCerrarSesion, 1);
      expect(authRepository.estaAutenticado, isFalse);
      expect(authRepository.usuarioId, isNull);
    });

    testWidgets('INI-011 muestra un error si falla el cierre de sesión', (
      tester,
    ) async {
      authRepository.errorCerrarSesion = Exception('Error de prueba');

      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_cerrar_sesion')));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();

      expect(authRepository.llamadasCerrarSesion, 1);
      expect(authRepository.estaAutenticado, isTrue);
      expect(find.text('No se ha podido cerrar la sesión.'), findsOneWidget);

      expect(
        find.byKey(const ValueKey('inicio_cerrar_sesion')),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('INI-012 crea una partida con los datos seleccionados', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_nueva_partida')));
      await tester.pumpAndSettle();

      expect(find.text('¿Qué tipo de nombres buscas?'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nueva_partida_masculino')));
      await tester.pumpAndSettle();

      expect(find.text('¿Incluir nombres Unisex?'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nueva_partida_unisex_si')));
      await tester.pumpAndSettle();

      expect(find.text('Pon nombre a tu partida'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('nueva_partida_nombre')),
        'Nombres favoritos',
      );

      await tester.tap(find.byKey(const ValueKey('nueva_partida_crear')));
      await tester.pumpAndSettle();

      expect(partidasRepository.llamadasCrearPartida, 1);

      expect(partidasRepository.parametrosCreacion.single, {
        'genero': 'Masculino',
        'incluirUnisex': true,
        'nombre': 'Nombres favoritos',
      });

      expect(find.text('Nombres favoritos'), findsOneWidget);
      expect(find.text('¡Has terminado!'), findsOneWidget);
    });

    testWidgets(
      'INI-013 cancela la creación al volver desde selección de género',
      (tester) async {
        await mostrarPantalla(tester);

        await tester.tap(find.byKey(const ValueKey('inicio_nueva_partida')));
        await tester.pumpAndSettle();

        expect(find.text('¿Qué tipo de nombres buscas?'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('¿Qué tipo de nombres buscas?'), findsNothing);
        expect(partidasRepository.llamadasCrearPartida, 0);
        expect(find.text('0 partidas'), findsOneWidget);
      },
    );

    testWidgets('INI-014 cancela la creación al cerrar diálogo Unisex', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_nueva_partida')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nueva_partida_masculino')));
      await tester.pumpAndSettle();

      expect(find.text('¿Incluir nombres Unisex?'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('¿Incluir nombres Unisex?'), findsNothing);
      expect(partidasRepository.llamadasCrearPartida, 0);
      expect(find.text('0 partidas'), findsOneWidget);
    });

    testWidgets('INI-015 crea una partida sin incluir nombres Unisex', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_nueva_partida')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nueva_partida_femenino')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nueva_partida_unisex_no')));
      await tester.pumpAndSettle();

      expect(find.text('Pon nombre a tu partida'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('nueva_partida_nombre')),
        'Nombres femeninos',
      );

      await tester.tap(find.byKey(const ValueKey('nueva_partida_crear')));
      await tester.pumpAndSettle();

      expect(partidasRepository.llamadasCrearPartida, 1);

      expect(partidasRepository.parametrosCreacion.single, {
        'genero': 'Femenino',
        'incluirUnisex': false,
        'nombre': 'Nombres femeninos',
      });

      expect(find.text('Nombres femeninos'), findsOneWidget);
      expect(find.text('¡Has terminado!'), findsOneWidget);
    });

    testWidgets('INI-016 crea una partida con nombre automático', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_nueva_partida')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nueva_partida_masculino')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nueva_partida_unisex_si')));
      await tester.pumpAndSettle();

      expect(find.text('Pon nombre a tu partida'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('nueva_partida_nombre_automatico')),
      );
      await tester.pumpAndSettle();

      expect(partidasRepository.llamadasCrearPartida, 1);

      expect(partidasRepository.parametrosCreacion.single, {
        'genero': 'Masculino',
        'incluirUnisex': true,
        'nombre': '',
      });

      expect(find.text('Partida de prueba 1'), findsOneWidget);
      expect(find.text('¡Has terminado!'), findsOneWidget);
    });

    testWidgets('INI-017 permite compartir una partida propia', (tester) async {
      final partida = crearPartida(nombre: 'Partida para compartir');

      partidasRepository.agregarPartida(partida);

      invitacionesRepository.establecerInvitacion(
        partida.uuid,
        InvitacionPartida(
          codigo: 'TEST-1234',
          fechaCaducidad: DateTime.now().add(const Duration(days: 7)),
        ),
      );

      await mostrarPantalla(tester);

      expect(find.byTooltip('Compartir partida'), findsOneWidget);

      await tester.tap(find.byTooltip('Compartir partida'));
      await tester.pumpAndSettle();

      expect(invitacionesRepository.llamadasObtenerInvitacion, 1);
      expect(invitacionesRepository.ultimoPartidaUuidObtener, partida.uuid);

      expect(find.text('Compartir Partida para compartir'), findsOneWidget);
      expect(find.text('TEST-1234'), findsOneWidget);
      expect(find.textContaining('Válido hasta el'), findsOneWidget);
    });

    testWidgets(
      'INI-018 deshabilita unirse si no hay repositorio de invitaciones',
      (tester) async {
        tester.view.physicalSize = const Size(1000, 1200);
        tester.view.devicePixelRatio = 1;

        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: InicioScreen(
              nombre: 'Ana',
              partidasRepository: partidasRepository,
              nombresRepository: nombresRepository,
              eleccionesRepository: eleccionesRepository,
              authRepository: authRepository,
              invitacionesRepository: null,
            ),
          ),
        );

        await tester.pumpAndSettle();

        final boton = tester.widget<OutlinedButton>(
          find.byKey(const ValueKey('inicio_unirse_partida')),
        );

        expect(boton.onPressed, isNull);
        expect(find.text('Unirme a una partida'), findsOneWidget);
      },
    );
    testWidgets(
      'INI-019 muestra un error si no hay usuario autenticado al intentar unirse',
      (tester) async {
        authRepository.limpiarSesion();

        await mostrarPantalla(tester);

        final boton = tester.widget<OutlinedButton>(
          find.byKey(const ValueKey('inicio_unirse_partida')),
        );

        expect(boton.onPressed, isNotNull);

        await tester.tap(find.byKey(const ValueKey('inicio_unirse_partida')));
        await tester.pumpAndSettle();

        expect(
          find.text('No se puede procesar la invitación en este momento.'),
          findsOneWidget,
        );

        expect(find.byKey(const ValueKey('unirse_codigo')), findsNothing);
        expect(invitacionesRepository.llamadasAceptarInvitacion, 0);
      },
    );
    testWidgets(
      'INI-020 acepta una invitación y actualiza la lista de partidas',
      (tester) async {
        final partida = crearPartida(
          id: 2,
          nombre: 'Partida recibida',
          genero: 'Femenino',
        );

        await mostrarPantalla(tester);

        // La pantalla empieza sin partidas.
        expect(find.text('0 partidas'), findsOneWidget);
        expect(find.text('Partida recibida'), findsNothing);

        // Preparamos el resultado de la aceptación y la partida que
        // aparecerá al consultar de nuevo el repositorio.
        invitacionesRepository.resultadoAceptarInvitacion = partida.uuid;
        partidasRepository.agregarPartida(partida);

        final llamadasCargarPartidasAntes =
            partidasRepository.llamadasCargarPartidas;
        final llamadasCargarEleccionesAntes =
            eleccionesRepository.llamadasCargarElecciones;
        final llamadasObtenerPartidasAntes =
            partidasRepository.llamadasObtenerPartidas;

        await tester.tap(find.byKey(const ValueKey('inicio_unirse_partida')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('unirse_codigo')), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('unirse_codigo')),
          'abcd1234efgh5678ijkl',
        );

        await tester.tap(find.byKey(const ValueKey('unirse_confirmar')));
        await tester.pumpAndSettle();

        // Se acepta el código normalizado.
        expect(invitacionesRepository.llamadasAceptarInvitacion, 1);
        expect(
          invitacionesRepository.ultimoCodigoAceptado,
          'ABCD1234EFGH5678IJKL',
        );

        // Se recargan partidas y elecciones del usuario.
        expect(
          partidasRepository.llamadasCargarPartidas,
          llamadasCargarPartidasAntes + 1,
        );
        expect(
          eleccionesRepository.llamadasCargarElecciones,
          llamadasCargarEleccionesAntes + 1,
        );
        expect(
          partidasRepository.llamadasObtenerPartidas,
          llamadasObtenerPartidasAntes + 1,
        );

        expect(partidasRepository.usuariosCargados.last, usuarioId);
        expect(eleccionesRepository.usuariosCargados.last, usuarioId);

        // La lista de InicioScreen se actualiza con la nueva partida.
        expect(find.text('Partida recibida'), findsOneWidget);
        expect(find.text('1 partida'), findsOneWidget);

        // Se muestra la confirmación con el nombre de la partida.
        expect(find.text('Te has unido a «Partida recibida».'), findsOneWidget);
      },
    );
    testWidgets('INI-021 limita el nombre de partida a 40 caracteres', (
      tester,
    ) async {
      await mostrarPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('inicio_nueva_partida')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nueva_partida_masculino')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nueva_partida_unisex_si')));
      await tester.pumpAndSettle();

      final campoNombre = find.byKey(const ValueKey('nueva_partida_nombre'));

      expect(campoNombre, findsOneWidget);

      await tester.enterText(
        campoNombre,
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ12345678901234567890',
      );
      await tester.pump();

      final textoIntroducido = tester
          .widget<TextField>(campoNombre)
          .controller!
          .text;

      expect(textoIntroducido.length, 40);
      expect(tester.widget<TextField>(campoNombre).maxLength, 40);
    });
    testWidgets(
      'INI-022 muestra el icono y color según el género de cada partida',
      (tester) async {
        partidasRepository
          ..agregarPartida(crearPartida(id: 1, nombre: 'Partida masculina'))
          ..agregarPartida(
            crearPartida(id: 2, nombre: 'Partida femenina', genero: 'Femenino'),
          )
          ..agregarPartida(
            crearPartida(id: 3, nombre: 'Partida unisex', genero: 'Unisex'),
          );

        await mostrarPantalla(tester);

        final iconoMasculino = tester.widget<Icon>(
          find.byIcon(Icons.face_rounded),
        );
        final iconoFemenino = tester.widget<Icon>(
          find.byIcon(Icons.face_3_rounded),
        );
        final iconoUnisex = tester.widget<Icon>(
          find.byIcon(Icons.person_rounded),
        );

        expect(iconoMasculino.color, GeneroVisual.masculinoColor);
        expect(iconoFemenino.color, GeneroVisual.femeninoColor);
        expect(iconoUnisex.color, GeneroVisual.unisexColor);
      },
    );
  });
}
