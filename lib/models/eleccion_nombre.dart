enum EstadoEleccion {
  meGusta,
  favorito,
  descartado,
}

class EleccionNombre {
  final int partidaId;
  final String nombreId;
  final EstadoEleccion estado;

  const EleccionNombre({
    required this.partidaId,
    required this.nombreId,
    required this.estado,
  });

  Map<String, dynamic> toJson() {
    return {
      'partidaId': partidaId,
      'nombreId': nombreId,
      'estado': estado.name,
    };
  }

  factory EleccionNombre.fromJson(Map<String, dynamic> json) {
    return EleccionNombre(
      partidaId: json['partidaId'] as int,
      nombreId: json['nombreId'] as String,
      estado: EstadoEleccion.values.firstWhere(
        (estado) => estado.name == json['estado'],
      ),
    );
  }
}