import 'eleccion_nombre.dart';

class EleccionParticipante {
  final String usuarioId;
  final String nombreParticipante;
  final EstadoEleccion? estado;
  final bool esMia;

  const EleccionParticipante({
    required this.usuarioId,
    required this.nombreParticipante,
    required this.estado,
    required this.esMia,
  });
}

class EleccionCompartida {
  final String nombreId;
  final List<EleccionParticipante> participantes;

  const EleccionCompartida({
    required this.nombreId,
    required this.participantes,
  });

  int get totalPositivas => participantes.where((participante) {
    return participante.estado == EstadoEleccion.meGusta ||
        participante.estado == EstadoEleccion.favorito;
  }).length;

  EstadoEleccion? get miEstado {
    for (final participante in participantes) {
      if (participante.esMia) return participante.estado;
    }

    return null;
  }
}
