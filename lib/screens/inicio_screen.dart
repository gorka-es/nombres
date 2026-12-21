import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../models/partida.dart';
import '../repositories/auth_repository.dart';
import '../repositories/partidas_repository.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../repositories/invitaciones_repository.dart';
import '../theme/app_theme.dart';
import 'invitacion_partida_dialog.dart';
import 'nueva_partida_screen.dart';
import 'seleccion_nombres_screen.dart';
import 'unirse_partida_dialog.dart';

class InicioScreen extends StatefulWidget {
  final String nombre;
  final PartidasRepository partidasRepository;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;
  final AuthRepository authRepository;
  final InvitacionesRepository? invitacionesRepository;

  const InicioScreen({
    super.key,
    required this.nombre,
    required this.partidasRepository,
    required this.nombresRepository,
    required this.eleccionesRepository,
    required this.authRepository,
    this.invitacionesRepository,
  });

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  List<Partida> partidas = [];
  bool _cerrandoSesion = false;
  bool _cargandoPartidas = false;
  bool _errorCargaPartidas = false;

  @override
  void initState() {
    super.initState();
    _cargarPartidas();
  }

  Future<void> _cargarPartidas() async {
    if (_cargandoPartidas) return;

    setState(() {
      _cargandoPartidas = true;
      _errorCargaPartidas = false;
    });

    try {
      final lista = await widget.partidasRepository.obtenerPartidas();

      if (!mounted) return;

      setState(() {
        partidas = lista;
        _cargandoPartidas = false;
        _errorCargaPartidas = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargandoPartidas = false;
        _errorCargaPartidas = true;
      });
    }
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.marfil,
          title: const Text(
            'Cerrar sesión',
            style: TextStyle(
              fontFamily: 'serif',
              color: AppTheme.textoPrincipal,
            ),
          ),
          content: const Text(
            '¿Quieres cerrar tu sesión? '
            'Tendrás que volver a iniciar sesión con Google para entrar.',
            style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      _cerrandoSesion = true;
    });

