import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

import '../models/nombre.dart';
import '../models/partida.dart';
import '../models/eleccion_nombre.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../theme/app_theme.dart';
import 'nombres_guardados_screen.dart';

enum _TipoAnimacion { rechazo, meGusta, favorito }

class SeleccionNombresScreen extends StatefulWidget {
  final Partida partida;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;

  const SeleccionNombresScreen({
    super.key,
    required this.partida,
    required this.nombresRepository,
    required this.eleccionesRepository,
  });

  @override
  State<SeleccionNombresScreen> createState() => _SeleccionNombresScreenState();
}

class _SeleccionNombresScreenState extends State<SeleccionNombresScreen>
    with SingleTickerProviderStateMixin {
  List<Nombre> _baraja = [];
  final List<Nombre> _repeticion = [];
  final Map<String, EstadoEleccion?> _estados = {};

  bool _cargando = true;
  bool _segundaVuelta = false;
  bool _terminado = false;
  int _swiperKey = 0;

  late final AnimationController _animacionController;
  _TipoAnimacion? _tipoAnimacion;

  @override
  void initState() {
    super.initState();

    _animacionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _animacionController.addStatusListener((estado) {
      if (estado == AnimationStatus.completed && mounted) {
        setState(() {
          _tipoAnimacion = null;
        });
      }
    });

    _cargarBaraja();
  }

  @override
  void dispose() {
    _animacionController.dispose();
    super.dispose();
  }

  Future<void> _abrirNombresGuardados() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NombresGuardadosScreen(
          partida: widget.partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );

    if (!mounted) return;

    // Actualizar los estados visibles sin reiniciar la baraja ni su progreso.
    final nombresBase = widget.partida.genero == 'Masculino'
        ? await widget.nombresRepository.obtenerMasculinos()
        : await widget.nombresRepository.obtenerFemeninos();

    final nombresUnisex = widget.partida.incluirUnisex
        ? await widget.nombresRepository.obtenerUnisex()
        : <Nombre>[];

    for (final nombre in [...nombresBase, ...nombresUnisex]) {
      _estados[nombre.id] = await widget.eleccionesRepository.obtenerEstado(
        widget.partida.id,
        nombre.id,
      );
    }

    if (mounted) setState(() {});
  }

  void _mostrarAnimacion(_TipoAnimacion tipo) {
    if (!mounted) return;

    setState(() {
      _tipoAnimacion = tipo;
    });

    _animacionController.forward(from: 0);
  }

  Future<void> _cargarBaraja() async {
    final nombresBase = widget.partida.genero == 'Masculino'
        ? await widget.nombresRepository.obtenerMasculinos()
        : await widget.nombresRepository.obtenerFemeninos();

    // Añadir Unisex únicamente si se activó al crear la partida.
    final nombresUnisex = widget.partida.incluirUnisex
        ? await widget.nombresRepository.obtenerUnisex()
        : <Nombre>[];

    final nombres = [...nombresBase, ...nombresUnisex];

    final List<Nombre> disponibles = [];

    for (final nombre in nombres) {
      final estado = await widget.eleccionesRepository.obtenerEstado(
        widget.partida.id,
        nombre.id,
      );

      _estados[nombre.id] = estado;

      if (estado != EstadoEleccion.descartado) {
        disponibles.add(nombre);
      }
    }

    disponibles.shuffle(Random());

    if (!mounted) return;

    setState(() {
      _baraja = disponibles;
      _terminado = _baraja.isEmpty;
      _cargando = false;
    });
  }

  Future<bool> _alDeslizar(
    int indiceAnterior,
    int? indiceActual,
    CardSwiperDirection direccion,
  ) async {
    if (indiceAnterior >= _baraja.length) {
      return false;
    }

    final nombre = _baraja[indiceAnterior];

    EstadoEleccion estado;

    if (direccion == CardSwiperDirection.left) {
      estado = EstadoEleccion.descartado;
      _mostrarAnimacion(_TipoAnimacion.rechazo);
    } else if (direccion == CardSwiperDirection.right) {
      estado = EstadoEleccion.meGusta;
      _mostrarAnimacion(_TipoAnimacion.meGusta);
    } else if (direccion == CardSwiperDirection.top) {
      estado = EstadoEleccion.favorito;
      _mostrarAnimacion(_TipoAnimacion.favorito);
    } else {
      return false;
    }

    await widget.eleccionesRepository.guardarEleccion(
      partidaId: widget.partida.id,
      partidaUuid: widget.partida.uuid,
      nombreId: nombre.id,
      estado: estado,
    );

    if (!mounted) return false;

    final estadoGuardado = await widget.eleccionesRepository.obtenerEstado(
      widget.partida.id,
      nombre.id,
    );

    if (!mounted) return false;

    setState(() {
      _estados[nombre.id] = estadoGuardado;
    });

    if (!_segundaVuelta && estado != EstadoEleccion.descartado) {
      _repeticion.add(nombre);
    }

    return true;
  }

  void _alTerminar() {
    if (!mounted) return;

    setState(() {
      if (!_segundaVuelta) {
        _baraja = List<Nombre>.from(_repeticion);
        _repeticion.clear();
        _segundaVuelta = true;
        _terminado = _baraja.isEmpty;
        _swiperKey++;
      } else {
        _terminado = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: Text(
          widget.partida.nombre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.marfil,
        actions: [
          IconButton(
            tooltip: 'Nombres guardados',
            onPressed: _abrirNombresGuardados,
            icon: const Icon(
              Icons.bookmarks_outlined,
              color: AppTheme.verdeOliva,
            ),
          ),
        ],
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.verdeOliva),
            )
          : _terminado
          ? _construirPantallaFinal()
          : _construirPantallaEleccion(),
    );
  }

  Widget _construirPantallaEleccion() {
    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 12),
              _construirCabecera(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Reverso de la baraja, visible cuando la carta se desplaza.
                      _construirReverso(),

                      CardSwiper(
                        key: ValueKey(_swiperKey),
                        cardsCount: _baraja.length,
                        isLoop: false,

                        // Solo se muestra la carta actual.
                        numberOfCardsDisplayed: 1,

                        duration: const Duration(milliseconds: 350),
                        maxAngle: 15,
                        threshold: 50,
                        scale: 1.0,

                        allowedSwipeDirection: const AllowedSwipeDirection.only(
                          left: true,
                          right: true,
                          up: true,
                        ),
                        onSwipe: _alDeslizar,
                        onEnd: _alTerminar,
                        cardBuilder:
                            (
                              context,
                              index,
                              porcentajeHorizontal,
                              porcentajeVertical,
                            ) {
                              return _construirTarjeta(_baraja[index]);
                            },
                      ),
                    ],
                  ),
                ),
              ),
              _construirIndicaciones(),
              const SizedBox(height: 18),
            ],
          ),

          // Animación que aparece por encima de las tarjetas.
          if (_tipoAnimacion != null)
            Positioned.fill(child: _construirAnimacion()),
        ],
      ),
    );
  }

  Widget _construirAnimacion() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _animacionController,
        builder: (context, child) {
          final progreso = Curves.easeOutCubic.transform(
            _animacionController.value,
          );

          switch (_tipoAnimacion!) {
            case _TipoAnimacion.rechazo:
              return CustomPaint(
                painter: _CristalRotoPainter(progreso),
                size: Size.infinite,
              );

            case _TipoAnimacion.meGusta:
              final entrada = Curves.easeOutBack.transform(progreso);

              return Center(
                child: Opacity(
                  opacity: progreso < 0.15
                      ? progreso / 0.15
                      : (1 - progreso).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(180 * (1 - entrada), 0),
                    child: Transform.scale(
                      scale: 0.45 + (entrada * 0.65),
                      child: const Icon(
                        Icons.favorite_rounded,
                        size: 112,
                        color: Color(0xFFD65B61),
                        shadows: [
                          Shadow(
                            color: Color(0x55D65B61),
                            blurRadius: 28,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

            case _TipoAnimacion.favorito:
              final entrada = Curves.bounceOut.transform(progreso);

              return Center(
                child: Opacity(
                  opacity: progreso < 0.12
                      ? progreso / 0.12
                      : (1 - progreso).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, -260 * (1 - entrada)),
                    child: Transform.scale(
                      scale: 0.55 + (entrada * 0.5),
                      child: const Icon(
                        Icons.star_rounded,
                        size: 124,
                        color: Color(0xFFD4A63F),
                        shadows: [
                          Shadow(
                            color: Color(0x66D4A63F),
                            blurRadius: 30,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
          }
        },
      ),
    );
  }

  Widget _construirReverso() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: CustomPaint(
        painter: _ReversoLauburuPainter(
          fondo: AppTheme.verdeOliva,
          simbolo: AppTheme.marfil,
          ornamento: AppTheme.arena,
          detalle: AppTheme.verdeClaro,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget _construirCabecera() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.verdeClaro,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              _segundaVuelta ? 'SEGUNDA VUELTA' : 'PRIMERA VUELTA',
              style: const TextStyle(
                color: AppTheme.verdeOliva,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _segundaVuelta ? 'Repasando tus elecciones' : 'Desliza para elegir',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 23,
              fontWeight: FontWeight.w600,
              color: AppTheme.textoPrincipal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _segundaVuelta
                ? 'Vuelve a valorar los nombres que te han gustado.'
                : 'Cada nombre puede convertirse en el elegido.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjeta(Nombre nombre) {
    final estado = _estados[nombre.id];

    final esMasculino = widget.partida.genero == 'Masculino';

    final colorAcento = esMasculino
        ? AppTheme.verdeOliva
        : const Color(0xFFAD8C78);

    final colorFondo = esMasculino
        ? AppTheme.verdeClaro
        : const Color(0xFFF0E5DC);

    return SizedBox.expand(
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.blanco,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppTheme.verdeClaro, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppTheme.textoPrincipal.withValues(alpha: 0.08),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 30,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: max(0.0, constraints.maxHeight - 60),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: colorFondo,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.spa_outlined,
                          color: colorAcento,
                          size: 29,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        nombre.nombre,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 46,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textoPrincipal,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: 48,
                        height: 1.5,
                        color: AppTheme.verdeSalvia,
                      ),
                      const SizedBox(height: 20),
                      if (estado == EstadoEleccion.meGusta)
                        _construirEstado(
                          icono: Icons.favorite,
                          texto: 'Te gusta',
                          color: const Color(0xFFAD706D),
                        ),
                      if (estado == EstadoEleccion.favorito)
                        _construirEstado(
                          icono: Icons.star_rounded,
                          texto: 'Tu favorito',
                          color: AppTheme.verdeOliva,
                        ),
                      _construirEtiqueta('ORIGEN Y REFERENCIAS'),
                      const SizedBox(height: 8),
                      Text(
                        nombre.referencias.isEmpty
                            ? 'Sin referencias disponibles'
                            : nombre.referencias,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          height: 1.6,
                          color: AppTheme.textoPrincipal.withValues(
                            alpha: 0.85,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _construirEtiqueta('SIGNIFICADO'),
                      const SizedBox(height: 8),
                      Text(
                        nombre.significado.isEmpty
                            ? 'Significado no disponible'
                            : nombre.significado,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: AppTheme.textoPrincipal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _construirEstado({
    required IconData icono,
    required String texto,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, color: color, size: 20),
          const SizedBox(width: 7),
          Text(
            texto,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirEtiqueta(String texto) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppTheme.verdeOliva,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    );
  }

  Widget _construirIndicaciones() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _construirIndicacion(
            icono: Icons.close_rounded,
            texto: 'Descartar',
            color: const Color(0xFFAD706D),
          ),
          _construirIndicacion(
            icono: Icons.favorite_rounded,
            texto: 'Me gusta',
            color: AppTheme.verdeOliva,
          ),
          _construirIndicacion(
            icono: Icons.star_rounded,
            texto: 'Favorito',
            color: const Color(0xFFB18A4A),
          ),
        ],
      ),
    );
  }

  Widget _construirIndicacion({
    required IconData icono,
    required String texto,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Icon(icono, color: color, size: 21),
        ),
        const SizedBox(height: 6),
        Text(
          texto,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textoPrincipal,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _construirPantallaFinal() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppTheme.verdeClaro,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppTheme.verdeOliva,
                size: 52,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              '¡Has terminado!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 27,
                fontWeight: FontWeight.w600,
                color: AppTheme.textoPrincipal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Has terminado esta baraja. Puedes volver a tus partidas cuando quieras.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dibuja fragmentos de cristal que se separan desde el centro
/// y desaparecen progresivamente.
class _CristalRotoPainter extends CustomPainter {
  final double progreso;

  _CristalRotoPainter(this.progreso);

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);

    const numeroFragmentos = 22;

    for (int i = 0; i < numeroFragmentos; i++) {
      final angulo = (2 * pi * i / numeroFragmentos) + ((i % 3) * 0.18);

      final distancia = 35.0 + (progreso * (100 + (i % 5) * 28));
      final tamano = 12.0 + (i % 4) * 7.0;

      final desplazamiento = Offset(
        cos(angulo) * distancia,
        sin(angulo) * distancia,
      );

      final puntoCentro = centro + desplazamiento;

      final punto1 =
          puntoCentro +
          Offset(cos(angulo + 0.7) * tamano, sin(angulo + 0.7) * tamano);

      final punto2 =
          puntoCentro +
          Offset(cos(angulo - 0.7) * tamano, sin(angulo - 0.7) * tamano);

      final opacidad = (1 - progreso).clamp(0.0, 1.0);

      final camino = Path()
        ..moveTo(puntoCentro.dx, puntoCentro.dy)
        ..lineTo(punto1.dx, punto1.dy)
        ..lineTo(punto2.dx, punto2.dy)
        ..close();

      final pinturaRelleno = Paint()
        ..color = Colors.white.withValues(alpha: 0.48 * opacidad)
        ..style = PaintingStyle.fill;

      final pinturaBorde = Paint()
        ..color = AppTheme.verdeSalvia.withValues(alpha: 0.75 * opacidad)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3;

      canvas.drawPath(camino, pinturaRelleno);
      canvas.drawPath(camino, pinturaBorde);
    }
  }

  @override
  bool shouldRepaint(covariant _CristalRotoPainter oldDelegate) {
    return oldDelegate.progreso != progreso;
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
