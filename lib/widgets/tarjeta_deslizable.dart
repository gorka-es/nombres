
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

enum DireccionTarjeta { izquierda, derecha, arriba, abajo }

typedef AccionDeslizamiento = Future<bool> Function(DireccionTarjeta direccion);

class TarjetaDeslizable extends StatefulWidget {
  final Object itemId;
  final Widget child;
  final Set<DireccionTarjeta> direccionesPermitidas;
  final AccionDeslizamiento onSwipe;
  final ValueChanged<DireccionTarjeta>? onSwipeStart;
  final ValueChanged<Offset>? onDragUpdate;
  final double umbral;
  final GlobalKey? tarjetaCaptureKey;
  final bool gestosHabilitados;

  const TarjetaDeslizable({
    super.key,
    required this.itemId,
    required this.child,
    required this.onSwipe,
    required this.direccionesPermitidas,
    this.onSwipeStart,
    this.onDragUpdate,
    this.umbral = 70,
    this.tarjetaCaptureKey,
    this.gestosHabilitados = true,
  });

  @override
  State<TarjetaDeslizable> createState() => _TarjetaDeslizableState();
}

class _TarjetaDeslizableState extends State<TarjetaDeslizable>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _fracturaController;

  Animation<Offset>? _animacionDesplazamiento;

  Offset _desplazamiento = Offset.zero;

  ui.Image? _imagenTarjeta;
  double _pixelRatio = 1;

  bool _procesando = false;
  bool _capturandoFractura = false;
  bool _capturaEnCurso = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _fracturaController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void didUpdateWidget(covariant TarjetaDeslizable oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.itemId != widget.itemId) {
      _controller.stop();
      _controller.reset();

      _fracturaController.stop();
      _fracturaController.reset();

      _imagenTarjeta?.dispose();
      _imagenTarjeta = null;

      _animacionDesplazamiento = null;
      _desplazamiento = Offset.zero;
      _capturandoFractura = false;
      _capturaEnCurso = false;
      _procesando = false;
    }
  }

  @override
  void dispose() {
    _imagenTarjeta?.dispose();
    _controller.dispose();
    _fracturaController.dispose();
    super.dispose();
  }

  void _alArrastrar(DragUpdateDetails detalles) {
    if (_procesando || _animacionDesplazamiento != null) return;

    setState(() {
      _desplazamiento += detalles.delta;
    });

    widget.onDragUpdate?.call(_desplazamiento);

    // Preparamos la captura al comenzar a arrastrar hacia la izquierda.
    if (_desplazamiento.dx < 0 && _imagenTarjeta == null && !_capturaEnCurso) {
      _prepararFractura();
    }
  }

  Future<void> _prepararFractura() async {
    if (_capturaEnCurso || _imagenTarjeta != null) return;

    _capturaEnCurso = true;

    try {
      await _capturarTarjeta();
    } finally {
      _capturaEnCurso = false;
    }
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

    if (horizontal) {
      direccion = dx < 0 || (dx == 0 && velocidad.dx < 0)
          ? DireccionTarjeta.izquierda
          : DireccionTarjeta.derecha;

      distancia = dx.abs();
    } else {
      direccion = dy < 0 || (dy == 0 && velocidad.dy < 0)
          ? DireccionTarjeta.arriba
          : DireccionTarjeta.abajo;

      distancia = dy.abs();
    }

    if (!widget.direccionesPermitidas.contains(direccion)) {
      await _volverAlCentro();
      return;
    }

    // Las tres acciones necesitan alcanzar el 45 % de la dimensión
    // correspondiente de la pantalla. La velocidad no puede saltarse
    // este límite.
    final pantalla = MediaQuery.sizeOf(context);

    final umbralAccion = switch (direccion) {
      DireccionTarjeta.izquierda ||
      DireccionTarjeta.derecha => pantalla.width * 0.45,
      DireccionTarjeta.arriba ||
      DireccionTarjeta.abajo => pantalla.height * 0.45,
    };

    if (distancia < umbralAccion) {
      await _volverAlCentro();
      return;
    }

    await _ejecutarDeslizamiento(direccion);
  }

  Future<bool> _capturarTarjeta() async {
    final key = widget.tarjetaCaptureKey;

    if (key == null) return false;

    if (!mounted) return false;

    final pixelRatio = MediaQuery.devicePixelRatioOf(context);

    try {
      await WidgetsBinding.instance.endOfFrame;

      if (!mounted) return false;

      final renderObject = key.currentContext?.findRenderObject();

      if (renderObject is! RenderRepaintBoundary) {
        return false;
      }

      final imagen = await renderObject.toImage(pixelRatio: pixelRatio);

      if (!mounted ||
          _desplazamiento.dx >= 0 ||
          _animacionDesplazamiento != null ||
          _procesando) {
        imagen.dispose();
        return false;
      }

      _pixelRatio = pixelRatio;
      _imagenTarjeta?.dispose();

      setState(() {
        _imagenTarjeta = imagen;
        _capturandoFractura = true;
      });

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _ejecutarDeslizamiento(DireccionTarjeta direccion) async {
    _procesando = true;

    final idInicial = widget.itemId;

    widget.onSwipeStart?.call(direccion);

    // La fragmentación ya se ha mostrado progresivamente durante
    // el arrastre. Ahora terminamos la salida de la tarjeta.
    await _animarSalida(direccion);

    if (!mounted) return;

    var aceptado = false;

    try {
      aceptado = await widget.onSwipe(direccion);
    } catch (_) {
      aceptado = false;
    }

    if (!mounted) return;

    if (!aceptado || widget.itemId == idInicial) {
      _limpiarFractura();
      await _volverAlCentro();
      return;
    }

    _limpiarFractura();

    if (!mounted) return;

    setState(() {
      _desplazamiento = Offset.zero;
      _animacionDesplazamiento = null;
      _procesando = false;
    });

    widget.onDragUpdate?.call(Offset.zero);

    _controller.reset();
  }

  Future<void> _animarSalida(DireccionTarjeta direccion) async {
    if (!mounted) return;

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
  }

  void _limpiarFractura() {
    _fracturaController.stop();
    _fracturaController.reset();

    _imagenTarjeta?.dispose();
    _imagenTarjeta = null;

    _capturandoFractura = false;
  }

  Future<void> _volverAlCentro() async {
    if (!mounted) return;

    _limpiarFractura();

    await _animarHasta(Offset.zero);

    if (!mounted) return;

    setState(() {
      _procesando = false;
    });

    widget.onDragUpdate?.call(Offset.zero);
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
        onPanUpdate: widget.gestosHabilitados ? _alArrastrar : null,
        onPanEnd: widget.gestosHabilitados ? _alSoltar : null,
        onPanCancel: widget.gestosHabilitados ? _alCancelar : null,
        child: AnimatedBuilder(
          animation: Listenable.merge([_controller, _fracturaController]),
          builder: (context, child) {
            final desplazamiento =
                _animacionDesplazamiento?.value ?? _desplazamiento;

            final ancho = MediaQuery.sizeOf(context).width;

            final rotacion = (desplazamiento.dx / ancho * 0.35).clamp(
              -0.35,
              0.35,
            );

            final mostrarFragmentos =
                _imagenTarjeta != null && _capturandoFractura;

            final progresoFractura =
                (-desplazamiento.dx / (MediaQuery.sizeOf(context).width * 0.45))
                    .clamp(0.0, 1.0)
                    .toDouble();

            return Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: mostrarFragmentos ? 0 : 1,
                  child: Transform.translate(
                    offset: desplazamiento,
                    child: Transform.rotate(angle: rotacion, child: child),
                  ),
                ),
                if (mostrarFragmentos)
                  Transform.translate(
                    offset: desplazamiento,
                    child: Transform.rotate(
                      angle: rotacion,
                      child: SizedBox(
                        width: _imagenTarjeta!.width / _pixelRatio,
                        height: _imagenTarjeta!.height / _pixelRatio,
                        child: CustomPaint(
                          painter: _TarjetaFragmentadaPainter(
                            imagen: _imagenTarjeta!,
                            progreso: progresoFractura,
                            pixelRatio: _pixelRatio,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _TarjetaFragmentadaPainter extends CustomPainter {
  final ui.Image imagen;
  final double progreso;
  final double pixelRatio;

  _TarjetaFragmentadaPainter({
    required this.imagen,
    required this.progreso,
    required this.pixelRatio,
  });

  static const int _numeroFragmentos = 32;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);

    final radio = math.sqrt(
      size.width * size.width + size.height * size.height,
    );

    final paso = (math.pi * 2) / _numeroFragmentos;

    final pintura = Paint()
      ..isAntiAlias = true
      ..filterQuality = FilterQuality.high;

    final progresoSuave = Curves.easeInCubic.transform(progreso);

    for (var i = 0; i < _numeroFragmentos; i++) {
      final angulo1 = i * paso;
      final angulo2 = (i + 1) * paso;

      final punto1 = Offset(
        centro.dx + math.cos(angulo1) * radio,
        centro.dy + math.sin(angulo1) * radio,
      );

      final punto2 = Offset(
        centro.dx + math.cos(angulo2) * radio,
        centro.dy + math.sin(angulo2) * radio,
      );

      final path = Path()
        ..moveTo(centro.dx, centro.dy)
        ..lineTo(punto1.dx, punto1.dy)
        ..lineTo(punto2.dx, punto2.dy)
        ..close();

      final anguloMedio = angulo1 + paso / 2;

      final distancia = 35 + (i % 5) * 13;

      final desplazamiento = Offset(
        math.cos(anguloMedio) * distancia * progresoSuave,
        math.sin(anguloMedio) * distancia * progresoSuave,
      );

      final rotacion = (i.isEven ? 1 : -1) * 0.16 * progresoSuave;

      final puntoGiro = Offset(
        centro.dx + desplazamiento.dx,
        centro.dy + desplazamiento.dy,
      );

      canvas.save();
      canvas.translate(puntoGiro.dx, puntoGiro.dy);
      canvas.rotate(rotacion);
      canvas.translate(-centro.dx, -centro.dy);

      canvas.clipPath(path);

      canvas.drawImageRect(
        imagen,
        Rect.fromLTWH(0, 0, imagen.width.toDouble(), imagen.height.toDouble()),
        Rect.fromLTWH(0, 0, size.width, size.height),
        pintura,
      );

      canvas.restore();
    }

    if (progreso > 0.65) {
      final opacidad = 1 - ((progreso - 0.65) / 0.35);

      final pinturaDesvanecimiento = Paint()
        ..color = Colors.white.withValues(
          alpha: (1 - opacidad).clamp(0.0, 1.0),
        );

      canvas.drawRect(Offset.zero & size, pinturaDesvanecimiento);
    }
  }

  @override
  bool shouldRepaint(covariant _TarjetaFragmentadaPainter oldDelegate) {
    return oldDelegate.progreso != progreso || oldDelegate.imagen != imagen;
  }
}
