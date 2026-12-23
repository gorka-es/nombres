import 'package:material_ui/material_ui.dart';

import '../models/nombre.dart';
import '../models/partida.dart';
import '../models/eleccion_nombre.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/tarjeta_nombre.dart';
import '../widgets/tarjeta_deslizable.dart';
import 'nombres_guardados_screen.dart';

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

class _SeleccionNombresScreenState extends State<SeleccionNombresScreen> {
  List<Nombre> _baraja = [];
  final List<Nombre> _repeticion = [];
  final Map<String, EstadoEleccion?> _estados = {};

  bool _cargando = true;
  bool _segundaVuelta = false;
  bool _terminado = false;
  bool _errorCarga = false;
  bool _modoLectura = false;

  final GlobalKey _tarjetaCapturaKey = GlobalKey();

  // Desplazamiento actual de la tarjeta mientras se arrastra.
  Offset _desplazamientoActual = Offset.zero;

  @override
  void initState() {
    super.initState();
    _cargarBaraja();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _alActualizarDeslizamiento(Offset desplazamiento) {
    if (!mounted) return;

    setState(() {
      _desplazamientoActual = desplazamiento;
    });
  }

  void _alternarModoLectura() {
    setState(() {
      _modoLectura = !_modoLectura;
      _desplazamientoActual = Offset.zero;
    });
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

  Future<void> _cargarBaraja() async {
    try {
      final nombresBase = widget.partida.genero == 'Masculino'
          ? await widget.nombresRepository.obtenerMasculinos()
          : await widget.nombresRepository.obtenerFemeninos();

      final nombresUnisex = widget.partida.incluirUnisex
          ? await widget.nombresRepository.obtenerUnisex()
          : <Nombre>[];

      final nombres = [...nombresBase, ...nombresUnisex];
      final disponibles = <Nombre>[];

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

      disponibles.shuffle();

      if (!mounted) return;

      setState(() {
        _baraja = disponibles;
        _terminado = _baraja.isEmpty;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
        _errorCarga = true;
      });
    }
  }

  Future<bool> _alDeslizar(DireccionTarjeta direccion) async {
    if (_baraja.isEmpty) return false;

    final nombre = _baraja.first;

    late final EstadoEleccion estado;

    switch (direccion) {
      case DireccionTarjeta.izquierda:
        estado = EstadoEleccion.descartado;
        break;
      case DireccionTarjeta.derecha:
        estado = EstadoEleccion.meGusta;
        break;
      case DireccionTarjeta.arriba:
        estado = EstadoEleccion.favorito;
        break;
      case DireccionTarjeta.abajo:
        return false;
    }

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
        _baraja.removeAt(0);

        _modoLectura = false;
        _desplazamientoActual = Offset.zero;

        if (!_segundaVuelta && estado != EstadoEleccion.descartado) {
          _repeticion.add(nombre);
        }

        if (_baraja.isEmpty) {
          if (!_segundaVuelta && _repeticion.isNotEmpty) {
            _baraja = List<Nombre>.from(_repeticion);
            _repeticion.clear();
            _segundaVuelta = true;
          } else {
            _terminado = true;
          }
        }
      });

      return true;
    } catch (e) {
      if (!mounted) return false;

      _desplazamientoActual = Offset.zero;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se ha podido guardar tu elección.')),
      );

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
            key: const ValueKey('seleccion_nombres_guardados'),
            tooltip: 'Nombres guardados',
            onPressed: _abrirNombresGuardados,
            icon: const Icon(
              Icons.bookmarks_outlined,
              color: AppTheme.verdeOliva,
            ),
          ),
        ],
      ),
      body: _errorCarga
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No se han podido cargar los nombres.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _cargando
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.verdeOliva),
            )
          : _terminado
          ? _construirPantallaFinal()
          : _construirPantallaEleccion(),
    );
  }

  Widget _construirPantallaEleccion() {
    final nombreActual = _baraja.first;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 12),
          _construirCabecera(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    TarjetaDeslizable(
                      key: ValueKey(nombreActual.id),
                      itemId: nombreActual.id,
                      gestosHabilitados: !_modoLectura,
                      direccionesPermitidas: const {
                        DireccionTarjeta.izquierda,
                        DireccionTarjeta.derecha,
                        DireccionTarjeta.arriba,
                      },
                      onDragUpdate: _alActualizarDeslizamiento,
                      onSwipe: _alDeslizar,
                      tarjetaCaptureKey: _tarjetaCapturaKey,
                      child: TarjetaNombre(
                        nombre: nombreActual,
                        genero: widget.partida.genero,
                        estado: _estados[nombreActual.id],
                        captureKey: _tarjetaCapturaKey,
                        modoLectura: _modoLectura,
                        onAlternarModoLectura: _alternarModoLectura,
                      ),
                    ),
                    Positioned.fill(child: _construirIndicadorArrastre()),
                  ],
                ),
              ),
            ),
          ),
          _construirIndicaciones(),
          const SizedBox(height: 18),
        ],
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

  Widget _construirIndicadorArrastre() {
    final dx = _desplazamientoActual.dx;
    final dy = _desplazamientoActual.dy;

    final pantalla = MediaQuery.sizeOf(context);

    // Los indicadores utilizan el mismo límite que las acciones:
    // 45 % del ancho para Me gusta y 45 % de la altura para Favorito.
    final limiteMeGusta = pantalla.width * 0.45;
    final limiteFavorito = pantalla.height * 0.45;

    final progresoMeGusta = Curves.easeInCubic.transform(
      (dx / limiteMeGusta).clamp(0.0, 1.0).toDouble(),
    );

    final progresoFavorito = Curves.easeInCubic.transform(
      (-dy / limiteFavorito).clamp(0.0, 1.0).toDouble(),
    );

    if (dx > 0 && dx.abs() >= dy.abs()) {
      return IgnorePointer(
        child: Center(
          child: Opacity(
            opacity: progresoMeGusta,
            child: Transform.scale(
              scale: 0.65 + progresoMeGusta * 0.35,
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
    }

    if (dy < 0 && dy.abs() > dx.abs()) {
      return IgnorePointer(
        child: Center(
          child: Opacity(
            opacity: progresoFavorito,
            child: Transform.scale(
              scale: 0.65 + progresoFavorito * 0.35,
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

    return const SizedBox.expand();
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
              'Has terminado esta baraja. '
              'Puedes volver a tus partidas cuando quieras.',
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
