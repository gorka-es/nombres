import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/eleccion_nombre.dart';
import 'package:nombres/models/nombre.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/screens/seleccion_nombres_screen.dart';

import '../../support/fakes/fake_elecciones_repository.dart';
import '../../support/fakes/fake_nombres_repository.dart';

Nombre _crearNombre({
  required String id,
  required String nombre,
  String genero = 'Masculino',
}) {
  return Nombre(
    id: id,
    nombre: nombre,
    genero: genero,
    referencias: 'Referencia de prueba',
    significado: 'Significado de prueba para $nombre.',
  );
}

void _configurarViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1200);
  tester.view.devicePixelRatio = 1;

  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _montarPantalla(
  WidgetTester tester, {
  required FakeNombresRepository nombresRepository,
  required FakeEleccionesRepository eleccionesRepository,
  bool incluirUnisex = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: SeleccionNombresScreen(
        partida: Partida(
          id: 1,
          uuid: 'partida-1',
          nombre: 'Partida de prueba',
          genero: 'Masculino',
          incluirUnisex: incluirUnisex,
        ),
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      ),
    ),
  );
}

Future<void> _deslizar(
  WidgetTester tester, {
  required String nombre,
  required Offset desplazamiento,
}) async {
  await tester.drag(find.text(nombre), desplazamiento);
  await tester.pumpAndSettle();
}

