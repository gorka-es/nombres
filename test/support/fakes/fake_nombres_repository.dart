import 'dart:async';

import 'package:nombres/models/nombre.dart';
import 'package:nombres/repositories/nombres_repository.dart';

class FakeNombresRepository implements NombresRepository {
  FakeNombresRepository({
    List<Nombre> masculinos = const [],
    List<Nombre> femeninos = const [],
    List<Nombre> unisex = const [],
    bool cargadosInicialmente = false,
  }) : _masculinos = List<Nombre>.of(masculinos),
       _femeninos = List<Nombre>.of(femeninos),
       _unisex = List<Nombre>.of(unisex),
       _cargados = cargadosInicialmente;

  final List<Nombre> _masculinos;
  final List<Nombre> _femeninos;
  final List<Nombre> _unisex;

  bool _cargados;

  // Errores configurables.
  Object? errorCargarNombres;
  Object? errorObtenerMasculinos;
  Object? errorObtenerFemeninos;
  Object? errorEstanCargados;
  Object? errorObtenerUnisex;

  // Operaciones pendientes configurables.
  Completer<void>? cargarNombresPendiente;
  Completer<void>? obtenerMasculinosPendiente;
  Completer<void>? obtenerFemeninosPendiente;
  Completer<void>? estanCargadosPendiente;
  Completer<void>? obtenerUnisexPendiente;

  // Contadores de llamadas.
  int llamadasCargarNombres = 0;
  int llamadasObtenerMasculinos = 0;
  int llamadasObtenerFemeninos = 0;
  int llamadasEstanCargados = 0;
  int llamadasObtenerUnisex = 0;

  @override
  Future<void> cargarNombres() async {
    llamadasCargarNombres++;

    await cargarNombresPendiente?.future;

    if (errorCargarNombres != null) {
      throw errorCargarNombres!;
    }

    _cargados = true;
  }

  @override
  Future<List<Nombre>> obtenerMasculinos() async {
    llamadasObtenerMasculinos++;

    await obtenerMasculinosPendiente?.future;

    if (errorObtenerMasculinos != null) {
      throw errorObtenerMasculinos!;
    }

    return List<Nombre>.unmodifiable(_masculinos);
  }

  @override
  Future<List<Nombre>> obtenerFemeninos() async {
    llamadasObtenerFemeninos++;

    await obtenerFemeninosPendiente?.future;

    if (errorObtenerFemeninos != null) {
      throw errorObtenerFemeninos!;
    }

    return List<Nombre>.unmodifiable(_femeninos);
  }

  @override
  Future<bool> estanCargados() async {
    llamadasEstanCargados++;

    await estanCargadosPendiente?.future;

    if (errorEstanCargados != null) {
      throw errorEstanCargados!;
    }

    return _cargados;
  }

  @override
  Future<List<Nombre>> obtenerUnisex() async {
    llamadasObtenerUnisex++;

    await obtenerUnisexPendiente?.future;

    if (errorObtenerUnisex != null) {
      throw errorObtenerUnisex!;
    }

    return List<Nombre>.unmodifiable(_unisex);
  }

  /// Permite cambiar el estado de carga para preparar escenarios.
  void establecerCargados(bool valor) {
    _cargados = valor;
  }

  /// Devuelve una copia de los nombres masculinos.
  List<Nombre> get masculinosActuales => List<Nombre>.unmodifiable(_masculinos);

  /// Devuelve una copia de los nombres femeninos.
  List<Nombre> get femeninosActuales => List<Nombre>.unmodifiable(_femeninos);

  /// Devuelve una copia de los nombres unisex.
  List<Nombre> get unisexActuales => List<Nombre>.unmodifiable(_unisex);
}
