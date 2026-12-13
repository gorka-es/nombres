import 'package:flutter_test/flutter_test.dart';
import 'package:nombres/app_dependencies.dart';
import 'package:nombres/main.dart';
import 'package:nombres/repositories/auth_repository.dart';

class AuthRepositoryPrueba implements AuthRepository {
  @override
  bool get estaAutenticado => false;

  @override
  String? get usuarioId => null;

  @override
  Future<void> iniciarSesionConGoogle() async {}

  @override
  Future<String?> obtenerNombrePerfil() async => null;

  @override
  Future<void> guardarNombrePerfil(String nombre) async {}

  @override
  Future<void> cerrarSesion() async {}

  @override
  Stream<void> get cambiosAutenticacion => const Stream<void>.empty();
}

void main() {
  testWidgets('La aplicación muestra la pantalla de acceso', (
    WidgetTester tester,
  ) async {
    final dependencies = AppDependencies.local(
      authRepository: AuthRepositoryPrueba(),
    );

    await tester.pumpWidget(
      MiAplicacion(nombreGuardado: null, dependencies: dependencies),
    );

    expect(find.text('Continuar con Google'), findsOneWidget);
  });
}
