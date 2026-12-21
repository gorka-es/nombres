
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/eleccion_compartida.dart';
import 'package:nombres/models/eleccion_nombre.dart';
import 'package:nombres/models/nombre.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/screens/nombres_guardados_screen.dart';
import '../../support/fakes/fake_elecciones_repository.dart';
import '../../support/fakes/fake_nombres_repository.dart';

Nombre crearNombre({
  required String id,
  required String nombre,
  String genero = 'Masculino',
}) {
  return Nombre(
    id: id,
    nombre: nombre,
    genero: genero,
    referencias: 'Referencia de prueba',
    significado: 'Significado de prueba',
  );
}

Partida crearPartida({
  String genero = 'Masculino',
  bool incluirUnisex = false,
}) {
  return Partida(
    id: 1,
    uuid: 'partida-test-uuid',
    nombre: 'Partida de prueba',
    genero: genero,
    incluirUnisex: incluirUnisex,
  );
}

EleccionParticipante crearParticipante({
  required String usuarioId,
  required String nombre,
  required EstadoEleccion? estado,
  required bool esMia,
}) {
  return EleccionParticipante(
    usuarioId: usuarioId,
    nombreParticipante: nombre,
    estado: estado,
    esMia: esMia,
  );
}

EleccionCompartida crearEleccionCompartida({
  required String nombreId,
  required List<EleccionParticipante> participantes,
}) {
  return EleccionCompartida(
    nombreId: nombreId,
    participantes: participantes,
  );
}

FakeEleccionesRepository crearRepositorioConFavorito(String nombreId) {
  return FakeEleccionesRepository(
    eleccionesCompartidas: [
      crearEleccionCompartida(
        nombreId: nombreId,
        participantes: [
          crearParticipante(
            usuarioId: 'usuario-1',
            nombre: 'Participante 1',
            estado: EstadoEleccion.favorito,
            esMia: true,
          ),
        ],
      ),
    ],
  );
}

Future<void> abrirPantalla(
  WidgetTester tester, {
  required Partida partida,
  required FakeNombresRepository nombresRepository,
  required FakeEleccionesRepository eleccionesRepository,
}) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await eleccionesRepository.dispose();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    MaterialApp(
      home: NombresGuardadosScreen(
        partida: partida,
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      ),
    ),
  );
}

Finder contadorFavoritos(int cantidad) {
  return find.descendant(
    of: find.byKey(const ValueKey('guardados_favoritos')),
    matching: find.text('$cantidad'),
  );
}

Finder contadorCoincidencias(int cantidad) {
  return find.descendant(
    of: find.byKey(const ValueKey('guardados_coincidencias')),
    matching: find.text('$cantidad'),
  );
}

