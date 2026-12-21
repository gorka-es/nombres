
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/widgets/tarjeta_deslizable.dart';

void main() {
  group('TarjetaDeslizable - gestos', () {
    testWidgets('no ejecuta decisiones cuando los gestos están deshabilitados', (
      tester,
    ) async {
      var llamadasSwipe = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 520,
                child: TarjetaDeslizable(
                  itemId: 'nombre-1',
                  gestosHabilitados: false,
                  direccionesPermitidas: const {
                    DireccionTarjeta.izquierda,
                    DireccionTarjeta.derecha,
                    DireccionTarjeta.arriba,
                  },
                  onSwipe: (direccion) async {
                    llamadasSwipe++;
                    return true;
                  },
                  child: const ColoredBox(
                    color: Colors.white,
                    child: Center(
                      child: Text('Tarjeta de prueba'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.drag(
        find.text('Tarjeta de prueba'),
        const Offset(150, 0),
      );
      await tester.pumpAndSettle();

      expect(llamadasSwipe, 0);
    });
  });
}
