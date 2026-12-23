import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/genero_visual.dart';

class NuevaPartidaScreen extends StatelessWidget {
  const NuevaPartidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      appBar: AppBar(
        title: const Text('Nueva partida'),
        backgroundColor: AppTheme.marfil,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),

                Container(
                  width: 76,
                  height: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.verdeClaro,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.spa_outlined,
                    size: 38,
                    color: AppTheme.verdeOliva,
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  '¿Qué tipo de nombres buscas?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textoPrincipal,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Elige una opción para comenzar a descubrir nombres.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppTheme.textoPrincipal,
                  ),
                ),

                const SizedBox(height: 40),

                _crearOpcion(
                  context,
                  titulo: 'Nombres masculinos',
                  descripcion: 'Descubre nombres de niño',
                  icono: GeneroVisual.masculinoIcono,
                  color: GeneroVisual.masculinoColor,
                  fondo: GeneroVisual.masculinoFondo,
                  genero: 'Masculino',
                  key: const ValueKey('nueva_partida_masculino'),
                ),

                const SizedBox(height: 18),

                _crearOpcion(
                  context,
                  titulo: 'Nombres femeninos',
                  descripcion: 'Descubre nombres de niña',
                  icono: GeneroVisual.femeninoIcono,
                  color: GeneroVisual.femeninoColor,
                  fondo: GeneroVisual.femeninoFondo,
                  genero: 'Femenino',
                  key: const ValueKey('nueva_partida_femenino'),
                ),

                const Spacer(),

                const Text(
                  'No hay elecciones definitivas. Puedes cambiar de opinión en cualquier momento.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppTheme.textoPrincipal,
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _crearOpcion(
    BuildContext context, {
    required Key key,
    required String titulo,
    required String descripcion,
    required IconData icono,
    required Color color,
    required Color fondo,
    required String genero,
  }) {
    return Material(
      color: AppTheme.blanco,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.of(context).pop(genero);
        },
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.verdeClaro, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: fondo,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icono, size: 32, color: color),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      descripcion,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textoPrincipal.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: AppTheme.verdeOliva,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
