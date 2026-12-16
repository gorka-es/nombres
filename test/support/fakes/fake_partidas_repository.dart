import 'dart:async';

import 'package:nombres/models/partida.dart';
import 'package:nombres/repositories/partidas_repository.dart';

class FakePartidasRepository implements PartidasRepository {
  FakePartidasRepository({
    List<Partida> partidasIniciales = const [],
    this.creadorIdPorDefecto,
  }) : _partidas = List<Partida>.of(partidasIniciales);

  final List<Partida> _partidas;

  final String? creadorIdPorDefecto;

  // Errores configurables.
  Object? errorCargarPartidas;
  Object? errorObtenerPartidas;
  Object? errorCrearPartida;
  Object? errorEliminarPartida;

  // Operaciones pendientes configurables.
  Completer<void>? cargarPartidasPendiente;
  Completer<void>? obtenerPartidasPendiente;
  Completer<void>? crearPartidaPendiente;
  Completer<void>? eliminarPartidaPendiente;

  // Contadores de llamadas.
  int llamadasCargarPartidas = 0;
  int llamadasObtenerPartidas = 0;
  int llamadasCrearPartida = 0;
  int llamadasEliminarPartida = 0;

  // Argumentos recibidos.
  final List<String> usuariosCargados = [];
  final List<Partida> partidasEliminadas = [];

  final List<Map<String, Object?>> parametrosCreacion = [];

  // Identificador para las partidas generadas por el fake.
  int _siguienteId = 1;

  @override
  Future<void> cargarPartidas(String usuarioId) async {
    llamadasCargarPartidas++;
    usuariosCargados.add(usuarioId);

    await cargarPartidasPendiente?.future;

    if (errorCargarPartidas != null) {
      throw errorCargarPartidas!;
    }
  }

  @override
  Future<List<Partida>> obtenerPartidas() async {
    llamadasObtenerPartidas++;

    await obtenerPartidasPendiente?.future;

    if (errorObtenerPartidas != null) {
      throw errorObtenerPartidas!;
    }

    return List<Partida>.unmodifiable(_partidas);
  }

  @override
  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) async {
    llamadasCrearPartida++;

    parametrosCreacion.add({
      'genero': genero,
      'incluirUnisex': incluirUnisex,
      'nombre': nombre,
    });

    await crearPartidaPendiente?.future;

    if (errorCrearPartida != null) {
      throw errorCrearPartida!;
    }

    final id = _siguienteId++;

    final nombrePersonalizado = nombre?.trim();

    final partida = Partida(
      id: id,
      uuid: 'fake-partida-$id',
      nombre: nombrePersonalizado == null || nombrePersonalizado.isEmpty
          ? 'Partida de prueba $id'
          : nombrePersonalizado,
      genero: genero,
      incluirUnisex: incluirUnisex,
      creadorId: creadorIdPorDefecto,
    );

    _partidas.add(partida);

    return partida;
  }

  @override
  Future<void> eliminarPartida(Partida partida) async {
    llamadasEliminarPartida++;
    partidasEliminadas.add(partida);

    await eliminarPartidaPendiente?.future;

    if (errorEliminarPartida != null) {
      throw errorEliminarPartida!;
    }

    _partidas.removeWhere((elemento) => elemento.uuid == partida.uuid);
  }

  /// Devuelve una copia de las partidas almacenadas.
  List<Partida> get partidasActuales => List<Partida>.unmodifiable(_partidas);

  /// Añade una partida directamente para preparar un escenario de prueba.
  void agregarPartida(Partida partida) {
    _partidas.add(partida);

    if (partida.id >= _siguienteId) {
      _siguienteId = partida.id + 1;
    }
  }

  /// Vacía las partidas almacenadas.
  void limpiarPartidas() {
    _partidas.clear();
    _siguienteId = 1;
  }
}
