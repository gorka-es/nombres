import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/screens/nueva_partida_screen.dart';
import 'package:nombres/theme/genero_visual.dart';

void main() {
  group('NuevaPartidaScreen', () {
    String? resultado;

    Future<void> abrirPantalla(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context)
                          .push<String>(
                            MaterialPageRoute<String>(
                              builder: (_) => const NuevaPartidaScreen(),
                            ),
                          )
                          .then((value) {
                            resultado = value;
                          });
                    },
                    child: const Text('Abrir nueva partida'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Abrir nueva partida'));
      await tester.pumpAndSettle();
    }

    setUp(() {
      resultado = null;
    });

    testWidgets('NPA-001 muestra el contenido inicial', (tester) async {
      await abrirPantalla(tester);

      expect(find.text('Nueva partida'), findsOneWidget);
      expect(find.text('¿Qué tipo de nombres buscas?'), findsOneWidget);
      expect(
        find.text('Elige una opción para comenzar a descubrir nombres.'),
        findsOneWidget,
      );

      expect(find.text('Nombres masculinos'), findsOneWidget);
      expect(find.text('Descubre nombres de niño'), findsOneWidget);
      expect(find.text('Nombres femeninos'), findsOneWidget);
      expect(find.text('Descubre nombres de niña'), findsOneWidget);

      expect(resultado, isNull);
    });

    testWidgets('NPA-002 devuelve Masculino al seleccionar la opción', (
      tester,
    ) async {
      await abrirPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('nueva_partida_masculino')));
      await tester.pumpAndSettle();

      expect(resultado, 'Masculino');
      expect(find.text('¿Qué tipo de nombres buscas?'), findsNothing);
    });

    testWidgets('NPA-003 devuelve Femenino al seleccionar la opción', (
      tester,
    ) async {
      await abrirPantalla(tester);

      await tester.tap(find.byKey(const ValueKey('nueva_partida_femenino')));
      await tester.pumpAndSettle();

      expect(resultado, 'Femenino');
      expect(find.text('¿Qué tipo de nombres buscas?'), findsNothing);
    });

    testWidgets('NPA-004 permite volver mediante la selección', (tester) async {
      await abrirPantalla(tester);

      expect(
        find.byKey(const ValueKey('nueva_partida_masculino')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('nueva_partida_masculino')));
      await tester.pumpAndSettle();

      expect(resultado, isNotNull);
      expect(find.text('Abrir nueva partida'), findsOneWidget);
    });
    testWidgets('NPA-005 muestra los iconos y colores de género correctos', (
      tester,
    ) async {
      await abrirPantalla(tester);

      final iconoMasculino = tester.widget<Icon>(
        find.byIcon(Icons.face_rounded),
      );
      final iconoFemenino = tester.widget<Icon>(
        find.byIcon(Icons.face_3_rounded),
      );

      expect(iconoMasculino.color, GeneroVisual.masculinoColor);
      expect(iconoFemenino.color, GeneroVisual.femeninoColor);
    });
  });
}
