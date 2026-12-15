import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/partida.dart';
import '../../repositories/partidas_repository.dart';

class PartidasSupabaseRepository implements PartidasRepository {
  final SupabaseClient supabase;

  final List<Partida> _partidas = [];

  String? _usuarioIdActual;
  int _siguienteId = 1;

  PartidasSupabaseRepository({required this.supabase});

  @override
  Future<void> cargarPartidas(String usuarioId) async {
    _usuarioIdActual = usuarioId;
    _partidas.clear();
    _siguienteId = 1;

    if (supabase.auth.currentUser?.id != usuarioId) {
      throw StateError('No hay una sesión válida para cargar las partidas.');
    }

    // RLS devuelve únicamente las partidas a las que este usuario
    // tiene acceso, tanto propias como compartidas.
    final respuesta = await supabase
        .from('games')
        .select('id, name, gender, include_unisex, created_at, created_by')
        .order('created_at', ascending: true);

    var idLocal = 1;

    for (final fila in respuesta) {
      final partida = Partida(
        id: idLocal,
        uuid: fila['id'] as String,
        nombre: fila['name'] as String,
        genero: fila['gender'] as String,
        incluirUnisex: fila['include_unisex'] == true,
        creadorId: fila['created_by'] as String,
      );

      _partidas.add(partida);
      idLocal++;
    }

    _siguienteId = idLocal;
  }

  Future<void> _asegurarMembresia(String partidaUuid, String usuarioId) async {
    final existente = await supabase
        .from('game_members')
        .select('game_id')
        .eq('game_id', partidaUuid)
        .eq('user_id', usuarioId)
        .maybeSingle();

    if (existente != null) {
      return;
    }

    await supabase.from('game_members').insert({
      'game_id': partidaUuid,
      'user_id': usuarioId,
      'role': 'owner',
    });
  }

  @override
  Future<List<Partida>> obtenerPartidas() async {
    _comprobarUsuario();

    return List.unmodifiable(_partidas);
  }

  @override
  Future<Partida> crearPartida(
    String genero, {
    bool incluirUnisex = false,
    String? nombre,
  }) async {
    final usuarioId = _comprobarUsuario();

    final numeroNombre = _obtenerSiguienteNumero();
    final nombrePersonalizado = nombre?.trim();

    final nombreFinal =
        nombrePersonalizado == null || nombrePersonalizado.isEmpty
        ? 'Nombre $numeroNombre'
        : nombrePersonalizado;

    final partida = Partida(
      id: _siguienteId,
      nombre: nombreFinal,
      genero: genero,
      incluirUnisex: incluirUnisex,
      creadorId: usuarioId,
    );

    await supabase.from('games').insert({
      'id': partida.uuid,
      'name': partida.nombre,
      'gender': partida.genero,
      'include_unisex': partida.incluirUnisex,
      'created_by': usuarioId,
    });

    await _asegurarMembresia(partida.uuid, usuarioId);

    _partidas.add(partida);
    _siguienteId++;

    return partida;
  }

  @override
  Future<void> eliminarPartida(Partida partida) async {
    final usuarioId = _comprobarUsuario();

    if (partida.creadorId != null && partida.creadorId != usuarioId) {
      throw StateError('Solo el propietario puede eliminar la partida.');
    }

    await supabase
        .from('games')
        .delete()
        .eq('id', partida.uuid)
        .eq('created_by', usuarioId);

    _partidas.removeWhere((elemento) => elemento.uuid == partida.uuid);
  }

  int _obtenerSiguienteNumero() {
    final numerosUsados = <int>{};

    for (final partida in _partidas) {
      final coincidencia = RegExp(r'^Nombre (\d+)$').firstMatch(partida.nombre);

      if (coincidencia != null) {
        final numero = int.tryParse(coincidencia.group(1)!);

        if (numero != null) {
          numerosUsados.add(numero);
        }
      }
    }

    var numero = 1;

    while (numerosUsados.contains(numero)) {
      numero++;
    }

    return numero;
  }

  String _comprobarUsuario() {
    final usuarioId = _usuarioIdActual;

    if (usuarioId == null || supabase.auth.currentUser?.id != usuarioId) {
      throw StateError(
        'No hay una sesión válida cargada para gestionar las partidas.',
      );
    }

    return usuarioId;
  }
}
