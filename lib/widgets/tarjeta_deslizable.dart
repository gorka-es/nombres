import 'package:material_ui/material_ui.dart';

enum DireccionTarjeta { izquierda, derecha, arriba, abajo }

typedef AccionDeslizamiento = Future<bool> Function(DireccionTarjeta direccion);

class TarjetaDeslizable extends StatefulWidget {
  final Object itemId;
  final Widget child;
  final Set<DireccionTarjeta> direccionesPermitidas;
  final AccionDeslizamiento onSwipe;
  final ValueChanged<DireccionTarjeta>? onSwipeStart;
  final double umbral;

  const TarjetaDeslizable({
    super.key,
    required this.itemId,
    required this.child,
    required this.onSwipe,
    required this.direccionesPermitidas,
    this.onSwipeStart,
    this.umbral = 70,
  });

  @override
  State<TarjetaDeslizable> createState() => _TarjetaDeslizableState();
}

class _TarjetaDeslizableState extends State<TarjetaDeslizable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Animation<Offset>? _animacionDesplazamiento;

  Offset _desplazamiento = Offset.zero;

  bool _procesando = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void didUpdateWidget(covariant TarjetaDeslizable oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.itemId != widget.itemId) {
      _controller.stop();
      _controller.reset();

      _animacionDesplazamiento = null;
      _desplazamiento = Offset.zero;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _alArrastrar(DragUpdateDetails detalles) {
    if (_procesando || _animacionDesplazamiento != null) return;

    setState(() {
      _desplazamiento += detalles.delta;
    });
  }

  Future<void> _alSoltar(DragEndDetails detalles) async {
    if (_procesando) return;

    final dx = _desplazamiento.dx;
    final dy = _desplazamiento.dy;

    final velocidad = detalles.velocity.pixelsPerSecond;

    final horizontal =
        dx.abs() > dy.abs() * 1.2 ||
        (dx.abs() <= widget.umbral &&
            velocidad.dx.abs() > velocidad.dy.abs() * 1.2);

    final vertical =
        dy.abs() > dx.abs() * 1.2 ||
        (dy.abs() <= widget.umbral &&
            velocidad.dy.abs() > velocidad.dx.abs() * 1.2);

    if (!horizontal && !vertical) {
      await _volverAlCentro();
      return;
    }

    late final DireccionTarjeta direccion;
    late final double distancia;
    late final double velocidadEje;

    if (horizontal) {
      direccion = dx < 0 || (dx == 0 && velocidad.dx < 0)
          ? DireccionTarjeta.izquierda
          : DireccionTarjeta.derecha;

      distancia = dx.abs();
      velocidadEje = velocidad.dx.abs();
    } else {
      direccion = dy < 0 || (dy == 0 && velocidad.dy < 0)
          ? DireccionTarjeta.arriba
          : DireccionTarjeta.abajo;

      distancia = dy.abs();
      velocidadEje = velocidad.dy.abs();
    }

    if (!widget.direccionesPermitidas.contains(direccion) ||
        (distancia < widget.umbral && velocidadEje < 700)) {
      await _volverAlCentro();
      return;
    }

    await _ejecutarDeslizamiento(direccion);
  }

  Future<void> _ejecutarDeslizamiento(DireccionTarjeta direccion) async {
    _procesando = true;

    final idInicial = widget.itemId;

    widget.onSwipeStart?.call(direccion);

    final pantalla = MediaQuery.sizeOf(context);

    final destino = switch (direccion) {
      DireccionTarjeta.izquierda => Offset(
        -pantalla.width * 1.3,
        _desplazamiento.dy,
      ),
      DireccionTarjeta.derecha => Offset(
        pantalla.width * 1.3,
        _desplazamiento.dy,
      ),
      DireccionTarjeta.arriba => Offset(
        _desplazamiento.dx,
        -pantalla.height * 1.3,
      ),
      DireccionTarjeta.abajo => Offset(
        _desplazamiento.dx,
        pantalla.height * 1.3,
      ),
    };

    await _animarHasta(destino);

    if (!mounted) return;

    var aceptado = false;

    try {
      aceptado = await widget.onSwipe(direccion);
    } catch (_) {
      aceptado = false;
    }

    if (!mounted) return;

    // Si la pantalla no ha cambiado de tarjeta,
    // la tarjeta debe regresar al centro.
    if (!aceptado || widget.itemId == idInicial) {
      await _volverAlCentro();
    }

    if (!mounted) return;

    setState(() {
      _procesando = false;
    });
  }

  Future<void> _volverAlCentro() async {
    if (!mounted) return;

    await _animarHasta(Offset.zero);

    if (!mounted) return;

    setState(() {
      _procesando = false;
    });
  }

  Future<void> _animarHasta(Offset destino) async {
    if (!mounted) return;

    _controller.duration = const Duration(milliseconds: 350);

    _animacionDesplazamiento = Tween<Offset>(
      begin: _desplazamiento,
      end: destino,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    setState(() {});

    await _controller.forward(from: 0);

    if (!mounted) return;

    setState(() {
      _desplazamiento = destino;
      _animacionDesplazamiento = null;
    });
  }

  void _alCancelar() {
    if (_procesando) return;
    _volverAlCentro();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: _alArrastrar,
        onPanEnd: _alSoltar,
        onPanCancel: _alCancelar,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final desplazamiento =
                _animacionDesplazamiento?.value ?? _desplazamiento;

            final ancho = MediaQuery.sizeOf(context).width;

            final rotacion = (desplazamiento.dx / ancho * 0.35).clamp(
              -0.35,
              0.35,
            );

            return Transform.translate(
              offset: desplazamiento,
              child: Transform.rotate(angle: rotacion, child: child),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
