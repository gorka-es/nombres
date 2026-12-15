import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/invitacion_partida.dart';
import '../../repositories/invitaciones_repository.dart';

class InvitacionesSupabaseRepository implements InvitacionesRepository {
  final SupabaseClient supabase;

  InvitacionesSupabaseRepository({required this.supabase});

  @override
  Future<InvitacionPartida?> obtenerInvitacion(String partidaUuid) async {
    final respuesta = await supabase.rpc(
      'obtener_invitacion_partida',
      params: {'p_game_id': partidaUuid},
    );

    if (respuesta is! List || respuesta.isEmpty) {
      return null;
    }

    return _convertirInvitacion(respuesta.first);
  }

  @override
  Future<InvitacionPartida> regenerarInvitacion(String partidaUuid) async {
    final respuesta = await supabase.rpc(
      'regenerar_invitacion_partida',
      params: {'p_game_id': partidaUuid},
    );

    if (respuesta is! List || respuesta.isEmpty) {
      throw Exception('No se ha podido regenerar la invitación.');
    }

    return _convertirInvitacion(respuesta.first);
  }

  @override
  Future<void> revocarInvitacion(String partidaUuid) async {
    await supabase.rpc(
      'revocar_invitacion_partida',
      params: {'p_game_id': partidaUuid},
    );
  }

  @override
  Future<String> aceptarInvitacion(String codigo) async {
    final respuesta = await supabase.rpc(
      'aceptar_invitacion',
      params: {'p_code': codigo.trim().toUpperCase()},
    );

    if (respuesta is! String || respuesta.isEmpty) {
      throw Exception('No se ha podido aceptar la invitación.');
    }

    return respuesta;
  }

  InvitacionPartida _convertirInvitacion(dynamic fila) {
    final datos = Map<String, dynamic>.from(fila as Map);

    return InvitacionPartida(
      codigo: datos['code'] as String,
      fechaCaducidad: DateTime.parse(datos['expires_at'] as String),
      fechaRevocacion: datos['revoked_at'] == null
          ? null
          : DateTime.parse(datos['revoked_at'] as String),
    );
  }
}
