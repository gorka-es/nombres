class InvitacionPartida {
  final String codigo;
  final DateTime fechaCaducidad;
  final DateTime? fechaRevocacion;

  const InvitacionPartida({
    required this.codigo,
    required this.fechaCaducidad,
    this.fechaRevocacion,
  });

  bool get estaActiva =>
      fechaRevocacion == null && fechaCaducidad.isAfter(DateTime.now());
}
