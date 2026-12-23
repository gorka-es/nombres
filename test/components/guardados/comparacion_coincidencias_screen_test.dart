import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/eleccion_compartida.dart';
import 'package:nombres/models/eleccion_nombre.dart';
import 'package:nombres/models/nombre.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/screens/comparacion_coincidencias_screen.dart';

import '../../support/fakes/fake_elecciones_repository.dart';
import '../../support/fakes/fake_nombres_repository.dart';

Nombre crearNombre(String id, String nombre, {String genero = 'Masculino'}) {
  return Nombre(
    id: id,
    nombre: nombre,
    genero: genero,
    referencias: '',
    significado: '',
  );
}

Partida crearPartida({
  String genero = 'Masculino',
  bool incluirUnisex = false,
}) {
  return Partida(
    id: 1,
    uuid: 'partida-uuid',
    nombre: 'Partida de prueba',
    genero: genero,
    incluirUnisex: incluirUnisex,
  );
}

EleccionParticipante crearParticipante({
  required String usuarioId,
  required String nombre,
  required EstadoEleccion? estado,
  bool esMia = false,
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
  return EleccionCompartida(nombreId: nombreId, participantes: participantes);
}

EleccionCompartida crearCoincidencia(String nombreId, {int participantes = 2}) {
  return crearEleccionCompartida(
    nombreId: nombreId,
    participantes: List.generate(
      participantes,
      (i) => crearParticipante(
        usuarioId: 'usuario-$i',
        nombre: 'Participante $i',
        estado: i == 0 ? EstadoEleccion.meGusta : EstadoEleccion.favorito,
        esMia: i == 0,
      ),
    ),
  );
}

Future<void> abrirPantalla(
  WidgetTester tester, {
  required Partida partida,
  required FakeNombresRepository nombresRepository,
  required FakeEleccionesRepository eleccionesRepository,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: ComparacionCoincidenciasScreen(
        key: UniqueKey(),
        partida: partida,
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ComparacionCoincidenciasScreen', () {
    testWidgets('COC-001: muestra la carga inicial y después los resultados', (
      tester,
    ) async {
      final nombre = crearNombre('1', 'Aitana');
      final nombresRepository = FakeNombresRepository(masculinos: [nombre]);
      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [crearCoincidencia('1')],
      );
      final pendiente = Completer<void>();
      eleccionesRepository.obtenerEleccionesCompartidasPendiente = pendiente;

      addTearDown(eleccionesRepository.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: ComparacionCoincidenciasScreen(
            partida: crearPartida(),
            nombresRepository: nombresRepository,
            eleccionesRepository: eleccionesRepository,
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Aitana'), findsNothing);

      pendiente.complete();
      await tester.pumpAndSettle();

      expect(find.text('Aitana'), findsOneWidget);
      expect(find.text('1 coincidencia'), findsOneWidget);
    });

    testWidgets('COC-002: consulta los nombres según el género de la partida', (
      tester,
    ) async {
      final nombreMasculino = crearNombre('m1', 'Mateo');
      final nombresMasculinos = FakeNombresRepository(
        masculinos: [nombreMasculino],
      );
      final eleccionesMasculinas = FakeEleccionesRepository();

      addTearDown(eleccionesMasculinas.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(genero: 'Masculino'),
        nombresRepository: nombresMasculinos,
        eleccionesRepository: eleccionesMasculinas,
      );

      expect(nombresMasculinos.llamadasObtenerMasculinos, 1);
      expect(nombresMasculinos.llamadasObtenerFemeninos, 0);
      expect(eleccionesMasculinas.consultasCompartidas.single['nombresIds'], [
        'm1',
      ]);

      final nombreFemenino = crearNombre('f1', 'Alba', genero: 'Femenino');
      final nombresFemeninos = FakeNombresRepository(
        femeninos: [nombreFemenino],
      );
      final eleccionesFemeninas = FakeEleccionesRepository();

      addTearDown(eleccionesFemeninas.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(genero: 'Femenino'),
        nombresRepository: nombresFemeninos,
        eleccionesRepository: eleccionesFemeninas,
      );

      expect(nombresFemeninos.llamadasObtenerMasculinos, 0);
      expect(nombresFemeninos.llamadasObtenerFemeninos, 1);
      expect(eleccionesFemeninas.consultasCompartidas.single['nombresIds'], [
        'f1',
      ]);
    });

    testWidgets('COC-003: solo consulta nombres unisex si están habilitados', (
      tester,
    ) async {
      final masculino = crearNombre('m1', 'Mateo');
      final unisex = crearNombre('u1', 'Alex', genero: 'Unisex');

      final nombresConUnisex = FakeNombresRepository(
        masculinos: [masculino],
        unisex: [unisex],
      );
      final eleccionesConUnisex = FakeEleccionesRepository();

      addTearDown(eleccionesConUnisex.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(incluirUnisex: true),
        nombresRepository: nombresConUnisex,
        eleccionesRepository: eleccionesConUnisex,
      );

      expect(nombresConUnisex.llamadasObtenerUnisex, 1);
      expect(eleccionesConUnisex.consultasCompartidas.single['nombresIds'], [
        'm1',
        'u1',
      ]);

      final nombresSinUnisex = FakeNombresRepository(
        masculinos: [masculino],
        unisex: [unisex],
      );
      final eleccionesSinUnisex = FakeEleccionesRepository();

      addTearDown(eleccionesSinUnisex.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(incluirUnisex: false),
        nombresRepository: nombresSinUnisex,
        eleccionesRepository: eleccionesSinUnisex,
      );

      expect(nombresSinUnisex.llamadasObtenerUnisex, 0);
      expect(eleccionesSinUnisex.consultasCompartidas.single['nombresIds'], [
        'm1',
      ]);
    });

    testWidgets('COC-004: aplica el umbral y descarta IDs ajenos al catálogo', (
      tester,
    ) async {
      final nombres = [
        crearNombre('cero', 'Cero'),
        crearNombre('uno', 'Uno'),
        crearNombre('dos', 'Dos'),
      ];

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [
          crearEleccionCompartida(
            nombreId: 'cero',
            participantes: [
              crearParticipante(
                usuarioId: '1',
                nombre: 'Ana',
                estado: EstadoEleccion.descartado,
              ),
              crearParticipante(
                usuarioId: '2',
                nombre: 'Luis',
                estado: EstadoEleccion.descartado,
              ),
            ],
          ),
          crearEleccionCompartida(
            nombreId: 'uno',
            participantes: [
              crearParticipante(
                usuarioId: '1',
                nombre: 'Ana',
                estado: EstadoEleccion.meGusta,
              ),
              crearParticipante(
                usuarioId: '2',
                nombre: 'Luis',
                estado: EstadoEleccion.descartado,
              ),
            ],
          ),
          crearCoincidencia('dos'),
          crearCoincidencia('id-ajeno'),
        ],
      );

      eleccionesRepository.devolverEleccionesFueraDelCatalogo = true;

      addTearDown(eleccionesRepository.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: FakeNombresRepository(masculinos: nombres),
        eleccionesRepository: eleccionesRepository,
      );

      expect(find.text('Cero'), findsNothing);
      expect(find.text('Uno'), findsNothing);
      expect(find.text('Dos'), findsOneWidget);
      expect(find.text('id-ajeno'), findsNothing);
      expect(find.text('1 coincidencia'), findsOneWidget);
    });

    testWidgets('COC-005: ordena las coincidencias alfabéticamente', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final nombres = [
        crearNombre('z', 'Zoe'),
        crearNombre('m', 'Marta'),
        crearNombre('a', 'Aitana'),
      ];

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [
          crearCoincidencia('z'),
          crearCoincidencia('m'),
          crearCoincidencia('a'),
        ],
      );

      addTearDown(eleccionesRepository.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: FakeNombresRepository(masculinos: nombres),
        eleccionesRepository: eleccionesRepository,
      );

      final posicionAitana = tester.getTopLeft(find.text('Aitana')).dy;
      final posicionMarta = tester.getTopLeft(find.text('Marta')).dy;
      final posicionZoe = tester.getTopLeft(find.text('Zoe')).dy;

      expect(posicionAitana, lessThan(posicionMarta));
      expect(posicionMarta, lessThan(posicionZoe));
    });

    testWidgets(
      'COC-006: muestra el resumen de coincidencias y participantes',
      (tester) async {
        final nombres = [crearNombre('1', 'Aitana'), crearNombre('2', 'Marta')];

        final eleccionesRepository = FakeEleccionesRepository(
          eleccionesCompartidas: [
            crearCoincidencia('1', participantes: 3),
            crearCoincidencia('2', participantes: 3),
          ],
        );

        addTearDown(eleccionesRepository.dispose);

        await abrirPantalla(
          tester,
          partida: crearPartida(),
          nombresRepository: FakeNombresRepository(masculinos: nombres),
          eleccionesRepository: eleccionesRepository,
        );

        expect(find.text('2 coincidencias'), findsOneWidget);
        expect(find.text('Entre 3 participantes'), findsOneWidget);
      },
    );

    testWidgets('COC-007: muestra participantes y todos sus estados', (
      tester,
    ) async {
      final nombre = crearNombre('1', 'Aitana');

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [
          crearEleccionCompartida(
            nombreId: '1',
            participantes: [
              crearParticipante(
                usuarioId: '1',
                nombre: 'Ana',
                estado: EstadoEleccion.meGusta,
                esMia: true,
              ),
              crearParticipante(
                usuarioId: '2',
                nombre: 'Bruno',
                estado: EstadoEleccion.favorito,
              ),
              crearParticipante(
                usuarioId: '3',
                nombre: 'Carla',
                estado: EstadoEleccion.descartado,
              ),
              crearParticipante(usuarioId: '4', nombre: 'Diego', estado: null),
            ],
          ),
        ],
      );

      addTearDown(eleccionesRepository.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: FakeNombresRepository(masculinos: [nombre]),
        eleccionesRepository: eleccionesRepository,
      );

      expect(find.text('Ana (tú)'), findsOneWidget);
      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text('Carla'), findsOneWidget);
      expect(find.text('Diego'), findsOneWidget);

      expect(find.text('Me gusta'), findsOneWidget);
      expect(find.text('Favorito'), findsOneWidget);
      expect(find.text('Descartado'), findsOneWidget);
      expect(find.text('Sin elegir'), findsOneWidget);
      expect(find.text('2/4'), findsOneWidget);
    });

    testWidgets('COC-008: muestra el estado vacío si no hay coincidencias', (
      tester,
    ) async {
      final nombre = crearNombre('1', 'Aitana');
      final eleccionesRepository = FakeEleccionesRepository();

      addTearDown(eleccionesRepository.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: FakeNombresRepository(masculinos: [nombre]),
        eleccionesRepository: eleccionesRepository,
      );

      expect(
        find.textContaining('Todavía no hay coincidencias.'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Aitana'), findsNothing);
    });

    testWidgets('COC-009: muestra el error y permite reintentar', (
      tester,
    ) async {
      final nombre = crearNombre('1', 'Aitana');
      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [crearCoincidencia('1')],
      )..errorObtenerEleccionesCompartidas = Exception('Error de prueba');

      addTearDown(eleccionesRepository.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: FakeNombresRepository(masculinos: [nombre]),
        eleccionesRepository: eleccionesRepository,
      );

      expect(
        find.text('No se han podido cargar las coincidencias.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('comparacion_reintentar')),
        findsOneWidget,
      );

      eleccionesRepository.errorObtenerEleccionesCompartidas = null;

      await tester.tap(find.byKey(const ValueKey('comparacion_reintentar')));
      await tester.pumpAndSettle();

      expect(find.text('Aitana'), findsOneWidget);
      expect(find.text('1 coincidencia'), findsOneWidget);
      expect(eleccionesRepository.llamadasObtenerEleccionesCompartidas, 2);
    });

    testWidgets('COC-010: actualiza los datos manualmente y por stream', (
      tester,
    ) async {
      final nombres = [
        crearNombre('1', 'Aitana'),
        crearNombre('2', 'Marta'),
        crearNombre('3', 'Zoe'),
      ];

      final eleccionesRepository = FakeEleccionesRepository(
        eleccionesCompartidas: [crearCoincidencia('1')],
      );

      addTearDown(eleccionesRepository.dispose);

      await abrirPantalla(
        tester,
        partida: crearPartida(),
        nombresRepository: FakeNombresRepository(masculinos: nombres),
        eleccionesRepository: eleccionesRepository,
      );

      expect(find.text('Aitana'), findsOneWidget);
      expect(eleccionesRepository.llamadasObtenerEleccionesCompartidas, 1);

      eleccionesRepository.establecerEleccionesCompartidas([
        crearCoincidencia('2'),
      ]);

      await tester.tap(find.byTooltip('Actualizar'));
      await tester.pumpAndSettle();

      expect(find.text('Aitana'), findsNothing);
      expect(find.text('Marta'), findsOneWidget);
      expect(eleccionesRepository.llamadasObtenerEleccionesCompartidas, 2);

      eleccionesRepository.establecerEleccionesCompartidas([
        crearCoincidencia('3'),
      ]);
      eleccionesRepository.emitirCambioElecciones();
      await tester.pumpAndSettle();

      expect(find.text('Marta'), findsNothing);
      expect(find.text('Zoe'), findsOneWidget);
      expect(eleccionesRepository.llamadasObtenerEleccionesCompartidas, 3);
    });
  });
}
