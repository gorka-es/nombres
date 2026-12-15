import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/nombre.dart';
import '../models/partida.dart';
import '../models/eleccion_nombre.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../theme/app_theme.dart';
import 'nombres_guardados_screen.dart';
import '../widgets/tarjeta_nombre.dart';
import '../widgets/tarjeta_nombre_reverso.dart';
import '../widgets/tarjeta_deslizable.dart';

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

  void _alIniciarDeslizamiento(DireccionTarjeta direccion) {
    switch (direccion) {
      case DireccionTarjeta.izquierda:
        _mostrarAnimacion(_TipoAnimacion.rechazo);
        break;

      case DireccionTarjeta.derecha:
        _mostrarAnimacion(_TipoAnimacion.meGusta);
        break;

      case DireccionTarjeta.arriba:
        _mostrarAnimacion(_TipoAnimacion.favorito);
        break;

      case DireccionTarjeta.abajo:
        break;
    }
  }

  Future<bool> _alDeslizar(DireccionTarjeta direccion) async {
    if (_baraja.isEmpty) return false;

    final nombre = _baraja.first;

    final estado = switch (direccion) {
      DireccionTarjeta.izquierda => EstadoEleccion.descartado,
      DireccionTarjeta.derecha => EstadoEleccion.meGusta,
      DireccionTarjeta.arriba => EstadoEleccion.favorito,
      DireccionTarjeta.abajo => null,
    };

    if (estado == null) return false;

    try {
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

        if (!_segundaVuelta && estado != EstadoEleccion.descartado) {
          _repeticion.add(nombre);
        }

        _baraja.removeAt(0);

        if (_baraja.isEmpty) {
          if (!_segundaVuelta) {
            _baraja = List<Nombre>.from(_repeticion);
            _repeticion.clear();
            _segundaVuelta = true;
            _terminado = _baraja.isEmpty;
          } else {
            _terminado = true;
          }
        }
      });

      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se ha podido guardar tu elección.')),
        );
      }

      return false;
    }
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
                      const TarjetaNombreReverso(),

                      TarjetaDeslizable(
                        key: ValueKey(_baraja.first.id),
                        itemId: _baraja.first.id,
                        direccionesPermitidas: const {
                          DireccionTarjeta.izquierda,
                          DireccionTarjeta.derecha,
                          DireccionTarjeta.arriba,
                        },
                        onSwipeStart: _alIniciarDeslizamiento,
                        onSwipe: _alDeslizar,
                        child: _construirTarjeta(_baraja.first),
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
    return TarjetaNombre(
      nombre: nombre,
      genero: widget.partida.genero,
      estado: _estados[nombre.id],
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
