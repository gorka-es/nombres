import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/nombre.dart';
import '../../repositories/nombres_repository.dart';

class NombresSupabaseRepository implements NombresRepository {
  final SupabaseClient supabase;

  List<Nombre> _nombres = [];
  bool _cargados = false;

  NombresSupabaseRepository({required this.supabase});

  @override
  Future<void> cargarNombres() async {
    if (_cargados) return;

    final respuesta = await supabase
        .from('names')
        .select('id, name, gender, references_text, meaning')
        .order('name');

    _nombres = respuesta
        .map((fila) {
          return Nombre(
            id: fila['id'].toString(),
            nombre: fila['name']?.toString() ?? '',
            genero: fila['gender']?.toString() ?? '',
            referencias: fila['references_text']?.toString() ?? '',
            significado: fila['meaning']?.toString() ?? '',
          );
        })
        .where((nombre) => nombre.nombre.isNotEmpty)
        .toList();

    _cargados = true;
  }

  String _normalizarGenero(String genero) {
    return genero
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
  }

  @override
  Future<List<Nombre>> obtenerMasculinos() async {
    _comprobarCarga();

    return List.unmodifiable(
      _nombres.where((nombre) {
        final genero = _normalizarGenero(nombre.genero);
        return genero == 'masculino' || genero == 'male';
      }),
    );
  }

  @override
  Future<List<Nombre>> obtenerFemeninos() async {
    _comprobarCarga();

    return List.unmodifiable(
      _nombres.where((nombre) {
        final genero = _normalizarGenero(nombre.genero);
        return genero == 'femenino' || genero == 'female';
      }),
    );
  }

  @override
  Future<List<Nombre>> obtenerUnisex() async {
    _comprobarCarga();

    return List.unmodifiable(
      _nombres.where((nombre) {
        return _normalizarGenero(nombre.genero) == 'unisex';
      }),
    );
  }

  @override
  Future<bool> estanCargados() async {
    return _cargados;
  }

  void _comprobarCarga() {
    if (!_cargados) {
      throw StateError('Los nombres todavía no se han cargado desde Supabase.');
    }
  }
}
