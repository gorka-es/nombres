import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

import '../models/nombre.dart';
import '../models/partida.dart';
import '../models/eleccion_nombre.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../theme/app_theme.dart';

class NombresGuardadosScreen extends StatefulWidget {
  final Partida partida;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;

  const NombresGuardadosScreen({
    super.key,
    required this.partida,
    required this.nombresRepository,
    required this.eleccionesRepository,
  });

  @override
  State<NombresGuardadosScreen> createState() => _NombresGuardadosScreenState();
}

class _NombresGuardadosScreenState extends State<NombresGuardadosScreen> {
  List<Nombre> _baraja = [];
  final Map<String, EstadoEleccion> _estados = {};

  bool _cargando = true;
  bool _procesando = false;

  int _indiceActual = 0;
  int _swiperKey = 0;

  @override
  void initState() {
    super.initState();
    _cargarNombresGuardados();
  }

  Future<void> _cargarNombresGuardados() async {
    final nombresBase = widget.partida.genero == 'Masculino'
        ? await widget.nombresRepository.obtenerMasculinos()
        : await widget.nombresRepository.obtenerFemeninos();

    final nombresUnisex = widget.partida.incluirUnisex
        ? await widget.nombresRepository.obtenerUnisex()
        : <Nombre>[];

    final nombres = [...nombresBase, ...nombresUnisex];
    final List<Nombre> guardados = [];

    _estados.clear();

    for (final nombre in nombres) {
      final estado = await widget.eleccionesRepository.obtenerEstado(
        widget.partida.id,
        nombre.id,
      );

      if (estado == EstadoEleccion.meGusta ||
          estado == EstadoEleccion.favorito) {
        guardados.add(nombre);
        _estados[nombre.id] = estado!;
      }
    }

    guardados.shuffle(Random());

    if (!mounted) return;

    setState(() {
      _baraja = guardados;
      _indiceActual = 0;
      _cargando = false;
    });
  }

