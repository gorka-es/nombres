
import 'package:material_ui/material_ui.dart';

import '../models/nombre.dart';
import '../models/eleccion_nombre.dart';
import '../theme/app_theme.dart';

class TarjetaNombre extends StatelessWidget {
  final Nombre nombre;
  final String genero;
  final EstadoEleccion? estado;
  final GlobalKey? captureKey;
  final bool modoLectura;
  final VoidCallback? onAlternarModoLectura;

  const TarjetaNombre({
    super.key,
    required this.nombre,
    required this.genero,
    this.estado,
    this.captureKey,
    this.modoLectura = false,
    this.onAlternarModoLectura,
  });

  static const double ancho = 320;
  static const double alto = 520;

  @override
  Widget build(BuildContext context) {
    final esMasculino = genero == 'Masculino';

    final colorAcento = esMasculino
        ? AppTheme.verdeOliva
        : const Color(0xFFAD8C78);

    final colorFondo = esMasculino
        ? AppTheme.verdeClaro
        : const Color(0xFFF0E5DC);

    return Center(
      child: RepaintBoundary(
        key: captureKey,
        child: SizedBox(
          width: ancho,
          height: alto,
          child: Container(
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 30,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 60 > 0
                            ? constraints.maxHeight - 60
                            : 0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: colorFondo,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.spa_outlined,
                              color: colorAcento,
                              size: 29,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            nombre.nombre,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 46,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textoPrincipal,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: 48,
                            height: 1.5,
                            color: AppTheme.verdeSalvia,
                          ),
                          const SizedBox(height: 20),

                          // Espacio reservado para el estado.
                          SizedBox(
                            height: 38,
                            child: _construirEstadoActual(estado),
                          ),

                          _construirEtiqueta('ORIGEN Y REFERENCIAS'),
                          const SizedBox(height: 8),
                          Text(
                            nombre.referencias.isEmpty
                                ? 'Sin referencias disponibles'
                                : nombre.referencias,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                              height: 1.6,
                              color: AppTheme.textoPrincipal.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          _construirEtiqueta('SIGNIFICADO'),
                          const SizedBox(height: 8),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onAlternarModoLectura,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: modoLectura ? 120 : 66,
                                  child: SingleChildScrollView(
                                    physics: modoLectura
                                        ? const ClampingScrollPhysics()
                                        : const NeverScrollableScrollPhysics(),
                                    child: Text(
                                      nombre.significado.isEmpty
                                          ? 'Significado no disponible'
                                          : nombre.significado,
                                      maxLines: modoLectura ? null : 3,
                                      overflow: modoLectura
                                          ? TextOverflow.visible
                                          : TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.6,
                                        color: AppTheme.textoPrincipal,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      modoLectura
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.touch_app_outlined,
                                      size: 15,
                                      color: AppTheme.verdeOliva,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      modoLectura ? 'Cerrar' : 'Leer',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppTheme.verdeOliva,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirEstadoActual(EstadoEleccion? estado) {
    if (estado == EstadoEleccion.meGusta) {
      return _construirEstado(
        icono: Icons.favorite,
        texto: 'Te gusta',
        color: const Color(0xFFAD706D),
      );
    }

    if (estado == EstadoEleccion.favorito) {
      return _construirEstado(
        icono: Icons.star_rounded,
        texto: 'Tu favorito',
        color: AppTheme.verdeOliva,
      );
    }

    return const SizedBox.expand();
  }

  Widget _construirEstado({
    required IconData icono,
    required String texto,
    required Color color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icono, color: color, size: 20),
        const SizedBox(width: 7),
        Text(
          texto,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _construirEtiqueta(String texto) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppTheme.verdeOliva,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    );
  }
}
