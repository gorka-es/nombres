
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

import '../models/nombre.dart';
import '../models/partida.dart';
import '../models/eleccion_nombre.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';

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
  State<SeleccionNombresScreen> createState() =>
      _SeleccionNombresScreenState();
}

class _SeleccionNombresScreenState
    extends State<SeleccionNombresScreen> {
  List<Nombre> _baraja = [];

  final List<Nombre> _repeticion = [];

  final Map<String, EstadoEleccion?> _estados = {};

  bool _cargando = true;
  bool _segundaVuelta = false;
  bool _terminado = false;
  int _swiperKey = 0;

  @override
  void initState() {
    super.initState();
    _cargarBaraja();
  }

  Future<void> _cargarBaraja() async {
    final nombres = widget.partida.genero == 'Masculino'
        ? await widget.nombresRepository.obtenerMasculinos()
        : await widget.nombresRepository.obtenerFemeninos();

    final List<Nombre> disponibles = [];

    for (final nombre in nombres) {
      final estado =
          await widget.eleccionesRepository.obtenerEstado(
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
    } else if (direccion == CardSwiperDirection.right) {
      estado = EstadoEleccion.meGusta;
    } else if (direccion == CardSwiperDirection.top) {
      estado = EstadoEleccion.favorito;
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

    final estadoGuardado =
    await widget.eleccionesRepository.obtenerEstado(
      widget.partida.id,
      nombre.id,
    );

    if (!mounted) return false;

    setState(() {
      _estados[nombre.id] = estadoGuardado;
    });

    if (!_segundaVuelta &&
        estado != EstadoEleccion.descartado) {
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
      appBar: AppBar(
        title: Text(widget.partida.nombre),
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _terminado
              ? const Center(
                  child: Text(
                    '¡Has terminado esta baraja!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : Column(
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      _segundaVuelta
                          ? 'Repasando tus elecciones'
                          : 'Desliza para elegir',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Expanded(
                      child: CardSwiper(
                        key: ValueKey(_swiperKey),
                        cardsCount: _baraja.length,
                        isLoop: false,
                        numberOfCardsDisplayed:
                            min(2, _baraja.length),
                        duration:
                            const Duration(milliseconds: 350),
                        maxAngle: 15,
                        threshold: 50,
                        scale: 0.92,
                        allowedSwipeDirection:
                            const AllowedSwipeDirection.only(
                          left: true,
                          right: true,
                          up: true,
                        ),
                        onSwipe: _alDeslizar,
                        onEnd: _alTerminar,
                        cardBuilder: (
                          context,
                          index,
                          porcentajeHorizontal,
                          porcentajeVertical,
                        ) {
                          return _construirTarjeta(
                            _baraja[index],
                          );
                        },
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(
                        bottom: 24,
                        left: 12,
                        right: 12,
                      ),
                      child: Text(
                        '← Descartar     Me gusta →     Favorito ↑',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _construirTarjeta(Nombre nombre) {
    final estado = _estados[nombre.id];

    final color = widget.partida.genero == 'Masculino'
        ? Colors.blue.shade50
        : Colors.pink.shade50;

    return Card(
      color: color,
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                nombre.nombre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              if (estado == EstadoEleccion.meGusta)
                const Icon(
                  Icons.favorite,
                  color: Colors.red,
                  size: 32,
                ),
              if (estado == EstadoEleccion.favorito)
                const Icon(
                  Icons.star,
                  color: Colors.amber,
                  size: 36,
                ),
              const SizedBox(height: 20),
              Text(
                nombre.referencias.isEmpty
                    ? 'Sin referencias disponibles'
                    : nombre.referencias,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              Text(
                nombre.significado.isEmpty
                    ? 'Significado no disponible'
                    : nombre.significado,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
