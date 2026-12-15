import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

class TarjetaFragmentadaPainter extends CustomPainter {
  final ui.Image imagen;
  final double progreso;

  TarjetaFragmentadaPainter({required this.imagen, required this.progreso});

  List<List<Offset>> _crearFragmentos(Size size) {
    final random = math.Random(27);
    const cantidad = 28;

    final semillas = List.generate(
      cantidad,
      (_) => Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      ),
    );

    final limites = <Offset>[
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ];

    final fragmentos = <List<Offset>>[];

    for (int i = 0; i < semillas.length; i++) {
      final semilla = semillas[i];
      var poligono = List<Offset>.from(limites);

      for (int j = 0; j < semillas.length; j++) {
        if (i == j) continue;

        final otra = semillas[j];

        final a = 2 * (otra.dx - semilla.dx);
        final b = 2 * (otra.dy - semilla.dy);
        final c =
            otra.dx * otra.dx +
            otra.dy * otra.dy -
            semilla.dx * semilla.dx -
            semilla.dy * semilla.dy;

        poligono = _recortarPoligono(poligono, a, b, c);

        if (poligono.isEmpty) break;
      }

      if (poligono.length >= 3) {
        fragmentos.add(poligono);
      }
    }

    return fragmentos;
  }

  List<Offset> _recortarPoligono(
    List<Offset> poligono,
    double a,
    double b,
    double c,
  ) {
    if (poligono.isEmpty) return [];

    final resultado = <Offset>[];

    for (int i = 0; i < poligono.length; i++) {
      final actual = poligono[i];
      final anterior = poligono[(i + poligono.length - 1) % poligono.length];

      final valorActual = a * actual.dx + b * actual.dy - c;
      final valorAnterior = a * anterior.dx + b * anterior.dy - c;

      final actualDentro = valorActual <= 0;
      final anteriorDentro = valorAnterior <= 0;

      if (actualDentro != anteriorDentro) {
        final denominador = valorAnterior - valorActual;

        if (denominador.abs() > 0.00001) {
          final t = valorAnterior / denominador;

          resultado.add(
            Offset(
              anterior.dx + (actual.dx - anterior.dx) * t,
              anterior.dy + (actual.dy - anterior.dy) * t,
            ),
          );
        }
      }

      if (actualDentro) {
        resultado.add(actual);
      }
    }

    return resultado;
  }

  Offset _centro(List<Offset> puntos) {
    var x = 0.0;
    var y = 0.0;

    for (final punto in puntos) {
      x += punto.dx;
      y += punto.dy;
    }

    return Offset(x / puntos.length, y / puntos.length);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fragmentos = _crearFragmentos(size);

    final centroTarjeta = Offset(size.width / 2, size.height / 2);

    final origenImagen = Rect.fromLTWH(
      0,
      0,
      imagen.width.toDouble(),
      imagen.height.toDouble(),
    );

    final destinoImagen = Rect.fromLTWH(0, 0, size.width, size.height);

    final desplazamiento = math.pow(progreso, 1.35).toDouble();

    for (int i = 0; i < fragmentos.length; i++) {
      final puntos = fragmentos[i];
      final centro = _centro(puntos);

      var direccion = centro - centroTarjeta;

      if (direccion.distance < 0.1) {
        direccion = Offset(math.cos(i * 2.4), math.sin(i * 2.4));
      } else {
        direccion = direccion / direccion.distance;
      }

      final distancia =
          desplazamiento * (size.longestSide * (0.65 + (i % 5) * 0.09));

      final rotacion =
          desplazamiento * ((i.isEven ? 1 : -1) * (0.35 + (i % 4) * 0.22));

      final camino = Path()..moveTo(puntos.first.dx, puntos.first.dy);

      for (int j = 1; j < puntos.length; j++) {
        camino.lineTo(puntos[j].dx, puntos[j].dy);
      }

      camino.close();

      final opacidad = (1 - progreso * 0.95).clamp(0.0, 1.0);

      canvas.save();

      canvas.translate(
        centro.dx + direccion.dx * distancia,
        centro.dy + direccion.dy * distancia,
      );

      canvas.rotate(rotacion);

      canvas.translate(-centro.dx, -centro.dy);

      canvas.clipPath(camino);

      canvas.drawImageRect(
        imagen,
        origenImagen,
        destinoImagen,
        Paint()
          ..filterQuality = FilterQuality.high
          ..color = Color.fromRGBO(255, 255, 255, opacidad),
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant TarjetaFragmentadaPainter oldDelegate) {
    return oldDelegate.progreso != progreso || oldDelegate.imagen != imagen;
  }
}