void main() {
  group('SeleccionNombresScreen', () {
    late FakeNombresRepository nombresRepository;
    late FakeEleccionesRepository eleccionesRepository;

    setUp(() {
      nombresRepository = FakeNombresRepository();
      eleccionesRepository = FakeEleccionesRepository();
    });

    tearDown(() async {
      await eleccionesRepository.dispose();
    });

    testWidgets(
      'SNS-001 bloquea los gestos de decisión durante el modo lectura',
      (tester) async {
        _configurarViewport(tester);

        nombresRepository = FakeNombresRepository(
          masculinos: [_crearNombre(id: 'nombre-1', nombre: 'Aitor')],
        );

        await _montarPantalla(
          tester,
          nombresRepository: nombresRepository,
          eleccionesRepository: eleccionesRepository,
        );

        await tester.pumpAndSettle();

        expect(find.text('Leer'), findsOneWidget);

        await tester.tap(find.text('Leer'));
        await tester.pumpAndSettle();

        expect(find.text('Cerrar'), findsOneWidget);

        await tester.drag(find.text('Aitor'), const Offset(500, 0));
        await tester.pumpAndSettle();

        expect(eleccionesRepository.llamadasGuardarEleccion, 0);
        expect(eleccionesRepository.eleccionesActuales, isEmpty);
        expect(find.text('Aitor'), findsOneWidget);
        expect(find.text('Cerrar'), findsOneWidget);

        await tester.tap(find.text('Cerrar'));
        await tester.pumpAndSettle();

        expect(find.text('Leer'), findsOneWidget);

        await _deslizar(
          tester,
          nombre: 'Aitor',
          desplazamiento: const Offset(500, 0),
        );

        expect(eleccionesRepository.llamadasGuardarEleccion, 1);
        expect(
          eleccionesRepository.eleccionesActuales['1_nombre-1'],
          EstadoEleccion.meGusta,
        );
      },
    );

    testWidgets('SNS-002 muestra el indicador mientras carga los nombres', (
      tester,
    ) async {
      _configurarViewport(tester);

      final pendiente = Completer<void>();

      nombresRepository = FakeNombresRepository(
        masculinos: [_crearNombre(id: 'nombre-1', nombre: 'Aitor')],
      )..obtenerMasculinosPendiente = pendiente;

      await _montarPantalla(
        tester,
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Aitor'), findsNothing);

      pendiente.complete();

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Aitor'), findsOneWidget);
    });

    testWidgets('SNS-003 carga el género de la partida y los nombres Unisex', (
      tester,
    ) async {
      _configurarViewport(tester);

      nombresRepository = FakeNombresRepository(
        masculinos: [_crearNombre(id: 'masculino-1', nombre: 'Aitor')],
        femeninos: [
          _crearNombre(id: 'femenino-1', nombre: 'Ane', genero: 'Femenino'),
        ],
        unisex: [
          _crearNombre(id: 'unisex-1', nombre: 'Alex', genero: 'Unisex'),
        ],
      );

      await _montarPantalla(
        tester,
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
        incluirUnisex: true,
      );

      await tester.pumpAndSettle();

      expect(nombresRepository.llamadasObtenerMasculinos, 1);
      expect(nombresRepository.llamadasObtenerFemeninos, 0);
      expect(nombresRepository.llamadasObtenerUnisex, 1);

      final idsConsultados = eleccionesRepository.consultasEstado
          .map((consulta) => consulta['nombreId'])
          .toSet();

      expect(idsConsultados, containsAll(['masculino-1', 'unisex-1']));
      expect(idsConsultados, isNot(contains('femenino-1')));
    });

    testWidgets(
      'SNS-004 excluye de la baraja los nombres previamente descartados',
      (tester) async {
        _configurarViewport(tester);

        nombresRepository = FakeNombresRepository(
          masculinos: [
            _crearNombre(id: 'descartado', nombre: 'Nombre descartado'),
            _crearNombre(id: 'disponible', nombre: 'Nombre disponible'),
          ],
        );

        eleccionesRepository.establecerEleccion(
          partidaId: 1,
          nombreId: 'descartado',
          estado: EstadoEleccion.descartado,
        );

        await _montarPantalla(
          tester,
          nombresRepository: nombresRepository,
          eleccionesRepository: eleccionesRepository,
        );

        await tester.pumpAndSettle();

        expect(find.text('Nombre descartado'), findsNothing);
        expect(find.text('Nombre disponible'), findsOneWidget);
      },
    );

    testWidgets(
      'SNS-005 muestra la pantalla final cuando no hay nombres disponibles',
      (tester) async {
        _configurarViewport(tester);

        nombresRepository = FakeNombresRepository();

        await _montarPantalla(
          tester,
          nombresRepository: nombresRepository,
          eleccionesRepository: eleccionesRepository,
        );

        await tester.pumpAndSettle();

        expect(find.text('¡Has terminado!'), findsOneWidget);
        expect(find.text('PRIMERA VUELTA'), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets('SNS-006 informa del error al cargar los nombres', (
      tester,
    ) async {
      _configurarViewport(tester);

      nombresRepository = FakeNombresRepository()
        ..errorObtenerMasculinos = Exception('Error de prueba');

      await _montarPantalla(
        tester,
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      expect(find.text('No se han podido cargar los nombres.'), findsOneWidget);
      expect(find.text('¡Has terminado!'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets(
      'SNS-007 guarda el estado descartado al deslizar a la izquierda',
      (tester) async {
        _configurarViewport(tester);

        nombresRepository = FakeNombresRepository(
          masculinos: [_crearNombre(id: 'nombre-1', nombre: 'Aitor')],
        );

        await _montarPantalla(
          tester,
          nombresRepository: nombresRepository,
          eleccionesRepository: eleccionesRepository,
        );

        await tester.pumpAndSettle();

        await _deslizar(
          tester,
          nombre: 'Aitor',
          desplazamiento: const Offset(-500, 0),
        );

        expect(eleccionesRepository.llamadasGuardarEleccion, 1);
        expect(
          eleccionesRepository.eleccionesActuales['1_nombre-1'],
          EstadoEleccion.descartado,
        );
        expect(find.text('¡Has terminado!'), findsOneWidget);
      },
    );

    testWidgets('SNS-008 guarda el estado Me gusta al deslizar a la derecha', (
      tester,
    ) async {
      _configurarViewport(tester);

      nombresRepository = FakeNombresRepository(
        masculinos: [_crearNombre(id: 'nombre-1', nombre: 'Aitor')],
      );

      await _montarPantalla(
        tester,
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      await _deslizar(
        tester,
        nombre: 'Aitor',
        desplazamiento: const Offset(500, 0),
      );

      expect(eleccionesRepository.llamadasGuardarEleccion, 1);
      expect(
        eleccionesRepository.eleccionesActuales['1_nombre-1'],
        EstadoEleccion.meGusta,
      );
      expect(find.text('SEGUNDA VUELTA'), findsOneWidget);
      expect(find.text('Aitor'), findsOneWidget);
    });

    testWidgets('SNS-009 guarda el estado favorito al deslizar hacia arriba', (
      tester,
    ) async {
      _configurarViewport(tester);

      nombresRepository = FakeNombresRepository(
        masculinos: [_crearNombre(id: 'nombre-1', nombre: 'Aitor')],
      );

      await _montarPantalla(
        tester,
        nombresRepository: nombresRepository,
        eleccionesRepository: eleccionesRepository,
      );

      await tester.pumpAndSettle();

      await _deslizar(
        tester,
        nombre: 'Aitor',
        desplazamiento: const Offset(0, -600),
      );

      expect(eleccionesRepository.llamadasGuardarEleccion, 1);
      expect(
        eleccionesRepository.eleccionesActuales['1_nombre-1'],
        EstadoEleccion.favorito,
      );
      expect(find.text('SEGUNDA VUELTA'), findsOneWidget);
      expect(find.text('Aitor'), findsOneWidget);
    });

    testWidgets(
      'SNS-010 inicia una segunda vuelta solo con nombres no descartados',
      (tester) async {
        _configurarViewport(tester);

        nombresRepository = FakeNombresRepository(
          masculinos: [
            _crearNombre(id: 'nombre-1', nombre: 'Aitor'),
            _crearNombre(id: 'nombre-2', nombre: 'Unai'),
          ],
        );

        await _montarPantalla(
          tester,
          nombresRepository: nombresRepository,
          eleccionesRepository: eleccionesRepository,
        );

        await tester.pumpAndSettle();

        expect(find.text('PRIMERA VUELTA'), findsOneWidget);

        final primerNombre = find.text('Aitor').evaluate().isNotEmpty
            ? 'Aitor'
            : 'Unai';

        await _deslizar(
          tester,
          nombre: primerNombre,
          desplazamiento: const Offset(500, 0),
        );

        final segundoNombre = primerNombre == 'Aitor' ? 'Unai' : 'Aitor';

        expect(find.text(segundoNombre), findsOneWidget);

        await _deslizar(
          tester,
          nombre: segundoNombre,
          desplazamiento: const Offset(-500, 0),
        );

        expect(find.text('SEGUNDA VUELTA'), findsOneWidget);
        expect(find.text('Repasando tus elecciones'), findsOneWidget);
        expect(find.text(primerNombre), findsOneWidget);
        expect(find.text(segundoNombre), findsNothing);
      },
    );
  });
}
