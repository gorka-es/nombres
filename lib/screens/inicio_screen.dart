
import 'package:flutter/material.dart';
import '../models/partida.dart';
import '../services/partidas_service.dart';
import 'nueva_partida_screen.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'seleccion_nombres_screen.dart';

class InicioScreen extends StatefulWidget {
  final String nombre;

  const InicioScreen({
    super.key,
    required this.nombre,
  });

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  List<Partida> partidas = [];

  @override
  void initState() {
    super.initState();
    partidas = PartidasService.obtenerPartidas();
  }

  Future<void> _nuevaPartida() async {
    final genero = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const NuevaPartidaScreen(),
      ),
    );
    if (genero == null || !mounted) return;
    // Crear y guardar la partida.
    final partida = await PartidasService.crearPartida(genero);
    if (!mounted) return;
    // Actualizar la lista de partidas.
    setState(() {
      partidas = PartidasService.obtenerPartidas();
    });
    // Entrar directamente en la partida creada.
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeleccionNombresScreen(
          partida: partida,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis partidas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¡Hola, ${widget.nombre}!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Aquí podrás gestionar tus partidas.'),
            const SizedBox(height: 24),

            Expanded(
              child: partidas.isEmpty
                  ? _pantallaVacia()
                  : ListView.builder(
                      itemCount: partidas.length,
                      itemBuilder: (context, index) {
                        final partida = partidas[index];

                        final esMasculino =
                            partida.genero == 'Masculino';

                        final color = esMasculino
                            ? Colors.blue
                            : Colors.pink;

                        return Slidable(
                          key: ValueKey(partida.id),

                          endActionPane: ActionPane(
                            motion: const DrawerMotion(),
                            extentRatio: 0.25,
                            children: [
                              SlidableAction(
                                onPressed: (_) {
                                  _confirmarEliminacion(partida);
                                },
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                icon: Icons.delete,
                                label: 'Eliminar',
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ],
                          ),

                          child: Card(
                            child: ListTile(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SeleccionNombresScreen(
                                      partida: partida,
                                    ),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.15),
                                child: Icon(
                                  Icons.favorite,
                                  color: color,
                                ),
                              ),
                              title: Text(partida.nombre),
                              subtitle: Text(
                                'Nombres ${partida.genero.toLowerCase()}',
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 18,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _nuevaPartida,
                icon: const Icon(Icons.add),
                label: const Text('Nuevo nombre'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pantallaVacia() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.favorite_border,
            size: 64,
            color: Colors.pinkAccent,
          ),
          const SizedBox(height: 16),
          const Text(
            'Todavía no tienes partidas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '¡Crea una para empezar a elegir nombres!',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminacion(Partida partida) async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Eliminar partida'),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${partida.nombre}"?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.of(context).pop(true);
            },
            child: const Text('Eliminar'),
          ),
        ],
      );
    },
  );

  if (confirmar != true || !mounted) return;

  await PartidasService.eliminarPartida(partida.id);

  if (!mounted) return;

  setState(() {
    partidas = PartidasService.obtenerPartidas();
  });
}
}
