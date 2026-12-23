import 'dart:async';

import 'package:nombres/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this._autenticado = false,
    this._usuarioId,
    this.nombrePerfil,
  });

  bool _autenticado;
  String? _usuarioId;

  String? nombrePerfil;

  // Errores configurables.
  Object? errorIniciarSesionConGoogle;
  Object? errorObtenerNombrePerfil;
  Object? errorGuardarNombrePerfil;
  Object? errorCerrarSesion;

  // Operaciones pendientes configurables.
  Completer<void>? iniciarSesionConGooglePendiente;
  Completer<void>? guardarNombrePerfilPendiente;

  // Contadores de llamadas.
  int llamadasIniciarSesionConGoogle = 0;
  int llamadasObtenerNombrePerfil = 0;
  int llamadasGuardarNombrePerfil = 0;
  int llamadasCerrarSesion = 0;

  // Argumentos recibidos.
  final List<String> nombresGuardados = [];

  // Stream para simular cambios de autenticación.
  final StreamController<void> _controladorAutenticacion =
      StreamController<void>.broadcast(sync: true);

  @override
  bool get estaAutenticado => _autenticado;

  @override
  String? get usuarioId => _usuarioId;

  @override
  Stream<void> get cambiosAutenticacion => _controladorAutenticacion.stream;

  @override
  Future<void> iniciarSesionConGoogle() async {
    llamadasIniciarSesionConGoogle++;

    await iniciarSesionConGooglePendiente?.future;

    if (errorIniciarSesionConGoogle != null) {
      throw errorIniciarSesionConGoogle!;
    }
  }

  @override
  Future<String?> obtenerNombrePerfil() async {
    llamadasObtenerNombrePerfil++;

    if (errorObtenerNombrePerfil != null) {
      throw errorObtenerNombrePerfil!;
    }

    return nombrePerfil;
  }

  @override
  Future<void> guardarNombrePerfil(String nombre) async {
    llamadasGuardarNombrePerfil++;
    nombresGuardados.add(nombre);

    await guardarNombrePerfilPendiente?.future;

    if (errorGuardarNombrePerfil != null) {
      throw errorGuardarNombrePerfil!;
    }

    nombrePerfil = nombre;
  }

  @override
  Future<void> cerrarSesion() async {
    llamadasCerrarSesion++;

    if (errorCerrarSesion != null) {
      throw errorCerrarSesion!;
    }

    _autenticado = false;
    _usuarioId = null;

    emitirCambioAutenticacion();
  }

  /// Simula el establecimiento de una sesión.
  void establecerSesion({required String usuarioId, String? nombrePerfil}) {
    _autenticado = true;
    _usuarioId = usuarioId;
    this.nombrePerfil = nombrePerfil;

    emitirCambioAutenticacion();
  }

  /// Simula una sesión autenticada cuyo identificador todavía no está disponible.
  void establecerSesionSinUsuarioId() {
    _autenticado = true;
    _usuarioId = null;

    emitirCambioAutenticacion();
  }

  /// Simula la eliminación de una sesión.
  void limpiarSesion() {
    _autenticado = false;
    _usuarioId = null;

    emitirCambioAutenticacion();
  }

  /// Notifica a los suscriptores un cambio de autenticación.
  void emitirCambioAutenticacion() {
    if (!_controladorAutenticacion.isClosed) {
      _controladorAutenticacion.add(null);
    }
  }

  /// Cierra el stream al terminar las pruebas.
  Future<void> dispose() async {
    await _controladorAutenticacion.close();
  }
}
