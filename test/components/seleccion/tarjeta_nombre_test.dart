import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/models/eleccion_nombre.dart';
import 'package:nombres/models/nombre.dart';
import 'package:nombres/widgets/tarjeta_nombre.dart';
import 'package:nombres/theme/app_theme.dart';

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
    testWidgets('TNO-001: muestra el indicador para abrir la descripción', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(nombre: nombrePrueba, genero: 'Masculino'),
            ),
          ),
        ),
      );

      expect(find.text('Leer'), findsOneWidget);
    });

    testWidgets('TNO-002: activa la acción al pulsar el indicador', (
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

      await tester.tap(find.text('Leer'));

      expect(llamadas, 1);
    });

    testWidgets('TNO-003: muestra el indicador para cerrar en modo lectura', (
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

    testWidgets('TNO-004: permite cerrar la descripción al pulsar', (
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

    testWidgets(
      'TNO-005: permite desplazarse por el significado en modo lectura',
      (tester) async {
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

        final scrollInterno = tester.state<ScrollableState>(scrollables.last);

        expect(scrollInterno.position.maxScrollExtent, greaterThan(0));

        // Primero desplazamos el contenido exterior para hacer visible
        // la zona del significado.
        await tester.drag(scrollables.first, const Offset(0, -200));
        await tester.pumpAndSettle();

        // Después desplazamos el significado dentro de su propio espacio.
        await tester.drag(scrollables.last, const Offset(0, -80));
        await tester.pumpAndSettle();

        expect(scrollInterno.position.pixels, greaterThan(0));
      },
    );
  });

  group('TarjetaNombre - contenido y estado', () {
    testWidgets('TNO-006: muestra el nombre recibido', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(nombre: nombrePrueba, genero: 'Masculino'),
            ),
          ),
        ),
      );

      expect(find.text('Aitor'), findsOneWidget);
    });

    testWidgets('TNO-007: muestra las referencias disponibles', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(nombre: nombrePrueba, genero: 'Masculino'),
            ),
          ),
        ),
      );

      expect(find.text('Origen vasco'), findsOneWidget);
    });

    testWidgets('TNO-008: muestra el texto cuando no hay referencias', (
      tester,
    ) async {
      const nombreSinReferencias = Nombre(
        id: 'nombre-sin-referencias',
        nombre: 'Aitor',
        genero: 'Masculino',
        referencias: '',
        significado: 'Significado de prueba',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombreSinReferencias,
                genero: 'Masculino',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Sin referencias disponibles'), findsOneWidget);
    });

    testWidgets('TNO-009: muestra el texto cuando no hay significado', (
      tester,
    ) async {
      const nombreSinSignificado = Nombre(
        id: 'nombre-sin-significado',
        nombre: 'Aitor',
        genero: 'Masculino',
        referencias: 'Origen vasco',
        significado: '',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombreSinSignificado,
                genero: 'Masculino',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Significado no disponible'), findsOneWidget);
    });

    testWidgets('TNO-010: muestra el estado me gusta', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
                estado: EstadoEleccion.meGusta,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Te gusta'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('TNO-011: muestra el estado favorito', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
                estado: EstadoEleccion.favorito,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Tu favorito'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });

    testWidgets('TNO-012: no muestra indicador para estado descartado', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
                estado: EstadoEleccion.descartado,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Te gusta'), findsNothing);
      expect(find.text('Tu favorito'), findsNothing);
      expect(find.byIcon(Icons.favorite), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
    });

    testWidgets('TNO-013: conserva las dimensiones de 320 por 520', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(nombre: nombrePrueba, genero: 'Masculino'),
            ),
          ),
        ),
      );

      final tarjeta = find.byWidgetPredicate(
        (widget) =>
            widget is RepaintBoundary &&
            widget.child is SizedBox &&
            (widget.child as SizedBox).width == 320 &&
            (widget.child as SizedBox).height == 520,
      );

      expect(tarjeta, findsOneWidget);

      final dimensiones = tester.getSize(tarjeta);
      expect(dimensiones.width, 320);
      expect(dimensiones.height, 520);
    });

    testWidgets('TNO-014: asocia captureKey al RepaintBoundary', (
      tester,
    ) async {
      final captureKey = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: TarjetaNombre(
                nombre: nombrePrueba,
                genero: 'Masculino',
                captureKey: captureKey,
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(captureKey), findsOneWidget);
      expect(
        tester.widget<RepaintBoundary>(find.byKey(captureKey)),
        isA<RepaintBoundary>(),
      );
    });
  });
  group('TarjetaNombre - icono según género del nombre', () {
    testWidgets(
      'TNO-015: muestra el icono femenino aunque la partida sea masculina',
      (tester) async {
        const nombreFemenino = Nombre(
          id: 'nombre-femenino',
          nombre: 'Ane',
          genero: 'Femenino',
          referencias: 'Origen vasco',
          significado: 'Significado de prueba',
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Center(
                child: TarjetaNombre(
                  nombre: nombreFemenino,
                  genero: 'Masculino',
                ),
              ),
            ),
          ),
        );

        final icono = tester.widget<Icon>(find.byIcon(Icons.face_3_rounded));

        expect(icono.color, const Color(0xFFAD8C78));
        expect(find.byIcon(Icons.face_rounded), findsNothing);
      },
    );

    testWidgets(
      'TNO-016: muestra el icono unisex aunque la partida sea femenina',
      (tester) async {
        const nombreUnisex = Nombre(
          id: 'nombre-unisex',
          nombre: 'Alex',
          genero: 'Unisex',
          referencias: 'Uso internacional',
          significado: 'Significado de prueba',
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Center(
                child: TarjetaNombre(nombre: nombreUnisex, genero: 'Femenino'),
              ),
            ),
          ),
        );

        final icono = tester.widget<Icon>(find.byIcon(Icons.person_rounded));

        expect(icono.color, const Color(0xFF858477));
        expect(find.byIcon(Icons.face_3_rounded), findsNothing);
      },
    );

    testWidgets(
      'TNO-017: muestra el icono masculino según el género del nombre',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Center(
                child: TarjetaNombre(nombre: nombrePrueba, genero: 'Femenino'),
              ),
            ),
          ),
        );

        final icono = tester.widget<Icon>(find.byIcon(Icons.face_rounded));

        expect(icono.color, AppTheme.verdeOliva);
        expect(find.byIcon(Icons.face_3_rounded), findsNothing);
      },
    );
  });
}
