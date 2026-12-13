import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/partida.dart';
import '../../repositories/partidas_repository.dart';
import '../../services/partidas_service.dart';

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

    // 1. Recuperar las partidas locales para la migración inicial.
    await PartidasService.cargarPartidas(usuarioId);

    final partidasLocales = PartidasService.obtenerPartidas();

    // 2. Consultar las partidas existentes en Supabase.
    final respuesta = await supabase
        .from('games')
        .select('id, name, gender, include_unisex')
        .eq('created_by', usuarioId);

    final partidasRemotas = (respuesta as List).map((fila) {
      return Partida(
        id: 0,
        uuid: fila['id'] as String,
        nombre: fila['name'] as String,
        genero: fila['gender'] as String,
        incluirUnisex: fila['include_unisex'] == true,
      );
    }).toList();

    final uuidsRemotos = partidasRemotas.map((partida) => partida.uuid).toSet();

    // 3. Migrar las partidas locales que todavía no estén en Supabase.
    for (final partida in partidasLocales) {
      if (uuidsRemotos.contains(partida.uuid)) continue;

      await supabase.from('games').insert({
        'id': partida.uuid,
        'name': partida.nombre,
        'gender': partida.genero,
        'include_unisex': partida.incluirUnisex,
        'created_by': usuarioId,
      });

      partidasRemotas.add(partida);
      uuidsRemotos.add(partida.uuid);
    }

    // 4. Asegurar la membresía del propietario.
    for (final partida in partidasRemotas) {
      await _asegurarMembresia(partida.uuid, usuarioId);
    }

    // 5. Construir la lista en memoria.
    // Se conservan los IDs locales cuando existe una partida migrada.
    final idsLocales = {
      for (final partida in partidasLocales) partida.uuid: partida.id,
    };

    _siguienteId = partidasLocales.isEmpty
        ? 1
        : partidasLocales
                  .map((partida) => partida.id)
                  .reduce((a, b) => a > b ? a : b) +
              1;

    for (final remota in partidasRemotas) {
      final id = idsLocales[remota.uuid] ?? _siguienteId;

      _partidas.add(
        Partida(
          id: id,
          uuid: remota.uuid,
          nombre: remota.nombre,
          genero: remota.genero,
          incluirUnisex: remota.incluirUnisex,
        ),
      );

      if (id >= _siguienteId) {
        _siguienteId = id + 1;
      }
    }

    _partidas.sort((a, b) => a.id.compareTo(b.id));
  }

  Future<void> _asegurarMembresia(String partidaUuid, String usuarioId) async {
    final existente = await supabase
        .from('game_members')
        .select('game_id')
        .eq('game_id', partidaUuid)
        .eq('user_id', usuarioId)
        .maybeSingle();

    if (existente != null) return;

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
  }) async {
    final usuarioId = _comprobarUsuario();

    final numeroNombre = _obtenerSiguienteNumero();

    final partida = Partida(
      id: _siguienteId,
      nombre: 'Nombre $numeroNombre',
      genero: genero,
      incluirUnisex: incluirUnisex,
    );

    // Primero se crea directamente en Supabase.
    await supabase.from('games').insert({
      'id': partida.uuid,
      'name': partida.nombre,
      'gender': partida.genero,
      'include_unisex': partida.incluirUnisex,
      'created_by': usuarioId,
    });

    // Después se registra al propietario.
    await _asegurarMembresia(partida.uuid, usuarioId);

    _partidas.add(partida);
    _siguienteId++;

    return partida;
  }

  @override
  Future<void> eliminarPartida(Partida partida) async {
    final usuarioId = _comprobarUsuario();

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
        if (numero != null) numerosUsados.add(numero);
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
