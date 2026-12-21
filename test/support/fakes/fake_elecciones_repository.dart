import 'dart:async';

import 'package:nombres/models/eleccion_compartida.dart';
import 'package:nombres/models/eleccion_nombre.dart';
import 'package:nombres/repositories/elecciones_repository.dart';

class FakeEleccionesRepository implements EleccionesRepository {
  FakeEleccionesRepository({
    List<EleccionNombre> eleccionesIniciales = const [],
    List<EleccionCompartida> eleccionesCompartidas = const [],
  }) : _eleccionesCompartidas = List.of(eleccionesCompartidas) {
    for (final eleccion in eleccionesIniciales) {
      _elecciones[_crearClave(eleccion.partidaId, eleccion.nombreId)] =
          eleccion.estado;
    }
  }

  final Map<String, EstadoEleccion> _elecciones = {};

  final List<EleccionCompartida> _eleccionesCompartidas;

  /// Permite simular respuestas con identificadores ajenos al catálogo.
  bool devolverEleccionesFueraDelCatalogo = false;

  final StreamController<void> _controladorCambios =
      StreamController<void>.broadcast(sync: true);

  String _crearClave(int partidaId, String nombreId) =>
      '${partidaId}_$nombreId';

  // Errores configurables.
  Object? errorCargarElecciones;
  Object? errorObtenerEstado;
  Object? errorObtenerEleccionesCompartidas;
  Object? errorGuardarEleccion;
  Object? errorEliminarEleccion;
  Object? errorActualizarEleccion;

  // Operaciones pendientes configurables.
  Completer<void>? cargarEleccionesPendiente;
  Completer<void>? obtenerEstadoPendiente;
  Completer<void>? obtenerEleccionesCompartidasPendiente;
  Completer<void>? guardarEleccionPendiente;
  Completer<void>? eliminarEleccionPendiente;
  Completer<void>? actualizarEleccionPendiente;

  // Contadores de llamadas.
  int llamadasCargarElecciones = 0;
  int llamadasObtenerEstado = 0;
  int llamadasObtenerEleccionesCompartidas = 0;
  int llamadasGuardarEleccion = 0;
  int llamadasEliminarEleccion = 0;
  int llamadasActualizarEleccion = 0;
  int llamadasEscucharCambios = 0;

  // Argumentos recibidos.
  final List<String> usuariosCargados = [];

  final List<Map<String, Object?>> consultasEstado = [];
  final List<Map<String, Object?>> consultasCompartidas = [];
  final List<Map<String, Object?>> eleccionesGuardadas = [];
  final List<Map<String, Object?>> eleccionesEliminadas = [];
  final List<Map<String, Object?>> eleccionesActualizadas = [];

  final List<String> partidasEscuchadas = [];

  @override
  Future<void> cargarElecciones(String usuarioId) async {
    llamadasCargarElecciones++;
    usuariosCargados.add(usuarioId);

    await cargarEleccionesPendiente?.future;

    if (errorCargarElecciones != null) {
      throw errorCargarElecciones!;
    }
  }

  @override
  Future<EstadoEleccion?> obtenerEstado(int partidaId, String nombreId) async {
    llamadasObtenerEstado++;

    consultasEstado.add({'partidaId': partidaId, 'nombreId': nombreId});

    await obtenerEstadoPendiente?.future;

    if (errorObtenerEstado != null) {
      throw errorObtenerEstado!;
    }

    return _elecciones[_crearClave(partidaId, nombreId)];
  }

  @override
  Future<List<EleccionCompartida>> obtenerEleccionesCompartidas({
    required int partidaId,
    required String partidaUuid,
    required List<String> nombresIds,
  }) async {
    llamadasObtenerEleccionesCompartidas++;

    consultasCompartidas.add({
      'partidaId': partidaId,
      'partidaUuid': partidaUuid,
      'nombresIds': List<String>.of(nombresIds),
    });

    await obtenerEleccionesCompartidasPendiente?.future;

    if (errorObtenerEleccionesCompartidas != null) {
      throw errorObtenerEleccionesCompartidas!;
    }

    return List<EleccionCompartida>.unmodifiable(
      devolverEleccionesFueraDelCatalogo
          ? _eleccionesCompartidas
          : _eleccionesCompartidas.where(
              (eleccion) => nombresIds.contains(eleccion.nombreId),
            ),
    );
  }

  @override
  Stream<void> escucharCambiosElecciones({required String partidaUuid}) {
    llamadasEscucharCambios++;
    partidasEscuchadas.add(partidaUuid);

    return _controladorCambios.stream;
  }

  @override
  Future<void> guardarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    llamadasGuardarEleccion++;

    eleccionesGuardadas.add({
      'partidaId': partidaId,
      'partidaUuid': partidaUuid,
      'nombreId': nombreId,
      'estado': estado,
    });

    await guardarEleccionPendiente?.future;

    if (errorGuardarEleccion != null) {
      throw errorGuardarEleccion!;
    }

    _elecciones[_crearClave(partidaId, nombreId)] = estado;
  }

  @override
  Future<void> eliminarEleccion(int partidaId, String nombreId) async {
    llamadasEliminarEleccion++;

    eleccionesEliminadas.add({'partidaId': partidaId, 'nombreId': nombreId});

    await eliminarEleccionPendiente?.future;

    if (errorEliminarEleccion != null) {
      throw errorEliminarEleccion!;
    }

    _elecciones.remove(_crearClave(partidaId, nombreId));
  }

  @override
  Future<void> actualizarEleccion({
    required int partidaId,
    String? partidaUuid,
    required String nombreId,
    required EstadoEleccion estado,
  }) async {
    llamadasActualizarEleccion++;

    eleccionesActualizadas.add({
      'partidaId': partidaId,
      'partidaUuid': partidaUuid,
      'nombreId': nombreId,
      'estado': estado,
    });

    await actualizarEleccionPendiente?.future;

    if (errorActualizarEleccion != null) {
      throw errorActualizarEleccion!;
    }

    _elecciones[_crearClave(partidaId, nombreId)] = estado;
  }

  /// Emite un aviso de cambio para los suscriptores.
  void emitirCambioElecciones() {
    if (!_controladorCambios.isClosed) {
      _controladorCambios.add(null);
    }
  }

  /// Sustituye las elecciones compartidas para preparar cambios en tiempo real.
  void establecerEleccionesCompartidas(List<EleccionCompartida> elecciones) {
    _eleccionesCompartidas
      ..clear()
      ..addAll(elecciones);
  }

  /// Permite establecer directamente una elección para preparar pruebas.
  void establecerEleccion({
    required int partidaId,
    required String nombreId,
    required EstadoEleccion estado,
  }) {
    _elecciones[_crearClave(partidaId, nombreId)] = estado;
  }

  /// Devuelve una copia de las elecciones almacenadas.
  Map<String, EstadoEleccion> get eleccionesActuales =>
      Map.unmodifiable(_elecciones);

  /// Cierra el stream al terminar las pruebas.
  Future<void> dispose() async {
    await _controladorCambios.close();
  }
}
