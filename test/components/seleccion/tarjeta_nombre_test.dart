
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/nombre.dart';
import 'package:nombres/widgets/tarjeta_nombre.dart';

void main() {
  const nombrePrueba = Nombre(
    id: 'nombre-1',
    nombre: 'Aitor',
    genero: 'Masculino',
    referencias: 'Origen vasco',
    significado:
        'Este es un significado de prueba suficientemente largo '
        'para comprobar el funcionamiento del modo lectura.',
  );

  group('TarjetaNombre - modo lectura', () {
    testWidgets('muestra el indicador para abrir la descripción', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
              ),
            ),
          ),
        ),
      );

      expect(
        find.text('Leer'),
        findsOneWidget,
      );
    });

    testWidgets('activa la acción al pulsar el indicador', (
      tester,
    ) async {
      var llamadas = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
                onAlternarModoLectura: () {
                  llamadas++;
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(
        find.text('Leer'),
      );

      expect(llamadas, 1);
    });

    testWidgets('muestra el indicador para cerrar en modo lectura', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
                modoLectura: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Cerrar'), findsOneWidget);
    });

    testWidgets('permite cerrar la descripción al pulsar', (
      tester,
    ) async {
      var llamadas = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
                modoLectura: true,
                onAlternarModoLectura: () {
                  llamadas++;
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Cerrar'));

      expect(llamadas, 1);
    });
  });
  testWidgets('permite desplazarse por el significado en modo lectura', (
  tester,
) async {
  const significadoLargo =
      'Primera parte del significado. '
      'Segunda parte del significado. '
      'Tercera parte del significado. '
      'Cuarta parte del significado. '
      'Quinta parte del significado. '
      'Sexta parte del significado. '
      'Séptima parte del significado. '
      'Octava parte del significado. '
      'Novena parte del significado. '
      'Décima parte del significado. '
      'Undécima parte del significado. '
      'Duodécima parte del significado.';

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: TarjetaNombre(
            nombre: const Nombre(
              id: 'nombre-scroll',
              nombre: 'Aitor',
              genero: 'Masculino',
              referencias: 'Origen vasco',
              significado: significadoLargo,
            ),
            genero: 'Masculino',
            modoLectura: true,
          ),
        ),
      ),
    ),
  );

  final scrollables = find.byType(Scrollable);
  expect(scrollables, findsNWidgets(2));

  final scrollInterno = tester.state<ScrollableState>(
    scrollables.last,
  );

  expect(scrollInterno.position.maxScrollExtent, greaterThan(0));

  // Primero desplazamos el contenido exterior para hacer visible
// la zona del significado.
await tester.drag(
  scrollables.first,
  const Offset(0, -200),
);
await tester.pumpAndSettle();

// Después desplazamos el significado dentro de su propio espacio.
await tester.drag(
  scrollables.last,
  const Offset(0, -80),
);
await tester.pumpAndSettle();

expect(scrollInterno.position.pixels, greaterThan(0));
});
}