void main() {
  group('NombresGuardadosScreen', () {
    testWidgets('NGU-001 - muestra la carga inicial y después los nombres', (
      tester,
    ) async {
      final nombre = crearNombre(id: 'aitor', nombre: 'Aitor');

      final nombresRepository = FakeNombresRepository(
        masculinos: [nombre],
      );

      final eleccionesRepository = crearRepositorioConFavorito('aitor');

      final cargaPendiente = Completer<void>();
      nombresRepository.obtenerMasculinosPendiente = cargaPendiente;

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      cargaPendiente.complete();

      await tester.pumpAndSettle();

      expect(find.text('Aitor'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('NGU-002 - carga los nombres según el género de la partida', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
        femeninos: [
          crearNombre(
            id: 'alba',
            nombre: 'Alba',
            genero: 'Femenino',
          ),
        ],
      );

      final eleccionesRepository = crearRepositorioConFavorito('aitor');

      await abrirPantalla(
        tester,
        partida: crearPartida(genero: 'Masculino'),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(nombresRepository.llamadasObtenerMasculinos, 1);
      expect(nombresRepository.llamadasObtenerFemeninos, 0);
      expect(find.text('Aitor'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());

      final nombresRepositoryFemeninos = FakeNombresRepository(
        femeninos: [
          crearNombre(
            id: 'alba',
            nombre: 'Alba',
            genero: 'Femenino',
          ),
        ],
      );

      final eleccionesRepositoryFemeninas = crearRepositorioConFavorito('alba');

      await abrirPantalla(
        tester,
        partida: crearPartida(genero: 'Femenino'),
        nombresRepository: nombresRepositoryFemeninos,
        eleccionesRepository: eleccionesRepositoryFemeninas,
      );

      await tester.pumpAndSettle();

      expect(nombresRepositoryFemeninos.llamadasObtenerFemeninos, 1);
      expect(nombresRepositoryFemeninos.llamadasObtenerMasculinos, 0);
      expect(find.text('Alba'), findsOneWidget);
    });

    testWidgets('NGU-003 - carga nombres unisex solo si están incluidos', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
        unisex: [
          crearNombre(id: 'alex', nombre: 'Alex'),
        ],
      );

      final eleccionesRepository = FakeEleccionesRepository();

      await abrirPantalla(
        tester,
        partida: crearPartida(incluirUnisex: true),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(nombresRepository.llamadasObtenerUnisex, 1);

      await tester.pumpWidget(const SizedBox.shrink());

      final nombresRepositorySinUnisex = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
        unisex: [
          crearNombre(id: 'alex', nombre: 'Alex'),
        ],
      );

      final eleccionesRepositorySinUnisex = FakeEleccionesRepository();

      await abrirPantalla(
        tester,
        partida: crearPartida(incluirUnisex: false),
        nombresRepository: nombresRepositorySinUnisex,
        eleccionesRepository: eleccionesRepositorySinUnisex,
      );

      await tester.pumpAndSettle();

      expect(nombresRepositorySinUnisex.llamadasObtenerUnisex, 0);
    });

    testWidgets('NGU-004 - muestra los favoritos propios ordenados', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'zoe', nombre: 'Zoe'),
          crearNombre(id: 'aitor', nombre: 'Aitor'),
          crearNombre(id: 'leo', nombre: 'Leo'),
        ],
      );

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [
          crearEleccionCompartida(
            nombreId: 'zoe',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.meGusta,
                esMia: true,
              ),
            ],
          ),
          crearEleccionCompartida(
            nombreId: 'aitor',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.favorito,
                esMia: true,
              ),
            ],
          ),
          crearEleccionCompartida(
            nombreId: 'leo',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.descartado,
                esMia: true,
              ),
            ],
          ),
        ],
      );

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(contadorFavoritos(2), findsOneWidget);
      expect(find.text('Aitor'), findsOneWidget);
      expect(find.text('Tu favorito'), findsOneWidget);
    });

    testWidgets('NGU-005 - muestra las coincidencias con dos o más positivos', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'zoe', nombre: 'Zoe'),
          crearNombre(id: 'aitor', nombre: 'Aitor'),
          crearNombre(id: 'leo', nombre: 'Leo'),
        ],
      );

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [
          crearEleccionCompartida(
            nombreId: 'zoe',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.meGusta,
                esMia: true,
              ),
              crearParticipante(
                usuarioId: 'usuario-2',
                nombre: 'Participante 2',
                estado: EstadoEleccion.favorito,
                esMia: false,
              ),
            ],
          ),
          crearEleccionCompartida(
            nombreId: 'aitor',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.favorito,
                esMia: true,
              ),
              crearParticipante(
                usuarioId: 'usuario-2',
                nombre: 'Participante 2',
                estado: EstadoEleccion.meGusta,
                esMia: false,
              ),
            ],
          ),
          crearEleccionCompartida(
            nombreId: 'leo',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.meGusta,
                esMia: true,
              ),
              crearParticipante(
                usuarioId: 'usuario-2',
                nombre: 'Participante 2',
                estado: EstadoEleccion.descartado,
                esMia: false,
              ),
            ],
          ),
        ],
      );

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();

      expect(contadorCoincidencias(2), findsOneWidget);
      expect(find.text('Aitor'), findsOneWidget);
    });

    testWidgets('NGU-006 - muestra los estados vacíos de ambas secciones', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
      );

      final eleccionesRepository = FakeEleccionesRepository();

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Todavía no tienes nombres guardados.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();

      expect(
        find.text('Todavía no hay coincidencias.'),
        findsOneWidget,
      );
    });

    testWidgets('NGU-007 - permite reintentar después de un error de carga', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
      )..errorObtenerMasculinos = Exception('Error de prueba');

      final eleccionesRepository = crearRepositorioConFavorito('aitor');

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(
        find.text('No se han podido cargar los nombres guardados.'),
        findsOneWidget,
      );

      expect(
        find.byKey(const ValueKey('guardados_reintentar')),
        findsOneWidget,
      );

      nombresRepository.errorObtenerMasculinos = null;

      await tester.tap(
        find.byKey(const ValueKey('guardados_reintentar')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aitor'), findsOneWidget);
      expect(
        find.text('No se han podido cargar los nombres guardados.'),
        findsNothing,
      );
      expect(nombresRepository.llamadasObtenerMasculinos, 2);
    });

    testWidgets('NGU-008 - actualiza manualmente los nombres guardados', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
      );

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [
          crearEleccionCompartida(
            nombreId: 'aitor',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.favorito,
                esMia: true,
              ),
            ],
          ),
        ],
      );

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(contadorFavoritos(1), findsOneWidget);

      eleccionesRepository.establecerEleccionesCompartidas([]);

      await tester.tap(find.byTooltip('Actualizar'));
      await tester.pumpAndSettle();

      expect(contadorFavoritos(0), findsOneWidget);
      expect(
        find.text('Todavía no tienes nombres guardados.'),
        findsOneWidget,
      );
      expect(
        eleccionesRepository.llamadasObtenerEleccionesCompartidas,
        2,
      );
    });

    testWidgets('NGU-009 - recarga los datos al recibir un cambio en tiempo real', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
      );

      final eleccionesRepository = FakeEleccionesRepository();

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(contadorFavoritos(0), findsOneWidget);

      eleccionesRepository.establecerEleccionesCompartidas([
        crearEleccionCompartida(
          nombreId: 'aitor',
          participantes: [
            crearParticipante(
              usuarioId: 'usuario-1',
              nombre: 'Participante 1',
              estado: EstadoEleccion.favorito,
              esMia: true,
            ),
          ],
        ),
      ]);

      eleccionesRepository.emitirCambioElecciones();

      await tester.pumpAndSettle();

      expect(contadorFavoritos(1), findsOneWidget);
      expect(find.text('Aitor'), findsOneWidget);
      expect(
        eleccionesRepository.llamadasObtenerEleccionesCompartidas,
        2,
      );
    });

    testWidgets('NGU-010 - permite abrir la comparación de participantes', (
      tester,
    ) async {
      final nombresRepository = FakeNombresRepository(
        masculinos: [
          crearNombre(id: 'aitor', nombre: 'Aitor'),
        ],
      );

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [
          crearEleccionCompartida(
            nombreId: 'aitor',
            participantes: [
              crearParticipante(
                usuarioId: 'usuario-1',
                nombre: 'Participante 1',
                estado: EstadoEleccion.favorito,
                esMia: true,
              ),
              crearParticipante(
                usuarioId: 'usuario-2',
                nombre: 'Participante 2',
                estado: EstadoEleccion.meGusta,
                esMia: false,
              ),
            ],
          ),
        ],
      );

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Coincidencias'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('guardados_comparar')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('guardados_comparar')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Comparar coincidencias'), findsOneWidget);
      expect(find.text('Participante 1 (tú)'), findsOneWidget);
      expect(find.text('Participante 2'), findsOneWidget);
    });
  });
}
