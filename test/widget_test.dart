import 'package:flutter_test/flutter_test.dart';
import 'package:nombres/main.dart';

void main() {
  testWidgets('La aplicación muestra la bienvenida', (WidgetTester tester) async {
    await tester.pumpWidget(const MiAplicacion());

    expect(find.text('¡Bienvenido!'), findsOneWidget);
    expect(find.text('¿Cómo te llamas?'), findsOneWidget);
  });
}
