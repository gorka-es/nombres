
enum EstadoEleccion {
  meGusta,
  favorito,
  descartado,
}

class EleccionNombre {
  final int partidaId;
  final String? partidaUuid;
  final String nombreId;
  final EstadoEleccion estado;

  const EleccionNombre({
    required this.partidaId,
    this.partidaUuid,
    required this.nombreId,
    required this.estado,
  });

  Map<String, dynamic> toJson() {
    return {
      'partidaId': partidaId,
      'partidaUuid': partidaUuid,
      'nombreId': nombreId,
      'estado': estado.name,
    };
  }

  factory EleccionNombre.fromJson(Map<String, dynamic> json) {
    return EleccionNombre(
      partidaId: json['partidaId'] as int,
      partidaUuid: json['partidaUuid'] as String?,
      nombreId: json['nombreId'] as String,
      estado: EstadoEleccion.values.firstWhere(
        (estado) => estado.name == json['estado'],
      ),
    );
  }
}
