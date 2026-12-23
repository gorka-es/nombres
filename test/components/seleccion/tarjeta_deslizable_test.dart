import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nombres/widgets/tarjeta_deslizable.dart';

const _direccionesHorizontales = {
  DireccionTarjeta.izquierda,
  DireccionTarjeta.derecha,
};

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('TarjetaDeslizable - gestos y decisiones', () {
    testWidgets('TDS-001: bloquea los gestos cuando están deshabilitados', (
      tester,
    ) async {
      var llamadasSwipe = 0;

      await _montarTarjeta(
        tester,
        gestosHabilitados: false,
        onSwipe: (direccion) async {
          llamadasSwipe++;
          return true;
        },
      );

      await tester.drag(find.text('Tarjeta de prueba'), const Offset(150, 0));
      await tester.pumpAndSettle();

      expect(llamadasSwipe, 0);
    });

    testWidgets('TDS-002: rechaza un arrastre insuficiente', (tester) async {
      var llamadasSwipe = 0;
      final offsets = <Offset>[];

      await _montarTarjeta(
        tester,
        onDragUpdate: offsets.add,
        onSwipe: (direccion) async {
          llamadasSwipe++;
          return true;
        },
      );

      await tester.drag(find.text('Tarjeta de prueba'), const Offset(100, 0));
      await tester.pumpAndSettle();

      expect(llamadasSwipe, 0);
      expect(offsets.last, Offset.zero);
    });

    testWidgets('TDS-003: rechaza una dirección no permitida', (tester) async {
      var llamadasSwipe = 0;
      final offsets = <Offset>[];

      await _montarTarjeta(
        tester,
        direccionesPermitidas: {DireccionTarjeta.izquierda},
        onDragUpdate: offsets.add,
        onSwipe: (direccion) async {
          llamadasSwipe++;
          return true;
        },
      );

      await tester.drag(find.text('Tarjeta de prueba'), const Offset(200, 0));
      await tester.pumpAndSettle();

      expect(llamadasSwipe, 0);
      expect(offsets.last, Offset.zero);
    });

    testWidgets('TDS-004: acepta el deslizamiento al cambiar itemId', (
      tester,
    ) async {
      var llamadasSwipe = 0;
      var itemId = 'nombre-1';

      await tester.pumpWidget(
        _aplicacion(
          StatefulBuilder(
            builder: (context, setState) {
              return TarjetaDeslizable(
                key: const ValueKey('tarjeta'),
                itemId: itemId,
                direccionesPermitidas: _direccionesHorizontales,
                onSwipe: (direccion) async {
                  llamadasSwipe++;
                  expect(direccion, DireccionTarjeta.derecha);

                  setState(() {
                    itemId = 'nombre-2';
                  });

                  return true;
                },
                child: const Text('Tarjeta de prueba'),
              );
            },
          ),
        ),
      );

      await tester.drag(find.text('Tarjeta de prueba'), const Offset(200, 0));
      await tester.pumpAndSettle();

      expect(llamadasSwipe, 1);
      expect(itemId, 'nombre-2');
    });

    testWidgets('TDS-005: recupera la tarjeta si la decisión es rechazada', (
      tester,
    ) async {
      var llamadasSwipe = 0;
      final offsets = <Offset>[];

      await _montarTarjeta(
        tester,
        onDragUpdate: offsets.add,
        onSwipe: (direccion) async {
          llamadasSwipe++;
          return false;
        },
      );

      await tester.drag(find.text('Tarjeta de prueba'), const Offset(200, 0));
      await tester.pumpAndSettle();

      expect(llamadasSwipe, 1);
      expect(offsets.last, Offset.zero);
    });

    testWidgets('TDS-006: notifica el arrastre y el inicio de la decisión', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      final offsets = <Offset>[];
      final eventos = <String>[];
      var itemId = 'nombre-1';

      await tester.pumpWidget(
        _aplicacion(
          StatefulBuilder(
            builder: (context, setState) {
              return TarjetaDeslizable(
                key: const ValueKey('tarjeta'),
                itemId: itemId,
                direccionesPermitidas: _direccionesHorizontales,
                onDragUpdate: (offset) {
                  offsets.add(offset);
                  if (offset != Offset.zero) {
                    eventos.add('arrastre');
                  }
                },
                onSwipeStart: (direccion) {
                  eventos.add('inicio');
                  expect(direccion, DireccionTarjeta.derecha);
                },
                onSwipe: (direccion) async {
                  eventos.add('swipe');

                  setState(() {
                    itemId = 'nombre-2';
                  });

                  return true;
                },
                child: const Text('Tarjeta de prueba'),
              );
            },
          ),
        ),
      );

      await tester.drag(find.text('Tarjeta de prueba'), const Offset(400, 0));
      await tester.pumpAndSettle();

      expect(offsets.any((offset) => offset != Offset.zero), isTrue);
      expect(eventos, contains('arrastre'));
      expect(eventos, contains('inicio'));
      expect(eventos, contains('swipe'));

      expect(eventos.indexOf('inicio'), lessThan(eventos.indexOf('swipe')));
    });

    testWidgets('TDS-007: reinicia el desplazamiento al cambiar itemId', (
      tester,
    ) async {
      final offsets = <Offset>[];
      var itemId = 'nombre-1';

      await tester.pumpWidget(
        _aplicacion(
          StatefulBuilder(
            builder: (context, setState) {
              return TarjetaDeslizable(
                key: const ValueKey('tarjeta'),
                itemId: itemId,
                direccionesPermitidas: _direccionesHorizontales,
                onDragUpdate: offsets.add,
                onSwipe: (direccion) async => false,
                child: const Text('Tarjeta de prueba'),
              );
            },
          ),
        ),
      );

      final gesto = await tester.startGesture(
        tester.getCenter(find.text('Tarjeta de prueba')),
      );

      await gesto.moveBy(const Offset(40, 0));
      await tester.pump();

      expect(offsets.last, const Offset(40, 0));

      await tester.pumpWidget(
        _aplicacion(
          StatefulBuilder(
            builder: (context, setState) {
              return TarjetaDeslizable(
                key: const ValueKey('tarjeta'),
                itemId: 'nombre-2',
                direccionesPermitidas: _direccionesHorizontales,
                onDragUpdate: offsets.add,
                onSwipe: (direccion) async => false,
                child: const Text('Tarjeta de prueba'),
              );
            },
          ),
        ),
      );

      await gesto.moveBy(const Offset(10, 0));
      await tester.pump();

      expect(offsets.last, const Offset(10, 0));

      await gesto.up();
      await tester.pumpAndSettle();
    });
  });
}

Widget _aplicacion(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Center(child: SizedBox(width: 320, height: 520, child: child)),
    ),
  );
}

Future<void> _montarTarjeta(
  WidgetTester tester, {
  bool gestosHabilitados = true,
  Set<DireccionTarjeta> direccionesPermitidas = _direccionesHorizontales,
  ValueChanged<Offset>? onDragUpdate,
  required AccionDeslizamiento onSwipe,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;

  await tester.pumpWidget(
    _aplicacion(
      TarjetaDeslizable(
        itemId: 'nombre-1',
        gestosHabilitados: gestosHabilitados,
        direccionesPermitidas: direccionesPermitidas,
        onDragUpdate: onDragUpdate,
        onSwipe: onSwipe,
        child: const Text('Tarjeta de prueba'),
      ),
    ),
  );
}
