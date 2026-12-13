import 'package:material_ui/material_ui.dart';

import 'inicio_screen.dart';
import '../repositories/almacenamiento_repository.dart';
import '../repositories/partidas_repository.dart';
import '../repositories/nombres_repository.dart';
import '../repositories/elecciones_repository.dart';
import '../theme/app_theme.dart';
import '../repositories/auth_repository.dart';

class BienvenidaScreen extends StatefulWidget {
  final AlmacenamientoRepository almacenamiento;
  final PartidasRepository partidasRepository;
  final NombresRepository nombresRepository;
  final EleccionesRepository eleccionesRepository;
  final AuthRepository authRepository;

  const BienvenidaScreen({
    super.key,
    required this.almacenamiento,
    required this.partidasRepository,
    required this.nombresRepository,
    required this.eleccionesRepository,
    required this.authRepository,
  });

  @override
  State<BienvenidaScreen> createState() => _BienvenidaScreenState();
}

class _BienvenidaScreenState extends State<BienvenidaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    if (!_formKey.currentState!.validate()) return;

    final nombre = _nombreController.text.trim();

    await widget.almacenamiento.guardarNombre(nombre);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => InicioScreen(
          nombre: nombre,
          partidasRepository: widget.partidasRepository,
          nombresRepository: widget.nombresRepository,
          eleccionesRepository: widget.eleccionesRepository,
          authRepository: widget.authRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.marfil,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Ilustración principal.
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        color: AppTheme.verdeClaro,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.arena, width: 1),
                      ),
                      child: const Icon(
                        Icons.spa_outlined,
                        size: 62,
                        color: AppTheme.verdeOliva,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Nombre de la aplicación.
                    const Text(
                      'Nombres',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 43,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textoPrincipal,
                        letterSpacing: 1.2,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Separador decorativo.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(width: 55, height: 1, color: AppTheme.arena),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(
                            Icons.favorite,
                            size: 15,
                            color: AppTheme.verdeOliva,
                          ),
                        ),
                        Container(width: 55, height: 1, color: AppTheme.arena),
                      ],
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Cada nombre tiene una historia.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 23,
                        height: 1.4,
                        color: AppTheme.textoPrincipal,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Vamos a descubrir juntos nombres especiales '
                      'y encontrar aquellos que os enamoren.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: AppTheme.verdeOliva,
                      ),
                    ),

                    const SizedBox(height: 42),

                    // Tarjeta del formulario.
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppTheme.verdeClaro,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.textoPrincipal.withValues(
                              alpha: 0.05,
                            ),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Antes de empezar...',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 21,
                              color: AppTheme.textoPrincipal,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            '¿Cómo te llamas?',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.verdeOliva,
                            ),
                          ),

                          const SizedBox(height: 18),

                          TextFormField(
                            controller: _nombreController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              hintText: 'Escribe tu nombre',
                              prefixIcon: Icon(
                                Icons.person_outline,
                                color: AppTheme.verdeOliva,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Escribe tu nombre para continuar';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _continuar(),
                          ),

                          const SizedBox(height: 22),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _continuar,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 3),
                                child: Text('Comenzar'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.eco_outlined,
                          size: 15,
                          color: AppTheme.verdeSalvia,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Una bonita historia empieza aquí',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.verdeOliva,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
