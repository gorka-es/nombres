import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/eleccion_compartida.dart';
import '../models/eleccion_nombre.dart';
import '../models/nombre.dart';
import '../models/partida.dart';
import '../repositories/elecciones_repository.dart';
import '../repositories/nombres_repository.dart';
import '../theme/app_theme.dart';
import 'comparacion_coincidencias_screen.dart';
import '../widgets/tarjeta_nombre.dart';
import '../widgets/tarjeta_nombre_reverso.dart';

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
  final PageController _pageController = PageController(initialPage: 10000);

  static const int _paginaInicial = 10000;

  StreamSubscription<void>? _suscripcionElecciones;
  bool _recargaPendiente = false;
  bool _cargandoDatos = false;

  List<Nombre> _misFavoritos = [];
  List<Nombre> _coincidencias = [];

  final Map<String, EleccionCompartida> _eleccionesPorNombre = {};

  bool _cargando = true;
  bool _procesandoAccion = false;
  String? _error;

  int _seccionSeleccionada = 0;
  int _paginaActual = _paginaInicial;

  Offset? _inicioPuntero;

  List<Nombre> get _nombresActuales =>
      _seccionSeleccionada == 0 ? _misFavoritos : _coincidencias;

  Nombre? get _nombreActual {
    final nombres = _nombresActuales;

    if (nombres.isEmpty) return null;

    final indice = _paginaActual % nombres.length;
    return nombres[indice];
  }

  @override
  void initState() {
    super.initState();

    _cargarNombresGuardados();

    _suscripcionElecciones = widget.eleccionesRepository
        .escucharCambiosElecciones(partidaUuid: widget.partida.uuid)
        .listen((_) {
          if (!mounted) return;

          if (_cargandoDatos || _procesandoAccion) {
            _recargaPendiente = true;
            return;
          }

          unawaited(
            _cargarNombresGuardados(
              conservarNombreId: _nombreActual?.id,
              mostrarCarga: false,
            ),
          );
        });
  }

  @override
  void dispose() {
    unawaited(_suscripcionElecciones?.cancel());
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _cargarNombresGuardados({
    String? conservarNombreId,
    bool mostrarCarga = true,
  }) async {
    if (_cargandoDatos) {
      _recargaPendiente = true;
      return;
    }

    _cargandoDatos = true;

    if (mounted) {
      setState(() {
        if (mostrarCarga) {
          _cargando = true;
        }
        _error = null;
      });
    }

    try {
      final nombresBase = widget.partida.genero == 'Masculino'
          ? await widget.nombresRepository.obtenerMasculinos()
          : await widget.nombresRepository.obtenerFemeninos();

      final nombresUnisex = widget.partida.incluirUnisex
          ? await widget.nombresRepository.obtenerUnisex()
          : <Nombre>[];

      final todosLosNombres = [...nombresBase, ...nombresUnisex];

      final elecciones = await widget.eleccionesRepository
          .obtenerEleccionesCompartidas(
            partidaId: widget.partida.id,
            partidaUuid: widget.partida.uuid,
            nombresIds: todosLosNombres.map((nombre) => nombre.id).toList(),
          );

      final eleccionesPorId = {
        for (final eleccion in elecciones) eleccion.nombreId: eleccion,
      };

      final nombresPorId = {
        for (final nombre in todosLosNombres) nombre.id: nombre,
      };

      final misFavoritos = <Nombre>[];
      final coincidencias = <Nombre>[];

      for (final eleccion in elecciones) {
        final nombre = nombresPorId[eleccion.nombreId];
        if (nombre == null) continue;

        final miEstado = eleccion.miEstado;

        if (miEstado == EstadoEleccion.meGusta ||
            miEstado == EstadoEleccion.favorito) {
          misFavoritos.add(nombre);
        }

        if (eleccion.totalPositivas >= 2) {
          coincidencias.add(nombre);
        }
      }

      int compararNombres(Nombre a, Nombre b) {
        return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
      }

      misFavoritos.sort(compararNombres);
      coincidencias.sort(compararNombres);

      if (!mounted) return;

      setState(() {
        _eleccionesPorNombre
          ..clear()
          ..addAll(eleccionesPorId);

        _misFavoritos = misFavoritos;
        _coincidencias = coincidencias;
        _cargando = false;
      });

      // Intentar conservar el nombre que se estaba viendo.
      if (conservarNombreId != null && _nombresActuales.isNotEmpty) {
        final indice = _nombresActuales.indexWhere(
          (nombre) => nombre.id == conservarNombreId,
        );

        if (indice >= 0) {
          final paginaObjetivo =
              _paginaActual +
              indice -
              (_paginaActual % _nombresActuales.length);

          _paginaActual = paginaObjetivo;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _pageController.hasClients) {
              _pageController.jumpToPage(paginaObjetivo);
            }
          });
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'No se han podido cargar los nombres guardados.';
        _cargando = false;
      });
    } finally {
      _cargandoDatos = false;
    }

    _procesarRecargaPendiente();
  }

  void _procesarRecargaPendiente() {
    if (!_recargaPendiente || !mounted || _procesandoAccion || _cargandoDatos) {
      return;
    }

    _recargaPendiente = false;

    unawaited(
      _cargarNombresGuardados(
        conservarNombreId: _nombreActual?.id,
        mostrarCarga: false,
      ),
    );
  }

  void _cambiarSeccion(int indice) {
    if (_seccionSeleccionada == indice) return;

    setState(() {
      _seccionSeleccionada = indice;
      _paginaActual = _paginaInicial;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(_paginaInicial);
      }
    });
  }

  Future<void> _alternarEstado() async {
    final nombre = _nombreActual;
    if (nombre == null || _procesandoAccion) return;

    final eleccion = _eleccionesPorNombre[nombre.id];
    final estadoActual = eleccion?.miEstado;

    final nuevoEstado = switch (estadoActual) {
      EstadoEleccion.meGusta => EstadoEleccion.favorito,
      EstadoEleccion.favorito => EstadoEleccion.meGusta,
      EstadoEleccion.descartado => EstadoEleccion.meGusta,
      null => EstadoEleccion.meGusta,
    };

    await _guardarEstado(nombre, nuevoEstado);
  }

  Future<void> _guardarEstado(Nombre nombre, EstadoEleccion estado) async {
    if (_procesandoAccion) return;

    setState(() {
      _procesandoAccion = true;
    });

    try {
      await widget.eleccionesRepository.actualizarEleccion(
        partidaId: widget.partida.id,
        partidaUuid: widget.partida.uuid,
        nombreId: nombre.id,
        estado: estado,
      );

      if (!mounted) return;

      await _cargarNombresGuardados(conservarNombreId: nombre.id);
    } catch (e) {
      if (!mounted) return;
      _mostrarError('No se ha podido actualizar tu elección.');
    } finally {
      if (mounted) {
        setState(() {
          _procesandoAccion = false;
        });
        _procesarRecargaPendiente();
      }
    }
  }

  Future<void> _eliminarEleccionActual() async {
    final nombre = _nombreActual;
    if (nombre == null || _procesandoAccion) return;

    final eleccion = _eleccionesPorNombre[nombre.id];

    // Si la coincidencia la han creado otros participantes,
    // no hay ninguna elección propia que eliminar.
    if (eleccion?.miEstado == null) return;

    setState(() {
      _procesandoAccion = true;
    });

    try {
      await widget.eleccionesRepository.eliminarEleccion(
        widget.partida.id,
        nombre.id,
      );

      if (!mounted) return;

      await _cargarNombresGuardados();
    } catch (e) {
      if (!mounted) return;
      _mostrarError('No se ha podido eliminar tu elección.');
    } finally {
      if (mounted) {
        setState(() {
          _procesandoAccion = false;
        });
        _procesarRecargaPendiente();
      }
    }
  }

  void _abrirComparacionCoincidencias() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ComparacionCoincidenciasScreen(
          partida: widget.partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  void _procesarDeslizamientoVertical(double desplazamiento) {
    if (desplazamiento < -70) {
      _alternarEstado();
    } else if (desplazamiento > 70) {
      _eliminarEleccionActual();
    }
  }

  void _procesarDeslizamientoHorizontal(double desplazamiento) {
    if (_nombresActuales.length < 2 || !_pageController.hasClients) {
      return;
    }

    final siguientePagina = desplazamiento < 0
        ? _paginaActual + 1
        : _paginaActual - 1;

    _pageController.animateToPage(
      siguientePagina,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _construirSelectorSecciones() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: ToggleButtons(
        isSelected: [_seccionSeleccionada == 0, _seccionSeleccionada == 1],
        onPressed: _cambiarSeccion,
        borderRadius: BorderRadius.circular(24),
        constraints: const BoxConstraints(minHeight: 44, minWidth: 140),
        borderColor: AppTheme.verdeClaro,
        selectedBorderColor: AppTheme.verdeOliva,
        fillColor: AppTheme.verdeOliva,
        color: AppTheme.verdeOliva,
        selectedColor: Colors.white,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite_rounded, size: 17),
                const SizedBox(width: 7),
                const Text('Mis favoritos'),
                const SizedBox(width: 6),
                Text(
                  '${_misFavoritos.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite_border_rounded, size: 17),
                const SizedBox(width: 7),
                const Text('Coincidencias'),
                const SizedBox(width: 6),
                Text(
                  '${_coincidencias.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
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
      estado: _eleccionesPorNombre[nombre.id]?.miEstado,
    );
  }

  Widget _construirContenidoVacio() {
    final esCoincidencias = _seccionSeleccionada == 1;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              esCoincidencias
                  ? Icons.favorite_border_rounded
                  : Icons.favorite_rounded,
              size: 58,
              color: AppTheme.verdeOliva,
            ),
            const SizedBox(height: 18),
            Text(
              esCoincidencias
                  ? 'Todavía no hay coincidencias.'
                  : 'Todavía no tienes nombres guardados.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontSize: 21,
                color: AppTheme.textoPrincipal,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              esCoincidencias
                  ? 'Cuando al menos dos participantes elijan positivamente '
                        'el mismo nombre, aparecerá aquí.'
                  : 'Desliza los nombres para marcar los que te gustan '
                        'o tus favoritos.',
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

  Widget _construirCarrusel() {
    final nombres = _nombresActuales;

    if (nombres.isEmpty) {
      return _construirContenidoVacio();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const TarjetaNombreReverso(),

          Listener(
            onPointerDown: (evento) {
              _inicioPuntero = evento.position;
            },
            onPointerUp: (evento) {
              final inicio = _inicioPuntero;
              _inicioPuntero = null;

              if (inicio == null) return;

              final desplazamiento = evento.position - inicio;

              if (desplazamiento.dx.abs() > 70 &&
                  desplazamiento.dx.abs() > desplazamiento.dy.abs() * 1.2) {
                _procesarDeslizamientoHorizontal(desplazamiento.dx);
              } else if (desplazamiento.dy.abs() > 70 &&
                  desplazamiento.dy.abs() > desplazamiento.dx.abs() * 1.2) {
                _procesarDeslizamientoVertical(desplazamiento.dy);
              }
            },
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: null,
              onPageChanged: (pagina) {
                setState(() {
                  _paginaActual = pagina;
                });
              },
              itemBuilder: (context, index) {
                final indice = index % nombres.length;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _construirTarjeta(nombres[indice]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirIndicaciones() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Column(
        children: [
          Text(
            'Desliza para navegar entre nombres',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textoPrincipal.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _construirIndicacion(
                icono: Icons.arrow_upward_rounded,
                texto: 'Cambiar elección',
                color: const Color(0xFFD4A63F),
              ),
              _construirIndicacion(
                icono: Icons.arrow_downward_rounded,
                texto: 'Eliminar elección',
                color: const Color(0xFFAD706D),
              ),
            ],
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 17, color: color),
        const SizedBox(width: 5),
        Text(
          texto,
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.textoPrincipal.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _construirCuerpo() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.verdeOliva),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 42,
                color: Color(0xFFAD706D),
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textoPrincipal,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _cargarNombresGuardados,
                icon: const Icon(Icons.refresh),
                label: const Text('Volver a intentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        _construirSelectorSecciones(),
        Expanded(child: _construirCarrusel()),
        _construirIndicaciones(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        backgroundColor: AppTheme.marfil,
        title: const Text(
          'Me gustan',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.textoPrincipal,
          ),
        ),
        actions: [
          if (_seccionSeleccionada == 1 && _coincidencias.isNotEmpty)
            IconButton(
              tooltip: 'Comparar participantes',
              onPressed: _cargando || _procesandoAccion
                  ? null
                  : _abrirComparacionCoincidencias,
              icon: const Icon(
                Icons.people_alt_outlined,
                color: AppTheme.verdeOliva,
              ),
            ),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _cargando || _procesandoAccion
                ? null
                : _cargarNombresGuardados,
            icon: const Icon(Icons.refresh, color: AppTheme.verdeOliva),
          ),
        ],
      ),
      body: Stack(
        children: [
          _construirCuerpo(),
          if (_procesandoAccion)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.08),
                child: const Center(
                  child: CircularProgressIndicator(color: AppTheme.verdeOliva),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
