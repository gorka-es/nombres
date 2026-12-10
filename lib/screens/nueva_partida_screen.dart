
import 'package:material_ui/material_ui.dart';

class NuevaPartidaScreen extends StatelessWidget {
  const NuevaPartidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva partida'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            const Text(
              '¿Qué tipo de nombres buscas?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Elige el género para comenzar tu partida.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // Nombres masculinos
            _crearOpcion(
              context,
              titulo: 'Nombres masculinos',
              icono: Icons.boy,
              color: Colors.blue,
            ),

            const SizedBox(height: 20),

            // Nombres femeninos
            _crearOpcion(
              context,
              titulo: 'Nombres femeninos',
              icono: Icons.girl,
              color: Colors.pink,
            ),
          ],
        ),
      ),
    );
  }

  Widget _crearOpcion(
    BuildContext context, {
    required String titulo,
    required IconData icono,
    required Color color,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).pop(
            titulo.contains('masculinos') ? 'Masculino' : 'Femenino',
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Icon(icono, size: 40, color: color),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios),
            ],
          ),
        ),
      ),
    );
  }
}
