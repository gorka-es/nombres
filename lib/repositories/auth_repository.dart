
abstract class AuthRepository {
  bool get estaAutenticado;

  String? get usuarioId;

  Future<void> registrar({
    required String email,
    required String password,
  });

  Future<void> iniciarSesion({
    required String email,
    required String password,
  });

  Future<void> cerrarSesion();
}
