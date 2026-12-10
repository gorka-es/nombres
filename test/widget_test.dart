
import 'package:flutter_test/flutter_test.dart';
import 'package:nombres/app_dependencies.dart';
import 'package:nombres/main.dart';

void main() {
  testWidgets('La aplicación muestra la pantalla de bienvenida', (
    WidgetTester tester,
  ) async {
    final dependencies = AppDependencies.local();

    await tester.pumpWidget(
      MiAplicacion(
        nombreGuardado: null,
        dependencies: dependencies,
      ),
    );

    expect(find.text('¡Bienvenido!'), findsOneWidget);
  });
}
