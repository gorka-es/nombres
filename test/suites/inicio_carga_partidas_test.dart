import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/screens/inicio_screen.dart';

import '../support/fakes/fake_auth_repository.dart';
import '../support/fakes/fake_elecciones_repository.dart';
import '../support/fakes/fake_invitaciones_repository.dart';
import '../support/fakes/fake_nombres_repository.dart';
import '../support/fakes/fake_partidas_repository.dart';

void main() {
  group('E2E - InicioScreen', () {
    late FakeAuthRepository authRepository;
    late FakePartidasRepository partidasRepository;
    late FakeNombresRepository nombresRepository;
    late FakeEleccionesRepository eleccionesRepository;
    late FakeInvitacionesRepository invitacionesRepository;

    const usuarioId = 'usuario-1';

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

    testWidgets(
      'E2E-10 muestra el error de carga y permite recuperar la lista mediante reintento',
      (tester) async {
        // Simulamos un fallo en la carga inicial.
        partidasRepository.errorObtenerPartidas = Exception(
          'Error de carga de prueba',
        );

        await mostrarPantalla(tester);

        // Comprobamos el estado de error.
        expect(
          find.text('No se han podido cargar las partidas.'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('inicio_reintentar_carga')),
          findsOneWidget,
        );
        expect(
          find.text('Todo empieza con una elección'),
          findsNothing,
        );
        expect(partidasRepository.llamadasObtenerPartidas, 1);

        // Preparamos una partida para comprobar la recuperación.
        partidasRepository
          ..errorObtenerPartidas = null
          ..agregarPartida(
            Partida(
              id: 1,
              uuid: 'uuid-1',
              nombre: 'Partida recuperada',
              genero: 'Masculino',
              creadorId: usuarioId,
            ),
          );

        // Ejecutamos el reintento.
        await tester.tap(
          find.byKey(const ValueKey('inicio_reintentar_carga')),
        );
        await tester.pumpAndSettle();

        // Comprobamos que la lista se recupera correctamente.
        expect(
          find.text('No se han podido cargar las partidas.'),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('inicio_reintentar_carga')),
          findsNothing,
        );
        expect(find.text('Partida recuperada'), findsOneWidget);
        expect(find.text('1 partida'), findsOneWidget);
        expect(partidasRepository.llamadasObtenerPartidas, 2);
      },
    );
  });
}