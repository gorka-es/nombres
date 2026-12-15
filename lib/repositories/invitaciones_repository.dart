import '../models/invitacion_partida.dart';

abstract class InvitacionesRepository {
  Future<InvitacionPartida?> obtenerInvitacion(String partidaUuid);

  Future<InvitacionPartida> regenerarInvitacion(String partidaUuid);

  Future<void> revocarInvitacion(String partidaUuid);

  Future<String> aceptarInvitacion(String codigo);
}
