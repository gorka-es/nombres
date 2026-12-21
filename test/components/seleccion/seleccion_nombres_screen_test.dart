import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/nombre.dart';
import 'package:nombres/models/partida.dart';
import 'package:nombres/screens/seleccion_nombres_screen.dart';
import 'package:nombres/models/eleccion_nombre.dart';

import '../../support/fakes/fake_elecciones_repository.dart';
import '../../support/fakes/fake_nombres_repository.dart';

void main() {
  group('SeleccionNombresScreen - modo lectura', () {
    late FakeNombresRepository nombresRepository;
    late FakeEleccionesRepository eleccionesRepository;

    setUp(() {
      nombresRepository = FakeNombresRepository(
        masculinos: [
          Nombre(
            id: 'nombre-1',
            nombre: 'Aitor',
            genero: 'Masculino',
            referencias: 'Origen vasco',
            significado: List.filled(20, 'Nombre de origen vasco.').join(' '),
          ),
        ],
      );

      eleccionesRepository = FakeEleccionesRepository();
    });

    tearDown(() async {
      await eleccionesRepository.dispose();
    });

    testWidgets(
      'bloquea los gestos de decisión mientras está activo el modo lectura',
      (tester) async {
        tester.view.physicalSize = const Size(1000, 1200);
        tester.view.devicePixelRatio = 1;

        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: SeleccionNombresScreen(
              partida: Partida(
                id: 1,
                uuid: 'partida-1',
                nombre: 'Partida de prueba',
                genero: 'Masculino',
              ),
              nombresRepository: nombresRepository,
              eleccionesRepository: eleccionesRepository,
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Inicialmente aparece la opción para leer.
        expect(find.text('Leer'), findsOneWidget);

        // Activamos el modo lectura.
        await tester.tap(find.text('Leer'));
        await tester.pumpAndSettle();

        expect(find.text('Cerrar'), findsOneWidget);

        // Intentamos realizar un gesto de decisión.
        await tester.drag(find.text('Aitor'), const Offset(500, 0));
        await tester.pumpAndSettle();

        // No debe haberse guardado ninguna elección.
        expect(eleccionesRepository.llamadasGuardarEleccion, 0);
        expect(eleccionesRepository.eleccionesActuales, isEmpty);

        // La tarjeta continúa mostrando el mismo nombre.
        expect(find.text('Aitor'), findsOneWidget);
        expect(find.text('Cerrar'), findsOneWidget);

        // Cerramos el modo lectura.
        await tester.tap(find.text('Cerrar'));
        await tester.pumpAndSettle();

        expect(find.text('Leer'), findsOneWidget);

        // Comprobamos que los gestos de decisión vuelven a funcionar.
        await tester.drag(find.text('Aitor'), const Offset(500, 0));
        await tester.pumpAndSettle();

        expect(eleccionesRepository.llamadasGuardarEleccion, 1);
        expect(
          eleccionesRepository.eleccionesActuales['1_nombre-1'],
          EstadoEleccion.meGusta,
        );
      },
    );
  });
}
