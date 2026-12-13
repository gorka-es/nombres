abstract class AuthRepository {
  bool get estaAutenticado;

  String? get usuarioId;

  Stream<void> get cambiosAutenticacion;

  Future<void> iniciarSesionConGoogle();

  Future<String?> obtenerNombrePerfil();

  Future<void> guardarNombrePerfil(String nombre);

  Future<void> cerrarSesion();
}