    try {
      await widget.authRepository.cerrarSesion();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cerrandoSesion = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se ha podido cerrar la sesión.')),
      );
    }
  }

  Future<void> _nuevaPartida() async {
    final genero = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const NuevaPartidaScreen()),
    );

    if (genero == null || !mounted) return;

    final incluirUnisex = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.marfil,
          title: const Text(
            '¿Incluir nombres Unisex?',
            style: TextStyle(
              fontFamily: 'Georgia',
              color: AppTheme.textoPrincipal,
            ),
          ),
          content: const Text(
            'Además de los nombres de la baraja elegida, '
            'podrás descubrir nombres Unisex en esta partida.',
            style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              key: const ValueKey('nueva_partida_unisex_no'),
              child: const Text('No, gracias'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              key: const ValueKey('nueva_partida_unisex_si'),
              child: const Text('Sí, incluirlos'),
            ),
          ],
        );
      },
    );

    if (incluirUnisex == null || !mounted) return;

    final nombrePartida = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DialogoNombrePartida(),
    );

    if (nombrePartida == null || !mounted) return;

    final partida = await widget.partidasRepository.crearPartida(
      genero,
      incluirUnisex: incluirUnisex,
      nombre: nombrePartida,
    );

    if (!mounted) return;

    final lista = await widget.partidasRepository.obtenerPartidas();

    if (!mounted) return;

    setState(() {
      partidas = lista;
    });

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeleccionNombresScreen(
          partida: partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );
  }

  void _abrirPartida(Partida partida) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeleccionNombresScreen(
          partida: partida,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
        ),
      ),
    );
  }

  void _mostrarInvitacion(Partida partida) {
    final repositorio = widget.invitacionesRepository;

    if (repositorio == null) return;

    showDialog<void>(
      context: context,
      builder: (_) => InvitacionPartidaDialog(
        partida: partida,
        invitacionesRepository: repositorio,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: const Text(
          'Nombres',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 24,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _cerrandoSesion ? null : _cerrarSesion,
            key: const ValueKey('inicio_cerrar_sesion'),
            icon: _cerrandoSesion
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cabecera(),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Partidas',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 25,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textoPrincipal,
                        ),
                      ),
                      Text(
                        '${partidas.length} '
                        '${partidas.length == 1 ? 'partida' : 'partidas'}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.verdeOliva,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _cargandoPartidas
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : _errorCargaPartidas
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.cloud_off_outlined,
                                      size: 48,
                                      color: AppTheme.verdeOliva,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No se han podido cargar las partidas.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppTheme.textoPrincipal,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    OutlinedButton.icon(
                                      onPressed: _cargarPartidas,
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Reintentar'),
                                      key: const ValueKey('inicio_reintentar_carga'),
                                    ),
                                  ],
                                ),
                              )
                            : partidas.isEmpty
                                ? _pantallaVacia()
                                : ListView.separated(
                                    itemCount: partidas.length,
                                    padding: const EdgeInsets.only(bottom: 16),
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      return _tarjetaPartida(partidas[index]);
                                    },
                                  ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _nuevaPartida,
                      icon: const Icon(Icons.add),
                      label: const Text('Nueva partida'),
                      key: const ValueKey('inicio_nueva_partida'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.invitacionesRepository == null
                          ? null
                          : _unirsePartida,
                      icon: const Icon(Icons.group_add_outlined),
                      label: const Text('Unirme a una partida'),
                      key: const ValueKey('inicio_unirse_partida'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cabecera() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.verdeClaro,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Hola, ${widget.nombre}!',
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 27,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Vuestros nombres empiezan aquí. '
                  'Cada elección os acerca un poquito más.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.verdeOliva,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.spa_outlined, size: 48, color: AppTheme.verdeOliva),
        ],
      ),
    );
  }

  Widget _tarjetaPartida(Partida partida) {
    final esMasculino = partida.genero == 'Masculino';

    final color = esMasculino ? AppTheme.verdeOliva : const Color(0xFFAD8C78);

    final icono = esMasculino
        ? Icons.eco_outlined
        : Icons.local_florist_outlined;

    // En producción todas las partidas de Supabase tienen creadorId.
    // El valor null se conserva como compatibilidad con el repositorio local.
    final esPropietario =
        partida.creadorId == null ||
        partida.creadorId == widget.authRepository.usuarioId;

    return Slidable(
      key: ValueKey(partida.id),
      endActionPane: esPropietario
          ? ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.28,
              children: [
                SlidableAction(
                  onPressed: (_) => _confirmarEliminacion(partida),
                  backgroundColor: const Color(0xFFAD625A),
                  foregroundColor: Colors.white,
                  icon: Icons.delete_outline,
                  label: 'Eliminar',
                  borderRadius: BorderRadius.circular(20),
                ),
              ],
            )
          : null,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => _abrirPartida(partida),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.verdeClaro),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icono, color: color, size: 27),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        partida.nombre,
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textoPrincipal,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${esPropietario ? 'Tu partida' : 'Compartida'}'
                        ' · Nombres ${partida.genero.toLowerCase()}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.verdeOliva,
                        ),
                      ),
                    ],
                  ),
                ),
                if (esPropietario && widget.invitacionesRepository != null)
                  IconButton(
                    tooltip: 'Compartir partida',
                    onPressed: () => _mostrarInvitacion(partida),
                    icon: const Icon(
                      Icons.copy_outlined,
                      color: AppTheme.verdeOliva,
                    ),
                  ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppTheme.verdeSalvia,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pantallaVacia() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: const BoxDecoration(
                  color: AppTheme.verdeClaro,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  size: 58,
                  color: AppTheme.verdeOliva,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Todo empieza con una elección',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 22,
                  color: AppTheme.textoPrincipal,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Todavía no tienes partidas.\n'
                'Crea la primera y empieza a descubrir nombres.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: AppTheme.verdeOliva,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmarEliminacion(Partida partida) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.marfil,
          title: const Text(
            'Eliminar partida',
            style: TextStyle(
              fontFamily: 'serif',
              color: AppTheme.textoPrincipal,
            ),
          ),
          content: Text(
            '¿Estás seguro de que quieres eliminar '
            '"${partida.nombre}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFAD625A),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    await widget.partidasRepository.eliminarPartida(partida);

    if (!mounted) return;

    final lista = await widget.partidasRepository.obtenerPartidas();

    if (!mounted) return;

    setState(() {
      partidas = lista;
    });
  }

  Future<void> _unirsePartida() async {
    final invitacionesRepository = widget.invitacionesRepository;
    final usuarioId = widget.authRepository.usuarioId;

    if (invitacionesRepository == null || usuarioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se puede procesar la invitación en este momento.'),
        ),
      );
      return;
    }

    final partidaUuid = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          UnirsePartidaDialog(invitacionesRepository: invitacionesRepository),
    );

    if (partidaUuid == null || !mounted) return;

    try {
      await widget.partidasRepository.cargarPartidas(usuarioId);
      await widget.eleccionesRepository.cargarElecciones(usuarioId);

      final lista = await widget.partidasRepository.obtenerPartidas();

      if (!mounted) return;

      setState(() {
        partidas = lista;
      });

      final partida = lista.where((p) => p.uuid == partidaUuid).firstOrNull;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            partida == null
                ? 'Te has unido a la partida correctamente.'
                : 'Te has unido a «${partida.nombre}».',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Te has unido, pero no se ha podido actualizar la lista. '
            'Vuelve a intentarlo.',
          ),
        ),
      );
    }
  }
}

class _DialogoNombrePartida extends StatefulWidget {
  const _DialogoNombrePartida();

  @override
  State<_DialogoNombrePartida> createState() => _DialogoNombrePartidaState();
}

class _DialogoNombrePartidaState extends State<_DialogoNombrePartida> {
  final TextEditingController _controladorNombre = TextEditingController();

  @override
  void dispose() {
    _controladorNombre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.marfil,
      title: const Text(
        'Pon nombre a tu partida',
        style: TextStyle(fontFamily: 'Georgia', color: AppTheme.textoPrincipal),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Puedes darle un nombre para identificarla. '
            'Si lo dejas vacío, le asignaremos uno automáticamente.',
            style: TextStyle(height: 1.5, color: AppTheme.textoPrincipal),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controladorNombre,
            autofocus: true,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            key: const ValueKey('nueva_partida_nombre'),
            decoration: const InputDecoration(
              labelText: 'Nombre de la partida',
              hintText: 'Ej. Nombres favoritos',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          key: const ValueKey('nueva_partida_nombre_automatico'),
          child: const Text('Nombre automático'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(_controladorNombre.text);
          },
          key: const ValueKey('nueva_partida_crear'),
          child: const Text('Crear partida'),
        ),
      ],
    );
  }
}
