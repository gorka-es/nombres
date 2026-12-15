import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'tarjeta_nombre.dart';

class TarjetaNombreReverso extends StatelessWidget {
  const TarjetaNombreReverso({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: SizedBox(
          width: TarjetaNombre.ancho,
          height: TarjetaNombre.alto,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: CustomPaint(
              painter: const _ReversoLauburuPainter(
                fondo: AppTheme.verdeOliva,
                simbolo: AppTheme.marfil,
                ornamento: AppTheme.arena,
                detalle: AppTheme.verdeClaro,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReversoLauburuPainter extends CustomPainter {
  final Color fondo;
  final Color simbolo;
  final Color ornamento;
  final Color detalle;

  const _ReversoLauburuPainter({
    required this.fondo,
    required this.simbolo,
    required this.ornamento,
    required this.detalle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centro = Offset(w / 2, h / 2);
    final unidad = min(w, h);
    final escala = unidad / 400;

    Paint trazo(Color color, double grosor) {
      return Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor * escala
        ..isAntiAlias = true;
    }

    final relleno = Paint()
      ..color = fondo
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Fondo.
    canvas.drawRect(Offset.zero & size, relleno);

    // Marco exterior doble.
    final marco = Rect.fromLTWH(
      14 * escala,
      14 * escala,
      w - 28 * escala,
      h - 28 * escala,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(marco, Radius.circular(10 * escala)),
      trazo(ornamento, 1.8),
    );

    final marcoInterior = marco.deflate(8 * escala);

    canvas.drawRRect(
      RRect.fromRectAndRadius(marcoInterior, Radius.circular(5 * escala)),
      trazo(detalle, 1.0),
    );

    // Líneas verticales decorativas.
    final margen = 24 * escala;

    for (final x in [margen, w - margen]) {
      canvas.drawLine(
        Offset(x, 45 * escala),
        Offset(x, h * 0.27),
        trazo(ornamento, 1.2),
      );

      canvas.drawLine(
        Offset(x, h * 0.73),
        Offset(x, h - 45 * escala),
        trazo(ornamento, 1.2),
      );
    }

    // Líneas horizontales superiores e inferiores.
    canvas.drawLine(
      Offset(38 * escala, 22 * escala),
      Offset(w * 0.42, 22 * escala),
      trazo(ornamento, 1.2),
    );

    canvas.drawLine(
      Offset(w * 0.58, 22 * escala),
      Offset(w - 38 * escala, 22 * escala),
      trazo(ornamento, 1.2),
    );

    canvas.drawLine(
      Offset(38 * escala, h - 22 * escala),
      Offset(w * 0.42, h - 22 * escala),
      trazo(ornamento, 1.2),
    );

    canvas.drawLine(
      Offset(w * 0.58, h - 22 * escala),
      Offset(w - 38 * escala, h - 22 * escala),
      trazo(ornamento, 1.2),
    );

    // Gran composición circular central.
    final radio = unidad * 0.365;

    for (final factor in [1.0, 0.94, 0.87, 0.79, 0.70]) {
      canvas.drawCircle(
        centro,
        radio * factor,
        trazo(factor == 1.0 ? ornamento : detalle, factor == 1.0 ? 1.7 : 0.9),
      );
    }

    // Anillos de puntos.
    for (final factor in [0.91, 0.75]) {
      final r = radio * factor;
      const cantidad = 72;

      for (int i = 0; i < cantidad; i++) {
        final angulo = 2 * pi * i / cantidad;

        final punto = Offset(
          centro.dx + cos(angulo) * r,
          centro.dy + sin(angulo) * r,
        );

        canvas.drawCircle(
          punto,
          1.0 * escala,
          Paint()
            ..color = ornamento
            ..isAntiAlias = true,
        );
      }
    }

    // Marcas geométricas alrededor del lauburu.
    for (int i = 0; i < 32; i++) {
      final angulo = 2 * pi * i / 32;
      final interior = radio * 0.79;
      final exterior = radio * 0.85;

      final inicio = Offset(
        centro.dx + cos(angulo) * interior,
        centro.dy + sin(angulo) * interior,
      );

      final fin = Offset(
        centro.dx + cos(angulo) * exterior,
        centro.dy + sin(angulo) * exterior,
      );

      canvas.drawLine(inicio, fin, trazo(ornamento, 1.0));
    }

    // Motivos geométricos en los cuatro puntos cardinales.
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.rotate(i * pi / 2);
      canvas.translate(0, -radio);

      final rombo = Path()
        ..moveTo(0, -10 * escala)
        ..lineTo(12 * escala, 0)
        ..lineTo(0, 10 * escala)
        ..lineTo(-12 * escala, 0)
        ..close();

      canvas.drawPath(rombo, trazo(ornamento, 1.2));

      canvas.drawLine(
        Offset(-7 * escala, 0),
        Offset(7 * escala, 0),
        trazo(detalle, 0.8),
      );

      canvas.restore();
    }

    // Lauburu central.
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.scale(escala);

    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.rotate(i * pi / 2);

      final brazo = Path()
        ..moveTo(0, 0)
        ..cubicTo(-8, -15, -43, -24, -48, -53)
        ..cubicTo(-54, -84, -27, -104, -2, -94)
        ..cubicTo(20, -86, 20, -61, 4, -53)
        ..cubicTo(-8, -47, -20, -42, -17, -25)
        ..cubicTo(-15, -12, -7, -5, 0, 0)
        ..close();

      canvas.drawPath(
        brazo,
        Paint()
          ..color = simbolo
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );

      canvas.restore();
    }

    canvas.restore();

    // Adornos de las cuatro esquinas.
    _pintarEsquina(canvas, Offset(30 * escala, 30 * escala), escala, ornamento);

    _pintarEsquina(
      canvas,
      Offset(w - 30 * escala, 30 * escala),
      escala,
      ornamento,
      giro: pi / 2,
    );

    _pintarEsquina(
      canvas,
      Offset(w - 30 * escala, h - 30 * escala),
      escala,
      ornamento,
      giro: pi,
    );

    _pintarEsquina(
      canvas,
      Offset(30 * escala, h - 30 * escala),
      escala,
      ornamento,
      giro: -pi / 2,
    );
  }

  void _pintarEsquina(
    Canvas canvas,
    Offset posicion,
    double escala,
    Color color, {
    double giro = 0,
  }) {
    canvas.save();
    canvas.translate(posicion.dx, posicion.dy);
    canvas.rotate(giro);

    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * escala
      ..isAntiAlias = true;

    // Arcos concéntricos.
    for (int i = 0; i < 3; i++) {
      final radio = (25 + i * 7) * escala;

      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radio),
        0,
        pi / 2,
        false,
        pincel,
      );
    }

    // Estrella ornamental.
    final estrella = Path();

    for (int i = 0; i < 16; i++) {
      final angulo = -pi / 2 + i * pi / 8;
      final radio = (i.isEven ? 17 : 8) * escala;

      final punto = Offset(cos(angulo) * radio, sin(angulo) * radio);

      if (i == 0) {
        estrella.moveTo(punto.dx, punto.dy);
      } else {
        estrella.lineTo(punto.dx, punto.dy);
      }
    }

    estrella.close();

    canvas.drawPath(estrella, pincel);
    canvas.drawCircle(Offset.zero, 4 * escala, pincel);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ReversoLauburuPainter oldDelegate) {
    return fondo != oldDelegate.fondo ||
        simbolo != oldDelegate.simbolo ||
        ornamento != oldDelegate.ornamento ||
        detalle != oldDelegate.detalle;
  }
}
