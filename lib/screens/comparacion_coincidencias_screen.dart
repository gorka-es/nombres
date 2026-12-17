import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/eleccion_compartida.dart';
import '../models/eleccion_nombre.dart';
import '../models/nombre.dart';
import '../models/partida.dart';
import '../repositories/elecciones_repository.dart';
import '../repositories/nombres_repository.dart';
import '../theme/app_theme.dart';

class ComparacionCoincidenciasScreen extends StatefulWidget {
  final Partida partida;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;

  const ComparacionCoincidenciasScreen({
    super.key,
    required this.partida,
    required this.nombresRepository,
    required this.eleccionesRepository,
  });

  @override
  State<ComparacionCoincidenciasScreen> createState() =>
      _ComparacionCoincidenciasScreenState();
}

class _ComparacionCoincidenciasScreenState
    extends State<ComparacionCoincidenciasScreen> {
  bool _cargando = true;
  bool _cargandoDatos = false;
  bool _recargaPendiente = false;

  StreamSubscription<void>? _suscripcionElecciones;

  String? _error;

  List<_Coincidencia> _coincidencias = [];
  int _totalParticipantes = 0;

  @override
  void initState() {
    super.initState();

    _cargarCoincidencias();

    _suscripcionElecciones = widget.eleccionesRepository
        .escucharCambiosElecciones(partidaUuid: widget.partida.uuid)
        .listen((_) {
          if (!mounted) return;

          if (_cargandoDatos) {
            _recargaPendiente = true;
            return;
          }

          unawaited(_cargarCoincidencias(mostrarCarga: false));
        });
  }

  @override
  void dispose() {
    unawaited(_suscripcionElecciones?.cancel());
    super.dispose();
  }

  Future<void> _cargarCoincidencias({bool mostrarCarga = true}) async {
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

      final nombresPorId = {
        for (final nombre in todosLosNombres) nombre.id: nombre,
      };

      final coincidencias = <_Coincidencia>[];

      for (final eleccion in elecciones) {
        if (eleccion.totalPositivas < 2) continue;

        final nombre = nombresPorId[eleccion.nombreId];
        if (nombre == null) continue;

        coincidencias.add(_Coincidencia(nombre: nombre, eleccion: eleccion));
      }

      coincidencias.sort(
        (a, b) => a.nombre.nombre.toLowerCase().compareTo(
          b.nombre.nombre.toLowerCase(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _coincidencias = coincidencias;
        _totalParticipantes = elecciones.isEmpty
            ? 0
            : elecciones.first.participantes.length;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'No se han podido cargar las coincidencias.';
        _cargando = false;
      });
    } finally {
      _cargandoDatos = false;
    }

    _procesarRecargaPendiente();
  }

  void _procesarRecargaPendiente() {
    if (!_recargaPendiente || !mounted || _cargandoDatos) {
      return;
    }

    _recargaPendiente = false;

    unawaited(_cargarCoincidencias(mostrarCarga: false));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: const Text(
          'Comparar coincidencias',
          style: TextStyle(
            fontFamily: 'Georgia',
            color: AppTheme.textoPrincipal,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _cargando ? null : _cargarCoincidencias,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _construirContenido(),
          ),
        ),
      ),
    );
  }

  Widget _construirContenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _construirEstadoVacio(
        icono: Icons.cloud_off_outlined,
        mensaje: _error!,
        mostrarReintentar: true,
      );
    }

    if (_coincidencias.isEmpty) {
      return _construirEstadoVacio(
        icono: Icons.favorite_border_rounded,
        mensaje:
            'Todavía no hay coincidencias.\n'
            'Cuando dos o más participantes elijan positivamente '
            'el mismo nombre, aparecerá aquí.',
      );
    }

    return RefreshIndicator(
      onRefresh: _cargarCoincidencias,
      color: AppTheme.verdeOliva,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          _construirResumen(),
          const SizedBox(height: 20),
          for (final coincidencia in _coincidencias) ...[
            _construirTarjetaCoincidencia(coincidencia),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _construirResumen() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.verdeClaro,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.favorite_rounded,
            color: AppTheme.verdeOliva,
            size: 30,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_coincidencias.length} '
                  '${_coincidencias.length == 1 ? 'coincidencia' : 'coincidencias'}',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 21,
                    color: AppTheme.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Entre $_totalParticipantes '
                  '${_totalParticipantes == 1 ? 'participante' : 'participantes'}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.verdeOliva,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjetaCoincidencia(_Coincidencia coincidencia) {
    final nombre = coincidencia.nombre;
    final eleccion = coincidencia.eleccion;

    final esMasculino = widget.partida.genero == 'Masculino';
    final colorAcento = esMasculino
        ? AppTheme.verdeOliva
        : const Color(0xFFAD8C78);

    final colorFondo = esMasculino
        ? AppTheme.verdeClaro
        : const Color(0xFFF0E5DC);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.blanco,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.verdeClaro, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.textoPrincipal.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colorFondo,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.spa_outlined, color: colorAcento, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  nombre.nombre,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textoPrincipal,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.verdeClaro,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${eleccion.totalPositivas}/${eleccion.participantes.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.verdeOliva,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: AppTheme.verdeClaro),
          const SizedBox(height: 8),
          for (final participante in eleccion.participantes)
            _construirFilaParticipante(participante),
        ],
      ),
    );
  }

  Widget _construirFilaParticipante(EleccionParticipante participante) {
    final estado = participante.estado;

    final (texto, icono, color) = switch (estado) {
      EstadoEleccion.meGusta => (
        'Me gusta',
        Icons.favorite_rounded,
        const Color(0xFFC66A70),
      ),
      EstadoEleccion.favorito => (
        'Favorito',
        Icons.star_rounded,
        const Color(0xFFD4A63F),
      ),
      EstadoEleccion.descartado => (
        'Descartado',
        Icons.close_rounded,
        const Color(0xFFAD625A),
      ),
      null => ('Sin elegir', Icons.remove_circle_outline, AppTheme.verdeSalvia),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: AppTheme.verdeClaro,
            child: Text(
              participante.nombreParticipante.isNotEmpty
                  ? participante.nombreParticipante[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: AppTheme.verdeOliva,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              participante.esMia
                  ? '${participante.nombreParticipante} (tú)'
                  : participante.nombreParticipante,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textoPrincipal,
              ),
            ),
          ),
          Icon(icono, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirEstadoVacio({
    required IconData icono,
    required String mensaje,
    bool mostrarReintentar = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 58, color: AppTheme.verdeSalvia),
            const SizedBox(height: 20),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: AppTheme.verdeOliva,
              ),
            ),
            if (mostrarReintentar) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const ValueKey('comparacion_reintentar'),
                onPressed: _cargarCoincidencias,
                icon: const Icon(Icons.refresh),
                label: const Text('Volver a intentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Coincidencia {
  final Nombre nombre;
  final EleccionCompartida eleccion;

  const _Coincidencia({required this.nombre, required this.eleccion});
}