  Future<bool> _alDeslizar(
    int indiceAnterior,
    int? indiceActual,
    CardSwiperDirection direccion,
  ) async {
    if (_procesando || _baraja.isEmpty) return false;

    _procesando = true;

    try {
      final nombre = _baraja[_indiceActual];
      final estadoActual = _estados[nombre.id];

      if (estadoActual == null) return false;

      // Izquierda: siguiente nombre.
      if (direccion == CardSwiperDirection.left) {
        setState(() {
          _indiceActual = (_indiceActual + 1) % _baraja.length;
          _swiperKey++;
        });

        return true;
      }

      // Derecha: nombre anterior.
      if (direccion == CardSwiperDirection.right) {
        setState(() {
          _indiceActual = (_indiceActual - 1 + _baraja.length) % _baraja.length;
          _swiperKey++;
        });

        return true;
      }

      // Arriba: alternar entre "Me gusta" y "Favorito".
      if (direccion == CardSwiperDirection.top) {
        final nuevoEstado = estadoActual == EstadoEleccion.meGusta
            ? EstadoEleccion.favorito
            : EstadoEleccion.meGusta;

        await widget.eleccionesRepository.actualizarEleccion(
          partidaId: widget.partida.id,
          partidaUuid: widget.partida.uuid,
          nombreId: nombre.id,
          estado: nuevoEstado,
        );

        if (!mounted) return false;

        setState(() {
          _estados[nombre.id] = nuevoEstado;
          _swiperKey++;
        });

        return true;
      }

      // Abajo: quitar el nombre de guardados.
      if (direccion == CardSwiperDirection.bottom) {
        await widget.eleccionesRepository.eliminarEleccion(
          widget.partida.id,
          nombre.id,
        );

        if (!mounted) return false;

        setState(() {
          _estados.remove(nombre.id);
          _baraja.removeAt(_indiceActual);

          if (_baraja.isEmpty) {
            _indiceActual = 0;
          } else if (_indiceActual >= _baraja.length) {
            _indiceActual = 0;
          }

          _swiperKey++;
        });

        return true;
      }

      return false;
    } finally {
      _procesando = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: const Text(
          'Nombres guardados',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.marfil,
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.verdeOliva),
            )
          : _baraja.isEmpty
          ? _construirPantallaVacia()
          : _construirBaraja(),
    );
  }

  Widget _construirBaraja() {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 18),
          const Text(
            'Repasa tus nombres elegidos',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppTheme.textoPrincipal,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Izquierda: siguiente · Derecha: anterior',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: CardSwiper(
                key: ValueKey(_swiperKey),
                cardsCount: 1,
                isLoop: true,
                numberOfCardsDisplayed: 1,
                duration: const Duration(milliseconds: 350),
                maxAngle: 15,
                threshold: 50,
                scale: 1,
                allowedSwipeDirection: const AllowedSwipeDirection.only(
                  left: true,
                  right: true,
                  up: true,
                  down: true,
                ),
                onSwipe: _alDeslizar,
                cardBuilder: (context, index, horizontal, vertical) {
                  return _construirTarjeta(_baraja[_indiceActual]);
                },
              ),
            ),
          ),
          _construirIndicaciones(),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  Widget _construirTarjeta(Nombre nombre) {
    final estado = _estados[nombre.id];
    final esFavorito = estado == EstadoEleccion.favorito;

    final colorEstado = esFavorito
        ? const Color(0xFFB18A4A)
        : const Color(0xFFAD706D);

    return Container(
      width: double.infinity,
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                esFavorito ? Icons.star_rounded : Icons.favorite_rounded,
                color: colorEstado,
                size: 42,
              ),
              const SizedBox(height: 22),
              Text(
                nombre.nombre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 42,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textoPrincipal,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 20),
              Container(width: 48, height: 1.5, color: AppTheme.verdeSalvia),
              const SizedBox(height: 20),
              Text(
                esFavorito ? 'TU FAVORITO' : 'TE GUSTA',
                style: TextStyle(
                  color: colorEstado,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'ORIGEN Y REFERENCIAS',
                style: TextStyle(
                  color: AppTheme.verdeOliva,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                nombre.referencias.isEmpty
                    ? 'Sin referencias disponibles'
                    : nombre.referencias,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  height: 1.6,
                  color: AppTheme.textoPrincipal,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'SIGNIFICADO',
                style: TextStyle(
                  color: AppTheme.verdeOliva,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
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
      ),
    );
  }

  Widget _construirIndicaciones() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 14,
        runSpacing: 12,
        children: [
          _indicacion(
            Icons.arrow_back_rounded,
            'Siguiente',
            AppTheme.textoPrincipal,
          ),
          _indicacion(
            Icons.arrow_forward_rounded,
            'Anterior',
            AppTheme.textoPrincipal,
          ),
          _indicacion(
            Icons.keyboard_arrow_up_rounded,
            'Cambiar estado',
            const Color(0xFFB18A4A),
          ),
          _indicacion(
            Icons.keyboard_arrow_down_rounded,
            'Quitar',
            AppTheme.verdeOliva,
          ),
        ],
      ),
    );
  }

  Widget _indicacion(IconData icono, String texto, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, color: color, size: 19),
        const SizedBox(width: 4),
        Text(
          texto,
          style: const TextStyle(fontSize: 11, color: AppTheme.textoPrincipal),
        ),
      ],
    );
  }

  Widget _construirPantallaVacia() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bookmark_border_rounded,
              size: 64,
              color: AppTheme.verdeSalvia,
            ),
            const SizedBox(height: 20),
            const Text(
              'No tienes nombres guardados',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 23,
                fontWeight: FontWeight.w600,
                color: AppTheme.textoPrincipal,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Los nombres que marques con un corazón o una estrella aparecerán aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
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
