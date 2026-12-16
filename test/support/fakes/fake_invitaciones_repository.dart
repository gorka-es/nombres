import 'dart:async';

import 'package:nombres/models/invitacion_partida.dart';
import 'package:nombres/repositories/invitaciones_repository.dart';

class FakeInvitacionesRepository implements InvitacionesRepository {
  FakeInvitacionesRepository({
    Map<String, InvitacionPartida> invitacionesIniciales = const {},
    this.resultadoAceptarInvitacion,
  }) : _invitaciones = Map<String, InvitacionPartida>.of(invitacionesIniciales);

  final Map<String, InvitacionPartida> _invitaciones;

  /// Resultado opcional que se devolverá al aceptar una invitación.
  String? resultadoAceptarInvitacion;

  // Errores configurables.
  Object? errorObtenerInvitacion;
  Object? errorRegenerarInvitacion;
  Object? errorRevocarInvitacion;
  Object? errorAceptarInvitacion;

  // Operaciones pendientes configurables.
  Completer<void>? obtenerInvitacionPendiente;
  Completer<void>? regenerarInvitacionPendiente;
  Completer<void>? revocarInvitacionPendiente;
  Completer<void>? aceptarInvitacionPendiente;

  // Contadores de llamadas.
  int llamadasObtenerInvitacion = 0;
  int llamadasRegenerarInvitacion = 0;
  int llamadasRevocarInvitacion = 0;
  int llamadasAceptarInvitacion = 0;

  // Registro de argumentos.
  String? ultimoPartidaUuidObtener;
  String? ultimoPartidaUuidRegenerar;
  String? ultimoPartidaUuidRevocar;
  String? ultimoCodigoAceptado;

  int _contadorCodigos = 0;

  @override
  Future<InvitacionPartida?> obtenerInvitacion(String partidaUuid) async {
    llamadasObtenerInvitacion++;
    ultimoPartidaUuidObtener = partidaUuid;

    await obtenerInvitacionPendiente?.future;

    if (errorObtenerInvitacion != null) {
      throw errorObtenerInvitacion!;
    }

    return _invitaciones[partidaUuid];
  }

  @override
  Future<InvitacionPartida> regenerarInvitacion(String partidaUuid) async {
    llamadasRegenerarInvitacion++;
    ultimoPartidaUuidRegenerar = partidaUuid;

    await regenerarInvitacionPendiente?.future;

    if (errorRegenerarInvitacion != null) {
      throw errorRegenerarInvitacion!;
    }

    _contadorCodigos++;

    final invitacion = InvitacionPartida(
      codigo: 'INV-${_contadorCodigos.toString().padLeft(4, '0')}',
      fechaCaducidad: DateTime.now().add(const Duration(days: 7)),
    );

    _invitaciones[partidaUuid] = invitacion;

    return invitacion;
  }

  @override
  Future<void> revocarInvitacion(String partidaUuid) async {
    llamadasRevocarInvitacion++;
    ultimoPartidaUuidRevocar = partidaUuid;

    await revocarInvitacionPendiente?.future;

    if (errorRevocarInvitacion != null) {
      throw errorRevocarInvitacion!;
    }

    final invitacion = _invitaciones[partidaUuid];

    if (invitacion != null) {
      _invitaciones[partidaUuid] = InvitacionPartida(
        codigo: invitacion.codigo,
        fechaCaducidad: invitacion.fechaCaducidad,
        fechaRevocacion: DateTime.now(),
      );
    }
  }

  @override
  Future<String> aceptarInvitacion(String codigo) async {
    llamadasAceptarInvitacion++;
    ultimoCodigoAceptado = codigo;

    await aceptarInvitacionPendiente?.future;

    if (errorAceptarInvitacion != null) {
      throw errorAceptarInvitacion!;
    }

    if (resultadoAceptarInvitacion != null) {
      return resultadoAceptarInvitacion!;
    }

    final codigoNormalizado = codigo.trim().toUpperCase();

    for (final entrada in _invitaciones.entries) {
      final invitacion = entrada.value;

      if (invitacion.codigo.toUpperCase() == codigoNormalizado &&
          invitacion.estaActiva) {
        return entrada.key;
      }
    }

    throw StateError('La invitación no existe o no está activa.');
  }

  /// Permite preparar o sustituir una invitación para una partida.
  void establecerInvitacion(String partidaUuid, InvitacionPartida invitacion) {
    _invitaciones[partidaUuid] = invitacion;
  }

  /// Devuelve una copia de las invitaciones actuales.
  Map<String, InvitacionPartida> get invitacionesActuales =>
      Map<String, InvitacionPartida>.unmodifiable(_invitaciones);
}
