import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/widgets/tarjeta_nombre_reverso.dart';

void main() {
  group('TarjetaNombreReverso', () {
    testWidgets('TNR-001: construye correctamente el reverso', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TarjetaNombreReverso())),
      );

      expect(find.byType(TarjetaNombreReverso), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TarjetaNombreReverso),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
    });

    testWidgets('TNR-002: mantiene las dimensiones de 320 × 520', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TarjetaNombreReverso())),
      );

      final tarjeta = find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox && widget.width == 320 && widget.height == 520,
      );

      expect(tarjeta, findsOneWidget);
      expect(tester.getSize(tarjeta), const Size(320, 520));
    });

    testWidgets('TNR-003: utiliza un recorte con radio de 28', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TarjetaNombreReverso())),
      );

      final recorte = tester.widget<ClipRRect>(find.byType(ClipRRect));

      expect(recorte.borderRadius, BorderRadius.circular(28));
    });

    testWidgets('TNR-004: no intercepta los toques del detector inferior', (
      tester,
    ) async {
      var llamadas = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 520,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        llamadas++;
                      },
                      child: const SizedBox.expand(),
                    ),
                    const TarjetaNombreReverso(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final tarjeta = find.descendant(
        of: find.byType(TarjetaNombreReverso),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.width == 320 && widget.height == 520,
        ),
      );

      await tester.tapAt(tester.getCenter(tarjeta));

      expect(llamadas, 1);
    });

    testWidgets('TNR-005: no solicita repintado cuando no hay cambios', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TarjetaNombreReverso())),
      );

      final customPaint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(TarjetaNombreReverso),
          matching: find.byType(CustomPaint),
        ),
      );

      final painter = customPaint.painter!;

      expect(painter.shouldRepaint(painter), isFalse);
    });
  });
}
